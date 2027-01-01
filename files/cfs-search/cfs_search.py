# Stops looking for the CFS while its USB adapter is unplugged, makes the CFS use the temperatures of
# the slicer, and keeps it feeding when its USB connection drops during a print.
#
# This file may be distributed under the terms of the GNU GPLv3 license.
import logging
import os
import re
import sys

CHECK_INTERVAL = 5.
FEED_INTERVAL = 5.
FEED_TIMEOUT = 30.
REFILL_LENGTH = 20


class CfsSearch:
    def __init__(self, config):
        # Without the CFS sections there is nothing to do, and Klipper has to start anyway.
        if not config.has_section('auto_addr'):
            return
        self.printer = config.get_printer()
        self.reactor = self.printer.get_reactor()
        self.port = config.getsection('serial_485 serial485').get('serial')
        self.printer.register_event_handler('klippy:connect', self._handle_connect)
        CfsTemps(self.printer)
        CfsFeed(self.printer)

    def _handle_connect(self):
        auto_addr = self.printer.lookup_object('auto_addr')
        self.get_slave_info = auto_addr.get_slave_info
        auto_addr.get_slave_info = self._get_slave_info

    # First step of every search round of auto_addr: wait here while there is nothing to look for.
    def _get_slave_info(self, dev_table_map):
        while (not os.path.exists(self.port) and not self.printer.is_shutdown()
               and not any(box.online for box in dev_table_map.addr_manager_table)):
            self.reactor.pause(self.reactor.monotonic() + CHECK_INTERVAL)
        self.get_slave_info(dev_table_map)


# The CFS takes the temperatures from its material database, or 220 when it does not know the filament,
# and goes back to the part while the nozzle is still at the temperature of the purge. Print with the
# temperature of the file, and wait for it before going back.
class CfsTemps:
    def __init__(self, printer):
        self.printer = printer
        self.file = None
        self.temps = self.first_layer = []
        self.print_temp = 0
        printer.register_event_handler('klippy:ready', self._handle_ready)

    def _handle_ready(self):
        try:
            self.sdcard = self.printer.lookup_object('virtual_sdcard')
            self.extruder = self.printer.lookup_object('extruder')
            self.gcode = self.printer.lookup_object('gcode')
            self.action = self.printer.lookup_object('box').box_action
            self.stock_temp = self.action.get_material_target_temp
            self.stock_flush_temp = self.action.get_flush_temp
            self.stock_extrude = self.action.Tn_Extrude
        except Exception:
            logging.exception('cfs_search: the temperatures of the CFS were not changed')
            return
        self.action.get_material_target_temp = self._get_temp
        self.action.get_flush_temp = self._get_flush_temp
        self.action.Tn_Extrude = self._extrude

    # Temperatures of the filaments of the file, 0 for the ones that the print does not use.
    def _read_file(self):
        current = self.sdcard.current_file
        if current is self.file:
            return
        self.file, self.temps, self.first_layer = current, [], []
        if current is None:
            return
        with open(current.name, 'rb') as f:
            f.seek(max(0, os.path.getsize(current.name) - 262144))
            end = f.read()

        def values(name):
            found = re.search(rb'^; ' + name + rb' = ([\d., ]+)', end, re.M)
            return [float(v) for v in found.group(1).split(b',')] if found else []
        temps = values(b'nozzle_temperature')
        first_layer = values(b'nozzle_temperature_initial_layer')
        used = values(rb'filament used \[mm\]') or temps
        self.temps = [int(t) if u else 0 for t, u in zip(temps, used)]
        self.first_layer = [int(t) if u else 0 for t, u in zip(first_layer, used)]

    def _file_temp(self, tnn):
        self._read_file()
        temps = self.sdcard.layer <= 1 and self.first_layer or self.temps
        state = self.action.box_state
        for i, temp in enumerate(temps):
            if temp and state.Tnn_map.get(state.Tn_map.get('T%d' % i)) == tnn:
                return temp
        return 0

    def _get_temp(self, tnn):
        try:
            # After a pause: keep the temperature that the print had.
            resumed = self.sdcard.resume_tnn
            if resumed and self.action.box_state.Tnn_map.get(resumed) == tnn:
                target = self.extruder.get_heater().target_temp
                if target:
                    return int(target)
            temp = self._file_temp(tnn)
            if temp:
                return temp
        except Exception:
            logging.exception('cfs_search')
        return self.stock_temp(tnn)

    # The purge itself is never colder than the one of the firmware.
    def _get_flush_temp(self, last_tnn, tnn):
        last, current, flush = self.stock_flush_temp(last_tnn, tnn)
        self.print_temp = current
        return last, current, max([flush] + [self.stock_temp(t) for t in (last_tnn, tnn) if t])

    # Every purge ends here, with the nozzle next to the purge chute. It drips while it cools down, so
    # wait over the chute and fill it again before cleaning it.
    def _extrude(self, length, velocity, temp, *args, **kwargs):
        done = self.stock_extrude(length, velocity, temp, *args, **kwargs)
        target, self.print_temp = self.print_temp, 0
        if done and length > 0 and target and temp > target:
            self.gcode.run_script_from_command(
                'G90\nG0 Y%.2f F8000\nM104 S%d\nTEMPERATURE_WAIT SENSOR=extruder MAXIMUM=%d\n'
                'SAVE_GCODE_STATE NAME=cfs_refill\nM83\nG1 E%d F180\nM400\n'
                'RESTORE_GCODE_STATE NAME=cfs_refill'
                % (self.action.boxcfg.extrude_pos_y, target, target + 1, REFILL_LENGTH))
            self.action.strike_clean_box()
        return done


# When the CFS connects again after a cut, the firmware sends it to idle even during a print, and the
# extruder ends up printing in the air. Keep it feeding, and pause the print when it does not come back.
class CfsFeed:
    def __init__(self, printer):
        self.printer = printer
        self.reactor = printer.get_reactor()
        self.feeding = self.lost = None
        printer.register_event_handler('klippy:ready', self._handle_ready)

    def _handle_ready(self):
        try:
            box = self.printer.lookup_object('box')
            self.sdcard = self.printer.lookup_object('virtual_sdcard')
            self.gcode = self.printer.lookup_object('gcode')
            self.action = box.box_action
            self.stock_set_mode = self.action.communication_set_box_mode
            self.stock_check = box.box_connect_state_check
        except Exception:
            logging.exception('cfs_search: the CFS will not feed again after a cut')
            return
        self.action.communication_set_box_mode = self._set_mode
        box.box_connect_state_check = self._check

    # What the commands of the print ask for is what the CFS has to be doing. The idle after a cut comes
    # from a background task instead: the reactor is the caller (the firmware itself leaves no frames).
    def _set_mode(self, addr, m, num='0'):
        if sys._getframe(1).f_code.co_name != 'invoke':
            self.feeding = (addr, m, num) if m == 'PRINT' else None
        elif m == 'IDLE' and self.feeding and self.sdcard.is_active():
            logging.info('cfs_search: the CFS is back, keep feeding %s', self.feeding)
            return self.stock_set_mode(*self.feeding)
        return self.stock_set_mode(addr, m, num)

    # Last step of every round of the process of the firmware that watches the CFS, once a second.
    def _check(self):
        self.stock_check()
        try:
            self._keep_feeding()
        except Exception:
            logging.exception('cfs_search')

    def _keep_feeding(self):
        if not self.feeding or not self.sdcard.is_active():
            self.lost = None
            return
        box = self.action.box_state.Tn_data['T%d' % self.feeding[0]]
        connected = box['state'] == 'connect'
        if connected and str(box['mode']) == '2':
            self.lost = None
            return
        now = self.reactor.monotonic()
        if self.lost is None:
            self.lost = now
            self.retry = now + FEED_INTERVAL
        if connected and now >= self.retry:
            self.retry = now + FEED_INTERVAL
            self.stock_set_mode(*self.feeding)
        if now - self.lost > FEED_TIMEOUT:
            self.lost = None
            self.reactor.register_callback(self._pause)

    def _pause(self, eventtime):
        try:
            self.gcode.respond_info('The CFS stopped feeding and did not come back: print paused')
            self.gcode.run_script('PAUSE')
        except Exception:
            logging.exception('cfs_search')


def load_config(config):
    return CfsSearch(config)

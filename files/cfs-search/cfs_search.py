# Stops looking for the CFS while its USB adapter is unplugged.
#
# This file may be distributed under the terms of the GNU GPLv3 license.
import os

CHECK_INTERVAL = 5.


class CfsSearch:
    def __init__(self, config):
        # Without the CFS sections there is nothing to do, and Klipper has to start anyway.
        if not config.has_section('auto_addr'):
            return
        self.printer = config.get_printer()
        self.reactor = self.printer.get_reactor()
        self.port = config.getsection('serial_485 serial485').get('serial')
        self.printer.register_event_handler('klippy:connect', self._handle_connect)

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


def load_config(config):
    return CfsSearch(config)

# Switches without a real pin, for the [output_pin] sections of adaptive-print.cfg.
# Klipper only stores their value: START_PRINT reads it.
#
# This file may be distributed under the terms of the GNU GPLv3 license.

class SwitchPin:
    def setup_max_duration(self, max_duration):
        pass

    def setup_start_value(self, start_value, shutdown_value, is_static=False):
        pass

    def set_digital(self, print_time, value):
        pass


class PowerScriptSwitches:
    def __init__(self, config):
        self.pins = config.get_printer().lookup_object('pins')
        self.pins.register_chip('ps_switch', self)

    def setup_pin(self, pin_type, pin_params):
        if pin_type != 'digital_out':
            raise self.pins.error("ps_switch pins can only be on or off")
        return SwitchPin()


def load_config(config):
    return PowerScriptSwitches(config)

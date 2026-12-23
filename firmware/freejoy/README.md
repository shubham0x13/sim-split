# FreeJoy Configs

Ready-made [FreeJoy](https://github.com/FreeJoy-Team/FreeJoy) configs for SimSplit with the WeAct Studio BluePill Plus (STM32F103C8T6), made with FreeJoy **v1.7.3**.

> [!NOTE]
> If you use a different FreeJoy version, check the settings after loading the config, before writing it to the device.

| File                                             | Description                                                  |
| :----------------------------------------------- | :----------------------------------------------------------- |
| [`sim-split-default.cfg`](sim-split-default.cfg) | All four ports: H-shifter, button box, handbrake and pedals. |

## Usage

1. Flash FreeJoy to the module (see the [FreeJoy wiki](https://github.com/FreeJoy-Team/FreeJoyWiki)).
2. Load a config in the FreeJoy Configurator and write it to the device.
3. Calibrate each axis. The configs leave calibration, filters, deadband and curves at FreeJoy's defaults, since they depend on your sensors.

## Pin Settings

All configs use these settings. To set up FreeJoy yourself, start from these.

| Pin | FreeJoy setting | Port                  |
| :-- | :-------------- | :-------------------- |
| PB5 | ShiftReg Latch  | Button box, H-shifter |
| PB6 | ShiftReg Clock  | Button box, H-shifter |
| PB7 | ShiftReg Data   | Button box            |
| PB8 | ShiftReg Data   | H-shifter             |
| PA1 | Axis Analog     | Handbrake             |
| PA3 | Axis Analog     | Throttle              |
| PA5 | Axis Analog     | Clutch                |
| PA7 | Axis Analog     | Brake                 |

Both shift registers use the `HC165 pull-up` type. FreeJoy numbers them by pin order, so the button box (PB7) is shift register 1 and the H-shifter (PB8) is shift register 2.

> [!IMPORTANT]
> Keep each button count a multiple of 8, even if fewer inputs are wired (a 6-position H-shifter still uses 8).

## Default Config

`sim-split-default.cfg` maps the ports as below.

| Port       | FreeJoy setting                            |
| :--------- | :----------------------------------------- |
| Button box | Shift register 1, 8 buttons → buttons 1–8  |
| H-shifter  | Shift register 2, 8 buttons → buttons 9–16 |
| Pedals     | X (throttle), Y (brake), Z (clutch)        |
| Handbrake  | Rx                                         |

The other axes are turned off, and the device shows up as `SimSplit`.

If the button box or H-shifter has more than one 74HC165, raise its button count by 8 per extra 74HC165 and map the new buttons. Raising the button box count also shifts the H-shifter's physical button numbers, so remap its buttons too.

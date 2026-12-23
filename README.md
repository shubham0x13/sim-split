# SimSplit - Sim Racing Input Hub

[![Release](https://img.shields.io/github/v/release/shubham0x13/sim-split)](https://github.com/shubham0x13/sim-split/releases)
[![License](https://img.shields.io/github/license/shubham0x13/sim-split)](LICENSE)
[![KiCad](https://img.shields.io/badge/KiCad-10.0-314CB0?logo=kicad&logoColor=white)](https://www.kicad.org/)

A carrier board for **WeAct Studio BluePill Plus and BlackPill** modules that connects DIY sim racing controls to a PC over one USB cable. Designed and tested with the **BluePill Plus (STM32F103C8T6)**; see [Module Compatibility](#module-compatibility) for the others. Four shielded RJ45 ports take standard Ethernet cables to an H-shifter, a button box, a handbrake and pedals. Connect only what you have.

<!-- markdownlint-disable MD033 -->
<div align="center">
  <img src="assets/images/board-front.png" width="45%" alt="SimSplit Top 3D View">
  &emsp;&emsp;
  <img src="assets/images/board-back.png" width="45%" alt="SimSplit Bottom 3D View">
</div>
<!-- markdownlint-enable MD033 -->

## Features & Specs

* **MCU:** WeAct Studio BluePill Plus (STM32F103C8T6) module, powered from its USB-C port. See [Module Compatibility](#module-compatibility) for other modules.
* **Digital inputs:** Two ports (H-shifter, button box), each reading 74HC165 shift registers: 8 inputs per register, chain more for more inputs. Both ports share the same `CLK` and `LOAD` pins and have separate `DATA` lines. See [Digital Ports](#digital-ports-h-shifter-button-box).
* **Analog inputs:** Two ports (handbrake, pedals) for four axes: handbrake, throttle, clutch and brake. See [Analog Ports](#analog-ports-handbrake-pedals).
* **Signal conditioning:**
  * 47 Ω series resistors on `CLK` and `LOAD` to damp reflections on long cables.
  * 10 kΩ pull-ups on both `DATA` lines, so an unplugged port reads as nothing pressed.
  * 470 kΩ pull-down on each analog input (an unplugged sensor reads 0), plus a 1 kΩ + 100 nF low-pass filter.
  * Separate sensor supply (`+3V3A`), filtered from the 3.3 V rail by a ferrite bead and capacitors.
* **Cabling:** Standard Cat5e/Cat6, with every signal sharing a twisted pair with a ground.
* **ESD protection (optional, recommended):** TVS diode footprints on the shift-register lines (not fitted by default). See [ESD Protection (Optional)](#esd-protection-optional).
* **Headers:** SWD (3V3, SWDIO, SWCLK, GND) and aux/expansion (3V3, 5V, PA10, PA9, PA8, GND).
* **Test points:** `TP101`–`TP104` on `+5V`, `+3V3`, `+3V3A` and `GND`, labelled on the silkscreen.
* **Chassis ground:** Solder jumper `JP101` (`CHASSIS GND`) ties the top-right mounting hole to GND. Open by default.
* **Dimensions:** 100 × 70 mm. Four M3 mounting holes at 92 × 62 mm.

## Pinout

<!-- markdownlint-disable MD033 -->
<div align="center">
  <img src="assets/images/board-top.png" width="45%" alt="SimSplit Top View">
  &emsp;&emsp;
  <img src="assets/images/board-bottom.png" width="45%" alt="SimSplit Bottom View">
</div>
<!-- markdownlint-enable MD033 -->

### RJ45 Ports

| Pin | H-Shifter (J101) | Button Box (J102) | Handbrake (J103) | Pedals (J104) |
| :-: | :--------------- | :---------------- | :--------------- | :------------ |
|  1  | GND              | GND               | GND              | GND           |
|  2  | DATA             | DATA              | Handbrake        | Throttle      |
|  3  | GND              | GND               | GND              | GND           |
|  4  | CLK              | CLK               | GND              | Clutch        |
|  5  | GND              | GND               | GND              | GND           |
|  6  | LOAD             | LOAD              | GND              | Brake         |
|  7  | GND              | GND               | GND              | GND           |
|  8  | +3V3             | +3V3              | +3V3A            | +3V3A         |

Any straight-through cable works, T568A or T568B, so wire by pin number. The cable shields connect to GND.

> [!WARNING]
> These are not Ethernet ports. Never connect them to a PC, router or switch, or to commercial sim gear with RJ45 plugs, which uses a different pinout. Either could damage the board or the device.

### MCU Pin Mapping

| Function                      | BluePill Plus | BlackPill |
| :---------------------------- | :------------ | :-------- |
| `LOAD` (shared by both ports) | PB5           | PB5       |
| `CLK` (shared by both ports)  | PB6           | PB6       |
| Button box `DATA`             | PB7           | PB7       |
| H-shifter `DATA`              | PB8           | PB8       |
| Handbrake                     | PA1           | PA0       |
| Throttle                      | PA3           | PA2       |
| Clutch                        | PA5           | PA4       |
| Brake                         | PA7           | PA6       |

## Module Compatibility

All of these modules fit the board.

| Module                                    | MCU                                       | Firmware                          | Status                       |
| :---------------------------------------- | :---------------------------------------- | :-------------------------------- | :--------------------------- |
| WeAct Studio BluePill Plus                | STM32F103C8T6                             | FreeJoy                           | Tested                       |
| WeAct Studio BluePill Plus                | STM32F103CBT6                             | FreeJoy                           | Untested (more flash)        |
| WeAct Studio BluePill Plus (CH32 version) | CH32F103 / CH32V103 / CH32V203 / CH32V303 | Other (see [Firmware](#firmware)) | Untested                     |
| WeAct Studio BlackPill V1.2 to V3.1       | STM32F401 / STM32F411                     | Other (see [Firmware](#firmware)) | Untested, analog pins differ |

The CH32 version of the BluePill Plus uses the same board and pinout, so it follows the BluePill Plus column in [MCU Pin Mapping](#mcu-pin-mapping).

On the BlackPill, `NRST` sits at a different position on one header, so the analog inputs move one pin down (see [MCU Pin Mapping](#mcu-pin-mapping)). Everything else lines up. BlackPill V1.3 and later also have the on-board KEY button on PA0, so pressing it disturbs the handbrake reading.

> [!NOTE]
> WeAct Studio modules have an unpopulated SPI flash footprint on PA4–PA7. On a BlackPill, a fitted flash chip interferes with the clutch and brake inputs, so use a module without one.

## Building

### Manufacturing & Downloads

Ready-to-order fabrication files are available in the [Releases](https://github.com/shubham0x13/sim-split/releases) tab. Each release includes:

* **Gerber `.zip` file**
* **Assembly files** (Interactive HTML BOM for easy hand-soldering and standard CSV BOM)
* **Schematic PDF**

The STEP 3D model is not included, since the RJ45 jack model can't be redistributed (see [3D Models](libs/sim-split.3dshapes/README.md)). To build it locally, download the RJ45 model with `just models`, then run `just step` (see [Generating Files](#generating-files)).

**PCB specs:** 2 layers, 1.6 mm recommended.

### Additional Parts

Not on the board's BOM:

* **2× 1×20 female headers, 2.54 mm** (recommended): makes the module removable. The module can also be soldered directly; both fit over the parts beneath it.
* **1× 1×4 female header, 2.54 mm** (optional), same height as the 1×20 headers: only needed to use the board's SWD header (J105) with a socketed module, since J105 connects to the module's own SWD pins. Otherwise, program the module through its own SWD pins.
* **Cat5e/Cat6 cables and RJ45 plugs.**

### ESD Protection (Optional)

`D101`–`D106` are SOD-323 TVS diode footprints on the `DATA`, `CLK` and `LOAD` lines of the two digital ports, on the bottom side below each jack. They are marked DNP and the board works without them, but fitting them is recommended: the cables run out to controls you touch, so static can reach the shift-register lines.

The intended part is the **Toshiba DF2B7AFU** (5.5 V, bidirectional). The **Diodes Incorporated D5V0FA1B2WS-7** (5 V, bidirectional) also fits. If you fit a unidirectional part instead, its cathode band goes on pad 1, the signal side.

## Connecting Devices

### Digital Ports (H-Shifter, Button Box)

Each digital port needs a 74HC165 shift register at the other end of the cable: one for up to 8 buttons or switches, more chained together for more. This can be the [74HC165 Daisy-Chainable Shift Register Module](https://github.com/shubham0x13/74hc165-module), a generic 74HC165 board, or your own circuit, as long as it:

* runs at 3.3 V (the 74HC165 works from 2 V to 6 V),
* has a pull-up on each input, with buttons switching to GND (active-low),
* when chained, connects Q7 of each register to DS of the next.

Generic boards use different header pinouts, so wire them by signal name.

For the 74HC165 module, connect the cable to its **J2 (OUT)**, either through a 5-pin JST-XH connector or with the wires soldered directly:

| Module J2 Pin | Signal | RJ45 Pin   |
| :-----------: | :----- | :--------- |
|       1       | VCC    | 8          |
|       2       | DOUT   | 2          |
|       3       | LOAD   | 6          |
|       4       | CLK    | 4          |
|       5       | GND    | 1, 3, 5, 7 |

> [!TIP]
> A JST-XH crimp holds one wire. Join the four ground wires first, then crimp a single lead.

### Analog Ports (Handbrake, Pedals)

Each analog input reads a 0–3.3 V signal. Use a 10 kΩ linear potentiometer, an analog Hall sensor that runs at 3.3 V such as the SS49E (49E clones vary, so check the datasheet of your part), or a load cell with an amplifier:

* **Potentiometer:** outer pins to `+3V3A` and GND, middle pin (wiper) to the signal pin. Commercial pedals that only contain potentiometers, such as the Logitech G29's, should also work if you rewire them to this pinout.
* **Hall sensor:** VCC to `+3V3A`, GND to GND, output to the signal pin. A 100 nF capacitor between VCC and GND, close to the sensor, is recommended.
* **Load cell:** its output is only a few millivolts, so fit an instrumentation amplifier at the pedal, such as the INA333 with its REF pin tied to GND. Power the amplifier from `+3V3A`, with a 100 nF capacitor between its supply pins, and connect its output to the signal pin.

> [!WARNING]
> The analog inputs connect to STM32 ADC pins, which are **not** 5 V tolerant. Power sensors from `+3V3A` only, so their output stays within 0–3.3 V.

## Firmware

The board is designed for [FreeJoy](https://github.com/FreeJoy-Team/FreeJoy). Other firmware works too if it can read 74HC165 shift registers and ADC inputs on the pins in [MCU Pin Mapping](#mcu-pin-mapping).

| Firmware | Module                                        | Configs and settings                     |
| :------- | :-------------------------------------------- | :--------------------------------------- |
| FreeJoy  | BluePill Plus (STM32F103C8T6 / STM32F103CBT6) | [`firmware/freejoy/`](firmware/freejoy/) |

FreeJoy runs only on the STM32F103, so a CH32 BluePill Plus or a BlackPill needs other firmware. For the STM32F411 BlackPill, [FreeJoyX](https://github.com/anpeaco/FreeJoyX) is a FreeJoy fork with an F411 port. It is in early development and untested with SimSplit.

## Generating Files

All files can be regenerated with the included [justfile](justfile). It runs ERC and DRC first, then exports the Gerbers, drill files, BOMs, schematic PDF, STEP model, and 3D renders.

**Requirements:**

* [KiCad 10.0+](https://www.kicad.org/) (`kicad-cli` must be available in `PATH`)
* [just](https://just.systems/) command runner
* Python 3.10+ (Linux/macOS; Windows uses KiCad's bundled Python)
* [InteractiveHtmlBom](https://github.com/openscopeproject/InteractiveHtmlBom) (v2.13.0+)
* [easyeda2kicad](https://github.com/uPesy/easyeda2kicad.py) (optional, for `just models`)
* **Windows:** Git for Windows (must be in `PATH` to provide `sh.exe` for commands like `rm` and `mkdir`)

**Usage** (from the repository root):

```bash
just        # list commands
just models # download the RJ45 3D model (not included, see libs/sim-split.3dshapes/)
just all    # generate all files (fab files and Gerber zip, schematic PDF, renders, BOMs, STEP)
```

The STEP model and renders show the module on female headers. For the direct-solder build, open the module footprint's **Footprint Properties → 3D Models**, untick the models under `SOCKETED BUILD`, tick the ones under `DIRECT SOLDER BUILD`, and regenerate.

## Revision History

### Rev 2.0 (2026-12-23)

First published release. Changes from the unpublished Rev 1.0:

* **`DATA` pull-ups:** Rev 1.0 had 10 kΩ pull-downs on both `DATA` lines, so an unplugged port read as every button pressed. Rev 2.0 uses pull-ups.
* **ESD protection:** Added optional TVS diode footprints (`D101`–`D106`).
* **Test points:** Added `TP101`–`TP104`.

## License

This project is open-source hardware licensed under the **CERN-OHL-S v2**. See [LICENSE](LICENSE) for details.

The third-party 3D models in [`libs/sim-split.3dshapes/`](libs/sim-split.3dshapes/) are not covered by this license. See [their README](libs/sim-split.3dshapes/README.md) for sources and terms.

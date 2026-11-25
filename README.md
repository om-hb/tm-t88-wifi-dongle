# Build guide: WiFi dongle for the Epson TM-T88V

A small box that plugs into the DB25 serial port of an Epson TM-T88V receipt printer and puts it on your WiFi. Inside are an ESP32-C3 running [ESPHome](https://esphome.io/), an RS-232 level shifter and a 24V → 5V regulator. It takes its power from the printer's cash-drawer port, so there is no extra power supply. Home Assistant sees the printer as a network serial port and can print to it with the [ESC/POS Thermal Printer](https://github.com/cognitivegears/ha-escpos-thermal-printer) integration.

![The finished dongle](docs/images/build/03-dongle-closed.jpg)

![The dongle on the back of the printer](docs/images/build/05-on-printer-top.jpg)

**Skill level:** basic through-hole soldering. There are no SMD parts. The trickiest bits are eight short wire links on the RS-232 module and four wires to the DB25 connector.

> [!WARNING]
> **Disclaimer:** I'm a hobbyist, not an electronics engineer, and honestly I'm mostly figuring this out as I go. The dongle has been running on my printer without problems for a while, but I can't guarantee that it's safe or that it won't damage your printer, your ESP or anything else. Epson says that connecting anything other than a cash drawer to the drawer port voids the warranty. You build and use this entirely at your own risk, and I accept no liability for any damage. See also the warranty disclaimers in the [licenses](LICENSE).

> [!NOTE]
> As you might have guessed, this README and the guides were written by Claude Code, from the notes I took while building the dongle. I figured that's better than no documentation at all, which is what I'd have had time for otherwise. I've read through everything, but there may still be mistakes. If you find one, I'd be happy about a short note, for example as an [issue](https://github.com/om-hb/tm-t88-wifi-dongle/issues).

---

## How it works

```
Home Assistant ──WiFi──▶ ESP32-C3 SuperMini (ESPHome serial_proxy)
                                │ 3.3V UART (GPIO1 TX, GPIO3 RX)
                                ▼
                         MAX3232 module (HW-027)
                                │ RS-232 (±5.5V)
                                ▼
                         DB25 male ──▶ printer's serial port (UB-S01 board)

printer's drawer port (RJ12, 24V) ──▶ SIP-3 switching regulator ──▶ 5V
```

- Only four DB25 pins are used: 2 (TXD, data from the printer), 3 (RXD, data to the printer), 6 (DSR, held at "host ready" by a resistor) and 7 (ground).
- The DB25 has no power pin, so power comes from the **cash-drawer kick-out port** (RJ12) next to it. Its pin 4 carries 24V. The board accepts both straight and reversed 6P6C cables.
- You can also power it from any USB charger through the ESP's USB-C port, and plug USB in while it runs on 24V to flash it or read logs. A diode keeps the two supplies apart.

Schematic: [PDF](hardware/fab/pos-serial-dongle-schematic.pdf). The design notes (why each part is there) are in [pcb.md](docs/pcb.md).

## Will it fit your printer?

- **Built and tested on:** Epson TM-T88V (M244A) with the **UB-S01 serial interface board** (DB25 female on the back).
- Other Epson TM printers with a UB-S01 board and a 24V drawer port will likely work electrically, but this is **untested**.

## What you need

### PCB

Order the board from the Gerbers in [hardware/fab/pos-serial-dongle-gerbers.zip](hardware/fab/pos-serial-dongle-gerbers.zip). Upload the zip as-is to JLCPCB, PCBWay, Aisler or similar. Default settings are fine:

| Setting | Value |
|---|---|
| Layers | 2 |
| Size | 53 × 45 mm |
| Thickness | 1.6 mm |
| Min. track / spacing | 0.25 mm (standard rules) |

### Parts

| Ref | Part | Qty | Notes |
|---|---|---|---|
| U2 | **ESP32-C3 SuperMini**, preferably the **SuperMini Plus** | 1 | The common 22.5 × 18 mm board with USB-C. **Recommended: the Plus version.** The plain SuperMini's antenna is weak. Check that the pin labels `5V`, `G`, `3V3` match the dongle's silkscreen. |
| – | 1×8 female header, 2.54 mm (~8.5 mm tall) | 2 | Socket for the ESP on the dongle. |
| – | 1×8 male pin header, 2.54 mm | 2 | Soldered to the ESP. Often included with it. |
| U1 | **HW-027 mini MAX3232 module** (RS232 ↔ TTL, 15.9 × 9.4 mm) | 1 | The tiny one without a DB9 socket. Search "MAX3232 mini module" or "HW-027". The build used [this one](https://www.aliexpress.com/item/1005010400056016.html). |
| – | Double-sided foam tape, ~1 mm | a strip | Holds the module. |
| – | Tinned wire 0.5–0.6 mm, or cut resistor leads | ~10 cm | Links from the module's pads to the PCB. |
| U3 | **5V SIP-3 switching regulator**: Traco TSR 1-2450E | 1 | Possible alternatives (not tested): Traco TSR 1-2450, Recom R-78E5.0-0.5, Mornsun K7805-500R3. **Never a linear 7805**: at 24V in it would have to burn off ~5W. |
| J2 | **RJ12 6P6C PCB jack**, 1.27 mm staggered pins, pegs 10.16 mm apart: `95001-6P6C`, also sold as `53-6P6C` | 1 | The build used [this one](https://www.aliexpress.com/item/1005003078110991.html) (13.2 × 18 × 11.65 mm). The case is sized for this 11.7 mm height. Taller jacks need a re-exported case, see [Variants](#variants). |
| D1, D2 | 1N4004 | 2 | Alternatives (not tested): 1N4001…1N4007. Not a Schottky: it leaks too much into the printer's drawer-sense input. |
| D3 | 1N5819 Schottky | 1 | |
| R1 | 4.7 kΩ, 1/4 W | 1 | |
| R2 | 1 kΩ, 1/4 W | 1 | |
| C6 | 10 µF / 50V electrolytic, 5 mm diameter, 2 mm pitch | 1 | ≤ 11 mm tall. |
| – | **DB25 male, solder cup** | 1 | The plain loose connector, no hood. The build used [this one](https://www.aliexpress.com/item/1005010115677600.html). Measure its flange thickness (see [Print the case](#2-print-the-case)). |
| – | Insulated wire, thin | ~15 cm | Four short wires from the DB25 cups to the PCB. |
| – | Kapton tape or small heat-shrink | a bit | To insulate the solder cups. |
| J4 | 1×11 pin header, 2.54 mm | 1 | **Optional** expansion header with the spare GPIOs. |
| – | M3 × 10 socket head screws (ISO 4762) | 2 | Hold PCB, tray and lid together. |
| – | 6P6C cable, RJ12 to RJ12 (telephone style) | 1 | Drawer port → dongle. Straight or reversed, both work. Keep it short. A 6P4C cable (four wires) also works on the printer, but not for the bench test in step 5. See [Troubleshooting](#troubleshooting). |

The exported KiCad BOM is in [hardware/fab/pos-serial-dongle-bom.csv](hardware/fab/pos-serial-dongle-bom.csv). J1 (PCB-mount DB25) and J3 (2-pin power input) are on the board but not used in this build. See [Variants](#variants).

### Tools

- Soldering iron, solder, flush cutters
- Multimeter (needed: you will measure 24V before connecting anything)
- 3D printer
- A computer with Chrome or Edge (for flashing over USB) and a USB-C data cable
- A Home Assistant instance with [HACS](https://hacs.xyz/)

---

## 1. Order the PCB and parts

See above. While you wait, print the case and flash the ESP.

## 2. Print the case

![Printed tray (left) and lid (right, upside down)](docs/images/build/01-case-parts.jpg)

Two parts: a **tray** (floor, back wall, a groove that holds the DB25 by its flange) and a **lid** that goes on from above and slides back, so a tongue at its back edge locks into the tray. Two M3 screws from below hold everything together.

| File | |
|---|---|
| [pos-dongle-case-tray.stl](hardware/case/pos-dongle-case-tray.stl) | Tray, already oriented (on its floor) |
| [pos-dongle-case-lid.stl](hardware/case/pos-dongle-case-lid.stl) | Lid, already oriented (on its roof) |
| [pos-dongle-case.scad](hardware/case/pos-dongle-case.scad) | OpenSCAD source with all parameters |

**Print settings** (reference print): PETG, 0.2 mm layers, 4 walls, 4 top layers, 100% infill, no brim. The parts are designed without overhangs. PLA works too.

**Before you print, measure your DB25 connector.** The flange groove has only 0.1 mm clearance:

- **Flange thickness**: the default is `flange_t = 1.0` mm. If yours differs, change it in the .scad.
- **Body behind the flange**: it may be at most ~41.9 mm wide and reach at most ~7.7 mm back (without the solder cups). Set `db25_body_d`, `db25_body_h` and render with `part = "check"`. The result must be empty.

The STLs are for the build in this guide (loose DB25, ESP socketed, 95001 RJ12 jack). To change anything, edit the parameters at the top of the .scad and re-export with [export.sh](hardware/case/export.sh) (needs OpenSCAD):

```sh
cd hardware/case
./export.sh                  # with the values in the file
./export.sh -D flange_t=1.2  # or override a parameter
```

The screws cut their own thread into 2.8 mm pilot holes in the lid. If they go in too hard, set `screw_pilot = 3.0`, or set `use_inserts = true` for M3 heat-set inserts.

## 3. Flash ESPHome onto the ESP32

Do this before soldering anything, so you know the ESP works.

1. Solder the two 1×8 **male** headers to the ESP32-C3 SuperMini, long pins pointing down (away from the components). Tip: plug them into the female headers and a breadboard first to keep them straight.
2. In Home Assistant, open the **ESPHome Device Builder** add-on, create a new device, and replace its YAML with [esphome/tm-t88-wifi-dongle.yaml](esphome/tm-t88-wifi-dongle.yaml).
3. Add the secrets it references (`wifi_ssid`, `wifi_password`, `printer_api_key`, `printer_ap_password`) to ESPHome's `secrets.yaml`. The API key is a 32-byte base64 string. ESPHome shows a generated one when you create a device.
4. Choose **Install → Plug into this computer** and connect the ESP by USB. If it won't connect: hold the **BOOT** button, plug in USB, release BOOT, and try again.

You need an ESPHome release that includes the [`serial_proxy`](https://esphome.io/components/serial_proxy/) component. The comments in the config explain the settings that matter: the UART pins and baud rate, the TX buffer, and the WiFi tweaks.

Once it is flashed, the ESP should show up as online in ESPHome. All later updates can go over WiFi.

## 4. Solder the board

![The assembled board in the tray](docs/images/build/02-board-in-tray.jpg)

Board orientation in this guide: component side up, DB25 edge away from you. The USB-C opening is on the left, the RJ12 jack on the right.

![PCB top side](hardware/images/pcb-top.png)

Solder from the lowest parts to the highest.

1. **D1, D2, D3** stand upright. Put the body on the **square pad inside the silkscreen circle**, ring (cathode) end down. Bend the other lead over and into the pad marked `A`. D1 and D2 are 1N4004, D3 is the 1N5819. Don't mix them up.
2. **R1** (4.7 kΩ) and **R2** (1 kΩ), lying flat. Polarity doesn't matter.
3. **U3**, the regulator. Pin 1 (Vin) goes into the **square pad**. Look up the pin 1 marking in your part's datasheet.
4. **C6**. The long leg (+) goes into the square pad. The stripe on the can faces the shaded half of the silkscreen circle.
5. **J2**, the RJ12 jack. Its face sits flush with the right board edge.
6. **J4** (optional), the 1×11 header along the back edge.
7. The two 1×8 **female headers** for the ESP. Plug the ESP in while you solder them, so they line up. The **USB-C must point to the left edge** (silkscreen `USB`), and the `5V`, `G`, `3V3` labels on the PCB must match the ones on the ESP. Then take the ESP out again.
8. **The MAX3232 module (U1).** This is the fiddly bit:
   - Find its RS-232 end. On the back it reads `RS232<->TTL`, and the RS-232 end is the one next to the word "RS232". Mark it with a pen. Both ends look the same otherwise.
   - Stick it on foam tape inside its silkscreen outline, **chip side up**, with the **RS-232 end towards the right edge** (silkscreen `RS232`) and the TTL end towards the ESP (`TTL`).
   - For each of its 8 pads, push a short piece of wire through the PCB hole next to the pad, bend it over onto the pad, solder both ends, trim. No link may touch its neighbour.
   - **Check it:** with the board as in the picture above, the module's **bottom pad on the right** (RS-232 end) and **top pad on the left** (TTL end) are GND. Both must beep against the J1 pad marked `7 GND`. If instead the top-right and bottom-left pads beep, the module is rotated by 180°. Unsolder it and turn it. (R1 protects the ESP if it happens, but it won't work.)

## 5. First power-up, without the ESP

The drawer port supplies 24V. Measure before you connect anything.

1. **Measure the printer.** Switch the printer on. On its drawer port (the RJ12 next to the DB25), measure between **pin 4 (+24V) and pin 6 (ground)**: you should see ~24V. You can also plug in the cable and measure at its far end. If the cable is reversed, the pins swap to 3 and 1.
2. With the **ESP not plugged in**, connect the cable to the dongle's RJ12 jack.
3. Measure on the board:
   - **~23V across C6.**
   - **~4.7V between the `5V` and `G` pads** of the ESP socket. (Not 5.0V: D3 drops a few hundred mV. That's on purpose, so USB can take over when it is plugged in.)
4. Unplug the cable, plug the ESP into its socket.

If C6 shows nothing, check the orientation of D1/D2. If C6 is fine but there's no 5V, check U3's orientation.

## 6. Wire the DB25

The DB25 is not soldered to the board. It sits in a groove in the tray in front of the board, and four short wires connect it to the J1 pads. The wiring is always 1:1: **pad *n* goes to DB25 pin *n***.

| PCB pad (J1) | DB25 pin | Signal on the printer side |
|---|---|---|
| 2 (`TXD`) | 2 | Data from the printer |
| 3 (`RXD`) | 3 | Data to the printer |
| 6 (`DSR`) | 6 | Held at "host ready" |
| 7 (`GND`) | 7 | Signal ground |

These four pads have a ring around them and their number and signal on both silkscreens. All other DB25 pins stay unconnected.

1. Solder a wire of ~5 cm to **cups 2, 3, 6 and 7**. The pin numbers are moulded into the plastic next to the cups. Check them, because on the solder side the numbering runs mirrored compared to the front. Cover each cup with Kapton tape or heat-shrink.
2. Put the board into the tray (see step 7.1) and the DB25 flange into its groove, cups facing the board, as in the photo in step 4.
3. Cut each wire to length, route it straight down to its pad and solder it from the top.
4. With a multimeter, check each DB25 pin against its pad, and that neighbouring pins aren't shorted.

## 7. Close the case

1. Tilt the board with the front (DB25 edge) raised. Slide its back edge under the ledge on the tray's back wall, then lower the front onto the two bosses.
2. Make sure the DB25 flange sits fully in its groove, between the posts behind it and the lip in front.
3. Put the lid on straight down, about 2 mm forward of its final position, with the tongue just in front of the back wall. Push it back until the tongue sits fully in the slot and the screw holes line up.
4. Turn it over and fit the two M3 × 10 screws through the board's corner holes into the lid. Don't overtighten. They cut into plastic.

![The DB25 side of the closed dongle](docs/images/build/04-dongle-db25.jpg)

## 8. Set up the printer

The dongle talks at **115200 baud, 8N1**. The printer's DIP switches only go up to 19200, so the speed has to come from its memory switches.

1. Switch the printer off. Under the cover on its bottom, set **DIP switches 1-7 and 1-8 both ON**. With these on, the printer uses the baud rate from its memory switches. Without them it ignores that setting. DIP switches are only read at power-on.
2. Set the memory switch **baud rate to 115200**. This works without a PC through the printer's own menu, operated with the FEED button ([video walkthrough](https://www.youtube.com/watch?v=rBMdf72bfok)), or with Epson's TM-T88V Utility over USB.
3. Recommended: in the same menu, set **print speed to 2** (of 13). A slower head runs out of data less often, which avoids faint horizontal lines in image prints.
4. Leave the handshake at DTR/DSR. The dongle holds DSR at "ready".
5. Check it: hold **FEED** while switching the printer on. The self-test print shows the interface settings. It should say 115200.

Why 115200: at 19200, image prints were slow and showed a horizontal line every ~3.8 mm, where the printer ran out of data, stopped the motor and restarted it.

## 9. Plug in and connect Home Assistant

1. Plug the dongle into the printer's DB25 port and run the RJ12 cable to the drawer port. The dongle is held by the 25 pins alone. There are no screws to the printer (the flange holes can't be reached from behind).
2. Switch the printer on. The ESP should come online in Home Assistant within a few seconds. Adopt it in the **ESPHome** integration if HA asks.
3. Install the **[ESC/POS Thermal Printer](https://github.com/cognitivegears/ha-escpos-thermal-printer)** integration through HACS and add it. Choose the ESPHome serial proxy connection type and select the dongle's `Receipt Printer` proxy.
4. Set the baud rate in the integration to **115200** as well. Its setting overrides the one in ESPHome.
5. Test it by calling one of the integration's print actions under **Developer tools → Actions**. The integration also ships blueprints (morning briefing, to-do tickets) to start from.

![Plugged in, seen from behind](docs/images/build/06-on-printer-back.jpg)

---

## Troubleshooting

| Problem | Check |
|---|---|
| Nothing prints, ESP online | Printer baud rate (self-test print), DIP 1-7/1-8 ON, baud in the HA integration. Then the module orientation (GND check in step 4.8) and the four DB25 wires. |
| Garbage characters | Baud rate mismatch between printer, ESPHome and the HA integration. |
| Long prints stop or lose the end | `tx_buffer_size: 32768` in the `uart:` block. Without it the serial proxy drops bytes. |
| Faint horizontal lines every few mm in images | The printer runs out of data. Use 115200 baud and a lower print speed (step 8). |
| ESP drops off WiFi | Keep `output_power: 8.5dB` and `power_save_mode: none`, and watch the WiFi signal sensor. The plain SuperMini's antenna is weak; the SuperMini Plus does better. Print jobs sent during a dropout are lost, so add a retry in your automations: wrap the print in a script that reports success, and call it again when it times out or fails. |
| ESP won't power up on the printer | Measure again (step 5). A 6P4C cable (middle four wires only) carries the 24V but no ground: the return then runs through DB25 pin 7, so it only works with the dongle plugged into the DB25 port. |
| A job cut in the middle loses data | The printer's receive buffer (4 KB) covers only ~0.35 s at 115200. Try 38400 baud in all three places. |

To see the raw bytes going over the serial line, add `debug:` under `uart:` temporarily and watch the ESPHome logs over USB or WiFi.

## Variants

The board supports a few other builds. They are **not tested**.

- **USB power only.** Leave out J2, J3, D1, D2, D3, C6 and U3, and power the dongle from a phone charger on the ESP's USB-C port.
- **2-pin power input (J3)** instead of the RJ12 jack, for 24V from somewhere else. It is reverse-polarity protected by D1. Fit **either J2 or J3**, never both.
- **PCB-mount DB25 (J1)** instead of the loose connector: right angle, male, with a **9.4 mm pin-to-flange offset** (sometimes called "EU", e.g. reichelt `D-SUB ST 25EU`). The US style with 7.2 mm does not fit. Re-export the case with `db25_loose = false` (it gets 50.6 mm deep instead of 53.9).
- **ESP soldered directly** (lower case): set `esp_lift = 2.5` and re-export. Flash it before soldering.
- **Taller RJ12 jack** (`MEBP 6-6S`, 16 mm): set `rj12_h = 16`.
- **Add-ons on J4.** Pinout: GPIO5, 6, 7, 8, 9, 10, 20, 21, GND, 3V3, 5V. GPIO5, 6, 7 and 10 are free to use. 5–7 are also the JTAG pins, which only matters with an external JTAG probe. GPIO8 (on-board LED) and GPIO9 (BOOT button) are strapping pins: don't pull them low at power-up. GPIO20/21 are UART0, and the boot log appears on 21. J4 has no usable analog input: GPIO5 is on ADC2, which Espressif advises against on the C3. Budget: ~0.5 A at 5V, ~100 mA at 3.3V. For a right-angle header out of the back, set `j4_slot = true`.

## Files

| Path | Contents |
|---|---|
| [hardware/fab/](hardware/fab/) | Gerbers (zip), schematic PDF, BOM |
| [hardware/](hardware/) | KiCad 10 project with custom symbols and footprints |
| [hardware/case/](hardware/case/) | Case: OpenSCAD source and STLs |
| [esphome/](esphome/) | ESPHome config for the ESP32 |
| [docs/pcb.md](docs/pcb.md) | Design notes: circuit, part choices, case details |

## Credits

- The idea of a daily to-do printer comes from Laurie Hérault's [A receipt printer cured my procrastination](https://www.laurieherault.com/articles/a-thermal-receipt-printer-cured-my-procrastination).
- The case style follows the [BlueSCSI v2 DB25 external case](https://www.printables.com/model/600204-bluescsi-v2-db25-external-case-for-v2-202306a).
- Printing from Home Assistant: [ha-escpos-thermal-printer](https://github.com/cognitivegears/ha-escpos-thermal-printer) by cognitivegears, and ESPHome's [`serial_proxy`](https://esphome.io/components/serial_proxy/).

## License

- **Hardware** (everything in `hardware/`: KiCad project, Gerbers, case): [CERN-OHL-S-2.0](LICENSES/CERN-OHL-S-2.0.txt)
- **ESPHome config** (`esphome/`): [MIT](LICENSES/MIT.txt)
- **Documentation and photos** (this README, `docs/`): [CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt)

See [LICENSE](LICENSE).

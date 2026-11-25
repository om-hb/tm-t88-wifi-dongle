# Custom PCB: PoS Serial Dongle

A 53 × 45 mm two-layer board, all through-hole, that plugs straight into the printer's DB25 serial port. It carries the ESP32-C3 SuperMini, a mini MAX3232 module (HW-027) and a 24V → 5V regulator, and takes its power from the printer's drawer kick-out port (or from the ESP's USB-C, see [Powering over USB-C](#powering-over-usb-c)). The case is 3D-printed (in the style of the [BlueSCSI v2 DB25 case](https://www.printables.com/model/600204-bluescsi-v2-db25-external-case-for-v2-202306a)).

![3D view](../hardware/images/pcb-3d.png)

KiCad 10 project: [hardware/](../hardware/)

| File | Contents |
|---|---|
| [pos-serial-dongle.kicad_sch](../hardware/pos-serial-dongle.kicad_sch) | Schematic ([PDF](../hardware/fab/pos-serial-dongle-schematic.pdf)) |
| [pos-serial-dongle.kicad_pcb](../hardware/pos-serial-dongle.kicad_pcb) | Board (routed, DRC clean) |
| [PosDongle.pretty](../hardware/PosDongle.pretty), [PosDongle.kicad_sym](../hardware/PosDongle.kicad_sym) | Footprints/symbols: ESP32-C3 SuperMini, HW-027 MAX3232 module, 2-pad power input |
| [fab/pos-serial-dongle-gerbers.zip](../hardware/fab/pos-serial-dongle-gerbers.zip) | Gerbers + drill files, ready to upload (JLCPCB, PCBWay, Aisler, …) |
| [fab/pos-serial-dongle-bom.csv](../hardware/fab/pos-serial-dongle-bom.csv) | BOM exported from the schematic |

The Gerbers are exported from the current board. Re-export them after any change in KiCad (File → Fabrication Outputs).

## Circuit

![Schematic](../hardware/images/schematic.png)

**RS-232 (U1, HW-027 module).** A 15.9 × 9.4 mm board with a MAX3232 and its charge-pump capacitors. It has one transmit and one receive channel; the RS-232 pads are at one short end, the TTL pads at the other. It runs from the ESP's 3.3V, so its TTL output is safe for the ESP32.

| DB25 pin | Printer signal | Module | ESP32-C3 |
|---|---|---|---|
| 2 | TXD (printer → ESP) | RS232 RXD → TTL TXD | GPIO3 (UART RX), via R1 |
| 3 | RXD (ESP → printer) | RS232 TXD ← TTL RXD | GPIO1 (UART TX) |
| 6 | DSR (host ready) | – | R2 (1 kΩ) to +5V: always "ready" |
| 7 | Signal ground | GND | GND |
| 20 | DTR (busy) | – | not used |

- **DSR** is held at "host ready" by R2. +5V is a valid RS-232 SPACE level. In DTR/DSR mode the printer only sends status bytes while DSR is ready, so a floating DSR would block status replies.
- **BUSY (DTR)** is not wired: the module has only one channel, and ESPHome's serial proxy doesn't use it anyway. If long or image-heavy prints ever overrun the printer, switch the printer to XON/XOFF with its DIP switches.
- **R1 (4.7 kΩ)** sits between the module's TTL output and GPIO3. The module's two ends look identical (GND, VCC, 2 signals), so it can be fitted rotated by 180°. R1 then limits the current from the ±5.5V RS-232 output into the ESP's clamp diodes to ~1 mA. Even at 115200 baud it has no effect on the signal.
- **GPIO choice:** GPIO20/21 are avoided because the ROM bootloader prints its boot log on GPIO21 (it would land on the printer as garbage), and GPIO2/8/9 are strapping pins.

**Power (J2, D1, D2, C6, U3, D3).** 24V comes from the drawer kick-out port (RJ12, pin 4 = +24V, pin 6 = signal GND). Telephone-style 6P6C cables are often *reversed* (pin 1 ↔ 6, 3 ↔ 4), so the board accepts both:

- D1 takes +24V from J2 pin 4 (straight cable), D2 from pin 3 (reversed cable). The other diode is reverse-biased against the printer's drawer-sense input. 1N4004s are used instead of Schottkys because of their much lower reverse leakage into that input.
- J2 pins 1 and 6 both go to GND (signal GND on one end, frame GND on the other, depending on the cable).
- Pins 2 and 5 (solenoid drivers) are not connected, so a drawer-kick command does nothing.
- A 6P4C cable (only the middle four wires) also works: the return current then flows through DB25 pin 7.

U3 is any 3-pin 7805-style *switching* regulator (pin 1 Vin, 2 GND, 3 Vout): Traco TSR 1-2450 / TSR 1-2450E (6.5–36V in), Recom R-78E5.0-0.5 (7–28V in), or the cheap Mornsun K7805-500R3. Only the TSR 1-2450E has been tested in the build. **Never fit a linear 7805**: it would burn ~5W.

D3 (1N5819 Schottky) sits between U3 and the 5V rail, which therefore runs at ~4.7V from the regulator. That is plenty for the SuperMini's 3.3V regulator and for R2. Its job is USB: see below.

Why not the MINI560 Pro: at 33 × 18 mm it is bigger than the ESP32 module. On this board it would have added a third row of parts (~20 mm more depth), and its pad positions are only known from photos. The SIP-3 regulator needs ~12 × 8 mm.

**J3** is an alternative 2-pin power input (+24V / GND, reverse-polarity protected by D1). It sits under the RJ12. Fit **either** J2 or J3, never both. Use J3 for a slim build or if the RJ12 isn't wanted.

**Expansion header (J4).** A 1×11 pin header along the back edge breaks out the spare GPIOs for add-ons (sensors, a status LED, buttons, a second UART …). Each GPIO pin sits directly below the matching ESP pin; the pin labels are on the bottom silkscreen.

| J4 pin | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Signal | GPIO5 | GPIO6 | GPIO7 | GPIO8 | GPIO9 | GPIO10 | GPIO20 | GPIO21 | GND | 3V3 | 5V |

- Free to use: GPIO5, 6, 7, 10. GPIO5–7 are also the JTAG pins (MTDI, MTCK, MTDO); that only matters with an external JTAG probe, since the C3 debugs over its built-in USB.
- GPIO8 drives the SuperMini's on-board LED and GPIO9 is the BOOT button. Both are strapping pins and must not be pulled low at power-up (GPIO9 low starts download mode; download mode needs GPIO8 high). Fine as outputs or for inputs that idle high.
- No usable analog input: GPIO5 is the only J4 pin with an ADC, and it is on ADC2, which Espressif advises against on the C3. The ADC1 pins (GPIO0–4) are not on J4.
- GPIO20/21 are UART0 (RX/TX). Usable as a second serial port, but the ROM boot log appears on GPIO21 at every start.
- Power budget for add-ons: 5V about 0.5 A (regulator and D3 are rated 1 A, the ESP needs ~350 mA peak; with USB it depends on the charger). 3V3 about 100 mA (the SuperMini's small LDO also feeds the ESP and the MAX3232 module).
- J4 is optional; leave it out if no add-ons are planned.

## Powering over USB-C

The dongle can also run from a USB charger plugged into the ESP's USB-C port. The SuperMini passes USB 5V to its `5V` pin, which feeds the board's +5V net (R2), and its own 3.3V regulator feeds the MAX3232 module. ~350 mA peak, so any phone charger works.

For a USB-only build, leave out **J2/J3, D1, D2, D3, C6 and U3**. Everything else stays the same.

**USB and the 24V input can be connected at the same time.** The SuperMini most likely ties USB VBUS directly to its `5V` pin. Without D3, the regulator would push current back into the USB host. With D3 the regulator only delivers ~4.7V, USB (5V) takes over while it is plugged in, and D3 blocks the reverse direction. So you can flash and read logs over USB with the dongle on the printer.

## Without a PCB-mount DB25 (hand-wired)

If you have a different DB25 (solder-cup connector, a connector in its own hood, or a cable), leave J1 out and run wires from its pads instead. Only four pins are used, and they are marked on both silkscreens (number, signal name, ring around the pad). The corner pads `1` and `13` show the numbering.

| PCB pad | Wire to DB25 pin | Signal (printer side) |
|---|---|---|
| 2 | 2 | TXD, data from the printer |
| 3 | 3 | RXD, data to the printer |
| 6 | 6 | DSR, held at "host ready" by R2 |
| 7 | 7 | Signal ground |

- The wiring is always 1:1: pad *n* goes to DB25 pin *n*. Use a **male** DB25, since the printer's port is female. All other pins stay unconnected.
- At 115200 baud a few metres of ordinary wire are fine; keep GND (pin 7) in the same cable.
- The case holds a loose solder-cup DB25 by its flange, in the position J1 would have (see [Case](#case)). The build uses [this one](https://www.aliexpress.com/item/1005010115677600.html). Solder the four wires to its cups first, then route them straight down to the pads behind it.

## Parts

| Ref | Part | Notes / reichelt |
|---|---|---|
| J1 | D-Sub 25 male, right angle, PCB, **9.4 mm pin offset ("EU")** | reichelt `D-SUB ST 25EU` (€0.69). The US style (7.2 mm) does **not** fit. Not fitted in the built dongle, which uses a loose solder-cup DB25 instead (see [Without a PCB-mount DB25](#without-a-pcb-mount-db25-hand-wired)). |
| J2 | RJ12 6P6C PCB jack, 1.27 mm staggered pins, pegs 10.16 mm apart | `95001-6P6C` / `53-6P6C` ([AliExpress](https://www.aliexpress.com/item/1005003078110991.html), 11.7 mm tall, preferred, used in the build) or reichelt `MEBP 6-6S` (€0.30, 16 mm tall). Both checked against their drawings. Mirrored pin numbering doesn't matter (same as a reversed cable). |
| J3 | 2-pin header 2.54 mm or two wires | only if J2 is not fitted |
| U1 | HW-027 mini MAX3232 module (RS232 ↔ TTL, 15.9 × 9.4 mm, [AliExpress](https://www.aliexpress.com/item/1005010400056016.html), used in the build) | + double-sided foam tape (~1 mm) and ~10 cm of 0.5–0.6 mm tinned wire (or cut resistor leads) for the links |
| U2 | ESP32-C3 SuperMini | + 2× 1×8 pin header (soldered) or female header (socketed) |
| U3 | TSR 1-2450E (used in the build); not tested: TSR 1-2450 / R-78E5.0-0.5 / K7805-500R3 | SIP-3, 2.54 mm |
| D1, D2 | 1N4004 (used in the build); not tested: 1N4001…1N4007 | mounted upright: body (ring end down) on the square pad inside the silkscreen circle, anode lead bent over to the pad marked `A` |
| D3 | 1N5819 (Schottky, 1A 40V) | same mounting as D1/D2. Leave it out only in a USB-only build. |
| R1 | 4.7 kΩ, 1/4 W | lying, 10.16 mm pitch |
| R2 | 1 kΩ, 1/4 W | lying, 10.16 mm pitch |
| C6 | 10 µF / 50V electrolytic, 5 mm diameter, 2 mm pitch | ≤ 11 mm tall |
| J4 | 1×11 pin header 2.54 mm (straight or right-angle) | optional, expansion header |
| MH1, MH2 | 2× M3 × 10 socket head screws (3.2 mm holes) | front corners, next to the DB25; hold PCB, tray and lid together |

## Heights and case

Everything except the MEBP 6-6S jack and a socketed ESP stays below the DB25 flange (12.5 mm above the board). The module on foam tape is ~5 mm tall, a standard straight pin header (J4) ~11 mm. The case thickness therefore depends on these choices:

| Variant | Tallest part | Height above PCB |
|---|---|---|
| J3 (wires) or 95001-6P6C jack, ESP soldered | DB25 flange | ~12.5 mm |
| MEBP 6-6S jack | jack | ~16 mm |
| ESP in female headers | ESP + USB-C | ~15 mm |

With the 95001-6P6C jack and a soldered ESP the case can stay at DB25 height. With the MEBP 6-6S fitted anyway, socketing the ESP costs no extra height.

Case notes:

- PCB: 53 × 45 mm, 1.6 mm. Two M3 holes in the front corners (MH1 at x 4.32 / y 9.0 mm, MH2 at x 48.77 / y 9.0 mm from the top-left corner, DB25 edge = top). The back edge should be clamped by the case.
- Openings: USB-C on the **left** edge (looking at the component side, DB25 facing away), RJ12 on the **right** edge, back half (jack face flush with the board edge, matching the drawer port's position on the printer). J4 runs along the back edge, left half (x 1.8–28.9 mm): either leave room above it for an add-on inside the case, or fit a right-angle header pointing out of the back and give the case a slot.
- Fastening to the printer: the printer's DB25 has female 4-40 UNC standoffs, but screws through the flange holes can't be reached from behind (U3 sits behind the left hole, the RJ12 behind the right one). The case doesn't screw to the printer; the 25-pin DB25 holds it by friction.
- Leave the area around the ESP's antenna end (centre of the board) free of metal. The PCB already has a copper keep-out there.

## Case

OpenSCAD model: [hardware/case/pos-dongle-case.scad](../hardware/case/pos-dongle-case.scad), STLs: [tray](../hardware/case/pos-dongle-case-tray.stl), [lid](../hardware/case/pos-dongle-case-lid.stl). Outside: 61.1 × 53.9 × 26.2 mm for a loose (hand-wired) DB25, the default. With a PCB-mount J1 (`db25_loose = false`) it is 50.6 mm deep.

- **Tray:** floor, full-height back wall, low side walls. The PCB sits on ledges and two bosses with 3.5 mm room below for the THT leads. A ledge on the back wall (right half, clear of J4) holds down the PCB's back edge.
- **Seams:** 1.5 mm lips on the inner half of the tray's side walls and tabs on its back wall reach into rebates in the lid's walls, and a skirt under the lid's back edge covers the top seam, so no light shows through where the fit isn't perfect. All outside seams have a small V-groove, so they read as parting lines.
- **Finish:** 3 mm rounded vertical corners, 0.8 mm chamfers on the top and bottom edges, chamfered USB-C opening. The roof is 3 mm thick so the top chamfer clears the USB-C opening.
- **Lid:** roof and side walls with the USB-C opening (left) and the RJ12 opening (right). A skirt under its back edge carries a tongue (flat below, 45° on top) that slides into a matching slot in the tray's back wall, 0.25 mm clearance all round. Both print without overhangs. Behind the RJ12 opening the tray's back wall has a full-thickness column up to the opening's top edge; the lid only spans the opening above it, so there is no thin strip of lid wall there.
- **DB25 flange:** forms the front face. The lips stay clear of the printer's 4-40 hex standoffs and stand 1.3 mm (loose) or 1.4 mm (PCB-mount) in front of the flange.
  - Loose DB25 (default): the flange sits in a groove in front of the PCB edge, 0.1 mm clearance all round. The tray holds it before the lid goes on: at each ear a 3 mm post behind it (outside the connector body) and a 2 mm side piece beside it (`side_t`), both up to the roof, the side piece out to the front face; a frame in front of the ear's lower half; below the flange a floor and a lip in front of its bottom edge. The printer's 4-40 hex standoffs need room in front of the ears (6 mm, `standoff_d`, from the side piece to the shroud), so they still sit on the flange and the connector mates fully. The tray's frames end flat below the standoffs; above them the lid has a solid block in front of each ear, joined to its lip in front of the flange's top edge. Between the ears the lid adds a rib on the top edge. The frames and blocks leave 40.5 mm for the shroud (39.9 mm at its widest, `shroud_x`). Because the lid slides back into place, it can only hold the flange from the front; pushing the connector in is taken by the tray's posts alone. (If that turns out too soft, the fallback is a drop-on lid with two extra screws through the back wall, which can then also reach behind the flange.) Plugging in pushes the flange against the posts, unplugging pulls it against the frames and lips.
  - PCB-mount J1: lips in front of the top and bottom edges, so pulling the dongle off the printer pulls on the flange, not on the solder joints.
  - There are no screws to the printer (see [Heights and case](#heights-and-case)). Nothing on the lid reaches down behind the flange, so the lid can slide in over it.
- **Screws:** 2× M3 × 10 socket head (ISO 4762) from below through MH1/MH2, self-tapping into the lid's bosses (2.8 mm pilot holes with a lead-in chamfer, `screw_pilot`). If the screws still go in hard, raise `screw_pilot` to 2.9–3.0 or tap the holes once with an M3 screw before assembly. For M3 heat-set inserts set `use_inserts = true`.
- **Print:** both parts without supports, the tray on its floor, the lid on its roof (the STLs are already oriented). PETG or PLA, 0.2 mm layers.
- **Assembly:** tilt the PCB with the front raised, slide its back edge under the ledge on the back wall, lower the front onto the bosses. With a loose DB25, drop its flange into the groove between the posts and the front lip. Put the lid on straight down, about 2 mm forward of its place (tongue just in front of the back wall), then push it back until the tongue sits fully in the slot and the screw holes line up. Fit the two screws.
- **Variants** (parameters at the top of the .scad, then `export.sh`): `db25_loose = false` for a PCB-mount J1, `rj12_h = 16` for the MEBP 6-6S, `esp_lift` for the height of the ESP's board above the PCB (2.5 mm soldered on a pin header, ~8.5 mm in female headers; the default 11.3 mm is the measured build, with the USB-C 1 mm under the roof), `j4_slot = true` for a right-angle J4 pointing out of the back.

Check before printing:

- **Flange thickness** (`flange_t`, default 1.0 mm): the KiCad model's flange is only 0.4 mm and may not match the real part. Measure the real connector; the groove is only 0.2 mm wider (`flange_fit`). If it ends up too tight, raise `flange_fit`.
- **Loose DB25 body:** the posts behind the ears leave 41.9 mm for the body behind the flange (`db25_body_x`, minus 0.4 mm each side), Check your connector's body width, height (`db25_body_h`) and depth (`db25_body_d`) and run `part = "check"`; it must render empty. The body may reach at most ~7.7 mm behind the flange (the default is 6 mm). The lid's screw bosses come down 2 mm forward of their place and would land on a deeper body. If there is hardware behind the mounting holes (nuts, rivets), the posts need a recess there.
- **Room around the printer's port:** the case sticks out past the flange by ~2.5 mm on each side, 6.9 mm above and 6.7 mm below (PCB, lead clearance, floor). Check that the port's surroundings on the printer leave space for that.
- The ESP and RJ12 jack positions come from the footprints. The inside is centred on the DB25 flange (`side_t` sets its width), so the USB-C plug reaches ~3.5 mm and the RJ12 plug ~4 mm into the side walls. The USB-C opening is 13 × 7.5 mm, centred on the port, enough for common cable overmolds. With the ESP high up it cuts 1.2 mm into the roof's edge, leaving ~1.5 mm above it.

## Assembly

Step-by-step instructions (soldering order, the MAX3232 module's wire links and orientation check, power test, DB25 wiring, closing the case, printer settings) are in the [build guide](../README.md).

With a PCB-mount J1 instead of the loose DB25: check that it really has the 9.4 mm pin-to-flange offset before ordering, and solder it after C6, before the ESP headers.

## ESPHome

The config running on the dongle is [esphome/tm-t88-wifi-dongle.yaml](../esphome/tm-t88-wifi-dongle.yaml). The API key, WiFi credentials and fallback hotspot password are `!secret` references to ESPHome's `secrets.yaml`.

- `logger: hardware_uart: USB_SERIAL_JTAG` keeps the logs on USB, off the printer UART.
- `uart:` GPIO1 (TX) / GPIO3 (RX), 115200 8N1, matching the printer's memory switches.
- `tx_buffer_size: 32768` queues Home Assistant's writes in RAM. Without it the serial proxy drops bytes once the 128-byte UART FIFO is full.
- `wifi: output_power: 8.5dB` is a known fix for flaky C3 SuperMini WiFi, and `power_save_mode: none` keeps the radio awake for the proxy.

## Build status

The board is built and in use (since 2026-11): powered from the drawer port, printing at 115200 baud. Step-by-step instructions for building one are in the [build guide](../README.md).

- **Drawer port:** the dongle runs from it without problems. Pin 4 = +24V and pin 6 = GND are from Epson's documentation for the TM series and have not been measured on this printer.
- **HW-027 module:** its pad positions are not published anywhere, but the wire links bridged the gap to the PCB holes without problems. Pinout and sides came from the seller's labelled photos and were right.
- **ESP32-C3 SuperMini footprint** (the common 22.5 × 18 mm board, rows 15.24 mm apart): fits. Other SuperMini clones may differ; compare the pin labels.
- **J1 (PCB-mount DB25)** has not been built. The dongle uses a loose solder-cup DB25 wired to the J1 pads, which is also the case's default.
- The board was autorouted (Freerouting) with the UART, 3.3V and RS-232 lines routed by hand. It passes KiCad's DRC and ERC.

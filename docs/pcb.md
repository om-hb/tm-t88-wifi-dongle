# Custom PCB: PoS Serial Dongle

A 53 × 45 mm two-layer board, all through-hole, that plugs straight into the printer's DB25 serial port. It carries the ESP32-C3 SuperMini, a mini MAX3232 module (HW-027) and a 24V → 5V regulator, and takes its power from the printer's drawer kick-out port.

![3D view](../hardware/images/pcb-3d.png)

KiCad 10 project: [hardware/](../hardware/)

| File | Contents |
|---|---|
| [pos-serial-dongle.kicad_sch](../hardware/pos-serial-dongle.kicad_sch) | Schematic ([PDF](../hardware/fab/pos-serial-dongle-schematic.pdf)) |
| [pos-serial-dongle.kicad_pcb](../hardware/pos-serial-dongle.kicad_pcb) | Board (routed, DRC clean) |
| [PosDongle.pretty](../hardware/PosDongle.pretty), [PosDongle.kicad_sym](../hardware/PosDongle.kicad_sym) | Footprints/symbols: ESP32-C3 SuperMini, HW-027 MAX3232 module, 2-pad power input |
| [fab/pos-serial-dongle-gerbers.zip](../hardware/fab/pos-serial-dongle-gerbers.zip) | Gerbers + drill files, ready to upload (JLCPCB, PCBWay, …) |
| [fab/pos-serial-dongle-bom.csv](../hardware/fab/pos-serial-dongle-bom.csv) | BOM exported from the schematic |

The Gerbers are exported from the current board. Re-export them after any change in KiCad (File → Fabrication Outputs).
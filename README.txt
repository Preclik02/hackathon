PuckBot - final package
=======================
Rope robot (rope 3 mm) that holds 4 PLA pucks (19.5 mm x 10 mm), drops them with a servo gate,
and carries a ball holder arm on the front. Third place at the hackathon (3rd of 8).

stl_to_print/   13 printable parts (all watertight). Print the gate with the recess side up,
                the wheels flat (flange on the bed), the ball arm flat, arm_drop on its side.
openscad/       puckbot.scad = master parametric model (set `part` to choose a part);
                parts/ = one standalone .scad per part.
wiring/         wiring_v6 = ESP32 version (batteries -> L298N 5 V rail). The final robot used a
                Raspberry Pi Pico WH instead, with its own re-made wiring and code (not in this zip).
code/           PuckBot.ino (first ESP32 version), PuckBot_v2.ino (ESP32, safer start-up).
pictures/       full build renders, side view (arm bottom = 12 cm under the rope), parts sheet, gate close-up.

Hardware: M3 x 26 mm bolt + nut at every joint; 50 mm inner-diameter O-rings (4.5 mm thick) as wheel tyres;
28BYJ-48 + ULN2003; SG90 servo; 2 x 18650 (7.4-8.4 V) with an L298N board used as a 5 V regulator.

Key settings in puckbot.scad: arm_drop (120 = bottom of the arm 12 cm below the rope), arm_t (ball arm thickness 5),
strut_t / dshelf_t (drop bracket 5 / 6 mm), horn_clr (gate recess play 0.5), key_h (holder handle thickness, assumed 6),
slot_depth (holder slot depth, assumed 14), horn_gap (servo horn height, assumed 3.5). Measure these on the real parts.

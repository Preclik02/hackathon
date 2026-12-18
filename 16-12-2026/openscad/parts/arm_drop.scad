// PuckBot - arm_drop
// Drop bracket (J shape): the 22 mm pad bolts on top of the tray front, the strut wraps the front edge, the shelf holds the ball arm, which hangs under it with its bottom 12 cm below the rope. Prints on its side, no supports. Print x1.
// Units: mm. Standalone file: open in OpenSCAD, F6, export STL.

$fn = 64;

// ---------- measured / chosen ----------
rope_d = 3;
puck_d = 19.5;  puck_t = 10;

// M3 hardware. Your bolts: M3 x 26 mm.
m3 = 3.4;                          // clearance hole
nut_d = 6.6;  nut_h = 2.5;         // hex pocket for an M3 nut (5.5 across flats, 2.4 thick)
head_d = 6.4; head_h = 1.6;        // round pocket for a bolt head
bolt_len = 26;

// O-ring tyre: sits in the groove bottom, the rope rides on top of it
oring_id = 50;  oring_cs = 4.5;    // MEASURE with calipers
seat_r  = oring_id*1.04/2;         // groove bottom radius (4 % stretch)
wheel_R = seat_r + oring_cs + rope_d;      // 33.5
wheel_w = 12;
hub_d = 12;  hub_len = 1.5;
axle_x = 48;
axle_z = seat_r + oring_cs + rope_d/2;     // 32

// carriage plates
plate_gap = 8;  plate_t = 3;       // inner half gap (16 mm total), plate thickness
plate_base_z = -20;
motor_plate_r = 24;                // round the motor side of the plate so it reaches the motor ears
post_x = 28;  post_z = -12;        // body thumbscrews
bridge_x = 5; bridge_z = 29;       // bridge bolts

// 28BYJ-48 stepper (CHECK on your motor)
motor_d = 28;  motor_len = 19;
motor_off = 8;                     // can centre is this far BELOW the shaft
ear_half = 17.5;                   // ear holes are +-17.5 from the can centre, on a horizontal line
boss_d = 9;  shaft_len = 10;

// body
tray_t = 4;  tray_z = -48;  tray_x = 86;  tray_y = 49;
elec_cx = -57; elec_w = 58; elec_l = 84; elec_h = 42; elec_bx = 16;   // electronics pod (left, deep)
batt_cx =  51; batt_w = 46; batt_l = 84; batt_h = 26; batt_bx = 14;   // battery pod (right, shallow: the servo sits under it)
function pod_bolts() = [ for (c=[[elec_cx,elec_bx,elec_l],[batt_cx,batt_bx,batt_l]], a=[-1,1], b=[-1,1]) [c[0]+a*c[1], b*(c[2]/2+3)] ];

// puck tube
tube_id = 21;  tube_wall = 2.5;  tube_od = tube_id + 2*tube_wall;
tube_h = 55;   flange_t = 5;  cone_h = 25;       // cone under the flange prints without supports

// gate: SG90 beside the tube (+X), swings a flat disc under the tube
sx = 28;                           // tube axis to servo shaft
shelf_bot = 0;  shelf_t = 3;       // z measured from the tube's bottom end
horn_hub_d = 7;  horn_len = 22;  horn_tip_d = 4.2;   // single-arm horn recess: round hub 7 mm, whole recess 22 mm long (measured by you)
horn_clr = 0.5;                    // extra play per side in the horn recess (printed holes come out small)
horn_gap = 3.5;                    // shelf underside to the horn's top face: MEASURE your SG90 + horn
gate_t = 3.5;   gate_d = 27;
gate_top = shelf_bot - horn_gap;
sv_l = 22.8;  sv_w = 12.4;         // SG90 body + 0.15 play per side
shaft_off = 5.7;                   // shaft to the SHORT end of the body
ear_span = 27.5;  screw_d = 1.8;   // ear hole spacing, pilot hole for the servo's own screws
sv_ear_z = 5;                      // ear plane height above the servo output face
ear_c = sx + (sv_l/2 - shaft_off);


// ---- ball arm (front of the robot, bolted on top of the tray, sticks out past the front edge) ----
arm_x0 = 60;        // world x where the arm's root starts (front = +X, over the battery pod side)
arm_len = 78;       // root of the arm (on the drop bracket's shelf) -> end of the platform
arm_t = 5;          // thickness of the free arm: 5 + 16 (bracket shelf) = 21 mm, so an M3x26 bolt reaches the nut with room to spare
arm_drop = 120;     // distance from the LOWEST point of the arm assembly up to the centre of the rope
drop_z = arm_drop + (tray_z + tray_t);   // how far the shelf bottom hangs below the tray top (the rope centre is at z = 0)
pad_x = 26;  pad_h = 22;     // pad on top of the tray (22 mm + 4 mm tray = one M3x26 bolt)
strut_t = 5;  dshelf_t = 6;           // drop bracket, EXTRA THIN: strut 5 mm, shelf 6 mm (5 arm + 6 shelf = 11 mm, the M3x26 bolt passes through with its tail sticking up)
arm_root = 38.4;                      // where the ball arm starts, from arm_x0 (same place as before, so the arm reaches just as far)
dshelf_len = 30 + (arm_root - (pad_x + 0.4 + strut_t));   // shelf grows backwards to make up for the thinner strut
arm_w_root = 34;  arm_bolts_x = [6, 18];  arm_bolts_y = [-9, 9];
slot_depth = 14;  slot_mouth = 15;  slot_back = 19;  clr = 0.2;   // the C-slot of the ball holder (measured from your photo: mouth 15, back 19, ~14 deep)
key_h = 6;                                                          // height of the dovetail key above the arm = thickness of the holder's handle (measure it!)
plat_w = 40;                                                        // width of the platform the holder's handle rests on

module arm_drop() {   // "J" bracket, drawn in tray-top coordinates (x forward, z up, z=0 = tray top). Prints on its side.
  sx0 = pad_x + 0.4;  sx1 = sx0 + strut_t;
  sb = -drop_z + arm_t;            // bottom face of the shelf = top face of the ball arm, which hangs UNDER the shelf
  difference() {
    rotate([90,0,0]) linear_extrude(arm_w_root, center=true)
      polygon([[0,0],[sx0,0],[sx0,sb],[sx1+dshelf_len,sb],[sx1+dshelf_len,sb+dshelf_t],[sx1,sb+dshelf_t],[sx1,pad_h],[0,pad_h]]);
    for (x=arm_bolts_x, y=arm_bolts_y) {                       // 4 bolts down through the pad into the tray
      translate([x,y,-1]) cylinder(d=m3, h=pad_h+2);
      translate([x,y,pad_h-head_h-0.5]) cylinder(d=head_d+0.4, h=head_h+1);
    }
    for (x=arm_bolts_x, y=arm_bolts_y) {                       // 4 bolts come up from the arm below; nuts sit in pockets on top of the shelf
      translate([arm_root+x,y,sb-1]) cylinder(d=m3, h=dshelf_t+2);
      translate([arm_root+x,y,sb+dshelf_t-nut_h]) cylinder(d=nut_d, h=nut_h+0.1, $fn=6);
    }
  }
}

translate([0,0,arm_w_root/2]) rotate([90,0,0]) arm_drop();

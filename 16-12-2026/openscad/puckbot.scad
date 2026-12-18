// ============================================================
// PuckBot v0.4 - rope robot with quick-release carriage (all units mm)
// X = along the rope, Y = across, Z = up. The rope's centre line is the X axis at z = 0.
//   CARRIAGE: 2 side plates + bridge + 2 wheels (O-ring tyres) + 28BYJ-48 stepper. Drops onto the rope from above.
//   BODY: tray + 2 posts, 2 pods, puck tube, servo gate. Pushed up from below, held by 2 thumbscrews.
// Set `part` to export one piece (print orientation):
//   plate_motor | plate_free | body | wheel_drive | wheel_idler | sleeve | knob | tube | gate | pod_elec | pod_batt
// `assembly` shows everything including the stepper, servo, bolts and wires (not printed).
// ============================================================
part = "assembly";
gate_angle = 0;       // assembly preview: 0 = gate closed, 90 = open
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

// ================= WHEEL =================
module wheel_raw(kind) {                  // axis = Z, centred on z = 0; the D-bore opens on the +Z side
  difference() {
    union() {
      // print-friendly profile: big flange flat on the bed (z=-7.5), core, then a 45 deg cone on top (no overhang, no supports)
      rotate_extrude() polygon([[0,-7.5],[wheel_R,-7.5],[wheel_R,-5],[seat_r,-5],[seat_r,-5+oring_cs+0.1],
                                [seat_r+5.9,-5+oring_cs+0.1+5.9],[seat_r+5.9,7],[0,7]]);
      translate([0,0,-7]) cylinder(d=hub_d, h=14.5);   // hub only on the top side
    }
    if (kind == "drive") {   // D bore for the 28BYJ-48 shaft: 5 mm, flats 3 mm apart
      linear_extrude(wheel_w/2+hub_len+1) intersection() { circle(d=5.2); square([6,3.4],center=true); }
      translate([0,0,wheel_w/2+hub_len-1.5]) cylinder(d=5.6, h=3);   // round entrance for the un-flattened part of the shaft
    } else
      translate([0,0,-10]) cylinder(d=5.6, h=20);   // idler spins on the sleeve
  }
}
module wheel(kind) { rotate([-90,0,0]) wheel_raw(kind); }   // axial +z -> +Y
module sleeve() {                         // keeps the plates 16 mm apart at the idler, wheel spins on it
  difference() { cylinder(d=5.2, h=2*plate_gap-0.1); translate([0,0,-1]) cylinder(d=m3, h=2*plate_gap+2); }
}

// ================= CARRIAGE PLATES =================
module plate2d(motor_side) {
  difference() {
    hull() {
      translate([-axle_x, axle_z]) circle(r = motor_side ? motor_plate_r : 12);
      translate([ axle_x, axle_z]) circle(r = 12);
      translate([-axle_x-10, plate_base_z]) square([2*axle_x+20, 1]);
    }
    if (motor_side) translate([-axle_x, axle_z]) circle(d=10);        // motor boss
    translate([axle_x, axle_z]) circle(d=m3);                           // idler bolt
    for (s=[-1,1]) translate([s*post_x, post_z]) circle(d=m3);          // body thumbscrews
    for (s=[-1,1]) translate([s*bridge_x, bridge_z]) circle(d=m3);      // bridge bolts
    if (motor_side) for (s=[-1,1]) translate([-axle_x+s*ear_half, axle_z-motor_off]) circle(d=m3);   // motor ears
  }
}
// +Y plate: motor on the outside, bridge bar on the inside. Nuts sit in hex pockets on the OUTER face.
module plate_motor() {
  difference() {
    union() {
      translate([0, plate_gap+plate_t, 0]) rotate([90,0,0]) linear_extrude(plate_t) plate2d(true);
      translate([-9, -plate_gap+0.15, bridge_z-4]) cube([18, 2*plate_gap+0.35, 8]);
    }
    for (s=[-1,1]) translate([s*bridge_x, -plate_gap-1, bridge_z]) rotate([-90,0,0]) cylinder(d=m3, h=2*plate_gap+4);
    for (p=[[axle_x,axle_z],[post_x,post_z],[-post_x,post_z],[bridge_x,bridge_z],[-bridge_x,bridge_z]])
      translate([p[0], plate_gap+plate_t-2.0, p[1]]) rotate([-90,0,0]) cylinder(d=nut_d, h=2.2, $fn=6);
    // motor ear bolts: heads sit in round pockets on the INNER face, the bolts go out through the ears, nuts on the motor side
    for (s=[-1,1]) translate([-axle_x+s*ear_half, plate_gap-0.1, axle_z-motor_off]) rotate([-90,0,0]) cylinder(d=head_d, h=head_h+0.1);
  }
}
// -Y plate: plain. Bolt heads and thumbscrew knobs sit on its outer face.
module plate_free() { translate([0, -plate_gap, 0]) rotate([90,0,0]) linear_extrude(plate_t) plate2d(false); }

// ================= BODY: tray + 2 posts =================
module tray_plain() {
  difference() {
    translate([-tray_x,-tray_y,tray_z]) cube([2*tray_x, 2*tray_y, tray_t]);
    translate([0,0,tray_z-1]) cylinder(d=22, h=tray_t+2);                                 // pucks drop into the tube here
    for (x=[-22,22], y=[-20.5,23]) translate([x,y,tray_z-1]) cylinder(d=m3, h=tray_t+2);   // tube flange bolts
    translate([-42,14,tray_z-1]) cube([8,6,tray_t+2]);                                     // stepper cable goes down here
    for (b=pod_bolts()) translate([b[0],b[1],tray_z-1]) cylinder(d=m3, h=tray_t+2);        // pod bolts
    for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+x, y, tray_z-1]) cylinder(d=m3, h=tray_t+2);              // ball-arm bolts
    for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+x, y, tray_z-0.1]) cylinder(d=nut_d, h=nut_h+0.1, $fn=6);  // nut pockets on the underside
  }
}
module body() {
  difference() {
    union() {
      tray_plain();
      for (s=[-1,1]) translate([s*post_x-4, -(plate_gap-0.2), tray_z+tray_t-1]) cube([8, 2*(plate_gap-0.2), -8-(tray_z+tray_t-1)]);
    }
    for (s=[-1,1]) translate([s*post_x, -plate_gap-1, post_z]) rotate([-90,0,0]) cylinder(d=m3, h=2*plate_gap+2);
  }
}
// thumbscrew knob: glue the head of an M3x26 bolt into the hex pocket (bolt points out of the pocket)
module knob() {
  difference() {
    cylinder(d=18, h=8);
    for (a=[0:30:359]) rotate(a) translate([9,0,-1]) cylinder(d=3.2, h=10, $fn=16);
    translate([0,0,-0.1]) cylinder(d=6.8, h=3.7, $fn=6);
  }
}

// ================= PODS =================
// inner = +1 if the wall facing the tube is the +X wall (left pod), -1 for the right pod
module pod(w, l, h, bx, inner) {
  difference() {
    translate([-w/2,-l/2,-h]) cube([w,l,h]);
    translate([-w/2+2,-l/2+2,-h+2]) cube([w-4,l-4,h]);
    translate([inner > 0 ? w/2-3 : -w/2-1, 32, -14]) cube([4,6,6]);      // wire notch in the wall facing the tube (beyond the flange cone)
  }
  for (x=[-bx,bx], b=[-1,1]) difference() {
    translate([x-4, b>0 ? l/2-1 : -l/2-6, -4]) cube([8,7,4]);
    translate([x, b*(l/2+3), -5]) cylinder(d=m3, h=6);
  }
}

// ================= DISPENSER =================
module shelf() {
  translate([6, -12, shelf_bot]) cube([(ear_c + ear_span/2 + 5) - 6, 24, shelf_t]);
  translate([6, -12, shelf_bot]) cube([9, 24, 12]);                        // lug stiffens the joint to the tube
}
module servo_cuts() {
  translate([sx-shaft_off, -sv_w/2, shelf_bot-1]) cube([sv_l, sv_w, shelf_t+2]);   // pocket: body can't turn
  for (x=[ear_c-ear_span/2, ear_c+ear_span/2]) translate([x,0,shelf_bot-1]) cylinder(d=screw_d, h=shelf_t+2);
}
module tube_holder() {
  difference() {
    union() {
      cylinder(d=tube_od, h=tube_h);
      translate([-26,-24,tube_h-flange_t]) cube([52,54,flange_t]);
      hull() {
        translate([0,0,tube_h-flange_t-cone_h]) cylinder(d=tube_od, h=0.01);
        translate([-26,-24,tube_h-flange_t]) cube([52,54,0.01]);
      }
      shelf();
    }
    translate([0,0,-1]) cylinder(d=tube_id, h=tube_h+2);
    for (x=[-22,22], y=[-20.5,23]) {
      translate([x,y,tube_h-flange_t-12]) cylinder(d=m3, h=flange_t+14);                 // bolt hole
      translate([x,y,tube_h-flange_t-12]) cylinder(d=nut_d, h=12+nut_h, $fn=6);        // nut drops in from below
    }
    servo_cuts();
  }
}
// Gate. Origin = servo shaft. Closed: the disc is under the tube. Open: turn it 90 deg.
// Print recess side UP. Glue a single-arm SG90 horn into the recess, screw horn + gate onto the servo from below.
module gate() {
  difference() {
    union() {
      cylinder(d=14, h=gate_t);
      hull() { cylinder(d=10, h=gate_t); translate([-sx,0,0]) cylinder(d=gate_d, h=gate_t); }
    }
    translate([0,0,gate_t-2.2]) hull() {   // recess = horn + horn_clr per side: hub 8 mm, 23 mm long in total, 2.2 deep
      hd = horn_hub_d+2*horn_clr;  td = horn_tip_d+2*horn_clr;  L = horn_len+2*horn_clr;
      cylinder(d=hd, h=3);
      translate([-(L-hd/2-td/2),0,0]) cylinder(d=td, h=3);
    }
    translate([0,0,-1]) cylinder(d=2.8, h=gate_t+2);
  }
}

// ================= NOT PRINTED: stepper, servo, bolts, wires (for the preview and the picture) =================
module stepper28() {      // face plane z = 0, can behind (-z), boss and shaft in front (+z), can centre at the origin
  translate([0,0,-motor_len]) cylinder(d=motor_d, h=motor_len);
  difference() {
    translate([-(ear_half+3.5),-3.5,-0.8]) cube([2*(ear_half+3.5),7,0.8]);
    for (s=[-1,1]) translate([s*ear_half,0,-2]) cylinder(d=4.2, h=3);
  }
  translate([0,motor_off,0]) {
    cylinder(d=boss_d, h=1.5);
    difference() { cylinder(d=5, h=shaft_len); for (s=[-1,1]) translate([-3, s*1.5 + (s>0?0:-3), 4]) cube([6,3,7]); }
  }
}
module sg90_ghost() {     // tube coordinates
  translate([sx-shaft_off, -6.1, shelf_bot+shelf_t-sv_ear_z]) cube([22.5, 12.2, 22.7]);
  translate([ear_c-16.25, -5.9, shelf_bot+shelf_t]) cube([32.5, 11.8, 2.5]);
  translate([sx, 0, shelf_bot+shelf_t-sv_ear_z-1.5]) cylinder(d=4.8, h=1.6);
}
module m3_bolt(len=bolt_len) { translate([0,0,-2]) cylinder(d=5.6, h=2); cylinder(d=3, h=len); }   // head under the origin, shank +Z
module m3_nut() { cylinder(d=6.35, h=2.4, $fn=6); }
module wire(pts, d=1.6) { for (i=[0:len(pts)-2]) hull() { translate(pts[i]) sphere(d=d, $fn=10); translate(pts[i+1]) sphere(d=d, $fn=10); } }

tz0 = tray_z - tube_h;      // z of the tube's bottom end
// ---- groups (world coordinates) ----
module g_plates() { plate_motor(); plate_free(); }
module g_wheels() { translate([-axle_x,0,axle_z]) wheel("drive"); translate([axle_x,0,axle_z]) wheel("idler"); }
module g_orings() { for (x=[-axle_x,axle_x]) translate([x,0,axle_z]) rotate([-90,0,0]) rotate_extrude() translate([seat_r+oring_cs/2,-5+oring_cs/2]) circle(d=oring_cs); }
module g_sleeve() { translate([axle_x,-plate_gap,axle_z]) rotate([-90,0,0]) sleeve(); }

// ================= ARM DROP BRACKET + BALL ARM =================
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
module ball_arm() {     // prints flat. Slot mouth of the holder faces the robot (-X); the holder is dropped onto the key from above.
  xm = arm_len - 20;
  difference() {
    union() {
      linear_extrude(arm_t) polygon([[0,-arm_w_root/2],[30,-arm_w_root/2],[44,-12],[arm_len-30,-12],[arm_len-16,-plat_w/2],[arm_len,-plat_w/2],
                                     [arm_len,plat_w/2],[arm_len-16,plat_w/2],[arm_len-30,12],[44,12],[30,arm_w_root/2],[0,arm_w_root/2]]);
      hull() {
        translate([0,0,arm_t-0.01]) linear_extrude(key_h-1) polygon([[xm,-(slot_mouth-clr)/2],[xm+slot_depth-clr,-(slot_back-clr)/2],[xm+slot_depth-clr,(slot_back-clr)/2],[xm,(slot_mouth-clr)/2]]);
        translate([0,0,arm_t+key_h-1]) linear_extrude(1) polygon([[xm+0.8,-(slot_mouth-clr)/2+0.8],[xm+slot_depth-clr-0.8,-(slot_back-clr)/2+0.8],[xm+slot_depth-clr-0.8,(slot_back-clr)/2-0.8],[xm+0.8,(slot_mouth-clr)/2-0.8]]);
      }
    }
    for (x=arm_bolts_x, y=arm_bolts_y) {
      translate([x,y,-1]) cylinder(d=m3, h=arm_t+2);
      translate([x,y,-1]) cylinder(d=head_d+0.4, h=head_h+1.5);      // bolt heads sit flush in the BOTTOM face
    }
  }
}
module g_arm() {
  translate([arm_x0,0,tray_z+tray_t]) arm_drop();
  translate([arm_x0+arm_root,0,tray_z+tray_t-drop_z]) ball_arm();      // arm bottom = exactly arm_drop below the rope
}
module g_body()   { body(); }
module g_knobs()  { for (s=[-1,1]) translate([s*post_x,-plate_gap-plate_t,post_z]) rotate([90,0,0]) knob(); }
module g_pods()   { translate([elec_cx,0,tray_z]) pod(elec_w,elec_l,elec_h,elec_bx,1); translate([batt_cx,0,tray_z]) pod(batt_w,batt_l,batt_h,batt_bx,-1); }
module g_tube()   { translate([0,0,tz0]) tube_holder(); }
module g_gate()   { translate([sx,0,tz0+gate_top-gate_t]) rotate([0,0,gate_angle]) gate(); }
module g_pucks()  { for (i=[0:3]) translate([0,0,tz0+gate_top+i*puck_t]) cylinder(d=puck_d, h=puck_t); }
module g_stepper(){ translate([-axle_x, plate_gap+plate_t, axle_z-motor_off]) rotate([90,0,0]) stepper28(); }
module g_servo()  { translate([0,0,tz0]) sg90_ghost(); }
module g_bolts() {
  for (p=[[axle_x,axle_z],[bridge_x,bridge_z],[-bridge_x,bridge_z]])
    translate([p[0], -plate_gap-plate_t, p[1]]) rotate([-90,0,0]) m3_bolt();
  for (s=[-1,1]) translate([s*post_x, -plate_gap-plate_t-1.6, post_z]) rotate([-90,0,0]) m3_bolt();
  for (s=[-1,1]) translate([-axle_x+s*ear_half, plate_gap+head_h, axle_z-motor_off]) rotate([-90,0,0]) m3_bolt();
  for (x=[-22,22], y=[-20.5,23]) translate([x,y,tray_z+tray_t]) rotate([180,0,0]) m3_bolt();
  for (b=pod_bolts()) translate([b[0],b[1],tray_z+tray_t]) rotate([180,0,0]) m3_bolt();
  for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+x,y,tray_z+tray_t+pad_h-2]) rotate([180,0,0]) m3_bolt();   // arm bolts: head flush in the pad, nut in the tray underside
  for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+arm_root+x,y,tray_z+tray_t-drop_z+2]) m3_bolt();   // arm root -> shelf, from below
}
module g_nuts() {
  for (p=[[axle_x,axle_z],[post_x,post_z],[-post_x,post_z],[bridge_x,bridge_z],[-bridge_x,bridge_z]])
    translate([p[0], plate_gap+plate_t-2.0, p[1]]) rotate([-90,0,0]) m3_nut();
  for (s=[-1,1]) translate([-axle_x+s*ear_half, plate_gap+plate_t+0.8, axle_z-motor_off]) rotate([-90,0,0]) m3_nut();
  for (x=[-22,22], y=[-20.5,23]) translate([x,y,tz0+tube_h-flange_t+nut_h-2.4]) m3_nut();
  for (b=pod_bolts()) translate([b[0],b[1],tray_z-4-2.4]) m3_nut();
  for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+x,y,tray_z]) m3_nut();
  for (x=arm_bolts_x, y=arm_bolts_y) translate([arm_x0+arm_root+x,y,tray_z+tray_t-drop_z+arm_t+dshelf_t-nut_h]) m3_nut();
}
module g_wire_step()  { wire([[-42,30.4,30],[-42,34,26],[-40,34,0],[-39,26,-30],[-38,17,-48],[-45,17,-62],[-56,16,-66]], 3.6); }
module g_wire_servo() { wire([[40,0,tz0+21.5],[38,10,tz0+22],[30,30,tz0+25],[24,33,tz0+30],[10,33,tz0+38],[-10,33,tz0+42],[-27,33,tz0+44],[-40,33,tz0+42],[-55,30,tz0+38]]); }
module g_wire_batr()  { wire([[45,35,-59],[29,35,-59],[10,35,-59],[-10,35,-59],[-27,35,-59],[-45,35,-61],[-60,33,-65]]); }
module g_wire_batb()  { wire([[45,37,-59],[29,37,-59],[10,37,-59],[-10,37,-59],[-27,37,-59],[-45,37,-61],[-60,38,-65]]); }

module assembly() {
  color("dimgray") rotate([0,90,0]) cylinder(d=rope_d, h=260, center=true);
  color("orange") g_plates();
  color("gainsboro") g_wheels();
  color("black") { g_orings(); g_sleeve(); }
  color("seagreen") { g_body(); g_knobs(); g_arm(); }
  color("khaki") g_pods();
  color("steelblue") g_tube();
  color("tomato") g_gate();
  color("white") g_pucks();
  color("silver") g_stepper();
  color("navy") g_servo();
  color("gray") { g_bolts(); g_nuts(); }
  color("pink") g_wire_step();
  color("brown") g_wire_servo();
  color("red") g_wire_batr();
  color("black") g_wire_batb();
}

if      (part == "assembly")    assembly();
else if (part == "plate_motor") translate([0,0,plate_gap+plate_t]) rotate([-90,0,0]) plate_motor();
else if (part == "plate_free")  translate([0,0,plate_gap+plate_t]) rotate([90,0,0]) plate_free();
else if (part == "body")        translate([0,0,-tray_z]) body();
else if (part == "wheel_drive") translate([0,0,wheel_w/2+hub_len]) wheel_raw("drive");
else if (part == "wheel_idler") translate([0,0,wheel_w/2+hub_len]) wheel_raw("idler");
else if (part == "sleeve")      sleeve();
else if (part == "knob")        knob();
else if (part == "tube")        tube_holder();
else if (part == "gate")        gate();
else if (part == "pod_elec")    translate([0,0,elec_h]) pod(elec_w,elec_l,elec_h,elec_bx,1);
else if (part == "pod_batt")    translate([0,0,batt_h]) pod(batt_w,batt_l,batt_h,batt_bx,-1);
else if (part == "g_plates")    g_plates();
else if (part == "g_wheels")    g_wheels();
else if (part == "g_orings")    g_orings();
else if (part == "g_sleeve")    g_sleeve();
else if (part == "ball_arm")    ball_arm();
else if (part == "arm_drop")    translate([0,0,arm_w_root/2]) rotate([90,0,0]) arm_drop();
else if (part == "g_arm")       g_arm();
else if (part == "g_body")      g_body();
else if (part == "g_knobs")     g_knobs();
else if (part == "g_pods")      g_pods();
else if (part == "g_tube")      g_tube();
else if (part == "g_gate")      g_gate();
else if (part == "g_pucks")     g_pucks();
else if (part == "g_stepper")   g_stepper();
else if (part == "g_servo")     g_servo();
else if (part == "g_bolts")     g_bolts();
else if (part == "g_nuts")      g_nuts();
else if (part == "g_wire_step") g_wire_step();
else if (part == "g_wire_servo")g_wire_servo();
else if (part == "g_wire_batr") g_wire_batr();
else if (part == "g_wire_batb") g_wire_batb();

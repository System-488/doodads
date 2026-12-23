// Cable staple: a bar with a round socket under each end. Each socket pushes
// onto a friction pin standing in a pin hole, and the cable runs under the bar
// between the two sockets.
//
//   part = "print"   as it prints: the bar's top face on the bed, sockets up
//   part = "staple"  in place: socket mouths at z = 0 (the surface it sits on)
//   part = "demo"    in place on a strip of plate, with its pins and a cable (for the picture)
//   part = "pins" / "plate" / "cable"   the demo's other pieces, one at a time
//
// The shape is the tall staple of the Tinkercad design "Cable Staples"
// (src/tinkercad/), rebuilt from its dimensions. Lengths in mm.

include <../../../lib/lego.scad>

part = "print";
$fn = 64;

// ---- Dimensions -----------------------------------------------------------
span = 2;        // grid units between the two sockets; 2 leaves one hole free under the bar
bar_t = 3.6;     // bar thickness: half a unit, less pd_edge on each face
leg_h = 8;       // socket length below the bar: the height of the opening for the cable
cap = 1;         // solid bar left over the end of each socket

width = pd_cell;                     // 7.6: one cell, less play
length = span * pd_unit + width;     // 23.6
height = bar_t + leg_h;              // 11.6
socket_depth = height - cap;         // 10.6; half a 2-unit friction pin is 8
opening = span * pd_unit - width;    // 8.4 between the sockets

socket_x = [-1, 1] * span * pd_unit / 2;

assert(socket_depth >= pd_unit, "the socket must take half a 2-unit friction pin (8 mm)");
assert(opening > 0, "the sockets touch: no room for a cable");

// ---- The staple -----------------------------------------------------------
// As printed: the bar's top face at z = 0, the socket mouths at z = height.
// Nothing overhangs, so it needs no support.
module staple_print() {
    difference() {
        union() {
            // the bar: a flat strip with round ends, the same radius as the sockets.
            // A hull of cylinders, not an extruded 2D outline: the bar's ends and the
            // sockets share a surface, and only the same cylinder gives both the same
            // corners. (An extruded outline differs in the last digits, and the union
            // then leaves zero-area triangles: an STL that is not closed, with no error.)
            hull() for (x = socket_x) translate([x, 0]) cylinder(d = width, h = bar_t);
            // the two sockets, flush with the bar's ends
            for (x = socket_x) translate([x, 0]) cylinder(d = width, h = height);
        }
        // a printed pin hole into each socket from its mouth, with the counterbore
        // for the pin's collar at the mouth. No taper: the mouth is not on the bed.
        for (x = socket_x) translate([x, 0, height]) mirror([0, 0, 1])
            pd_blind_pin_hole(depth = socket_depth, taper = false);
    }
}

// In place: turned over, socket mouths on the surface at z = 0.
module staple() translate([0, 0, height]) mirror([0, 0, 1]) staple_print();

// ---- The demo's other pieces (for the picture, not for printing) ----------
plate_holes = 5;                     // a strip of plate, one unit thick, top face at z = 0
cable_d = 5;

// A 2-unit friction pin (16 long) centred on a mating plane at the origin, along +z.
module pin_2l() {
    translate([0, 0, -8]) cylinder(d = 4.8, h = 16);
    translate([0, 0, -0.4]) cylinder(d = 6.2, h = 0.8);
}
module pins() for (x = socket_x) translate([x, 0]) pin_2l();

module plate() {
    hole_x = [for (i = [0 : plate_holes - 1]) (i - (plate_holes - 1) / 2) * pd_unit];
    translate([0, 0, -pd_cell]) difference() {
        linear_extrude(pd_cell) hull() for (x = [hole_x[0], hole_x[plate_holes - 1]]) translate([x, 0]) circle(d = pd_cell);
        for (x = hole_x) translate([x, 0]) pd_pin_hole(taper = false);
    }
}

module cable() translate([0, 0, cable_d / 2]) rotate([90, 0, 0]) cylinder(d = cable_d, h = 40, center = true);

if (part == "print") staple_print();
else if (part == "staple") staple();
else if (part == "pins") pins();
else if (part == "plate") plate();
else if (part == "cable") cable();
else if (part == "demo") {
    color("#d9362b") staple();
    color("#3b3e41") pins();
    color("#e8c547") plate();
    color("#2a2a2a") cable();
}
else assert(false, str("unknown part: ", part));

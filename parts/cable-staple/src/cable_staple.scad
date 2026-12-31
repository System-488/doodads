// Cable staple: a bar with a round socket under each end. Each socket pushes
// onto a friction pin standing in a pin hole, and the cable runs under the bar
// between the two sockets.
//
//   part = "print"        as it prints: the bar's top face on the bed, sockets up
//                         (size = "tall" or "short")
//   part = "staple"       the tall one in place: socket mouths at z = 0 (the surface it sits on)
//   part = "staple_short" the short one in place, further along the same strip of plate
//   part = "demo"         both in place, with their pins and cables (for the picture)
//   part = "pins" / "plate" / "cable" / "cable_thin"   the demo's other pieces, one at a time
//
// The shapes are the tall and the short staple of the Tinkercad design "Cable
// Staples" (src/tinkercad/), rebuilt from their dimensions. Lengths in mm.

include <../../../lib/lego.scad>

part = "print";
size = "tall";   // "tall": 1 unit under the bar; "short": half a unit
$fn = 64;

// ---- Dimensions -----------------------------------------------------------
span = 2;        // grid units between the two sockets; 2 leaves one hole free under the bar
width = pd_cell;                     // 7.6: one cell, less play
length = span * pd_unit + width;     // 23.6
opening = span * pd_unit - width;    // 8.4 between the sockets

// Each of these is for one size, "tall" or "short":
function leg_h(s) = s == "short" ? pd_unit / 2 : pd_unit;  // 4 or 8: the height of the opening for the cable
function bar_t(s) = s == "short" ? 4.6 : 3.6;    // bar thickness; the short one needs more, for the depth of its sockets
function cap(s) = s == "short" ? 0.6 : 1;        // solid bar left over the end of each socket
function height(s) = bar_t(s) + leg_h(s);        // 8.6 or 11.6
function socket_depth(s) = height(s) - cap(s);   // 8 or 10.6; half a 2-unit friction pin is 8

socket_x = [-1, 1] * span * pd_unit / 2;

assert(size == "tall" || size == "short", str("unknown size: ", size));
for (s = ["tall", "short"])
    assert(socket_depth(s) >= pd_unit, "the socket must take half a 2-unit friction pin (8 mm)");
assert(opening > 0, "the sockets touch: no room for a cable");

// ---- The staple -----------------------------------------------------------
// As printed: the bar's top face at z = 0, the socket mouths at z = height.
// Nothing overhangs, so it needs no support.
module staple_print(s = size) {
    difference() {
        union() {
            // the bar: a flat strip with round ends, the same radius as the sockets.
            // A hull of cylinders, not an extruded 2D outline: the bar's ends and the
            // sockets share a surface, and only the same cylinder gives both the same
            // corners. (An extruded outline differs in the last digits, and the union
            // then leaves zero-area triangles: an STL that is not closed, with no error.)
            hull() for (x = socket_x) translate([x, 0]) cylinder(d = width, h = bar_t(s));
            // the two sockets, flush with the bar's ends
            for (x = socket_x) translate([x, 0]) cylinder(d = width, h = height(s));
        }
        // a printed pin hole into each socket from its mouth, with the counterbore
        // for the pin's collar at the mouth. No taper: the mouth is not on the bed.
        for (x = socket_x) translate([x, 0, height(s)]) mirror([0, 0, 1])
            pd_blind_pin_hole(depth = socket_depth(s), taper = false);
    }
}

// In place: turned over, socket mouths on the surface at z = 0.
module staple(s = "tall") translate([0, 0, height(s)]) mirror([0, 0, 1]) staple_print(s);

// ---- The demo's other pieces (for the picture, not for printing) ----------
// A strip of plate, one unit thick, top face at z = 0. The tall staple is at
// x = 0 and the short one is 4 units along, with a free hole between them.
plate_from = -2;                     // first and last hole, in units
plate_to = 6;
short_x = 4 * pd_unit;
cable_d = 5;                         // under the tall staple
thin_d = 3;                          // under the short one

// A 2-unit friction pin (16 long) centred on a mating plane at the origin, along +z.
module pin_2l() {
    translate([0, 0, -8]) cylinder(d = 4.8, h = 16);
    translate([0, 0, -0.4]) cylinder(d = 6.2, h = 0.8);
}
module pins() for (at = [0, short_x], x = socket_x) translate([at + x, 0]) pin_2l();

module plate() {
    hole_x = [for (i = [plate_from : plate_to]) i * pd_unit];
    translate([0, 0, -pd_cell]) difference() {
        linear_extrude(pd_cell) hull() for (x = [plate_from, plate_to] * pd_unit) translate([x, 0]) circle(d = pd_cell);
        for (x = hole_x) translate([x, 0]) pd_pin_hole(taper = false);
    }
}

module cable(d = cable_d) translate([0, 0, d / 2]) rotate([90, 0, 0]) cylinder(d = d, h = 40, center = true);
module short_place() translate([short_x, 0]) children();

if (part == "print") staple_print();
else if (part == "staple") staple();
else if (part == "staple_short") short_place() staple("short");
else if (part == "pins") pins();
else if (part == "plate") plate();
else if (part == "cable") cable();
else if (part == "cable_thin") short_place() cable(thin_d);
else if (part == "demo") {
    color("#d9362b") staple();
    color("#2456c8") short_place() staple("short");
    color("#3b3e41") pins();
    color("#e8c547") plate();
    color("#2a2a2a") { cable(); short_place() cable(thin_d); }
}
else assert(false, str("unknown part: ", part));

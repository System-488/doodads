// Plate riser: an arch 11 units wide that stands on the edge columns of an 11 x 19 plate and
// holds up a second plate, over the robot's brick. And a hinged one for the other end, so that
// the upper plate opens like a lid.
//
//   height = 7         (the standard one) or 8: units from the lower plate's top to the upper plate's underside
//   top = "alternate"  the beam's holes go up at the odd columns, where the end row of a plate
//                      has its holes, and through the face at the even ones
//   top = "up"         every hole along the beam goes up
//
//   part = "print"         the riser as it prints: on its back, feet up
//   part = "hinge_print"   the hinge frame, the same way
//   part = "bar_print"     the hinge bar: flat, its underside on the bed
//   part = "riser" / "frame" / "bar" / "axles" / "pins" / "stubs" / "lower" / "upper" / "brick"
//                          one piece in place on the robot
//   part = "demo"          all of them, for the picture
//   open = 0 ... 97        how far the lid is open, in degrees
//
// Robot coordinates: X across, 0 in the middle; Y back from the plates' front edge; Z up from
// the top of the lower plate. Lengths in mm.

include <../../../lib/lego.scad>

part = "print";
height = 7;
top = "alternate";
open = 0;
$fn = 48;

// ---- Dimensions -----------------------------------------------------------
u = pd_unit;                    // 8, the grid unit
e = pd_edge;                    // 0.2, each face in from its cell
t = pd_cell;                    // 7.6, one unit thick less play
cols = 11;                      // the plates' short side
rows = 19;                      // and their long side
foot = 3;                       // cells the foot reaches along the plate's edge, the leg's included
pin_depth = u;                  // a blind hole: half a 2-unit pin
top_z = height * u - 2 * e;     // the riser's top, where the upper plate sits

// the hinge: the bar turns between the frame's two posts on an axle at each end
axis_down = t / 2 + 0.5;        // 4.3, the upper plate's underside to the axis
axis_z = top_z - axis_down;
post_r = 3.9;                   // the posts' tops stay this near the axis, inside axis_down
bar_gap = 0.4;                  // the bar's end to the post, each side
bar_l = 2 * (cx(cols) - t / 2 - bar_gap);   // 71.6
cross_row = height - 2;         // the frame's crossbar: one empty row, then the hinge bar
bore_r = pd_pin_r;              // 2.475, round: the axle turns in it

plate_t = 7.7;                  // the bought plate, measured
plate_play = 0.4;               // its outline, inside the grid on each side
brick = [60, 80, 43.7];         // the Nezha brick lengthwise, measured
assert(height >= 5 && (top == "alternate" || top == "up"));

function cx(c) = (c - (cols + 1) / 2) * u;      // column 1 to 11
function rz(r) = (r - 0.5) * u - e;             // height of row 1, 2, ... above the plate
function odd(n) = n % 2 == 1;

// ---- Holes, each at a cell's centre ---------------------------------------
// taper: the cone at the bottom, for a part whose underside prints on the bed
module hole_up(x, y, z0, h, taper = false) translate([x, y, z0]) pd_pin_hole(h, taper = taper);
module hole_face(x, z) translate([x, -t / 2, z]) rotate([-90, 0, 0]) pd_pin_hole(t, taper = true);   // cone on the bed
module hole_side(x, z) translate([x - t / 2, 0, z]) rotate([0, 90, 0]) pd_pin_hole(t, taper = false);

// ---- A leg with its foot. The leg's back is the face that prints on the bed ----
// The foot's cells: under the leg, a step 2 high, a step 1 high. On an odd row of the plate the
// first and the last are over holes; the middle one is over a hole in the plate's edge.
module leg_solid(h) {
    translate([-t / 2, -t / 2, 0]) cube([t, t, h]);
    translate([-t / 2, 0, 0]) cube([t, u + t / 2, 2 * u - 2 * e]);
    translate([-t / 2, 0, 0]) cube([t, 2 * u + t / 2, t]);
}
// top_row: the row at the top, which has its own hole
// closed_row: a row with a crossbar behind it, where a sideways hole goes in from outside only
module leg_holes(x, top_row, closed_row = 0) {
    translate([x, 0, 0]) pd_blind_pin_hole(pin_depth, taper = false);     // under the leg
    hole_up(x, u, 0, 2 * u - 2 * e);
    hole_up(x, 2 * u, 0, t);
    for (r = [2 : top_row - 1]) if (odd(r)) hole_face(x, rz(r));
        else if (r == closed_row) translate([sign(x) * (abs(x) + t / 2), 0, rz(r)]) rotate([0, -sign(x) * 90, 0]) pd_blind_pin_hole(pin_depth, taper = false);
        else hole_side(x, rz(r));
}

// ---- The riser ------------------------------------------------------------
module riser() difference() {
    union() {
        for (s = [-1, 1]) translate([s * cx(cols), 0, 0]) leg_solid(top_z);
        translate([cx(1) - t / 2, -t / 2, top_z - t]) cube([(cols - 1) * u + t, t, t]);
    }
    for (c = [1, cols]) {
        leg_holes(cx(c), height);
        translate([cx(c), 0, top_z]) mirror([0, 0, 1]) pd_blind_pin_hole(pin_depth, taper = false);   // above the leg
    }
    for (c = [2 : cols - 1])
        if (top == "up" || odd(c)) hole_up(cx(c), 0, top_z - t, t);
        else hole_face(cx(c), top_z - t / 2);
}

// ---- The hinge frame: two posts, joined along the plate and again below the hinge bar ----
module frame() difference() {
    union() {
        for (s = [-1, 1]) translate([s * cx(cols), 0, 0]) difference() {
            leg_solid(axis_z + post_r);
            // both top edges, cut at 45 degrees to clear the lid as it turns, whichever way it opens
            for (a = [-45, 45]) translate([0, 0, axis_z]) rotate([a, 0, 0]) translate([-u, -2 * u, post_r]) cube([2 * u, 4 * u, 2 * u]);
        }
        for (r = [1, cross_row]) translate([cx(1) - t / 2, -t / 2, rz(r) - t / 2]) cube([(cols - 1) * u + t, t, t]);
    }
    for (c = [1, cols]) {
        leg_holes(cx(c), height, cross_row);
        translate([cx(c) - u, 0, axis_z]) rotate([0, 90, 0]) cylinder(r = bore_r, h = 2 * u);
    }
    for (r = [1, cross_row], c = [2 : cols - 1]) if (odd(c)) hole_up(cx(c), 0, rz(r) - t / 2, t); else hole_face(cx(c), rz(r));
}

// ---- The hinge bar, about its axis: pinned under the lid's end row --------
module bar() difference() {
    translate([-bar_l / 2, -t / 2, axis_down - t]) cube([bar_l, t, t]);
    for (c = [3 : cols - 2]) if (odd(c)) hole_up(cx(c), 0, axis_down - t, t, taper = true);   // it prints on its underside
        else translate([cx(c), 0, axis_down - t / 2]) translate([0, -t / 2, 0]) rotate([-90, 0, 0]) pd_pin_hole(t, taper = false);
    for (s = [0, 1]) mirror([s, 0, 0]) translate([bar_l / 2 - u, 0, 0]) rotate([0, 90, 0]) pd_axle_hole(u, ext = 0.01);
}

// ---- The pieces it goes with (not for printing) ---------------------------
module plate() translate([0, rows * u / 2, 0]) difference() {
    translate([-cols * u / 2 + plate_play, -rows * u / 2 + plate_play, 0]) cube([cols * u - 2 * plate_play, rows * u - 2 * plate_play, plate_t]);
    for (c = [1 : cols], r = [1 : rows]) translate([cx(c), (r - (rows + 1) / 2) * u, 0]) {
        ends = (r == 1 || r == rows) && !odd(c);
        side = (c == 1 || c == cols) && !odd(r);
        if (ends) translate([0, 0, plate_t / 2]) rotate([r == 1 ? 90 : -90, 0, 0]) translate([0, 0, -u / 2]) cylinder(d = 4.95, h = u);
        else if (side) translate([0, 0, plate_t / 2]) rotate([0, c == 1 ? -90 : 90, 0]) translate([0, 0, -u / 2]) cylinder(d = 4.95, h = u);
        else pd_pin_hole(plate_t, taper = false);
    }
}
module pin() { translate([0, 0, -u]) cylinder(d = 4.8, h = 2 * u); translate([0, 0, -0.4]) cylinder(d = 6.2, h = 0.8); }
module cross(h) linear_extrude(h) intersection() {
    circle(d = 4.8);
    union() { square([1.8, 5], center = true); square([5, 1.8], center = true); }
}

riser_y = u / 2;                          // row 1, feet toward the brick
frame_y = (rows - 0.5) * u;               // row 19, turned round
module at_riser() translate([0, riser_y, 0]) children();
module at_frame() translate([0, frame_y, 0]) rotate([0, 0, 180]) children();
// what turns with the lid, given in place with the lid shut
module lid() translate([0, frame_y, axis_z]) rotate([-open, 0, 0]) translate([0, -frame_y, -axis_z]) children();

module lower() translate([0, 0, -plate_t]) plate();
module upper() lid() translate([0, 0, top_z]) plate();
module bar_in_place() lid() at_frame() translate([0, 0, axis_z]) bar();
module axles() at_frame() for (s = [0, 1]) mirror([s, 0, 0]) translate([bar_l / 2 - u + 0.1, 0, axis_z]) rotate([0, 90, 0]) cross(2 * u - 0.2);
// under the feet and the frame's floor, and between the bar and the lid
module pins() {
    for (c = [1, cols], y = [0, 2 * u]) { at_riser() translate([cx(c), y, 0]) pin(); at_frame() translate([cx(c), y, 0]) pin(); }
    for (c = [3, 5, 7, 9]) lid() translate([cx(c), frame_y, top_z]) pin();
}
// pins that are an axle at one end, pin end down in the riser: the lid lifts off the axles
module stubs() at_riser() for (c = [1, cols]) translate([cx(c), 0, top_z]) {
    translate([0, 0, -u + 0.1]) cylinder(d = 4.8, h = u - 0.1);
    translate([0, 0, -0.4]) cylinder(d = 6.2, h = 0.8);
    cross(u - 0.3);
}
module brick_box() translate([-brick[0] / 2, (rows * u - brick[1]) / 2, 0]) cube(brick);

on_back = [90, 0, 180];
if (part == "print") translate([0, 0, t / 2]) rotate(on_back) riser();
else if (part == "hinge_print") translate([0, 0, t / 2]) rotate(on_back) frame();
else if (part == "bar_print") translate([0, 0, t - axis_down]) bar();
else if (part == "riser") at_riser() riser();
else if (part == "frame") at_frame() frame();
else if (part == "bar") bar_in_place();
else if (part == "axles") axles();
else if (part == "pins") pins();
else if (part == "stubs") stubs();
else if (part == "lower") lower();
else if (part == "upper") upper();
else if (part == "brick") brick_box();
else if (part == "demo") {
    color("#b3202c") at_riser() riser();
    color("#b3202c") at_frame() frame();
    color("#3f7fd0") bar_in_place();
    color("#222222") axles();
    color("#3b3e41") pins();
    color("#c9b98f") stubs();
    color("#e8c547") { lower(); upper(); }
    color("#eeeeea") brick_box();
}
else assert(false, str("unknown part: ", part));

echo(height = height, under_beam = top_z - t, over_brick = top_z - t - brick[2], under_plate = top_z, axis_z = axis_z);

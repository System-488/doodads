// Tag hat: carries an AprilTag label on top of a robot, pinned down.
//
// Two rows of seven pin holes, 8 units apart, with a flat between them. The holes open
// downward only: a roof closes them on top, so the label lies over them.
//
// Datum: x = y = 0 the middle of the hat, z = 0 its underside, on the robot. The rows of
// holes run along y. The tag's up is +y.
//
// part: "print" (as it goes on the bed, label face down) | "hat" | "label" | "ink" | "pins" | "plate" | "demo"
include <../../../lib/lego.scad>

part = "demo";
lift = 0;                     // pictures: how far the label is above the hat

/* [The hat] */
rows = 7;                     // pin holes in each row
flat_cells = 7;               // the flat's width between the rows
flat_t = 4;                   // the flat's thickness: half a unit
raise = 2;                    // how much taller than one unit: the roof. 0: open holes, the first hat
corner_r = 2;                 // the label's cut corners stay on the hat up to this
groove_pitch = 2.125 * 25.4;  // the guide grooves, centre to centre, both ways: the label's width
groove = [0.5, 0.2];          // wide, deep (one first layer)
hole_depth = 8.2;             // half a 2-unit pin is 8

/* [The label] */
label_w = 153.12 * 25.4 / 72; // across: 54.0, as the printer has it
label_cut = 35.3;             // cut this far each side of the middle
tag_cell = 6;
text_x = 32.3;
example = ["########", "###.#.##", "#...####", "##...#.#", "###.#.##", "##..####", "###.####", "########"];  // 36h11 ID 7
example_id = "36h11  ID: 7";
example_name = "Rover";

$fn = 64;
eps = 0.01;
u = pd_unit;
t = pd_cell;
h = t + raise;
cols = flat_cells + 2;
half = [cols * u / 2 - pd_edge, rows * u / 2 - pd_edge];
flat_w = flat_cells * u;
hole_x = (cols - 1) / 2 * u;
function cy(i) = (i - (rows + 1) / 2) * u;

roof = h - hole_depth;
assert(raise == 0 || roof >= 1, "the roof is too thin");
echo(size = [2 * half[0], 2 * half[1], h], roof = raise ? roof : 0, clear_under_flat = h - flat_t);

// Up from the robot. The cone is at the top, so it prints without support, label face down.
module hole() {
    top = raise ? hole_depth : h + 1;
    rotate_extrude($fn = pd_fn) polygon([
        [0, -1], [pd_cb_r, -1], [pd_cb_r, pd_cb_depth], [pd_pin_r, pd_cb_depth],
        [pd_pin_r, t - pd_cb_depth - pd_taper], [pd_cb_r, t - pd_cb_depth], [pd_cb_r, top], [0, top]]);
}

module hat() difference() {
    linear_extrude(h) offset(r = corner_r) square([2 * (half[0] - corner_r), 2 * (half[1] - corner_r)], center = true);
    translate([-flat_w / 2, -half[1] - 1, -1]) cube([flat_w, 2 * half[1] + 2, h - flat_t + 1]);        // under the flat
    for (s = [-1, 1], i = [1 : rows]) translate([s * hole_x, cy(i), 0]) hole();
    for (s = [-1, 1]) {
        translate([-half[0] - 1, s * groove_pitch / 2 - groove[0] / 2, h - groove[1]]) cube([2 * half[0] + 2, groove[0], 1]);   // the label's long edges
        translate([s * groove_pitch / 2 - groove[0] / 2, -half[1] - 1, h - groove[1]]) cube([groove[0], 2 * half[1] + 2, 1]);
    }
}

// ---- What goes with it (not for printing) ----------------------------------
module label() translate([-label_cut, -label_w / 2, h + lift]) cube([2 * label_cut, label_w, 0.15]);

// the marks for the centre: fine dots, black on white and white on black
module dots() {
    module dot(x, y) translate([x, y]) square(0.25, center = true);
    dot(0, 0);
    for (s = [-1, 1]) {
        for (a = [1 : 5]) { dot(0, s * a); dot(s * a, 0); }
        for (i = [1 : 2]) dot(0, s * (4 * tag_cell + 0.7 * i));
        for (i = [1 : 7]) dot(s * (4 * tag_cell + 0.7 * i), 0);
    }
}

module tag() for (r = [0 : 7], c = [0 : 7]) if (example[r][c] == "#")
        translate([(c - 4) * tag_cell - eps, (3 - r) * tag_cell - eps]) square(tag_cell + 2 * eps);

module ink() translate([0, 0, h + lift + 0.14]) linear_extrude(0.08) {
    difference() { tag(); dots(); }
    difference() { dots(); tag(); }
    translate([-text_x - 0.3, 15]) square([0.6, 7]);          // the arrow to the tag's top
    translate([-text_x, 24]) polygon([[0, 0], [-1.6, -3.2], [1.6, -3.2]]);
    translate([-text_x, 0]) rotate(90) text(example_id, size = 2.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    translate([text_x, 0]) rotate(90) text(example_name, size = 3.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// 2-unit friction pins, one at each corner, half in the hat
module pins() for (sx = [-1, 1], i = [1, rows]) translate([sx * hole_x, cy(i), 0]) {
    translate([0, 0, -8]) cylinder(d = 4.8, h = 16);
    translate([0, 0, -0.4]) cylinder(d = 6.2, h = 0.8);
}

module plate() translate([-11 * u / 2, -9 * u / 2, -u]) difference() {
    cube([11 * u, 9 * u, u]);
    for (c = [1 : 11], r = [1 : 9]) translate([(c - 0.5) * u, (r - 0.5) * u, 0]) technic_pin_hole_fast(1, $fn = 24);
}

if (part == "print") translate([0, 0, h]) rotate([180, 0, 0]) hat();
else if (part == "hat") hat();
else if (part == "label") label();
else if (part == "ink") ink();
else if (part == "pins") pins();
else if (part == "plate") plate();
else if (part == "demo") {
    color("#3fae4a") hat();
    color("#fbfbf8") label();
    color("#111111") ink();
    color("#3b3e41") pins();
    color("#e8c547") plate();
}
else assert(false, str("unknown part: ", part));

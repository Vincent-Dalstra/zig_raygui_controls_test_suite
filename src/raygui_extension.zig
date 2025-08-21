//!
//!

const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");

// Un-namespace raygui stuff (will make it easier to merge it in later)
const cdef = rg.cdef;
const Control = rg.Control;

const ListViewProperty = rg.ListViewProperty;
const SliderProperty = rg.SliderProperty;

// While converting the 'controls_test_suite' example from c -> zig, I discovered
// that setStyle() wouldn't do ListView and Slider properties.
//
// Below functions solve that (and are much easier to use, too)
// TODO: Do something clever with a comptime function to make it one thing

pub fn setStyleListView(comptime property: ListViewProperty, value: i32) void {
    const control = Control.listview;
    const property_int: c_int = switch (property) {
        inline else => |val| @intCast(@intFromEnum(val)),
    };

    cdef.GuiSetStyle(control, property_int, @as(c_int, value));
}

pub fn setStyleSlider(comptime property: SliderProperty, value: i32) void {
    const control = Control.slider;
    const property_int: c_int = switch (property) {
        inline else => |val| @intCast(@intFromEnum(val)),
    };

    cdef.GuiSetStyle(control, property_int, @as(c_int, value));
}

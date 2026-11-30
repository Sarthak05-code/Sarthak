const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;

    const num: u32 = 100;

    const answer = @sizeOf(@TypeOf(num));
    const type_name = @typeName(@TypeOf(num));

    std.debug.print("{s} -> {d} bytes.\n", .{ type_name, answer });
}

const std = @import("std");
const lib = @import("Library.zig");

pub fn main(init: std.process.Init) !void {
    const files = lib.Files.init(init);
    const content = try files.read("src/notes.txt");
    defer files.free(content);

    var it = lib.lines(content);

    var line_number: usize = 1;

    while (it.next()) |line| : (line_number += 1) {
        std.debug.print("{d} : {s}\n", .{ line_number, line });
    }
}

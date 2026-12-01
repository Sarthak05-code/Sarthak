const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const cwd = std.Io.Dir.cwd();

    const content = try cwd.readFileAlloc(io, "src/notes.txt", gpa, .limited(1024 * 1024));
    defer gpa.free(content);

    var lines = std.mem.splitScalar(u8, content, '\n');
    var line_number: usize = 1; // lines start at 1

    while (lines.next()) |raw| : (line_number += 1) {
        // Windows files end lines with \r\n, so drop the leftover \r.
        const line = std.mem.trim(u8, raw, "\r");

        if (std.mem.find(u8, line, "H") != null) {
            std.debug.print("H present at line : {d}\n", .{line_number});
        } else {
            std.debug.print("Not present at line : {d}\n", .{line_number});
        }
    }
}

const std = @import("std");

/// code is made on zig 0.17.0 , so ensure the system is updated as per 0.17.0
pub fn main(init: std.process.Init) !void {
    var stdin_buffer: [1024]u8 = undefined;
    var stdin_file_reader = std.Io.File.stdin().reader(init.io, &stdin_buffer);
    const stdin = &stdin_file_reader.interface;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_file_writer.interface;

    var stderr_buffer: [512]u8 = undefined;
    var stderr_file_writer = std.Io.File.stderr().writer(init.io, &stderr_buffer);
    const stderr = &stderr_file_writer.interface;
    _ = stderr;

    var safe_allocator: std.heap.SafeAllocator = .init(std.heap.page_allocator, .{});

    defer std.debug.assert(safe_allocator.deinit() == 0);

    const allocator = safe_allocator.allocator();
    _ = allocator;
    while (true) {
        try stdout.writeAll("Simulcrum > ");
        try stdout.flush();

        const input = try stdin.takeDelimiter('\n') orelse break;
        const cmd_line = std.mem.trim(u8, input, &std.ascii.whitespace);

        if (cmd_line.len == 0) continue; // loop again

        // test 1 : if entering exit , exits or not.
        if (std.mem.eql(u8, cmd_line, "exit")) {
            try stdout.writeAll("Closed.");
            try stdout.flush();
            break;
        }

        // seperates the ['echo' & and `whatever texts was written here`]
        const name, const args = std.mem.cutScalar(u8, cmd_line, ' ') orelse .{ cmd_line, "" };

        if (std.mem.eql(u8, name, "echo")) {
            try stdout.print("{s}\n", .{std.mem.trimStart(u8, args, &std.ascii.whitespace)});
        }
    }
}

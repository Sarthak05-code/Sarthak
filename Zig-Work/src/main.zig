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

        const args = parseArguments(allocator, cmd_line) catch |err| {
            try reportError(stderr, err);
            continue;
        };

        defer {
            for (args) |arg| allocator.free(arg);
            allocator.free(args);
        }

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

const State = enum { normal, single_quote, double_quote };
const ShellError = error{UnclosedQuote};

pub fn parseArguments(allocator: std.mem.Allocator, cmd_line: []const u8) ShellError![][]const u8 {
    var args: std.ArrayList([]const u8) = .empty;

    errdefer {
        for (args.items) |arg| allocator.free(arg);
        args.deinit(allocator);
    }

    var current_token: std.ArrayList(u8) = .empty;
    defer current_token.deinit(allocator);

    var state: State = .normal;
    var in_token = false;
    var i: usize = 0;

    while (i < cmd_line.len) : (i += 1) {
        const c = cmd_line[i];

        switch (state) {
            .normal => {
                if (std.ascii.isWhitespace(c)) {
                    if (in_token) {
                        try args.append(allocator, try current_token.toOwnedSlice(allocator));
                        in_token = false;
                    }
                } else if (c == '\'') {
                    state = .single_quote;
                    in_token = true;
                } else if (c == '"') {
                    state = .double_quote;
                    in_token = true;
                } else if (c == '\\') {
                    in_token = true;
                    if (i + 1 < cmd_line.len) {
                        i += 1;
                        try current_token.append(allocator, cmd_line[i]);
                    }
                } else {
                    in_token = true;
                    try current_token.append(allocator, c);
                }
            },
            .single_quote => {
                if (c == '\'') {
                    state = .normal;
                } else {
                    try current_token.append(allocator, c);
                }
            },
            .double_quote => {
                if (c == '"') {
                    state = .normal;
                } else if (c == '\\' and i + 1 < cmd_line.len) {
                    const next_c = cmd_line[i + 1];

                    if (next_c == '\\' or next_c == '"' or next_c == '$') {
                        i += 1;
                        try current_token.append(allocator, next_c);
                    } else {
                        try current_token.append(allocator, c);
                    }
                } else {
                    try current_token.append(allocator, c);
                }
            },
        }
    }

    if (state != .normal) return ShellError.UnclosedQuote;
    if (in_token) try args.append(allocator, try current_token.toOwnedSlice(allocator));

    return args.toOwnedSlice(allocator);
}

pub fn reportError(stderr: *std.Io.Writer, err: anytype) !void {
    try stderr.print("Error : {s} \n", .{@errorName(err)});
    try stderr.flush();
}

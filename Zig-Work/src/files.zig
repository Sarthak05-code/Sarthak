const std = @import("std");

// ---------------------------------------------------------------------------
// File I/O
//
// Paste this block into Library.zig (it needs `const std = @import("std");`
// which Library.zig already has).
// ---------------------------------------------------------------------------

/// Largest file `Files.read` will load, in bytes (1 MiB).
pub const max_file_size = 1024 * 1024;

/// Simple file access, so `main` does not repeat the io/allocator/cwd setup.
///
/// Create it once from the `init` that `main` receives:
///
///     const files = lib.Files.init(init);
///     const content = try files.read("src/notes.txt");
///     defer files.free(content);
pub const Files = struct {
    io: std.Io,
    allocator: std.mem.Allocator,

    /// Takes the io and general-purpose allocator from `main`'s `init`.
    pub fn init(process: std.process.Init) Files {
        return .{ .io = process.io, .allocator = process.gpa };
    }

    /// Reads the whole file at `path` (relative to the current directory).
    /// Fails if the file is larger than `max_file_size`.
    /// Free the result with `free`.
    pub fn read(self: Files, path: []const u8) ![]u8 {
        const cwd = std.Io.Dir.cwd();
        return cwd.readFileAlloc(self.io, path, self.allocator, .limited(max_file_size));
    }

    /// Frees memory returned by `read`.
    pub fn free(self: Files, content: []u8) void {
        self.allocator.free(content);
    }

    /// Writes `data` to the file at `path`, creating it or replacing it.
    pub fn write(self: Files, path: []const u8, data: []const u8) !void {
        const cwd = std.Io.Dir.cwd();
        try cwd.writeFile(self.io, .{ .sub_path = path, .data = data });
    }
};

/// Walks through the lines of a text, one at a time. Does not allocate.
/// Handles both `\n` and Windows `\r\n` endings, and does not produce an
/// extra empty line when the text ends with a newline.
pub const LineIterator = struct {
    text: []const u8,
    pos: usize = 0,

    /// Returns the next line without its line ending, or null at the end.
    pub fn next(self: *LineIterator) ?[]const u8 {
        if (self.pos >= self.text.len) return null;

        const start = self.pos;
        var end = start;
        while (end < self.text.len and self.text[end] != '\n') end += 1;

        // Skip past the '\n' (if there was one) for the next call.
        self.pos = if (end < self.text.len) end + 1 else end;

        return std.mem.trim(u8, self.text[start..end], "\r");
    }
};

/// Returns an iterator over the lines of `text`.
///
///     var it = lib.lines(content);
///     var number: usize = 1;
///     while (it.next()) |line| : (number += 1) { ... }
pub fn lines(text: []const u8) LineIterator {
    return .{ .text = text };
}

test "lines splits on newlines and drops carriage returns" {
    var it = lines("one\r\ntwo\nthree");
    try std.testing.expectEqualStrings("one", it.next().?);
    try std.testing.expectEqualStrings("two", it.next().?);
    try std.testing.expectEqualStrings("three", it.next().?);
    try std.testing.expect(it.next() == null);
}

test "lines has no phantom line after a trailing newline" {
    var it = lines("a\nb\n");
    try std.testing.expectEqualStrings("a", it.next().?);
    try std.testing.expectEqualStrings("b", it.next().?);
    try std.testing.expect(it.next() == null);
}

test "lines keeps blank lines in the middle, and empty text has none" {
    var it = lines("a\n\nb");
    try std.testing.expectEqualStrings("a", it.next().?);
    try std.testing.expectEqualStrings("", it.next().?);
    try std.testing.expectEqualStrings("b", it.next().?);
    try std.testing.expect(it.next() == null);

    var empty = lines("");
    try std.testing.expect(empty.next() == null);
}

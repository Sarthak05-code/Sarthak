const std = @import("std");
const lib = @import("Library.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const cwd = std.Io.Dir.cwd();

    const content = try cwd.readFileAlloc(io, "src/notes.txt", gpa, .limited(1024 * 1024));
    defer gpa.free(content);

    var vowels: usize = 0;
    var consonants: usize = 0;
    var numbers: usize = 0;
    var special: usize = 0;
    var whitespace: usize = 0;
    var alphabets: usize = 0;

    for (content) |c| {
        if (std.ascii.isAlphabetic(c)) {
            alphabets += 1;
            if (lib.isVowel(c)) vowels += 1 else consonants += 1;
        } else if (std.ascii.isDigit(c)) {
            numbers += 1;
        } else if (std.ascii.isWhitespace(c)) {
            whitespace += 1;
        } else if (lib.isSpecial(c)) {
            special += 1;
        }
    }

    std.debug.print("File Statistics\n", .{});
    std.debug.print("Alphabets  : {d}\n", .{alphabets});
    std.debug.print("Vowels     : {d}\n", .{vowels});
    std.debug.print("Consonants : {d}\n", .{consonants});
    std.debug.print("Numbers    : {d}\n", .{numbers});
    std.debug.print("Whitespace : {d}\n", .{whitespace});
    std.debug.print("Special    : {d}\n", .{special});
}

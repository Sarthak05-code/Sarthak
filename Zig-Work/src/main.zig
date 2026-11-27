

const std = @import("std");

const Enemies = packed struct {
    enemies : i32 = 10,
    
};


const message = 700019;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var List : std.ArrayList(i32) = .empty;
    defer List.deinit(allocator);

    defer std.debug.print("Hello, world at second last... \n", .{});
    defer std.debug.print("This should be the last now...\n", .{});

    try List.append(allocator, 12);

    std.debug.print("This should print first.\n", .{});

    std.debug.print("caller of the night.", .{});
    
}
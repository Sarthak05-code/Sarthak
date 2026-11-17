const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const ip_address = "192.168.0.12";
    var text_split = std.mem.splitScalar(u8, ip_address, '.');
    const arena = init.arena;
    const allocator = arena.allocator();

    var array_ip: std.ArrayList(u8) = .empty;
    defer array_ip.deinit(allocator);

    while (text_split.next()) |value| {
        const parsed = try std.fmt.parseInt(u8, value, 10);
        try array_ip.append(allocator, parsed);
    }
    // turn the decimal into dotted value, where all have 8bits, extra space gets turned into '0'
    for (array_ip.items, 0..) |value,i|{
        if (i > 0 ) std.debug.print(".", .{});
        std.debug.print("{b:0>8}", .{value});
    }
}

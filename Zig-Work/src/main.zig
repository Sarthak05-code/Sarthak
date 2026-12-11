const std = @import("std");

pub fn main(init: std.process.Init) !void {
    _ = init;

    const HashMap: std.HashMap(i32, []const u8, "Testing HashMap", 100) = undefined;

    HashMap.put(100, "Sarthak");
    HashMap.put(101, "Sagar");
    HashMap.put(102, "Sagun");
    HashMap.put(103, "Sampradha");
    HashMap.put(104, "Samarpan");
}

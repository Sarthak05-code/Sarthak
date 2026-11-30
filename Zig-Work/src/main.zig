const std = @import("std");

const Load = enum {
    LowLevel,
    MediumLevel,
    HighLevel,
    Overloaded,
};

const UNIVERSAL_LIMIT: u32 = 1_000_000;

fn level_checker(value: u32) Load {
    const difference = if (value > UNIVERSAL_LIMIT)
        value - UNIVERSAL_LIMIT
    else
        UNIVERSAL_LIMIT - value;

    if (difference < 250_000) {
        return .Overloaded;
    } else if (difference < 500_000) {
        return .HighLevel;
    } else if (difference < 750_000) {
        return .MediumLevel;
    } else {
        return .LowLevel;
    }
}

// Convert a enum value to a string equivalent.
fn enumToString(enum_value: Load) []const u8 {
    return switch (enum_value) {
        .LowLevel => "Low - Level",
        .MediumLevel => "Medium - Level",
        .HighLevel => "High - Level",
        .Overloaded => "Overloaded",
    };
}

pub fn main(init: std.process.Init) !void {
    _ = init;

    const tester: u32 = 100_000;

    const answer = level_checker(tester);
    const name = @tagName(answer);

    std.debug.print("The answer is : {s}\n", .{enumToString(answer)});
    std.debug.print("Value := {s}\n", .{name});
}

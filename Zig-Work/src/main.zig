const std = @import("std");
const lib = @import("Library.zig");

const min_number: u32 = 1;
const max_number: u32 = 100;
const max_guesses: u32 = 7;

const Outcome = enum { won, lost, quit };

/// Plays one round and reports how it ended.
fn playRound(con: *lib.Console) !Outcome {
    const secret = lib.my_rand_range(min_number, max_number);
    var guesses_left: u32 = max_guesses;

    while (guesses_left > 0) {
        // `ask` returns the line already trimmed, or null at end of input.
        const line = try con.ask("Your guess: ") orelse return .quit;

        if (line.len == 0) continue;
        if (lib.equalsIgnoreCase(line, "q")) return .quit;

        const guess = std.fmt.parseInt(u32, line, 10) catch {
            try con.sayColored(lib.ColorAscii.yellow, "Please enter a whole number.\n", .{});
            continue;
        };

        if (guess < min_number or guess > max_number) {
            try con.sayColored(
                lib.ColorAscii.yellow,
                "Pick a number between {d} and {d}.\n",
                .{ min_number, max_number },
            );
            continue;
        }

        // Only valid guesses use up an attempt.
        guesses_left -= 1;

        if (guess == secret) {
            try con.sayStyled(
                lib.TextStyle.success,
                "Correct! You got it in {d} guess(es).\n",
                .{max_guesses - guesses_left},
            );
            return .won;
        }

        const hint: []const u8 = if (guess < secret) "Too low" else "Too high";
        try con.sayColored(
            lib.ColorAscii.cyan,
            "{s}! {d} guess(es) left.\n",
            .{ hint, guesses_left },
        );
    }

    try con.sayStyled(
        lib.TextStyle.error_msg,
        "Out of guesses! The number was {d}.\n",
        .{secret},
    );
    return .lost;
}

pub fn main(init: std.process.Init) !void {
    // Different secret numbers on every run.
    try lib.my_srand_system(init.io);

    var con: lib.Console = undefined;
    con.init(init.io);

    try con.sayStyled(lib.TextStyle.highlighted, "=== Number Guessing Game ===", .{});
    try con.say(
        "\nI'm thinking of a number from {d} to {d}. You have {d} guesses.\nType q at any time to quit.\n\n",
        .{ min_number, max_number, max_guesses },
    );

    var played: u32 = 0;
    var won: u32 = 0;

    while (true) {
        const outcome = try playRound(&con);
        if (outcome == .quit) break;

        played += 1;
        if (outcome == .won) won += 1;

        const answer = try con.ask("\nPlay again? (y/n): ") orelse break;
        if (!lib.startsWithIgnoreCase(answer, "y")) break;
        try con.say("\n", .{});
    }

    try con.sayColored(
        lib.ColorAscii.magenta,
        "\nThanks for playing! You won {d} of {d} round(s).\n",
        .{ won, played },
    );

    // if the player won every round they played.
    if (played == won) {
        try con.sayColored(lib.TextStyle.italic_underline ++ lib.ColorAscii.gold, "Sugoi! you won every round you played.\n", .{});
    }
}

const std = @import("std");
const assert = std.debug.assert;
const sample_input = "L68\nL30\nR48\nL5\nR60\nL55\nL1\nL99\nR14\nL82";
const DEBUG_OUTPUT = true;

pub fn debug(comptime fmt: []const u8, args: anytype) noreturn {
    if (DEBUG_OUTPUT) {
        std.debug.print(fmt, args);
    }
}

pub fn part1(input: []const u8) u8 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var i: u8 = 0;
    var total: u8 = 0;
    var position: i16 = 50;
    while (lines.next()) |line| {
        i += 1;
        const amount = std.fmt.parseInt(i16, line[1..], 10) catch {
            std.debug.panic("{s} isn't an integer!\n", .{line[1..]});
        };
        debug("Line {}: {c} by {}\n", .{ i, line[0], amount });
        if (line[0] == 'R') {
            position += amount;
        } else {
            position -= amount;
        }
        position = @mod(position, 100);
        debug("Now at {}\n", .{position});
        if (position == 0)
            total += 1;
    }
    return total;
}

pub fn main() !void {
    const result = part1(sample_input);
    assert(result == 3);
}

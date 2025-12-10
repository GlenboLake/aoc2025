const std = @import("std");
const common = @import("common.zig");
const assert = std.debug.assert;

const sample_input = "L68\nL30\nR48\nL5\nR60\nL55\nL1\nL99\nR14\nL82";

pub fn part1(input: []const u8) u32 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var i: u16 = 0;
    var total: u32 = 0;
    var position: i16 = 50;
    while (lines.next()) |line| {
        if (line.len == 0) {
            break;
        }
        i += 1;
        const amount = std.fmt.parseInt(i16, line[1..], 10) catch {
            std.debug.panic("{s} isn't an integer!\n", .{line[1..]});
        };
        common.debug("Line {}: {c} by {}\n", .{ i, line[0], amount });
        if (line[0] == 'R') {
            position += amount;
        } else {
            position -= amount;
        }
        position = @mod(position, 100);
        common.debug("Now at {}\n", .{position});
        if (position == 0) {
            total += 1;
            common.debug("Up to {d}\n", .{total});
        }
    }
    return total;
}

test part1 {
    try std.testing.expect(part1(sample_input) == 3);
}

pub fn part2(input: []const u8) u32 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var i: u16 = 0;
    var total: u32 = 0;
    var position: i16 = 50;
    while (lines.next()) |line| {
        if (line.len == 0) {
            break;
        }
        i += 1;
        const amount = std.fmt.parseInt(usize, line[1..], 10) catch {
            std.debug.panic("{s} isn't an integer!\n", .{line[1..]});
        };
        const diff: i8 = if (line[0] == 'R') 1 else -1;
        for (0..amount) |_| {
            position = @mod(position + diff, 100);
            if (position == 0) {
                total += 1;
            }
        }
    }
    return total;
}

test part2 {
    try std.testing.expect(part2(sample_input) == 6);
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const input = common.read_input(alloc, "input/day01.txt");
    defer alloc.free(input);
    std.debug.print("Part 1: {d}\n", .{part1(input)});
    std.debug.print("Part 2: {d}\n", .{part2(input)});
}

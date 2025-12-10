const std = @import("std");
const common = @import("common.zig");
const debug = common.debug;
const pow = std.math.pow;

pub fn maximize_joltage_2(bank: []const u8) u8 {
    var best10: usize = 0;
    var best1: usize = 1;
    for (bank, 0..) |ch, i| {
        if (ch > bank[best10] and i < bank.len - 1) {
            best10 = i;
            best1 = i + 1;
        } else if (ch > bank[best1] and i > best1) {
            best1 = i;
        }
    }
    const tens = std.fmt.charToDigit(bank[best10], 10) catch unreachable;
    const ones = std.fmt.charToDigit(bank[best1], 10) catch unreachable;
    return 10 * tens + ones;
}

pub fn maximize_joltage(bank: []const u8, num_batteries: u8) u64 {
    if (num_batteries == 0) {
        return 0;
    }
    const candidates = bank[0 .. bank.len - num_batteries + 1];
    debug("bank: {s}\nbatteries left: {d}\nopts: {s}\n----\n", .{bank, num_batteries, candidates});
    var best_value = bank[0];
    var best_pos: usize = 0;
    for (candidates, 0..) |ch, i| {
        if (ch > best_value) {
            best_value = ch;
            best_pos = i;
        }
    }
    const value = std.fmt.charToDigit(best_value, 10) catch unreachable;
    debug("Chose {d} at {d}\n========\n", .{value, best_pos});
    return value * pow(u64, 10, num_batteries - 1) + maximize_joltage(bank[best_pos + 1 ..], num_batteries - 1);
}

test maximize_joltage {
    try std.testing.expectEqual(98, maximize_joltage("987654321111111", 2));
    try std.testing.expectEqual(89, maximize_joltage("811111111111119", 2));
    try std.testing.expectEqual(78, maximize_joltage("234234234234278", 2));
    try std.testing.expectEqual(92, maximize_joltage("818181911112111", 2));
    try std.testing.expectEqual(987654321111, maximize_joltage("987654321111111", 12));
    try std.testing.expectEqual(811111111119, maximize_joltage("811111111111119", 12));
    try std.testing.expectEqual(434234234278, maximize_joltage("234234234234278", 12));
    try std.testing.expectEqual(888911112111, maximize_joltage("818181911112111", 12));
}

pub fn part1(input: []const u8) u64 {
    var total: u64 = 0;
    var banks = std.mem.splitAny(u8, common.trim(input), "\n");
    while (banks.next()) |bank| {
        total += maximize_joltage(bank, 2);
    }
    return total;
}

test part1 {
    try std.testing.expectEqual(357, part1("987654321111111\n811111111111119\n234234234234278\n818181911112111\n"));
}

pub fn part2(input: []const u8) u64 {
    var total: u64 = 0;
    var banks = std.mem.splitAny(u8, common.trim(input), "\n");
    while (banks.next()) |bank| {
        total += maximize_joltage(bank, 12);
    }
    return total;
}

test part2 {
    try std.testing.expectEqual(3121910778619, part2("987654321111111\n811111111111119\n234234234234278\n818181911112111\n"));
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const input = common.read_input(alloc, "input/day03.txt");
    defer alloc.free(input);
    std.debug.print("Part 1: {d}\n", .{part1(input)});
    std.debug.print("Part 2: {d}\n", .{part2(input)});
}

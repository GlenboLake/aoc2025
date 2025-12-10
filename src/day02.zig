const std = @import("std");
const math = std.math;
const Allocator = std.mem.Allocator;
const common = @import("common.zig");
const debug = common.debug;

const Range = struct {
    start: u64,
    end: u64,
};

pub fn parse_input(allocator: Allocator, filename: []const u8) []Range {
    const text = common.read_input(allocator, filename);
    defer allocator.free(text);
    const num_ranges = std.mem.count(u8, text, ",") + 1;
    var ranges = std.mem.splitScalar(u8, common.trim(text), ',');
    var result = allocator.alloc(Range, num_ranges) catch {
        std.debug.panic("Out of memory", .{});
    };
    debug("Parsed {d} ranges\n", .{num_ranges});
    var i: usize = 0;
    while (ranges.next()) |range| : (i += 1) {
        const dash = std.mem.indexOf(u8, range, "-").?;
        debug("Range #{d} (\"{s}\") has its dash at {d}\n", .{ i, range, dash });
        const start = std.fmt.parseInt(u64, range[0..dash], 10) catch {
            std.debug.panic("Couldn't parse \"{s}\"", .{range[0..dash]});
        };
        const end = std.fmt.parseInt(u64, range[dash + 1 .. range.len], 10) catch {
            std.debug.panic("Couldn't parse \"{s}\"", .{range[dash + 1 .. range.len]});
        };
        result[i] = .{
            .start = start,
            .end = end,
        };
    }
    return result;
}

pub fn is_invalid(id: u64) bool {
    const num_digits = @as(u64, @intFromFloat(@ceil(@log10(@as(f64, @floatFromInt(id))))));
    debug("{} has {} digits\n", .{id, num_digits});
    if (@mod(num_digits, 2) == 1) {
        return false;
    }
    const threshold = math.pow(usize, 10, num_digits / 2);
    const left = id / threshold;
    const right = @mod(id, threshold);
    return left == right;
}

test is_invalid {
    try std.testing.expect(is_invalid(55));
    try std.testing.expect(is_invalid(6464));
    try std.testing.expect(is_invalid(123123));
    try std.testing.expect(!is_invalid(101));
    try std.testing.expect(!is_invalid(123124));
}

pub fn part1(input: []Range) u64 {
    var result: u64 = 0;
    for (input) |range| {
        for (range.start..range.end+1) |value| {
            if (is_invalid(value)) {
                result += value;
            }
        }
    }
    return result;
}

test part1 {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const test_input = parse_input(alloc, "input/sample02.txt");
    defer alloc.free(test_input);
    try std.testing.expectEqual(part1(test_input), 1227775554);
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const input = parse_input(alloc, "input/day02.txt");
    defer alloc.free(input);
    std.debug.print("Part 1: {d}\n", .{part1(input)});
}

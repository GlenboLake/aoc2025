const std = @import("std");
const PointList = std.ArrayList(Point);
const Allocator = std.mem.Allocator;
const common = @import("common.zig");

const Point = struct {
    row: i16,
    col: i16,
};

pub fn parse_input(allocator: Allocator, filename: []const u8) []Point {
    const text = common.read_input(allocator, filename);
    defer allocator.free(text);
    const count = std.mem.count(u8, text, "@");
    var i: usize = 0;
    var row: i16 = 0;
    var col: i16 = 0;
    var rolls = allocator.alloc(Point, count) catch {
        @panic("Out of memory!\n");
    };
    for (text) |ch| {
        if (ch == '\n') {
            row += 1;
            col = 0;
        } else {
            if (ch == '@') {
                rolls[i] = Point{
                    .row = row,
                    .col = col,
                };
                i += 1;
            }
            col += 1;
        }
    }
    return rolls;
}

pub fn is_reachable(map: []Point, roll: Point) bool {
    var count: u8 = 0;
    for (map) |p| {
        if (@abs(p.row - roll.row) <= 1 and @abs(p.col - roll.col) <= 1) {
            count += 1;
        }
    }
    // The puzzle says "fewer than 4," but the for loop above will include the same roll, so we use <=
    return count <= 4;
}

test is_reachable {
    var sample_input: [71]Point = undefined;
    sample_input[0] = Point{ .row = 0, .col = 2 };
    sample_input[1] = Point{ .row = 0, .col = 3 };
    sample_input[2] = Point{ .row = 0, .col = 5 };
    sample_input[3] = Point{ .row = 0, .col = 6 };
    sample_input[4] = Point{ .row = 0, .col = 7 };
    sample_input[5] = Point{ .row = 0, .col = 8 };
    sample_input[6] = Point{ .row = 1, .col = 0 };
    sample_input[7] = Point{ .row = 1, .col = 1 };
    sample_input[8] = Point{ .row = 1, .col = 2 };
    sample_input[9] = Point{ .row = 1, .col = 4 };
    sample_input[10] = Point{ .row = 1, .col = 6 };
    sample_input[11] = Point{ .row = 1, .col = 8 };
    sample_input[12] = Point{ .row = 1, .col = 9 };
    sample_input[13] = Point{ .row = 2, .col = 0 };
    sample_input[14] = Point{ .row = 2, .col = 1 };
    sample_input[15] = Point{ .row = 2, .col = 2 };
    sample_input[16] = Point{ .row = 2, .col = 3 };
    sample_input[17] = Point{ .row = 2, .col = 4 };
    sample_input[18] = Point{ .row = 2, .col = 6 };
    sample_input[19] = Point{ .row = 2, .col = 8 };
    sample_input[20] = Point{ .row = 2, .col = 9 };
    sample_input[21] = Point{ .row = 3, .col = 0 };
    sample_input[22] = Point{ .row = 3, .col = 2 };
    sample_input[23] = Point{ .row = 3, .col = 3 };
    sample_input[24] = Point{ .row = 3, .col = 4 };
    sample_input[25] = Point{ .row = 3, .col = 5 };
    sample_input[26] = Point{ .row = 3, .col = 8 };
    sample_input[27] = Point{ .row = 4, .col = 0 };
    sample_input[28] = Point{ .row = 4, .col = 1 };
    sample_input[29] = Point{ .row = 4, .col = 3 };
    sample_input[30] = Point{ .row = 4, .col = 4 };
    sample_input[31] = Point{ .row = 4, .col = 5 };
    sample_input[32] = Point{ .row = 4, .col = 6 };
    sample_input[33] = Point{ .row = 4, .col = 8 };
    sample_input[34] = Point{ .row = 4, .col = 9 };
    sample_input[35] = Point{ .row = 5, .col = 1 };
    sample_input[36] = Point{ .row = 5, .col = 2 };
    sample_input[37] = Point{ .row = 5, .col = 3 };
    sample_input[38] = Point{ .row = 5, .col = 4 };
    sample_input[39] = Point{ .row = 5, .col = 5 };
    sample_input[40] = Point{ .row = 5, .col = 6 };
    sample_input[41] = Point{ .row = 5, .col = 7 };
    sample_input[42] = Point{ .row = 5, .col = 9 };
    sample_input[43] = Point{ .row = 6, .col = 1 };
    sample_input[44] = Point{ .row = 6, .col = 3 };
    sample_input[45] = Point{ .row = 6, .col = 5 };
    sample_input[46] = Point{ .row = 6, .col = 7 };
    sample_input[47] = Point{ .row = 6, .col = 8 };
    sample_input[48] = Point{ .row = 6, .col = 9 };
    sample_input[49] = Point{ .row = 7, .col = 0 };
    sample_input[50] = Point{ .row = 7, .col = 2 };
    sample_input[51] = Point{ .row = 7, .col = 3 };
    sample_input[52] = Point{ .row = 7, .col = 4 };
    sample_input[53] = Point{ .row = 7, .col = 6 };
    sample_input[54] = Point{ .row = 7, .col = 7 };
    sample_input[55] = Point{ .row = 7, .col = 8 };
    sample_input[56] = Point{ .row = 7, .col = 9 };
    sample_input[57] = Point{ .row = 8, .col = 1 };
    sample_input[58] = Point{ .row = 8, .col = 2 };
    sample_input[59] = Point{ .row = 8, .col = 3 };
    sample_input[60] = Point{ .row = 8, .col = 4 };
    sample_input[61] = Point{ .row = 8, .col = 5 };
    sample_input[62] = Point{ .row = 8, .col = 6 };
    sample_input[63] = Point{ .row = 8, .col = 7 };
    sample_input[64] = Point{ .row = 8, .col = 8 };
    sample_input[65] = Point{ .row = 9, .col = 0 };
    sample_input[66] = Point{ .row = 9, .col = 2 };
    sample_input[67] = Point{ .row = 9, .col = 4 };
    sample_input[68] = Point{ .row = 9, .col = 5 };
    sample_input[69] = Point{ .row = 9, .col = 6 };
    sample_input[70] = Point{ .row = 9, .col = 8 };

    try std.testing.expectEqual(true, is_reachable(&sample_input, Point{ .row = 0, .col = 3 }));
    try std.testing.expectEqual(false, is_reachable(&sample_input, Point{ .row = 2, .col = 2 }));
    try std.testing.expectEqual(false, is_reachable(&sample_input, Point{ .row = 0, .col = 7 }));
}

pub fn part1(rolls: []Point) usize {
    var result: usize = 0;
    for (rolls) |roll| {
        if (is_reachable(rolls, roll)) {
            result += 1;
        }
    }
    return result;
}

test part1 {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const test_input = parse_input(alloc, "input/sample04.txt");
    defer alloc.free(test_input);
    try std.testing.expectEqual(13, part1(test_input));
}

pub fn get_reachable(allocator: Allocator, rolls: []Point) PointList {
    var result = PointList.empty;
    for (rolls) |roll| {
        if (is_reachable(rolls, roll)) {
            result.append(allocator, roll) catch {
                @panic("Out of memory!\n");
            };
        }
    }
    return result;
}

pub fn part2(allocator: Allocator, rolls: []Point) usize {
    var remaining_rolls = PointList.empty;
    remaining_rolls.appendSlice(allocator, rolls) catch {
        @panic("Out of memory!\n");
    };
    defer remaining_rolls.deinit(allocator);
    var result: usize = 0;
    while (true) {
        var reachable = get_reachable(allocator, remaining_rolls.items);
        defer reachable.deinit(allocator);
        if (reachable.items.len == 0) {
            break;
        }
        result += reachable.items.len;
        for (reachable.items) |roll_a| {
            // std.mem.indexOf doesn't work for structs, so search manually
            for (remaining_rolls.items, 0..) |roll_b, i| {
                if (std.meta.eql(roll_a, roll_b)) {
                    _ = remaining_rolls.orderedRemove(i);
                    break;
                }
            }
        }
    }
    return result;
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const input = parse_input(alloc, "input/day04.txt");
    defer alloc.free(input);
    std.debug.print("Part 1: {d}\n", .{part1(input)});
    std.debug.print("Part 2: {d}\n", .{part2(alloc, input)});
}

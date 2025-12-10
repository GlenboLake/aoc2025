const std = @import("std");
const Allocator = std.mem.Allocator;
const common = @import("common.zig");

pub fn part1(allocator: Allocator, text: []const u8) usize {
    // Input is a square, so this is also height
    const width = std.mem.indexOf(u8, text, "\n").?;
    const input_size = std.mem.replacementSize(u8, text, "\n", "");
    const counts = allocator.alloc(u8, input_size) catch {
        std.debug.panic("Out of memory!", .{});
    };
    @memset(counts, 0);
    defer allocator.free(counts);
    const is_paper = allocator.alloc(bool, input_size) catch {
        std.debug.panic("Out of memory!", .{});
    };
    @memset(is_paper, false);
    defer allocator.free(is_paper);

    const trimmed = std.mem.trimEnd(u8, text, "\n");
    var rows = std.mem.splitAny(u8, trimmed, "\n");
    var r: usize = 0;
    while (rows.next()) |row| : (r += 1) {
        for (row, 0..) |ch, c| {
            if (ch != '@') {
                continue;
            }
            is_paper[r * width + c] = true;
            // Below arrays correspond to these neighbors:
            // 012
            // 3 4
            // 567
            var rs: [8]?usize = .{ r, r, r, r, r, r, r, r };
            var cs: [8]?usize = .{ c, c, c, c, c, c, c, c };
            if (r == 0) {
                rs[0] = null;
                rs[1] = null;
                rs[2] = null;
            } else {
                rs[0] = rs[0].? - 1;
                rs[1] = rs[1].? - 1;
                rs[2] = rs[2].? - 1;
            }
            if (r + 1 == width) {
                rs[5] = null;
                rs[6] = null;
                rs[7] = null;
            } else {
                rs[5] = rs[5].? + 1;
                rs[6] = rs[6].? + 1;
                rs[7] = rs[7].? + 1;
            }
            if (c == 0) {
                cs[0] = null;
                cs[3] = null;
                cs[5] = null;
            } else {
                cs[0] = cs[0].? - 1;
                cs[3] = cs[3].? - 1;
                cs[5] = cs[5].? - 1;
            }
            if (c + 1 == width) {
                cs[2] = null;
                cs[4] = null;
                cs[7] = null;
            } else {
                cs[2] = cs[2].? + 1;
                cs[4] = cs[4].? + 1;
                cs[7] = cs[7].? + 1;
            }
            for (rs, cs) |nr, nc| {
                if (nr == null or nc == null) {
                    continue;
                }
                // std.debug.print(" ({},{})", .{nr.?, nc.?});
                counts[nr.? * width + nc.?] += 1;
            }
            // std.debug.print("\n", .{});
        }
    }

    var reachable: usize = 0;
    for (counts, is_paper) |count, p| {
        if (p and count < 4) {
            reachable += 1;
        }
    }

    return reachable;
}

test part1 {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const test_input = common.read_input(alloc, "input/sample04.txt");
    defer alloc.free(test_input);
    try std.testing.expectEqual(13, part1(alloc, test_input));
}

pub fn main() !void {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const input = common.read_input(alloc, "input/day04.txt");
    defer alloc.free(input);
    std.debug.print("Part 1: {d}\n", .{part1(alloc, input)});
}

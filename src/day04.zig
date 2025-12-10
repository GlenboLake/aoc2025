const std = @import("std");
const Allocator = std.mem.Allocator;
const common = @import("common.zig");

const Point = struct {
    row: usize,
    col: usize,
};

const Map = struct {
    allocator: Allocator,
    text: []const u8,
    width: usize,
    height: usize,

    pub fn init(allocator: Allocator, text: []const u8) Map {
        const trimmed = std.mem.trimEnd(u8, text, "\n");
        const height = std.mem.count(u8, trimmed, "\n") + 1;
        const width = std.mem.indexOf(u8, trimmed, "\n").?;

        const buffer_size = std.mem.replacementSize(u8, trimmed, "\n", "");
        const result = allocator.alloc(u8, buffer_size) catch {
            std.debug.panic("Out of memory", .{});
        };
        _ = std.mem.replace(u8, trimmed, "\n", "", result);

        return Map{
            .allocator = allocator,
            .text = result,
            .width = width,
            .height = height,
        };
    }

    pub fn deinit(self: Map) void {
        self.allocator.free(self.text);
    }

    pub fn get(self: Map, row: usize, col: usize) ?u8 {
        if (row < 0 or row >= self.height) {
            return null;
        }
        if (col < 0 or col >= self.width) {
            return null;
        }
        return self.text[row * self.width + col];
    }

    pub fn count_neighbors(self: Map, row: usize, col: usize) u8 {
        var count = 0;
        const neighbors: [8]Point = .{
            Point{ .row = row - 1, .col = col - 1 },
            Point{ .row = row - 1, .col = col + 1 },
            Point{ .row = row + 1, .col = col - 1 },
            Point{ .row = row + 1, .col = col + 1 },
            Point{ .row = row - 1, .col = col },
            Point{ .row = row + 1, .col = col },
            Point{ .row = row, .col = col + 1 },
            Point{ .row = row, .col = col - 1 },
        };
        for (neighbors) |neighbor| {
            if (self.get(neighbor.row, neighbor.col) == '@') {
                count += 1;
            }
        }
        return count;
    }
};

test Map {
    var gpa: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();
    const map = Map.init(alloc, "123\n456\n");
    defer map.deinit();

    try std.testing.expectEqual(3, map.width);
    try std.testing.expectEqual(2, map.height);
    try std.testing.expectEqualStrings("123456", map.text);

    try std.testing.expectEqual('1', map.get(0, 0));
    try std.testing.expectEqual('2', map.get(0, 1));
    try std.testing.expectEqual('3', map.get(0, 2));
    try std.testing.expectEqual('4', map.get(1, 0));
    try std.testing.expectEqual('5', map.get(1, 1));
    try std.testing.expectEqual('6', map.get(1, 2));
    try std.testing.expectEqual(null, map.get(0, 10));
    try std.testing.expectEqual(null, map.get(10, 0));
}

pub fn parse_input(allocator: Allocator, filename: []const u8) void {
    const text = common.read_input(allocator, filename);
    defer allocator.free(text);
    return Map.init(text);
}


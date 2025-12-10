const std = @import("std");
const Allocator = std.mem.Allocator;

const DEBUG_OUTPUT = false;

pub fn debug(comptime fmt: []const u8, args: anytype) void {
    if (DEBUG_OUTPUT) {
        std.debug.print(fmt, args);
    }
}

pub fn is_whitespace(ch: u8) bool {
    const whitespace = " \t\n";
    for (whitespace) |w| {
        if (w == ch)
            return true;
    }
    return false;
}

pub fn trim(s: []const u8) []const u8 {
    var start: ?usize = null;
    var end: usize = 0;
    for (s, 0..) |ch, i| {
        if (!is_whitespace(ch)) {
            end = i;
            if (start == null)
                start = i;
        }
    }
    if (start == null) return "";
    return s[start.? .. end + 1];
}

test trim {
    try std.testing.expectEqualStrings("abc", trim("abc"));
    try std.testing.expectEqualStrings("abc", trim(" abc"));
    try std.testing.expectEqualStrings("abc", trim("abc "));
    try std.testing.expectEqualStrings("abc", trim("\nabc"));
    try std.testing.expectEqualStrings("abc", trim("abc\n"));
    try std.testing.expectEqualStrings("abc", trim("\tabc"));
    try std.testing.expectEqualStrings("abc", trim("abc\t"));
    try std.testing.expectEqualStrings("abc", trim("   abc   "));
    try std.testing.expectEqualStrings("", trim("   "));
    try std.testing.expectEqualStrings("", trim("   \n"));
}

pub fn read_input(allocator: Allocator, filename: []const u8) []u8 {
    const content = std.fs.cwd().readFileAlloc(allocator, filename, 0xFFFFFFFF) catch {
        std.debug.panic("Could not read: {s}\n", .{filename});
    };
    return content;
}

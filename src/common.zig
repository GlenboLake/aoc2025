const std = @import("std");
const Allocator = std.mem.Allocator;

const DEBUG_OUTPUT = false;

pub fn debug(comptime fmt: []const u8, args: anytype) void {
    if (DEBUG_OUTPUT) {
        std.debug.print(fmt, args);
    }
}

pub fn read_input(allocator: Allocator, filename: []const u8) []u8 {
    const content = std.fs.cwd().readFileAlloc(
        allocator,
        filename,
        0xFFFFFFFF
    ) catch {
        std.debug.panic("Could not read: {s}\n", .{filename});
    };
    return content;
}

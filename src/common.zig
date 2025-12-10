const std = @import("std");
const DEBUG_OUTPUT = false;

pub fn debug(comptime fmt: []const u8, args: anytype) void {
    if (DEBUG_OUTPUT) {
        std.debug.print(fmt, args);
    }
}

pub fn read_input(filename: []const u8) []u8 {
    var general_purpose_allocator: std.heap.GeneralPurposeAllocator(.{}) = .init;
    defer _ = general_purpose_allocator.deinit();
    const alloc = general_purpose_allocator.allocator();

    return std.fs.cwd().readFileAlloc(
        alloc,
        filename,
        0xFFFFFFFF
    ) catch {
        std.debug.panic("Could not read: {s}\n", .{filename});
    };
}

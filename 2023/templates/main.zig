const day = @import("aoc-day");
const std = @import("std");

pub fn main() !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var threaded: std.Io.Threaded = .init(allocator, .{});
    defer threaded.deinit();
    const io = threaded.io();

    var last = std.Io.Clock.now(.awake, io);

    try day.solution1();
    std.log.info("Solution 1 took {d:6.3}ms", .{nonosecond_to_millisecond(last.durationTo(std.Io.Clock.now(.awake, io)))});
    last = std.Io.Clock.now(.awake, io);

    try day.solution2();
    std.log.info("Solution 2 took {d:6.3}ms", .{nonosecond_to_millisecond(last.durationTo(std.Io.Clock.now(.awake, io)))});
}

fn nonosecond_to_millisecond(ns: std.Io.Duration) f64 {
    return @as(f64, @floatFromInt(ns.nanoseconds)) / 1_000_000;
}

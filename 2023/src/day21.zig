const std = @import("std");
const parse_utils = @import("parse_utils.zig");

var gpaimpl: std.heap.DebugAllocator(.{}) = .init;
const gpa = gpaimpl.allocator();

const data = @embedFile("data/input21.txt");

// Mine
const steps1 = 64;
const steps2 = 26501365;

pub fn solution1() !void {
    var map = Map.parse();

    var curr_poses = std.ArrayList(Point).empty;
    defer curr_poses.deinit(gpa);

    var occupied = std.AutoHashMap(Point, void).init(gpa);
    defer occupied.deinit();

    try curr_poses.append(gpa, map.find_start());

    for (0..steps1) |_| {
        var next_poses = std.ArrayList(Point).empty;
        occupied.clearRetainingCapacity();

        for (curr_poses.items) |cp| {
            inline for ([_]Direction{ .north, .east, .south, .west }) |dir| {
                if (map.try_move_to_unvisited_point(cp, dir)) |np| {
                    if (!occupied.contains(np)) {
                        try next_poses.append(gpa, np);
                        try occupied.put(np, {});
                    }
                }
            }
        }

        curr_poses.deinit(gpa);
        curr_poses = next_poses;
        // map.print();
    }

    std.debug.print("Solution 1: {}\n", .{ curr_poses.items.len });
}

pub fn solution2() !void {
    var map = Map.parse();

    var curr_poses = std.ArrayList(Point).empty;
    defer curr_poses.deinit(gpa);

    var occupied = std.AutoHashMap(Point, void).init(gpa);
    defer occupied.deinit();
    var valid = std.AutoHashMap(Point, u64).init(gpa);
    defer valid.deinit();

    try curr_poses.append(gpa, map.find_start());

    const steps :i32= 65 + 131 * 2;

    for (1..steps+1) |step| {
        var next_poses = std.ArrayList(Point).empty;
        occupied.clearRetainingCapacity();

        for (curr_poses.items) |cp| {
            inline for ([_]Direction{ .north, .east, .south, .west }) |dir| {
                if (map.try_move_to_unvisited_point(cp, dir)) |np| {
            
                    if (!occupied.contains(np)) {
                        try next_poses.append(gpa, np);
                        try occupied.put(np, {});
                    }

                    if ((step % 2) == 1) {
                        try valid.put(np, step);
                    }
                }
            }
        }

        curr_poses.deinit(gpa);
        curr_poses = next_poses;
        // map.print();
    }

    
    var counts = [_]u64{0, 0};
    var iterator = valid.iterator();
    while (iterator.next()) |entry| {
        if (entry.value_ptr.* < 65) {
            counts[0] += 1;
        } else {
            counts[1] += 1;
        }
    }

    std.debug.assert((steps2 - 65) % (131 * 2) == 0);
    const res = counts[0] + counts[1] * ((steps2 - 65) / (131 * 2));

    std.debug.print("Solution 2: {}\n", .{ res });
}

const Point = @import("point.zig").Point2(i32);

const Direction = enum {
    north, east, south, west,
};

const Map = struct {
    grid: [][]u8,

    fn parse() Map {
        var w: usize = 0;

        var lines = parse_utils.tokenize_non_empty_lines(data);
        var rows: std.ArrayList([]u8) = .empty;
        while (lines.next()) |line| {
            if (w == 0) {
                w = line.len;
            } else if (w != line.len) {
                @panic("Mismatched line lengths");
            }

            const row = gpa.dupe(u8, line) catch @panic("OOM");
            rows.append(gpa, row) catch @panic("OOM");
        }

        return .{ .grid = rows.toOwnedSlice(gpa) catch @panic("OOM") };
    }

    fn deinit(self: Map) void {
        for (self.grid) |r| gpa.free(r);
        gpa.free(self.grid);
    }

    fn try_move_to_unvisited_point(self: *Map, p: Point, dir: Direction) ?Point {
        if (p.x == 0 and dir == .west) return null;
        if (p.y == 0 and dir == .north) return null;
        if (p.x == self.grid[@as(usize, @intCast(p.y))].len - 1 and dir == .east) return null;
        if (p.y == self.grid.len - 1 and dir == .south) return null;

        const newp = p.add(switch (dir) {
            .north => .{ .y = -1 },
            .east => .{ .x = 1 },
            .south => .{ .y = 1 },
            .west => .{ .x = -1 },
        });

        const uy = @as(usize, @intCast(newp.y));
        const ux = @as(usize, @intCast(newp.x));

        const c = self.grid[uy][ux];
        if (c != '.' and c != 'S') return null;

        return newp;
    }

    fn find_start(self: Map) Point {
        for (self.grid, 0..) |row, y| {
            for (row, 0..) |c, x| {
                if (c == 'S') return .{ .x = @as(i32, @intCast(x)), .y = @as(i32, @intCast(y)) };
            }
        }

        @panic("No start found");
    }

    fn print(self: Map) void {
        std.debug.print("--- MAP ---\n", .{});
        for (self.grid) |row| {
            std.debug.print("{s}\n", .{ row });
        }
        std.debug.print("-----------\n", .{});
    }
};


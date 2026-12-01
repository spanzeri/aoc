const std = @import("std");

var gpaimpl: std.heap.DebugAllocator(.{}) = .init;
const gpa = gpaimpl.allocator();

pub fn build(b: *std.Build) !void {
    const io = b.graph.io;
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dnum = try find_target_day(b, io);
    try create_day_sources(b, io, dnum);

    const day_src_path = try std.fmt.allocPrint(gpa, "src/day{}.zig", .{dnum});

    const dmod = b.addModule("aoc-day", .{
        .root_source_file = b.path(day_src_path),
        .target = target,
    });

    const exe = b.addExecutable(.{
        .name = "aoc-zig",
        .root_module = b.createModule(.{
            .root_source_file = b.path("templates/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "aoc-day", .module = dmod },
            },
        }),
    });

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

    const unit_tests = b.addTest(.{
        .root_module = dmod,
    });

    const run_unit_tests = b.addRunArtifact(unit_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
}

const day_cache_fname = ".zig-cache/daycache.txt";

fn find_target_day(b: *std.Build, io: std.Io) !u32 {
    // First check if there is a specified day as an option
    var dopt = b.option(u32, "day", "Advent of code target day");

    // See if there is a cached file with the last day
    const root = b.root.root_dir.handle;
    try root.createDirPath(io, ".zig-cache");

    const day_cache_file = try root.createFile(io, day_cache_fname, .{
        .read = true,
        .truncate = false,
    });

    if (dopt == null) {
        var content_buf: [16]u8 = undefined;
        var reader = day_cache_file.reader(io, &content_buf);
        const content = reader.interface.allocRemaining(gpa, .limited(32)) catch null;
        if (content) |c| {
            defer gpa.free(c);
            dopt = std.fmt.parseUnsigned(u32, std.mem.trim(u8, c, " \r\n"), 10) catch null;
        }
    }

    day_cache_file.close(io);

    if (dopt == null) {
        // If all else failed, find the latest day in the src directory
        var i: u32 = 25;
        dopt = blk: while (i > 0) : (i -= 1) {
            var daybuff: ["src/dayXX.zig".len]u8 = undefined;
            const daystr = try std.fmt.bufPrint(daybuff[0..], "src/day{}.zig", .{i});
            b.root.access(io, daystr, .{}) catch continue;
            break :blk i;
        } else null;
    }

    const dnum = dopt orelse 1;
    var dbuf: [2]u8 = undefined;
    const dstr = try std.fmt.bufPrint(dbuf[0..], "{}", .{dnum});
    try b.root.root_dir.handle.writeFile(io, .{
        .sub_path = day_cache_fname,
        .data = dstr,
    });

    return dnum;
}

fn create_day_sources(b: *std.Build, io: std.Io, dnum: u32) !void {
    const root = b.root.root_dir.handle;

    // Ensure we have both a src and a src/data directories
    try root.createDirPath(io, "src/data");

    var srcbuf: ["src/dayXX.zig".len]u8 = undefined;
    var inpbuf: ["src/data/inputXX.txt".len]u8 = undefined;
    const srcpath = try std.fmt.bufPrint(srcbuf[0..], "src/day{}.zig", .{dnum});
    const inppath = try std.fmt.bufPrint(inpbuf[0..], "src/data/input{}.txt", .{dnum});

    root.access(io, srcpath, .{}) catch {
        const daycode = try create_day_source_from_code(gpa, @embedFile("templates/day.zig"), dnum);
        defer gpa.free(daycode);

        const srcfile = try root.createFile(io, srcpath, .{});
        defer srcfile.close(io);

        try srcfile.writeStreamingAll(io, daycode);
    };

    root.access(io, inppath, .{}) catch {
        const inpfile = try root.createFile(io, inppath, .{});
        inpfile.close(io);
    };
}

const SourceGenError = error{
    UnexpectedVariableStart,
    MissingVariableEnd,
    UnknownVariable,
};

fn create_day_source_from_code(alloc: std.mem.Allocator, template: []const u8, daynum: u32) ![]const u8 {
    var text: std.ArrayList([]const u8) = .empty;
    defer text.deinit(alloc);

    var daybuf: [2]u8 = undefined;
    const daystr = try std.fmt.bufPrint(daybuf[0..], "{}", .{daynum});

    var current = template;
    while (std.mem.indexOfScalar(u8, current, '$')) |index| {
        try text.append(alloc, current[0..index]);
        current = current[index + 1 ..];

        if (current.len < 3 or current[0] != '{') {
            std.log.err("Unexpected variable start at: {s}", .{current});
            return SourceGenError.UnexpectedVariableStart;
        }

        const var_end = std.mem.indexOfScalar(u8, current, '}') orelse return SourceGenError.MissingVariableEnd;

        const variable = current[1..var_end];
        current = current[var_end + 1 ..];

        if (std.mem.eql(u8, variable, "day")) {
            try text.append(alloc, daystr);
        } else {
            return SourceGenError.UnknownVariable;
        }
    }

    if (current.len > 0)
        try text.append(alloc, current);

    return try std.mem.concat(alloc, u8, text.items);
}

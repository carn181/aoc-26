const std = @import("std");
const print = std.debug.print;

// Improvements:
// - more comments
// - remove dead code
// - more idiomatic zig
// - separate into functions
// - maybe define type for pair ?

// Number + Count pair type
const Pair = struct {key: i32, count: i32};

// Number -> occurrences
const Counts = std.AutoHashMap(i32, i32);

fn countInput(io: std.Io, alloc: std.mem.Allocator, path: []const u8) !Counts {
    // Open file to read
    const cwd = std.Io.Dir.cwd();
    const file = try cwd.openFile(io, path, .{.mode = .read_only});
    defer file.close(io);

    // Define buffer and initialize reader interface
    var file_buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &file_buffer);

    var counts: Counts = .init(alloc);
    errdefer counts.deinit();

    while (try reader.interface.takeDelimiter('\n')) |line| {
        const num = try std.fmt.parseInt(i32, std.mem.trim(u8, line, " \t\r"), 10);
        const gop = try counts.getOrPut(num);
        gop.value_ptr.* = if (gop.found_existing) gop.value_ptr.* + 1 else 1;
    }

    return counts;
}

pub fn main(init: std.process.Init) !void {
    // Constants
    const path = "input.txt";
    const io = init.io;
    const gpa = init.gpa;

    // Read input and count occurrences
    var map = try countInput(io, gpa, path);
    defer map.deinit();

    // Transform Map to Arrays of Tuples
    var values: std.ArrayList(Pair) = .empty;
    defer values.deinit(gpa);

    var it = map.iterator();
    while (it.next()) |entry| {
        try values.append(gpa, .{.key = entry.key_ptr.*, .count = entry.value_ptr.* });
    }
    
    // Sort this array of tuples and get top 3 count
    std.mem.sort(Pair, values.items, {}, byCountDesc);
    
    print("Part 1: {d}\n", .{values.items[0].key * values.items[1].key * values.items[2].key});
    
    const n = values.items.len;
    print("Part 2: {d}\n", .{values.items[n-1].key * values.items[n-2].key * values.items[n-3].key});
    return;
}

fn byCountDesc(_: void, a: Pair, b: Pair) bool {
    return a.count > b.count; 
}

const std = @import("std");
const print = std.debug.print;
const Allocator = std.mem.Allocator;


// Rough Version
pub fn main(init: std.process.Init) !void {
    const path = "input.txt";
    const io = init.io;
    const gpa = init.gpa;
   
    const cwd = std.Io.Dir.cwd();
    const file = try cwd.openFile(io, path, .{.mode = .read_only});
    defer file.close(io);

    var file_buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &file_buffer);
    var line_no: usize = 0;


    var map: std.AutoHashMap(i32, i32) = .init(gpa);
    defer map.deinit();

    while (try reader.interface.takeDelimiter('\n')) |line| {
        line_no += 1;
        const num: i32 = try std.fmt.parseInt(i32, line, 10);
        try map.put(num, (map.get(num) orelse 0) + 1);
    }



    // Transform Map to Arrays of Tuples
    var it = map.iterator();

    var values: std.ArrayList(struct{i32, i32}) = .empty;
    defer values.deinit(gpa);
    while (it.next()) |entry| {
        try values.append(gpa, .{ entry.key_ptr.*, entry.value_ptr.* });
    }
    // Sort this array of tuples and get top 3 count
    //
    //
    const valuesSlice = try values.toOwnedSlice(init.gpa);
    defer gpa.free(valuesSlice);
    std.mem.sort(struct{i32,i32}, valuesSlice, {}, comptime sortTuple);

    
    print("Part 1: {d}\n", .{valuesSlice[0].@"0" * valuesSlice[1].@"0" * valuesSlice[2].@"0"});
    
    const n = valuesSlice.len;
    print("Part 2: {d}\n", .{valuesSlice[n-1].@"0" * valuesSlice[n-2].@"0" * valuesSlice[n-3].@"0"});
    return;
}

pub fn sortTuple(_: void, a:  struct{i32,i32}, b: struct{i32,i32}) bool {
    return a.@"1" > b.@"1"; 
}

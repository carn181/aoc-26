const std = @import("std");
const print = std.debug.print;
const Allocator = std.mem.Allocator;


pub fn main(init: std.process.Init) !void {
    const path = "input.txt";
    const io = init.io;
    const gpa = init.gpa;
   
    var file_buffer: [4096]u8 = undefined;

    const contents = try std.Io.Dir.cwd().readFile(io, path, &file_buffer);

    const waypoints = "roygbv";
    const len = 6;

    var charNumMap: std.AutoHashMap(u8, usize) = .init(gpa);
    defer charNumMap.deinit();
    
    var index: usize = 0;
    for (waypoints) |c| {
        try charNumMap.put(c, index);
        index+=1;
    }

    var distance: usize = 0;
    var curr: usize = 0;
    var freqCount: [6]usize = .{0,0,0,0,0,0};
    
    var totalLen: usize = 0;
    for (contents) |c| {
        if(c == '\n' or c == '\r') break;

        const idx = charNumMap.get(c).?;
        freqCount[idx]+=1;
        totalLen += 1;
        var dist: usize = 0;
        if (curr > idx) {
            dist = (len-curr) + idx;
        } else if (curr == idx){
            dist = len;
        } else {
            dist = idx - curr;
        }
        curr = idx;
        distance += dist;
    }

    // Part 1;
    print("{d}\n", .{distance});


    // Part 2: Have to reorder contents and maximize distance

    curr = 0;
    distance = 0;
    for(0..totalLen) |_| {
        var choice: usize = curr;
        while (true) {
            if (freqCount[choice] != 0) {
                break;
            }
            choice = (choice + len - 1) % len;
        }
        freqCount[choice] -= 1;

        var dist: usize = 0;
        if (curr > choice) {
            dist = (len-curr) + choice;
        } else if (curr == choice){
            dist = len;
        } else {
            dist = choice - curr;
        }
        curr = choice;
        distance += dist;
    }
    print("{d}\n", .{distance});
    return;
}


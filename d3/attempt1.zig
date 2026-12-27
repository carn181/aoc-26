const std = @import("std");
const print = std.debug.print;
const Allocator = std.mem.Allocator;

fn absDiff(a: usize, b: usize) usize {
    return if (a >= b) a - b else b - a;
}

const Pos = struct {
    x: usize,
    y: usize,
};

fn pointExists(xMap: *const std.AutoHashMap(usize, std.ArrayList(usize)), x: i64, y: i64) bool {
    if (x < 0 or y < 0) return false;
    const arr = xMap.get(@intCast(x)) orelse return false;
    return std.mem.indexOfScalar(usize, arr.items, @intCast(y)) != null;
}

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


    // PART 1
    // 1. (x,y) coords of #
    // 2. map of same x, same y maps to points
    //

    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const a = arena.allocator();

    // x -> [y]
    // y -> [x]
    var xMap: std.AutoHashMap(usize, std.ArrayList(usize)) = .init(a);
    var yMap: std.AutoHashMap(usize, std.ArrayList(usize)) = .init(a);
    var points: std.ArrayList(Pos) = .empty;

    var row: usize = 0;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        var col: usize = 0;
        for (line) |c| {
            if (c == '#') {
                try points.append(a, .{ .x = col, .y = row });

                const xgop = try xMap.getOrPut(col);
                if (!xgop.found_existing) xgop.value_ptr.* = .empty;
                try xgop.value_ptr.append(a, row);

                const ygop = try yMap.getOrPut(row);
                if (!ygop.found_existing) ygop.value_ptr.* = .empty;
                try ygop.value_ptr.append(a, col);
            }
            col+=1;
        }

        row+=1;
    }

    // Suppose point is top left of square
    // Then there should exist another point in its yMap, and another point in its xMap
    // and the points from those yMap xMap should exist 
    //
    // So do this operation over all points by iterating over xMap
    //
    // 1(x1,y1)   3(x2,y1)
    //
    // 2(x1,y2)   4(x2,y2)
    // 

    var iterator = xMap.iterator();
    var count: u32 = 0;
    while (iterator.next()) |entry| {
        const arr = &entry.value_ptr;
        const x1 = entry.key_ptr.*;
        for (0..arr.*.items.len) |i| {
          //  print("{}\n", .{arr.*.items[i]});

            // choose point1
            const y1 = arr.*.items[i];
            
            // choose a point 2 from remaining elements in items
            for (i..arr.*.items.len) |j| {
                const y2 = arr.*.items[j];

                // choose point 3
                const yarr = yMap.get(y1) orelse continue;
                for(0..yarr.items.len) |k| {
                    const x2 = yarr.items[k];
                    if (x2 == x1) continue;

                    // check if point 4 exists
                    if(std.mem.indexOfScalar(usize, yMap.get(y2).?.items, x2) != null and 
                        absDiff(x1, x2) == absDiff(y1, y2) and x1 < x2 and y1 < y2) {
                        print("{d}, {d} - {d}, {d}\n", .{x1,y1,x2,y2});
                        count+=1;
                    }

                }
            }
        }
    } 

    print("{}\n", .{count});


    // Part 2
    //
    // Cannot optimize with xMap yMap as any 2 points in any coordinates can be edge of square
    //
    // Condition that holds
    // dist(p1,p2) = dist(p2,p3) = dist(p3,p4) = dist(p4,p1)
    //
    // where dist(x,y) = x^2 + y^2 (do not need square root)
    
    // can we simplify other than taking any 4 random edge ?
    //
    // maybe keep map from edgeDist -> coords ? and then in each take all possible combinations of 4 coordinates ? this will reduce runtime
    //
    // what about: take all possible 2 points, find their distances and check if the other corresponding 2 coordinates exist 
    //

    var count2: u64 = 0;
    for (0..points.items.len) |i| {
        const p1 = points.items[i];
        const x1: i64 = @intCast(p1.x);
        const y1: i64 = @intCast(p1.y);

        for (i + 1..points.items.len) |j| {
            const p2 = points.items[j];
            const x2: i64 = @intCast(p2.x);
            const y2: i64 = @intCast(p2.y);

            // edge vector from p1 to p2
            const dx = x2 - x1;
            const dy = y2 - y1;

            // rotate the edge vector by +/- 90 degrees to get the other 2 points
            // (x2 - s*dy, y2 + s*dx) and (x1 - s*dy, y1 + s*dx)
            for ([_]i64{ 1, -1 }) |s| {
                const x3 = x2 - s * dy;
                const y3 = y2 + s * dx;
                const x4 = x1 - s * dy;
                const y4 = y1 + s * dx;

                if (pointExists(&xMap, x3, y3) and pointExists(&xMap, x4, y4)) {
                    count2 += 1;
                }
            }
        }
    }

    // each square was found by each of its 4 edges
    print("Part 2: {}\n", .{count2 / 4});

    return;
}

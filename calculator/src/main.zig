const std = @import("std");

pub fn factorial(n: f64) f64 {
    var result: f64 = 1;
    var i: f64 = 1;

    while (i <= n) : (i += 1)
        result *= i;

    return result;
}

pub fn main() !void {
    var in_buf: [256]u8 = undefined;
    var stdin_wrap = std.fs.File.stdin().reader(&in_buf);
    const stdin = &stdin_wrap.interface;

    var out_buf: [1024]u8 = undefined;
    var stdout_wrap = std.fs.File.stdout().writer(&out_buf);
    const stdout = &stdout_wrap.interface;

    const readTrimmedLine = struct {
        fn func(r: *std.Io.Reader) ![]const u8 {
            const slice = try r.takeDelimiterExclusive('\n');
            return std.mem.trim(u8, slice, &[_]u8{ ' ', '\t', '\r', '\n' });
        }
    }.func;

    try stdout.print("Simple Calculator (supports decimals)\n\n", .{});
    try stdout.flush();

    try stdout.print("Enter first number: ", .{});
    try stdout.flush();

    const str1 = readTrimmedLine(stdin) catch |err| switch (err) {
        error.EndOfStream => {
            try stdout.print("\nInput ended unexpectedly.\n", .{});
            return;
        },
        error.StreamTooLong => {
            try stdout.print("Input too long!\n", .{});
            try stdout.flush();
            return err;
        },
        else => return err,
    };

    const a = std.fmt.parseFloat(f64, str1) catch {
        try stdout.print("Invalid number: '{s}'\n", .{str1});
        return error.InvalidInput;
    };

    try stdout.print("Enter operator (+ - * /): ", .{});
    try stdout.flush();

    const op_str = readTrimmedLine(stdin) catch |err| switch (err) {
        error.EndOfStream => return,
        error.StreamTooLong => {
            try stdout.print("Input too long!\n", .{});
            try stdout.flush();
            return err;
        },
        else => return err,
    };

    if (op_str.len != 1) {
        try stdout.print("Operator must be one character (+ - * /,%,^,s)\n", .{});
        return error.InvalidInput;
    }
    const op = op_str[0];

    try stdout.print("Enter second number: ", .{});
    try stdout.flush();

    const str2 = readTrimmedLine(stdin) catch |err| switch (err) {
        error.EndOfStream => return,
        error.StreamTooLong => {
            try stdout.print("Input too long!\n", .{});
            try stdout.flush();
            return err;
        },
        else => return err,
    };

    const b = std.fmt.parseFloat(f64, str2) catch {
        try stdout.print("Invalid number: '{s}'\n", .{str2});
        return error.InvalidInput;
    };

    const result: f64 = switch (op) {
        '+' => a + b,
        '-' => a - b,
        '*' => a * b,
        '/' => if (b != 0) a / b else {
            try stdout.print("Division by zero!\n", .{});
            return error.DivisionByZero;
        },
        '%' => if (b != 0) @mod(a, b) else {
            try stdout.print("Division by zero!\n", .{});
            return error.DivisionByZero;
        },
        '^' => std.math.pow(f64, a, b),
        's' => if (a >= 0) std.math.sqrt(a) else {
            try stdout.print("Cannot take square root of a negative number!\n", .{});
            return error.InvalidInput;
        },
        'f' => factorial(a),
        else => {
            try stdout.print("Unknown operator '{c}'\n", .{op});
            return error.InvalidOperator;
        },
    };

    try stdout.print("{d} {c} {d} = {d}\n", .{ a, op, b, result });
    try stdout.flush();
}

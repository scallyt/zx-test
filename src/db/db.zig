const std = @import("std");
const zqlite = @import("zqlite");
const model = @import("./models.zig");

pub const DB = struct {
    const Self = @This();

    conn: zqlite.Conn,

    pub fn init() !Self {
        const flags = zqlite.OpenFlags.Create | zqlite.OpenFlags.EXResCode;
        const conn = try zqlite.open("/tmp/test.sqlite", flags);

        try createTables(conn);

        return Self{
            .conn = conn,
        };
    }

    pub fn createTables(conn: zqlite.Conn) !void {
        std.debug.print("LOG'\n", .{});
        try conn.exec(
            \\CREATE TABLE IF NOT EXISTS users (
            \\  id TEXT PRIMARY KEY,
            \\  name TEXT,
            \\  email TEXT,
            \\  password TEXT
            \\);
        ,
            .{},
        );
        std.debug.print("LOG1_END\n", .{});
    }

    pub fn createUser(self: *Self, user: model.User) !void {
        try self.conn.exec(
            "INSERT INTO users (id, name, email, password) VALUES (?1), (?2), (?3), (?4)",
            .{
                user.id.?,
                user.name.?,
                user.email.?,
                user.password.?,
            },
        );
    }

    pub fn deinit(self: *Self) void {
        self.conn.close();
    }
};

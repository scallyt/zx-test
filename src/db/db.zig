const std = @import("std");
const zqlite = @import("zqlite");
const model = @import("./models.zig");

pub const DB = struct {
    const Self = @This();
    conn: zqlite.Conn,

    pub fn init() !Self {
        const flags = zqlite.OpenFlags.Create | zqlite.OpenFlags.ReadWrite;
        const conn = try zqlite.open("/tmp/test.sqlite", flags);

        try conn.exec("PRAGMA busy_timeout = 5000", .{});
        try conn.exec("PRAGMA journal_mode = WAL", .{});

        try createTables(conn);
        return Self{ .conn = conn };
    }

    pub fn createTables(conn: zqlite.Conn) !void {
        try conn.exec(
            \\CREATE TABLE IF NOT EXISTS users (
            \\  id INTEGER PRIMARY KEY AUTOINCREMENT,
            \\  name TEXT NOT NULL,
            \\  email TEXT UNIQUE NOT NULL,
            \\  password TEXT NOT NULL
            \\);
        , .{});

        try conn.exec(
            \\CREATE TABLE IF NOT EXISTS sessions (
            \\  id TEXT PRIMARY KEY,
            \\  user_id INTEGER NOT NULL,
            \\  expires_at TEXT NOT NULL,
            \\  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            \\);
        , .{});
    }

    pub fn createUser(self: *Self, user: model.User) !void {
        std.debug.print("DB: Inserting user: {any}\n", .{user});
        try self.conn.exec(
            "INSERT INTO users (id, name, email, password) VALUES (?1, ?2, ?3, ?4)",
            .{
                user.id,
                user.name,
                user.email,
                user.password,
            },
        );
    }

    pub fn getUser(self: *Self, email: []const u8) !?model.User {
        const row = try self.conn.row("SELECT id, name, email, password FROM users WHERE email = ?1", .{email});
        if (row) |r| {
            return model.User{
                .id = @intCast(r.int(0)),
                .name = r.text(1),
                .email = r.text(2),
                .password = r.text(3),
            };
        }
        return null;
    }

    pub fn deleteUser(self: *Self, id: i64) !void {
        try self.conn.exec("DELETE FROM users WHERE id = ?1", .{id});
    }

    pub fn createSession(self: *Self, session: model.Session) !void {
        var buf: [64]u8 = undefined;
        const expires_str = std.fmt.bufPrint(&buf, "{d}", .{session.expires.?}) catch |err| {
            std.debug.print("DB: Failed to format expires_at: {any}\n", .{err});
            return err;
        };
        self.conn.exec(
            "INSERT INTO sessions (id, user_id, expires_at) VALUES (?1, ?2, ?3)",
            .{ session.session_id, session.user_id, expires_str },
        ) catch |err| {
            std.debug.print("DB: Failed to create session: {any}\n", .{err});
            return err;
        };
    }

    pub fn getSession(self: *Self, session_id: []const u8) !?model.Session {
        const row = try self.conn.row("SELECT id, user_id, expires_at FROM sessions WHERE id = ?1", .{session_id});
        if (row) |r| {
            return model.Session{
                .session_id = r.text(0),
                .user_id = try std.fmt.parseInt(i64, r.text(1), 10),
                .expires = try std.fmt.parseInt(i128, r.text(2), 10),
            };
        }
        return null;
    }

    pub fn deleteSession(self: *Self, session_id: []const u8) !void {
        try self.conn.exec("DELETE FROM sessions WHERE id = ?1", .{session_id});
    }

    pub fn deinit(self: *Self) void {
        self.conn.close();
    }
};

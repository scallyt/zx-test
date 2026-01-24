const std = @import("std");
const zeit = @import("zeit");
const DB = @import("./db/db.zig").DB;

pub fn createSession(
    allocator: std.mem.Allocator,
    db: *DB,
    id: u32,
) ![]const u8 {
    const rand = std.crypto.random;

    const session_token = try std.fmt.allocPrint(
        allocator,
        "{x}",
        .{rand.int(u64)},
    );
    std.debug.print("WORKS\n", .{});
    const now = try zeit.instant(.{});
    const expires_at = try now.add(.{ .days = 1 });

    std.debug.print("WORKS2\n", .{});
    try db.createSession(.{ .session_id = session_token, .user_id = id, .expires = expires_at.timestamp });
    std.debug.print("WORK3\n", .{});

    return session_token;
}

const SessionError = error{
    Expired,
    NotFound,
    InvalidTimestamp,
};

pub fn validateSession(db: *DB, session_id: []const u8) SessionError!void {
    const ssession_opt = db.getSession(session_id) catch {
        return SessionError.NotFound;
    };

    const session = ssession_opt orelse return SessionError.NotFound;

    if (session.session_id) |db_id| {
        if (!std.mem.eql(u8, session_id, db_id)) {
            return SessionError.NotFound;
        }
    } else {
        return SessionError.NotFound;
    }

    const now = zeit.instant(.{}) catch {
        return SessionError.InvalidTimestamp;
    };

    const expiry_instant = zeit.instant(.{ .source = .{ .unix_nano = session.expires.? } }) catch return SessionError.InvalidTimestamp;
    if (now.time().after(expiry_instant.time())) {
        return SessionError.Expired;
    }
}

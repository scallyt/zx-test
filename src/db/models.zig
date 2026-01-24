pub const User = struct { id: ?u32, name: ?[]const u8, email: ?[]const u8, password: ?[]const u8 };
pub const Session = struct { session_id: ?[]const u8, user_id: ?i64, expires: ?i128 };

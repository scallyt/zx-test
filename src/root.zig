pub const DB = @import("./db/db.zig").DB;

pub var db: DB = undefined;

pub const models = @import("./db/models.zig");
pub const sessions = @import("./sessions.zig");

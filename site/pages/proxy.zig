const whitelist = [_][]const u8{ "/sign-in", "/sign-up", "/" };

pub fn Proxy(ctx: *zx.ProxyContext) !void {
    // Validate session
    if (ctx.request.cookies.get("session")) |session_id| {
        session.validateSession(&root_mod.db, session_id) catch |err| {
            switch (err) {
                error.InvalidTimestamp => {
                    try root_mod.db.deleteSession(session_id);
                    return ctx.response.redirect("/sing-in", null);
                },
                error.NotFound => {
                    try root_mod.db.deleteSession(session_id);
                    return ctx.response.redirect("/sing-in", null);
                },
                error.Expired => {
                    try root_mod.db.deleteSession(session_id);
                    return ctx.response.redirect("/sing-in", null);
                },
            }
        };
        ctx.next();
    }
    for (whitelist) |path| {
        if (std.mem.eql(u8, path, ctx.request.pathname)) {
            ctx.next();
            return;
        }
    }

    return ctx.response.redirect("/sign-in", null);
}

const zx = @import("zx");
const std = @import("std");
const session = @import("root_mod").sessions;
const root_mod = @import("root_mod");

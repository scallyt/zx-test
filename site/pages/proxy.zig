const whitelist = [_][]const u8{ "/sign-in", "/sign-up", "/" };

pub fn Proxy(ctx: *zx.ProxyContext) !void {
    for (whitelist) |path| {
        if (std.mem.eql(u8, path, ctx.request.pathname)) {
            ctx.next();
            return;
        }
    }

    // Validate session
    if (ctx.request.cookies.get("session")) |session_id| {
        session.validateSession(&root_mod.db, session_id) catch |err| {
            // Cases are open if we want to do somethin special in the future
            switch (err) {
                error.InvalidTimestamp => {
                    return ctx.response.redirect("/sign-in", null);
                },
                error.NotFound => {
                    return ctx.response.redirect("/sign-in", null);
                },
                error.Expired => {
                    return ctx.response.redirect("/sign-in", null);
                },
            }
        };
        ctx.next();
        return;
    }

    return ctx.response.redirect("/sign-in", null);
}

const zx = @import("zx");
const std = @import("std");
const session = @import("root_mod").sessions;
const root_mod = @import("root_mod");

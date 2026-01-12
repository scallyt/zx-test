pub fn Proxy(ctx: *zx.ProxyContext) !void {
  if(ctx.request.cookies.get("session")) |token| {
    _ = token;
   ctx.next(); 
  } else {
      if(std.mem.eql(u8, ctx.request.pathname, "/auth")) {
          ctx.next();
      } else {
      ctx.response.redirect("/auth", null);
      ctx.abort();
      }
  }
}

const zx = @import("zx");
const std = @import("std");

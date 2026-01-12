ALma
const RequestInfo = struct {
    token: []const u8,
};

pub fn handleRequest(ctx: zx.PageContext) !RequestInfo {
    const fd = ctx.request.formData() catch @panic("Handle");
    std.debug.print("fd: {s}", .{fd});

    return RequestInfo{
        .token = "dummy_token",
    };
}

const zx = @import("zx");
const std = @import("std");

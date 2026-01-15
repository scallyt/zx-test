const meta = @import("zx_meta").meta;
const std = @import("std");
const zx = @import("zx");
const builtin = @import("builtin");
const root_mod = @import("root_mod");
const config = zx.Server(AppCtx).Config{ .server = .{ .port = 5588 } };

pub fn main() !void {
    if (zx.platform == .browser) return;

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    defer _ = gpa.deinit();

    var app_ctx = AppCtx{ .port = 5588 };

    root_mod.db = try root_mod.DB.init();
    defer root_mod.db.deinit();

    const server = try zx.Server(*AppCtx).init(allocator, config, &app_ctx);
    defer server.deinit();

    server.info();
    try server.start();
}

pub const AppCtx = struct {
    port: u16,
};

var client = zx.Client.init(
    zx.client_allocator,
    .{ .components = &@import("zx_components").components },
);

export fn mainClient() void {
    if (zx.platform != .browser) return;

    client.info();
    client.renderAll();
}

pub const std_options = zx.std_options;

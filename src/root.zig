const std = @import("std");
const Io = std.Io;

pub const sdl = @import("sdl");

pub const SDLError = error {FailedInit, FileNotFound};
pub fn init() SDLError!void {
    std.debug.print("Hello from ZDL, the Zig Language frontend for SDL!\n", .{});
    switch (sdl.SDL_Init(sdl.SDL_INIT_VIDEO)) {
        0 => {},
        else => return SDLError.FailedInit,
    }

    switch (sdl.TTF_Init()) {
        0 => {},
        else => return SDLError.FailedInit,
    }
}

pub fn cleanup() void {
    sdl.SDL_Quit();
}



pub const Window = struct {
    raw: *sdl.struct_SDL_Window,

    pub fn new(width: i32, height: i32) SDLError!Window {
        if (sdl.SDL_CreateWindow("zdl window", sdl.SDL_WINDOWPOS_CENTERED, sdl.SDL_WINDOWPOS_CENTERED, width, height, sdl.SDL_WINDOW_SHOWN)) |ptr| {
            return Window {.raw = ptr};
        } else {
            return SDLError.FailedInit;
        }
    }

    pub fn deinit(self: *Window) void {
        sdl.SDL_DestroyWindow(self.raw);
    }
};

pub const Renderer = @import("renderer.zig").Renderer;

pub const Font = @import("renderer.zig").Font;

pub const Event = @import("event.zig").Event;

pub const Color = packed struct(u24) {
    r: u8, g: u8, b: u8,

    pub fn rgb(R: u8, G: u8, B: u8) Color {
        return Color {
            .r = R,
            .g = G,
            .b = B
        };
    }

    pub fn hex(h: u24) Color {
        const R: u8 = @truncate(h >> 16);
        const G: u8 = @truncate(h >> 8);
        const B: u8 = @truncate(h);
        return Color {
            .r = R,
            .g = G,
            .b = B
        };
    }
};


test "color module" {
    try std.testing.expect(Color.hex(0xaf6745) == Color.rgb(175, 103, 69));
    try std.testing.expect(Color.hex(0x000000) == Color.rgb(0, 0, 0));
    try std.testing.expect(Color.hex(0xffffff) == Color.rgb(255, 255, 255));
    try std.testing.expect(Color.hex(0x42b883) == Color.rgb(66, 184, 131));
}

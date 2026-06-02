const std = @import("std");
const Io = std.Io;

pub const sdl = @import("sdl");

pub const SDLError = error {FailedInit, };
pub fn init() SDLError!void {
    std.debug.print("Hello from ZDL, the Zig Language frontend for SDL!\n", .{});
    switch (sdl.SDL_Init(sdl.SDL_INIT_VIDEO)) {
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

pub const Renderer = struct {
    raw: *sdl.struct_SDL_Renderer,

    pub fn new(win: Window) SDLError!Renderer {
       if (sdl.SDL_CreateRenderer(win.raw, -1, sdl.SDL_RENDERER_ACCELERATED | sdl.SDL_RENDERER_PRESENTVSYNC)) |ren| {
           return Renderer {.raw = ren};
       } else {
           return SDLError.FailedInit;
       }
    }

    pub fn deinit(self: *Renderer) void {
        sdl.SDL_DestroyRenderer(self.raw);
    }

    fn setcolor(self: *Renderer, color: Color) void {
        _ =sdl.SDL_SetRenderDrawColor(self.raw, color.r, color.g, color.b, 255);
    }

    fn _line(self: *Renderer, v1: []const i32, v2: []const i32) void {
        _=sdl.SDL_RenderDrawLine(self.raw, v1[0], v1[1], v2[0], v2[1]);
    }

    pub fn line(self: *Renderer, color: Color, v1: []const i32, v2: []const i32) void {
        self.setcolor(color);
        _=sdl.SDL_RenderDrawLine(self.raw, v1[0], v1[1], v2[0], v2[1]);
    }

    pub fn rect(self: *Renderer, color: Color, v1: []const i32, v2: []const i32) void {
        self.setcolor(color);
        _=sdl.SDL_RenderDrawRect(self.raw, &sdl.struct_SDL_Rect {.x = v1[0], .y = v1[1], .w = v2[0]-v1[0], .h = v2[1]-v1[1]});
    }


    pub fn rect_filled(self: *Renderer, color: Color, v1: []const i32, v2: []const i32) void {
        self.setcolor(color);
        const x1 = @min(v1[0], v2[0]);
        const x2 = @max(v1[0], v2[0]);
        const y2 = @max(v1[1], v2[1]);
        var y = @min(v1[1], v2[1]);

        while (y < y2) : (y += 1) {
            self._line(&.{ x1, y }, &.{ x2, y });
        }
    }

    pub fn fill(self: *Renderer, color: Color) void {
        self.setcolor(color);
        _=sdl.SDL_RenderClear(self.raw);
    }

    pub fn update(self: *Renderer) void {
        _=sdl.SDL_RenderPresent(self.raw);
    }


};

pub const Event = struct {
    pub fn poll() ?sdl.SDL_Event {
        var store: sdl.SDL_Event = undefined;
        if (sdl.SDL_PollEvent(&store) == 0) return null;

        return store;
    }
};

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

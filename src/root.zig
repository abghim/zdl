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
    pub const FIRSTEVENT = sdl.SDL_FIRSTEVENT;
    pub const QUIT = sdl.SDL_QUIT;
    pub const APP_TERMINATING = sdl.SDL_APP_TERMINATING;
    pub const APP_LOWMEMORY = sdl.SDL_APP_LOWMEMORY;
    pub const APP_WILLENTERBACKGROUND = sdl.SDL_APP_WILLENTERBACKGROUND;
    pub const APP_DIDENTERBACKGROUND = sdl.SDL_APP_DIDENTERBACKGROUND;
    pub const APP_WILLENTERFOREGROUND = sdl.SDL_APP_WILLENTERFOREGROUND;
    pub const APP_DIDENTERFOREGROUND = sdl.SDL_APP_DIDENTERFOREGROUND;
    pub const LOCALECHANGED = sdl.SDL_LOCALECHANGED;
    pub const DISPLAYEVENT = sdl.SDL_DISPLAYEVENT;
    pub const WINDOWEVENT = sdl.SDL_WINDOWEVENT;
    pub const SYSWMEVENT = sdl.SDL_SYSWMEVENT;
    pub const KEYDOWN = sdl.SDL_KEYDOWN;
    pub const KEYUP = sdl.SDL_KEYUP;
    pub const TEXTEDITING = sdl.SDL_TEXTEDITING;
    pub const TEXTINPUT = sdl.SDL_TEXTINPUT;
    pub const KEYMAPCHANGED = sdl.SDL_KEYMAPCHANGED;
    pub const TEXTEDITING_EXT = sdl.SDL_TEXTEDITING_EXT;
    pub const MOUSEMOTION = sdl.SDL_MOUSEMOTION;
    pub const MOUSEBUTTONDOWN = sdl.SDL_MOUSEBUTTONDOWN;
    pub const MOUSEBUTTONUP = sdl.SDL_MOUSEBUTTONUP;
    pub const MOUSEWHEEL = sdl.SDL_MOUSEWHEEL;
    pub const JOYAXISMOTION = sdl.SDL_JOYAXISMOTION;
    pub const JOYBALLMOTION = sdl.SDL_JOYBALLMOTION;
    pub const JOYHATMOTION = sdl.SDL_JOYHATMOTION;
    pub const JOYBUTTONDOWN = sdl.SDL_JOYBUTTONDOWN;
    pub const JOYBUTTONUP = sdl.SDL_JOYBUTTONUP;
    pub const JOYDEVICEADDED = sdl.SDL_JOYDEVICEADDED;
    pub const JOYDEVICEREMOVED = sdl.SDL_JOYDEVICEREMOVED;
    pub const JOYBATTERYUPDATED = sdl.SDL_JOYBATTERYUPDATED;
    pub const CONTROLLERAXISMOTION = sdl.SDL_CONTROLLERAXISMOTION;
    pub const CONTROLLERBUTTONDOWN = sdl.SDL_CONTROLLERBUTTONDOWN;
    pub const CONTROLLERBUTTONUP = sdl.SDL_CONTROLLERBUTTONUP;
    pub const CONTROLLERDEVICEADDED = sdl.SDL_CONTROLLERDEVICEADDED;
    pub const CONTROLLERDEVICEREMOVED = sdl.SDL_CONTROLLERDEVICEREMOVED;
    pub const CONTROLLERDEVICEREMAPPED = sdl.SDL_CONTROLLERDEVICEREMAPPED;
    pub const CONTROLLERTOUCHPADDOWN = sdl.SDL_CONTROLLERTOUCHPADDOWN;
    pub const CONTROLLERTOUCHPADMOTION = sdl.SDL_CONTROLLERTOUCHPADMOTION;
    pub const CONTROLLERTOUCHPADUP = sdl.SDL_CONTROLLERTOUCHPADUP;
    pub const CONTROLLERSENSORUPDATE = sdl.SDL_CONTROLLERSENSORUPDATE;
    pub const CONTROLLERUPDATECOMPLETE_RESERVED_FOR_SDL3 = sdl.SDL_CONTROLLERUPDATECOMPLETE_RESERVED_FOR_SDL3;
    pub const CONTROLLERSTEAMHANDLEUPDATED = sdl.SDL_CONTROLLERSTEAMHANDLEUPDATED;
    pub const FINGERDOWN = sdl.SDL_FINGERDOWN;
    pub const FINGERUP = sdl.SDL_FINGERUP;
    pub const FINGERMOTION = sdl.SDL_FINGERMOTION;
    pub const DOLLARGESTURE = sdl.SDL_DOLLARGESTURE;
    pub const DOLLARRECORD = sdl.SDL_DOLLARRECORD;
    pub const MULTIGESTURE = sdl.SDL_MULTIGESTURE;
    pub const CLIPBOARDUPDATE = sdl.SDL_CLIPBOARDUPDATE;
    pub const DROPFILE = sdl.SDL_DROPFILE;
    pub const DROPTEXT = sdl.SDL_DROPTEXT;
    pub const DROPBEGIN = sdl.SDL_DROPBEGIN;
    pub const DROPCOMPLETE = sdl.SDL_DROPCOMPLETE;
    pub const AUDIODEVICEADDED = sdl.SDL_AUDIODEVICEADDED;
    pub const AUDIODEVICEREMOVED = sdl.SDL_AUDIODEVICEREMOVED;
    pub const SENSORUPDATE = sdl.SDL_SENSORUPDATE;
    pub const RENDER_TARGETS_RESET = sdl.SDL_RENDER_TARGETS_RESET;
    pub const RENDER_DEVICE_RESET = sdl.SDL_RENDER_DEVICE_RESET;
    pub const POLLSENTINEL = sdl.SDL_POLLSENTINEL;
    pub const USEREVENT = sdl.SDL_USEREVENT;
    pub const LASTEVENT = sdl.SDL_LASTEVENT;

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

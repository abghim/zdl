const zdl = @import("root.zig");
const sdl = zdl.sdl;

const Window = zdl.Window;
const Color = zdl.Color;
const SDLError = zdl.SDLError;

pub const Font = struct {
    raw: *sdl.TTF_Font,

    pub fn new(path:  [*c]const u8, size: i32) SDLError!Font {
        if (sdl.TTF_OpenFont(path, size)) |ptr| {
            return Font {.raw = ptr};
        } else return SDLError.FileNotFound;
    }

    fn gettext(self: *Font, text: [:0]const u8, color: Color) SDLError!*sdl.SDL_Surface {
        if (sdl.TTF_RenderUTF8_Blended(
                self.raw, text.ptr, sdl.SDL_Color{.r = color.r, .g = color.g, .b = color.b, .a = 255})
        ) |surface| {
            return surface;
        } else return SDLError.FailedInit;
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

    fn _point(self: *Renderer, x: i32, y: i32) void {
        _ = sdl.SDL_RenderDrawPoint(self.raw, x, y);
    }

    pub fn line(self: *Renderer, color: Color, v1: []const i32, v2: []const i32) void {
        self.setcolor(color);
        _=sdl.SDL_RenderDrawLine(self.raw, v1[0], v1[1], v2[0], v2[1]);
    }

    pub fn circle(self: *Renderer, color: Color, v1: []const i32, px: i32) void {
        self.setcolor(color);
        if (px < 0) return;
        if (px == 0) {
            self._point(v1[0], v1[1]);
            return;
        }

        var x = px;
        var y: i32 = 0;
        var err: i32 = 0;

        while (x >= y) {
            self._point(v1[0] + x, v1[1] + y);
            self._point(v1[0] + y, v1[1] + x);
            self._point(v1[0] - y, v1[1] + x);
            self._point(v1[0] - x, v1[1] + y);
            self._point(v1[0] - x, v1[1] - y);
            self._point(v1[0] - y, v1[1] - x);
            self._point(v1[0] + y, v1[1] - x);
            self._point(v1[0] + x, v1[1] - y);

            y += 1;
            if (err <= 0) err += 2 * y + 1;
            if (err > 0) {
                x -= 1;
                err -= 2 * x + 1;
            }
        }
    }

    pub fn polygon(self: *Renderer, color: Color, vs: []const []const i32) void {
        self.setcolor(color);
        if (vs.len == 0) return;
        if (vs.len == 1) {
            self._point(vs[0][0], vs[0][1]);
            return;
        }

        var i: usize = 0;
        while (i + 1 < vs.len) : (i += 1) {
            self._line(vs[i], vs[i + 1]);
        }
        self._line(vs[vs.len - 1], vs[0]);
    }

    pub fn rect(self: *Renderer, color: Color, v1: []const i32, v2: []const i32) void {
        self.setcolor(color);
        _=sdl.SDL_RenderDrawRect(self.raw, &sdl.struct_SDL_Rect {.x = v1[0], .y = v1[1], .w = v2[0]-v1[0], .h = v2[1]-v1[1]});
    }

    pub fn rect_rounded(self: *Renderer, color: Color, v1: []const i32, v2: []const i32, px: i32) void {
        self.setcolor(color);

        const x1 = @min(v1[0], v2[0]);
        const x2 = @max(v1[0], v2[0]);
        const y1 = @min(v1[1], v2[1]);
        const y2 = @max(v1[1], v2[1]);
        const w = x2 - x1;
        const h = y2 - y1;

        var r = @max(px, 0);
        r = @min(r, @divTrunc(w, 2));
        r = @min(r, @divTrunc(h, 2));
        if (r == 0) {
            self.rect(color, &.{ x1, y1 }, &.{ x2, y2 });
            return;
        }

        self._line(&.{ x1 + r, y1 }, &.{ x2 - r, y1 });
        self._line(&.{ x1 + r, y2 }, &.{ x2 - r, y2 });
        self._line(&.{ x1, y1 + r }, &.{ x1, y2 - r });
        self._line(&.{ x2, y1 + r }, &.{ x2, y2 - r });

        const tlx = x1 + r;
        const trx = x2 - r;
        const ty = y1 + r;
        const by = y2 - r;

        var x = r;
        var y: i32 = 0;
        var err: i32 = 0;

        while (x >= y) {
            self._point(tlx - x, ty - y);
            self._point(tlx - y, ty - x);
            self._point(trx + x, ty - y);
            self._point(trx + y, ty - x);
            self._point(trx + x, by + y);
            self._point(trx + y, by + x);
            self._point(tlx - x, by + y);
            self._point(tlx - y, by + x);

            y += 1;
            if (err <= 0) err += 2 * y + 1;
            if (err > 0) {
                x -= 1;
                err -= 2 * x + 1;
            }
        }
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

    pub fn rect_filled_rounded(self: *Renderer, color: Color, v1: []const i32, v2: []const i32, px: i32) void {
        self.setcolor(color);

        const x1 = @min(v1[0], v2[0]);
        const x2 = @max(v1[0], v2[0]);
        const y1 = @min(v1[1], v2[1]);
        const y2 = @max(v1[1], v2[1]);
        const w = x2 - x1;
        const h = y2 - y1;

        var r = @max(px, 0);
        r = @min(r, @divTrunc(w, 2));
        r = @min(r, @divTrunc(h, 2));
        if (r == 0) {
            self.rect_filled(color, &.{ x1, y1 }, &.{ x2, y2 });
            return;
        }

        const rr = r * r;
        var y = y1;
        while (y < y2) : (y += 1) {
            var left = x1;
            var right = x2;

            if (y < y1 + r) {
                const dy = y1 + r - y - 1;
                var dx = r;
                while (dx > 0 and dx * dx + dy * dy > rr) : (dx -= 1) {}
                left = x1 + r - dx;
                right = x2 - r + dx;
            } else if (y >= y2 - r) {
                const dy = y - (y2 - r);
                var dx = r;
                while (dx > 0 and dx * dx + dy * dy > rr) : (dx -= 1) {}
                left = x1 + r - dx;
                right = x2 - r + dx;
            }

            self._line(&.{ left, y }, &.{ right, y });
        }
    }

    pub fn fill(self: *Renderer, color: Color) void {
        self.setcolor(color);
        _=sdl.SDL_RenderClear(self.raw);
    }


    pub fn text(self: *Renderer, color: Color, font: *Font, tex: [:0]const u8, dest: []const i32) void {
        const surf = font.gettext(tex, color) catch unreachable;
        if (sdl.SDL_CreateTextureFromSurface(self.raw, surf)) |texture| {
            _=sdl.SDL_RenderCopy(self.raw, texture, null, &sdl.SDL_Rect{ .x = dest[0], .y = dest[1], .w = surf.w, .h = surf.h});
        }
    }

    pub fn update(self: *Renderer) void {
        _=sdl.SDL_RenderPresent(self.raw);
    }
};

const std = @import("std");
const Io = std.Io;

const zdl = @import("zdl");
const sdl = zdl.sdl;

pub fn main(init: std.process.Init) !void {
     _ = init.io;
     
     const win = try zdl.Window.new(1440, 837);
     var ren = try zdl.Renderer.new(win);

     try zdl.init();

     var running: bool = true;

     while (running) {
         while (zdl.Event.poll()) |event| switch (event.type) {
             sdl.SDL_QUIT => {
                 running = false;
             },
             else => {},
         };


         ren.fill(zdl.Color.hex(0x14191f));
         ren.line(zdl.Color.rgb(255, 255, 0), &.{10,10}, &.{300, 400});
         ren.update();
     }

}

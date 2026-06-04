const std = @import("std");
const Io = std.Io;

const zdl = @import("zdl");

pub fn main(init: std.process.Init) !void {
     _ = init.io;
     
     var win = try zdl.Window.new(1440, 837);
     defer win.deinit();
     var ren = try zdl.Renderer.new(win);
     defer ren.deinit();

     try zdl.init();

     var font = try zdl.Font.new("/Users/aiden/.local/share/fonts/Chomsky.otf", 151);
     var running: bool = true;

     while (running) {
         while (zdl.Event.poll()) |event| switch (event.type) {
             zdl.Event.QUIT => {
                 running = false;
             },
             else => {},
         };


         ren.fill(zdl.Color.hex(0x14191f));

         ren.rect_filled(zdl.Color.hex(0xf4d35e), &.{ 40, 40 }, &.{ 240, 220 });
         ren.rect_filled(zdl.Color.hex(0xee964b), &.{ 520, 220 }, &.{ 320, 40 });
         ren.rect_filled(zdl.Color.hex(0xf95738), &.{ 40, 520 }, &.{ 240, 340 });
         ren.rect_filled(zdl.Color.hex(0x0d3b66), &.{ 520, 520 }, &.{ 320, 340 });
         
          ren.text(zdl.Color.hex(0xffffff), &font, "The New York Times", &.{200, 300});

          ren.update();
     }

}

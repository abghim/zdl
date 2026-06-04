const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sdl_translate = b.addTranslateC(.{
        .root_source_file = b.path("src/sdl.h"),
        .target = target,
        .optimize = optimize,
    });

    sdl_translate.linkSystemLibrary("SDL2_ttf", .{});

    const sdl_module = sdl_translate.createModule();

    const zdl_module = b.addModule("zdl", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{
                .name = "sdl",
                .module = sdl_module,
            },
        },
    });

    const exe = b.addExecutable(.{
        .name = "app",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{
                    .name = "zdl",
                    .module = zdl_module,
                },
            },
        }),
    });

    exe.root_module.link_libc = true;

    b.installArtifact(exe);
}

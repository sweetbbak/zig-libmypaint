const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("libmypaint", .{});

    const lib = b.addLibrary(.{
        .linkage = .static,
        .name = "mypaint",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
        }),
    });

    lib.linkLibC();
    lib.addCSourceFiles(.{
        .root = upstream.path(""),
        .files = c_source,
        .flags = &.{
            "-D_POSIX_C_SOURCE=200809L",
            "-g",
            "-O2",
            "-DHAVE_CONFIG_H",
        },
    });

    // json-c
    const jsonc = b.dependency("jsonc", .{
        .target = target,
        .optimize = optimize,
    });

    const libjsonc = jsonc.artifact("json-c");
    lib.linkLibrary(libjsonc);

    lib.addIncludePath(jsonc.path("json-c"));

    // install mypaint headers
    lib.installHeadersDirectory(upstream.path(""), "", .{
        .include_extensions = dist_headers,
    });

    const config_h = b.addConfigHeader(.{
        .style = .{ .autoconf_undef = b.path("config.h.in") },
    }, autoconf_options);

    lib.root_module.addConfigHeader(config_h);
    b.installArtifact(lib);
}

const c_source: []const []const u8 = &.{
    "brushmodes.c",
    "config.h",
    "fifo.c",
    "helpers.c",
    "mypaint-mapping.c",
    "mypaint.c",
    "mypaint.h",
    "mypaint-brush.c",
    "mypaint-brush-settings.c",
    "mypaint-fixed-tiled-surface.c",
    "mypaint-matrix.c",
    "mypaint-symmetry.c",
    "mypaint-rectangle.c",
    "mypaint-surface.c",
    "mypaint-tiled-surface.c",
    "operationqueue.c",
    "rng-double.c",
    "tilemap.c",
};

const c_include: []const []const u8 = &.{
    "mypaint-brush.h",
    "mypaint-brush-settings.h",
    "mypaint-brush-settings-gen.h",
    "mypaint-fixed-tiled-surface.h",
    "mypaint-rectangle.h",
    "mypaint-surface.h",
    "mypaint-tiled-surface.h",
    "fastapprox/fastpow.h",
    "fastapprox/sse.h",
    "fastapprox/fastexp.h",
    "fastapprox/cast.h",
    "fastapprox/fastlog.h",
};

const dist_headers: []const []const u8 = &.{
    "mypaint-brush-settings-gen.h",
    "mypaint-brush-settings.h",
    "mypaint-brush.h",
    "mypaint-config.h",
    "mypaint-fixed-tiled-surface.h",
    "mypaint-glib-compat.h",
    "mypaint-mapping.h",
    "mypaint-matrix.h",
    "mypaint-rectangle.h",
    "mypaint-surface.h",
    "mypaint-symmetry.h",
    "mypaint-tiled-surface.h",
    "fastapprox/fastpow.h",
    "fastapprox/sse.h",
    "fastapprox/fastexp.h",
    "fastapprox/cast.h",
    "fastapprox/fastlog.h",
};

const autoconf_options = .{
    //* always defined to indicate that i18n is enabled */
    .ENABLE_NLS = 1,
    //* The prefix for our gettext translation domains. */
    .GETTEXT_PACKAGE = "libmypaint-2.0",
    //* Define to 1 if you have the 'bind_textdomain_codeset' function. */
    .HAVE_BIND_TEXTDOMAIN_CODESET = 1,
    //* Define to 1 if you have the Mac OS X function CFLocaleCopyCurrent in the CoreFoundation framework. */
    .HAVE_CFLOCALECOPYCURRENT = null,
    //* Define to 1 if you have the Mac OS X function CFPreferencesCopyAppValue in the CoreFoundation framework. */
    .HAVE_CFPREFERENCESCOPYAPPVALUE = null,
    //* Define to 1 if you have the 'dcgettext' function. */
    .HAVE_DCGETTEXT = 1,
    //* Define to 1 if you have the <dlfcn.h> header file. */
    .HAVE_DLFCN_H = 1,
    //* Define if the GNU gettext() function is already present or preinstalled. */
    .HAVE_GETTEXT = 1,
    //* Define to 1 if you have the <inttypes.h> header file. */
    .HAVE_INTTYPES_H = 1,
    //* Define if your <locale.h> file defines LC_MESSAGES. */
    .HAVE_LC_MESSAGES = 1,
    //* Define to 1 if you have the <locale.h> header file. */
    .HAVE_LOCALE_H = 1,
    //* Define to 1 if you have the <stdint.h> header file. */
    .HAVE_STDINT_H = 1,
    //* Define to 1 if you have the <stdio.h> header file. */
    .HAVE_STDIO_H = 1,
    //* Define to 1 if you have the <stdlib.h> header file. */
    .HAVE_STDLIB_H = 1,
    //* Define to 1 if you have the <strings.h> header file. */
    .HAVE_STRINGS_H = 1,
    //* Define to 1 if you have the <string.h> header file. */
    .HAVE_STRING_H = 1,
    //* Define to 1 if you have the <sys/stat.h> header file. */
    .HAVE_SYS_STAT_H = 1,
    //* Define to 1 if you have the <sys/types.h> header file. */
    .HAVE_SYS_TYPES_H = 1,
    //* Define to 1 if you have the <unistd.h> header file. */
    .HAVE_UNISTD_H = 1,
    //* Define to the sub-directory where libtool stores uninstalled libraries. */
    .LT_OBJDIR = ".libs/",
    //* Define to 1 if glib is used */
    .MYPAINT_CONFIG_USE_GLIB = 0,
    //* Define to the address where bug reports for this package should be sent. */
    .PACKAGE_BUGREPORT = "https://github.com/mypaint/libmypaint/issues",
    //* Define to the full name of this package. */
    .PACKAGE_NAME = "libmypaint",
    //* Define to the full name and version of this package. */
    .PACKAGE_STRING = "libmypaint 2.0.0-beta",
    //* Define to the one symbol short name of this package. */
    .PACKAGE_TARNAME = "libmypaint",
    //* Define to the home page for this package. */
    .PACKAGE_URL = "https://github.com/mypaint/libmypaint",
    //* Define to the version of this package. */
    .PACKAGE_VERSION = "2.0.0-beta",
    //* Define to 1 if all of the C89 standard headers exist (not just the ones required in a freestanding environment). This macro is provided for backward compatibility; new code need not use it. */
    .STDC_HEADERS = 1,
};

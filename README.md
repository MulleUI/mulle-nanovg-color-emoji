# mulle-nanovg-color-emoji

Noto Color Emoji (OFL 1.1) embedded as a small Mulle/C library for
[MulleCG](../MulleCG) / [MulleCGNanovg](../MulleCGNanovg) consumers.

Use this when you want color emoji in a MulleUI or MulleCG application without
shipping the ~11 MB font as an extra file. The font is compiled into the
library and installed with one call.

## Add it to your project

```sh
mulle-sde dependency add --objc --github MulleUI mulle-nanovg-color-emoji
```

## Use it

Call this once, early, before using any other color emoji font on the same
layout context:

```objc
#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>

CGLayoutContext   *context;

context = (CGLayoutContext *) [[window view] layoutContext];
if( ! mulle_nanovg_color_emoji_install( context))
   MulleUILog( "color emoji font unavailable");
```

If you create the `CGLayoutContext` yourself, pass it directly. The cast in the
MulleUI example is the same one used by the MulleUI demos.

The installer uses the context's color emoji function table, so it works with
the NanoVG and Metal backends. It returns 0 if the backend has no color emoji
support.

If you want to provide the data yourself, use:

```objc
char   *data;
size_t  length;

data   = mulle_nanovg_color_emoji_font_data();
length = mulle_nanovg_color_emoji_font_length();

CGContextSetColorEmojiFontMem( context, data, length);
```

The data is static and must not be freed.

## Font

- **Family:** Noto Color Emoji
- **Version:** 2.051
- **Format:** CBDT/CBLC TrueType (10,673,480 bytes)
- **License:** SIL Open Font License 1.1, see `asset/LICENSE_OFL.txt`
- **Source:** `Fonts/NotoColorEmoji.ttf`
- **Embedded data:** `src/_NotoColorEmoji.ttf.inc`

The `.inc` file is generated and checked in, so consumers do not need
`mulle-c-string-escape`. To regenerate it:

```sh
make -C Fonts
```

## License

The library code is BSD 3-Clause (see `LICENSE`). The embedded font is under
the SIL Open Font License 1.1 (see `asset/LICENSE_OFL.txt`).

## mulle-sde

This is a [mulle-sde](//github.com/mulle-sde) project:

| Action  | Command                               |
|---------|---------------------------------------|
| Build   | `mulle-sde craft [--release/--debug]` |
| Test    | `mulle-sde test craft && mulle-sde test run` |
| Install | `mulle-sde install --prefix /usr/local https://github.com/MulleUI/mulle-nanovg-color-emoji.git` |

The installed library does not install the font as a file; it is compiled in.
Only the license is installed to `share/mulle-nanovg-color-emoji/`.

# mulle-nanovg-color-emoji Library Documentation for AI
<!-- Keywords: emoji, color, font, nanovg, embedded, Noto, MulleCG -->

## 1. Introduction & Purpose

`mulle-nanovg-color-emoji` embeds the Noto Color Emoji font (OFL 1.1, ~10.7 MB
CBDT/CBLC TrueType) directly into a tiny Mulle/Objective-C library. It solves
the problem of shipping color emoji in a MulleUI / MulleCG application without
distributing the large `.ttf` as a separate runtime file. Applications get a
single function call that registers the built-in font as the color emoji
fallback of a `CGLayoutContext`, plus raw accessors to the font bytes for
callers that want to register the font themselves.

The library is a leaf component of the MulleUI / MulleCG stack. Its only
library dependency is `MulleCG` (which supplies `CGLayoutContext` and
`CGContextSetColorEmojiFontMem`). It contains no mutable global state and no
allocation of its own.

## 2. Key Concepts & Design Philosophy

- **Compiled-in font:** The font is a `static` byte array in the library
  (`src/_NotoColorEmoji.ttf.inc`, included by `src/mulle-nanovg-color-emoji.m`).
  It is not installed as a file; only the license text is installed.
- **Process-lifetime data:** The returned font pointer is stable and valid for
  the entire process lifetime. It must never be freed.
- **Backend agnostic:** Installation goes through the context's font function
  table (`CGContextSetColorEmojiFontMem`), so it works for any backend that
  provides color emoji support (NanoVG, Metal, ...). Backends without a color
  emoji function table make the call return `0`.
- **Idempotent installation:** The font is registered under a reserved internal
  name, so calling the installer more than once on the same context has no
  further effect but does not fail.
- **Thin wrapper:** The three public functions are pure wrappers around the
  embedded data and `CGContextSetColorEmojiFontMem`. There is nothing to
  allocate, retain, or release.

## 3. Core API & Data Structures

All public declarations live in `src/mulle-nanovg-color-emoji.h`. The
`MULLE__NANOVG__COLOR__EMOJI_GLOBAL` prefix is the symbol-visibility macro
(`extern` for consumers, `MULLE_C_GLOBAL` while building / when dynamically
included); it controls DLL export, not the API itself. The header imports
`import.h`, which pulls in `<MulleCG/MulleCG.h>`.

### 3.1. `mulle-nanovg-color-emoji.h`

There are no public structs or constants. The functional API is three
functions; an auxiliary public category handles mulle-objc loader integration
(see 3.2).

#### Font Data Accessors

```c
MULLE__NANOVG__COLOR__EMOJI_GLOBAL
char   *mulle_nanovg_color_emoji_font_data( void);

MULLE__NANOVG__COLOR__EMOJI_GLOBAL
size_t  mulle_nanovg_color_emoji_font_length( void);
```

- **`mulle_nanovg_color_emoji_font_data( void)`** — Returns a pointer to the
  embedded Noto Color Emoji TrueType bytes. The pointer is static and remains
  valid for the lifetime of the process. **Do not free it.** Multiple calls
  return the same pointer.
- **`mulle_nanovg_color_emoji_font_length( void)`** — Returns the size in bytes
  of the embedded font (currently 10,673,480 bytes, i.e. the `.inc` array size
  minus one trailing NUL). The value is stable across calls.

These two accessors are used together to feed
`CGContextSetColorEmojiFontMem( context, data, length)` when the caller wants
to control when/how the font is registered.

#### Installer

```c
MULLE__NANOVG__COLOR__EMOJI_GLOBAL
int     mulle_nanovg_color_emoji_install( CGLayoutContext *context);
```

- **`mulle_nanovg_color_emoji_install( CGLayoutContext *context)`** — Installs
  the embedded Noto Color Emoji font as the color emoji fallback of `context`.
  Returns non-zero on success, `0` if the backend has no color emoji support
  (or the arguments are invalid). Call it once, early, **before** using any
  other color emoji font on the same context. Registered under a reserved
  internal name, so repeated calls on the same context have no further effect.
  Equivalent to `CGContextSetColorEmojiFontMem( context, data, length)` with
  the embedded data.

### 3.2. Auxiliary public headers

#### `generic/import.h` / `generic/include.h`

Public motile headers pulled in by `mulle-nanovg-color-emoji.h`. They define
the availability and symbol-visibility macros; they carry no runtime API.

- **`HAVE_IMPORT_MULLE__NANOVG__COLOR__EMOJI`** (`import.h`) — presence macro;
  defined when the library can be imported. Use it to feature-test at compile
  time.
- **`HAVE_INCLUDE_MULLE__NANOVG__COLOR__EMOJI`** (`include.h`) — corresponding
  presence macro for the C-include path.
- **`MULLE__NANOVG__COLOR__EMOJI_GLOBAL`** / **`MULLE__NANOVG__COLOR__EMOJI_GLOBAL_VAR`**
  — symbol-visibility prefixes for exported functions and global variables
  (`extern` for consumers, `MULLE_C_GLOBAL` while building / when dynamically
  included). Automatically applied to the three API functions; not something
  callers normally reference.

#### `generic/MulleObjCDeps+mulle-nanovg-color-emoji.h`

A public category that plugs this library into the mulle-objc loader so that
dependent libraries can declare their load order.

```objc
@interface MulleObjCDeps( mulle_nanovg_color_emoji)

+ (struct _mulle_objc_dependency *) dependencies;

@end
```

- **`+ (struct _mulle_objc_dependency *) dependencies`** — Returns the
  dependency table for this library. Used by `MulleObjcLoader` machinery in
  dependents (e.g. the test suites) to load runtime dependencies in the right
  order. Not called by normal application code.

## 4. Performance Characteristics

- **`mulle_nanovg_color_emoji_font_data` / `_font_length`:** O(1). They return
  the address of a compile-time array and a compile-time size.
- **`mulle_nanovg_color_emoji_install`:** O(1) in this library; the actual cost
  is whatever the backend pays to register ~10.7 MB of font bytes. Cheap
  after the first call because installation is idempotent.
- **Memory:** No heap allocation. The font occupies ~10.7 MB of read-only
  (static) storage in the linked image. No per-call memory is allocated.
- **Thread safety:** All three functions are stateless and thread-safe. The
  underlying context must be used according to `CGLayoutContext`'s own thread
  rules.

## 5. AI Usage Recommendations & Patterns

### Best Practices

- **Install once, early.** Call `mulle_nanovg_color_emoji_install( context)`
  right after obtaining the layout context, before any other code registers a
  color emoji font on it.
- **Check the return value.** `0` means the backend has no color emoji
  function table; fall back to text-only rendering rather than assuming color
  emoji works.
- **Pass the real layout context.** In MulleUI this is the window/view's
  `CGLayoutContext` (obtained via `[[window view] layoutContext]` or
  `[CGLayoutContext instance]`), cast to `CGLayoutContext *`.
- **Provide the data yourself only when needed.** Use the accessors plus
  `CGContextSetColorEmojiFontMem` if you want explicit control over the
  registration call.

### Common Pitfalls

- **Never free the font data.** The pointer from
  `mulle_nanovg_color_emoji_font_data()` points into static storage. `free()`
  or `-free` on it is a bug. Do not copy-and-own it either unless you keep the
  copy alive for the context's lifetime (the API does not copy the data).
- **The data must outlive the context.** Any memory-backed font registration
  requires the bytes to stay valid; the embedded data satisfies this
  automatically. If you supply your own buffer, keep it alive.
- **Installation order matters.** Registering a different color emoji font
  afterwards can shadow or conflict with this one; install before them.
- **No version/config knobs.** There is no version macro, configuration struct,
  or initialization routine in this library.

### Idiomatic Usage

- Rely on `mulle_nanovg_color_emoji_install()` for the common case; reach for
  the raw accessors only for custom font pipelines.
- Follow the project's Objective-C style: 3-space indent, Allman braces,
  aligned declarations, one declaration per line, and no `alloc`/`init` or
  `retain`/`release` outside `-init`/`-dealloc`. Use `[CGLayoutContext
  instance]` or a view-provided context.

## 6. Integration Examples

### Example 1: Installing the embedded font on a layout context

```objc
#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>

int   main( int argc, char *argv[])
{
   CGLayoutContext   *context;
   CGRect            bounds;

   MULLE_C_UNUSED( argc);
   MULLE_C_UNUSED( argv);

   @autoreleasepool
   {
      context = [CGLayoutContext instance];
      if( ! mulle_nanovg_color_emoji_install( context))
      {
         mulle_fprintf( stderr, "color emoji font unavailable\n");
         return( 1);
      }

      // repeated install is harmless
      mulle_nanovg_color_emoji_install( context);

      [context useDefaultFont];
      [context setFontSize:64.0f];
      [context getTextBounds:&bounds
                        text:"\xF0\x9F\x98\x80"   // U+1F600 grinning face
                      length:(NSUInteger) -1];
      if( bounds.size.width <= 0.0f || bounds.size.height <= 0.0f)
      {
         mulle_fprintf( stderr, "emoji has no bounds: %s\n", CGRectUTF8String( bounds));
         return( 1);
      }
   }
   return( 0);
}
```

### Example 2: Registering the font from raw data

```objc
#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>

int   main( int argc, char *argv[])
{
   CGLayoutContext   *context;
   char              *data;
   size_t             length;

   MULLE_C_UNUSED( argc);
   MULLE_C_UNUSED( argv);

   @autoreleasepool
   {
      data   = mulle_nanovg_color_emoji_font_data();
      length = mulle_nanovg_color_emoji_font_length();

      // NULL data / zero length is rejected by CGContextSetColorEmojiFontMem
      if( ! data || length == 0)
      {
         mulle_fprintf( stderr, "embedded font data missing\n");
         return( 1);
      }

      context = [CGLayoutContext instance];
      if( ! CGContextSetColorEmojiFontMem( context, data, length))
      {
         mulle_fprintf( stderr, "backend has no color emoji support\n");
         return( 1);
      }

      // data must NOT be freed: it points into static storage
   }
   return( 0);
}
```

### Example 3: Verifying the embedded data

```objc
#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>

#include <string.h>


int   main( int argc, char *argv[])
{
   char     *data;
   size_t   length;

   MULLE_C_UNUSED( argc);
   MULLE_C_UNUSED( argv);

   data   = mulle_nanovg_color_emoji_font_data();
   length = mulle_nanovg_color_emoji_font_length();

   if( ! data || length < 10000000)
      return( 1);

   /* TrueType files begin with the 0x00010000 version tag */
   if( memcmp( data, "\x00\x01\x00\x00", 4))
      return( 1);

   return( 0);
}
```

## 7. Dependencies

Direct `mulle-sde` dependencies (from `.mulle/etc/sourcetree/config`):

- **MulleCG** — required library and header dependency. Provides
  `CGLayoutContext` and the inline `CGContextSetColorEmojiFontMem` used by
  `mulle_nanovg_color_emoji_install` and by Example 2. (Flag: `no-singlephase`.)
- **mulle-objc-tools** — build-time tool only (`no-all-load`, `no-bequeath`,
  `no-cmake-inherit`, `no-header`, `no-link`). Not linked and not exposed in the
  public header.

Bundled, non-sde content: the Noto Color Emoji font (`Fonts/NotoColorEmoji.ttf`,
generated into `src/_NotoColorEmoji.ttf.inc`, OFL 1.1) and its license
(`asset/LICENSE_OFL.txt`). Library code is BSD 3-Clause.

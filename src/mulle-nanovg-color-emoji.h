#import "import.h"


// Noto Color Emoji (OFL 1.1) compiled into the library. The returned data
// stays valid for the lifetime of the process. Do not free it.
//
MULLE__NANOVG__COLOR__EMOJI_GLOBAL
char   *mulle_nanovg_color_emoji_font_data( void);

MULLE__NANOVG__COLOR__EMOJI_GLOBAL
size_t  mulle_nanovg_color_emoji_font_length( void);

// Install the embedded Noto Color Emoji font as the color emoji fallback of
// the context. Returns non-zero on success. Call this once, early, before
// using other color emoji fonts on the same context.
//
MULLE__NANOVG__COLOR__EMOJI_GLOBAL
int     mulle_nanovg_color_emoji_install( CGLayoutContext *context);

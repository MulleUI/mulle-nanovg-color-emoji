#import "mulle-nanovg-color-emoji.h"

#import "import-private.h"


static unsigned char   font_data[] =
#include "_NotoColorEmoji.ttf.inc"
;

static size_t   font_length = sizeof( font_data) - 1;


MULLE__NANOVG__COLOR__EMOJI_GLOBAL
char   *mulle_nanovg_color_emoji_font_data( void)
{
   return( (char *) font_data);
}


MULLE__NANOVG__COLOR__EMOJI_GLOBAL
size_t  mulle_nanovg_color_emoji_font_length( void)
{
   return( font_length);
}


MULLE__NANOVG__COLOR__EMOJI_GLOBAL
int   mulle_nanovg_color_emoji_install( CGLayoutContext *context)
{
   return( CGContextSetColorEmojiFontMem( context, font_data, font_length));
}

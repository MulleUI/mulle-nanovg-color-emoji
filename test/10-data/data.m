#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>

#include <string.h>


int   main( int argc, char *argv[])
{
   char     *data;
   char     *data2;
   size_t   length;
   size_t   length2;

   MULLE_C_UNUSED( argc);
   MULLE_C_UNUSED( argv);

   data    = mulle_nanovg_color_emoji_font_data();
   length  = mulle_nanovg_color_emoji_font_length();
   data2   = mulle_nanovg_color_emoji_font_data();
   length2 = mulle_nanovg_color_emoji_font_length();

   if( ! data || length < 10000000)
   {
      mulle_fprintf( stderr, "font data is missing or too small (%zu)\n", length);
      return( 1);
   }

   if( data != data2 || length != length2)
   {
      mulle_fprintf( stderr, "font data is not stable\n");
      return( 1);
   }

   if( memcmp( data, "\x00\x01\x00\x00", 4))
   {
      mulle_fprintf( stderr, "font data is not a TrueType font\n");
      return( 1);
   }

   return( 0);
}

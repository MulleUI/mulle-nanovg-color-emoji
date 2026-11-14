#import <mulle-nanovg-color-emoji/mulle-nanovg-color-emoji.h>


int   main( int argc, char *argv[])
{
   CGLayoutContext   *context;
   CGRect            bounds;
   char              *data;
   size_t            length;

   MULLE_C_UNUSED( argc);
   MULLE_C_UNUSED( argv);

   @autoreleasepool
   {
      context = [CGLayoutContext instance];
      if( ! mulle_nanovg_color_emoji_install( context))
      {
         mulle_fprintf( stderr, "could not install embedded color emoji font\n");
         return( 1);
      }

      // no effect the second time around, but it must not fail or crash
      if( ! mulle_nanovg_color_emoji_install( context))
      {
         mulle_fprintf( stderr, "installing the color emoji font again failed\n");
         return( 1);
      }

      [context useDefaultFont];
      [context setFontSize:64.0f];
      [context getTextBounds:&bounds
                        text:"\xF0\x9F\x98\x80"
                      length:(NSUInteger) -1];
      if( bounds.size.width <= 0.0f || bounds.size.height <= 0.0f)
      {
         mulle_fprintf( stderr, "emoji has no bounds: %s\n", CGRectUTF8String( bounds));
         return( 1);
      }

      // also exercise the raw memory API on a fresh context
      data   = mulle_nanovg_color_emoji_font_data();
      length = mulle_nanovg_color_emoji_font_length();

      context = [CGLayoutContext instance];
      if( ! CGContextSetColorEmojiFontMem( context, data, length))
      {
         mulle_fprintf( stderr, "could not set color emoji font from memory\n");
         return( 1);
      }

      if( CGContextSetColorEmojiFontMem( context, NULL, length))
      {
         mulle_fprintf( stderr, "NULL font data was accepted\n");
         return( 1);
      }
   }
   return( 0);
}

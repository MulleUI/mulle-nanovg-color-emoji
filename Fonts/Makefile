# Regenerate the embedded font. The generated .inc is checked in, so
# consumers do not need mulle-c-string-escape.
#
# mulle-c-string-escape 1.1.3 emits a bare "\x1b" for ESC. If the next
# byte is a hex digit, the compiler reads it as part of the escape. Break
# the string after "\x1b" in that case.

all: ../src/_NotoColorEmoji.ttf.inc

../src/_NotoColorEmoji.ttf.inc: NotoColorEmoji.ttf
	mulle-c-string-escape -0 -n $< | \
	perl -pe 's/\\x1b(?=[0-9a-fA-F])/\\x1b""/g' > $@

.PHONY: all

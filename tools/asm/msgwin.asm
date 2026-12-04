; msgwin.asm: message text x/y for a wrapped message (issue #2, library books).
;   armips tools/asm/msgwin.asm -strequ EXE <tree>/SLPS_010.30      (tools/build.py does this)
;
; The message renderer positions a message by measuring its first line (0x800546b8): it walks the string until
; the first escape that is not \x (a position) or \f, and for a line ending in \f it centres the line in the
; window (x = wrap*12/2 - width/2, y = height/2 - 6). A line ending in \n (a wrapped line) returns without
; setting x/y at all, so the JP inherited them from the previous message - fine for the JP, whose one-line ops
; start at x=0 set by the display, but our English is one block that wraps, so a book title drew at the last
; message's x (x 111 instead of 44) and the page hung low in the box. Now a wrapped first line starts the page
; at the box's text origin: x = 0, y = 0, then return - the same state a display op (37) leaves. Single-line
; pages (area banners, item pickups, centred lines ending in \f) are unchanged.
; The 5-instruction body does not fit in the 2-instruction site, so it sits in the padding after the `jr ra` at
; 0x800691e4 (6 nops, nothing branches into them). Verified cold boot: work/qa/i4b (book title at the box origin).
.psx
.open EXE, 0x8000F800

.org 0x800547ec                     ; `\n` in the measured line
  j 0x800691ec                      ; -> the cave below

.org 0x800691ec                     ; 6 nops of padding after 0x800691e4 (jr ra); unreachable by fall-through
  lui at, 0x8009
  sh zero, -0x7360(at)              ; text x = 0 (0x80088ca0): the box's own text origin
  sh zero, -0x735c(at)              ; text y = 0 (0x80088ca4): top of the box, not the middle
  j 0x800548f4                      ; return from the measure function
  nop

.close

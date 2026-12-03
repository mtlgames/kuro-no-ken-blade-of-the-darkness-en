; msgwin.asm: message text x for a wrapped message (issue #2, library books).
;   armips tools/asm/msgwin.asm -strequ EXE <tree>/SLPS_010.30      (tools/build.py does this)
;
; The message renderer sets a message's text x from its width, measured by 0x800546b8: it walks the string until
; the first escape that is not \x (a position) or \f, so a message whose first line ends in \n returns without
; setting x (0x800547ec `j 0x800548f4`) and inherits whatever the previous message left - the JP relied on that
; (a 28-char line always left x at 2), but our English wraps short lines where the JP did not, so a book title
; drew at the last centred message's x (x 111 instead of 44) and ran past the box. Instead, a wrapped message now
; computes x from the window's own width (0x20($fp) = the wrap field * 12): x = wrap/2 - wrap/2 = 0, i.e. the
; text starts at the box's text origin, which is where the JP's boxes sit. Single-line messages (banners, item
; pickups, centred lines) are unchanged; a *long* first line used to give a negative x, now 0.
.psx
.open EXE, 0x8000F800

.org 0x800547ec                     ; `\n` in the measured line: take the same path as `\f`
  j 0x800548a8                      ; compute x/y with the width already in v1
  lw v1, 0x20(fp)                   ; v1 = the window's wrap width (px) = what a full line gives

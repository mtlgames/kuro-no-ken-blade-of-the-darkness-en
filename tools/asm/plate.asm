; plate.asm: the area-name plate (the small purple banner an area entry shows) widened for English names.
;   armips tools/asm/plate.asm -strequ EXE <tree>/SLPS_010.30      (tools/build.py does this)
;
; The message renderer takes a window's geometry from the 20-byte table at 0x80080270, indexed by the window id
; the op `ff 08 <id>` selects (99CMN 0x4012 -> 0x4789 = `ff 08 2`, the plate). Entry 2 = the plate: 10 x u16
; (x, y, w, h, ?, ?, wrap, lines, ?, ?). JP 88,24,144,24,6,6,15,1,0,0 fits 9 full-width chars (108 px).
; English at 8 px/char: 28 chars (224 px) fit at 272 px wide, centred (24..296, text 48..272); the renderer
; centres a message from the width of its first line and leaves x at the previous message's when the line
; carries a \n, so a banner unit must stay on one line: `batches.py lint` caps banner at 28 chars.
; The wrap field 15 drew 22 chars, 28 draws 28+. See data/windows.json "plate".
.psx
.open EXE, 0x8000F800

.org 0x80080298                     ; window table entry 2 (the area-name plate)
  .halfword 24, 24, 272, 24         ; x, y, w, h
  .halfword 6, 6, 28, 1, 0, 0       ; ?, ?, wrap, lines/page, ?, ?

.close

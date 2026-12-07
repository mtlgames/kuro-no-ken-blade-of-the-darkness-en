; smx.asm: RAM slots of the item/skill tables (docs/re/text.md SMX, issue #8).
;   armips tools/asm/smx.asm -strequ EXE <tree>/SLPS_010.30      (tools/build.py does this)
;
; 0x8002a930 loads ITEM.SMX to 0x8009b870, then KIES.SMX to 0x8009a570 and SHINOBU.SMX to 0x8009ab50 (fixed
; BSS buffers, packed; the enemy slots start at 0x8009f770). The English KIES (0x608 B) passed its 0x5e0 and
; SHINOBU's load overwrote its last names; SHINOBU (0xcf6 B) now starts right after it. insert.SMX_SLOT holds
; the sizes these addresses leave; gate.py fails a file past its slot.

.psx
.open EXE, 0x8000F800

.org 0x8002a954
  addiu v0, v0, 0xab78 - 0x10000     ; SHINOBU.SMX: 0x8009ab50 -> 0x8009ab78 (lui v0, 0x800a above)

.close

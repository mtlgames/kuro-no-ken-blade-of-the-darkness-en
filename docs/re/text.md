# Text engine

Encoding everywhere: **Shift-JIS** (cp932) full-width, NUL-terminated. Some EXE strings mix half-width ASCII
("pts の経験値を得た", "Gold を得た"). RAM = EXE file offset - 0x800 + 0x80010000.

`tools/sctext.py` is the codec (`decode`/`encode`, byte-exact: `tests/test_extract.py`), `tools/extract.py` dumps
every string to `script/**/*.json` and gates coverage, `tools/scn.py` is the SCN codec (walk, assemble, rebuild).

## 1. Scripts: SCN.MPS/*.SCN (bulk of the game: 11,100 strings, ~236 KB SJIS)  **verified**
Bytecode interpreted by the EXE; gcc -O0, easy to read. Slot bases: 0 (area dispatcher), 0x2000 (map script),
0x4000 (99CMN), 0x5000 (event script) - RAM = 0x80168000 + address (`docs/re/scenes.md`).
- Dispatch table at RAM 0x800100ac (file 0x8ac), extended interpreter at 0x8002ec48 with its own table.
- Operand readers (each advances the script pointer 0x80088fd4):
  - 0x8002bfdc u16; 0x8002c5a8 u8; 0x8002ebe8 u32.
  - 0x8002c194 "value": type byte; 0 -> u16 literal, 1 -> u16 variable index, else 0.
  - 0x8002c2ec "address": a value, converted by 0x8002bb14 to a script pointer (jump targets, handler tables).
  - 0x8002c60c "switch": var u16, value, u8 N, N x address.
  - 0x8002c33c "string": type byte **2** -> inline NUL-terminated SJIS (pointer returned); any other type ->
    **an address of a string in whichever script owns that slot** (an area script can point into 99CMN).
  - 0x8002c3fc = 0x8002c33c plus a `d\` prefix skip: if byte 1 of the string is 0x5c the caller gets the name
    after the two-character command (`d\blk1`, `d\_sho_va3.bca` = resource names, not text).
- 0x3b is the message op (7,300 on the walked path; 11,100 counting the blocks reached through 0x7b).
- **Reachability** (phase 4): 0x7b stores "spawn a thread at address" for the next yield, so its operand is a
  control-flow edge - that is where whole conversation blocks hang off (`5b`/`55` … `7b #5043`). Following it
  takes the walk from 8,580 to 11,141 strings; the rest is found by scanning the file for `3b 02 <text> 00`
  (2,536 sites) and, for text with no message op at all (choice options, sign/hint texts, place-name banners
  like `\x18港町オールバイン`), by scanning for kana runs. 15 % of SCN bytes (130 KB of 866 KB) are data the walk
  cannot reach: zero padding plus tables and records of script addresses (door/choice dispatch pairs
  `7b 00 <addr> 06 <addr>`); none of it is text - `python -X utf8 tools/extract.py gaps` prints the split. Those
  tables are **not** relocated by `rebuild()` yet (it patches only u16s that match a moved op), so phase 7 has to
  add their form before a message in front of one grows.
- `tests/test_scn.py` tolerates two ops 0x52 whose "handler" value lands inside another op (15MKR02A 0x55f3,
  17DRL04 0x2cfc): either data or a form not decoded yet.
- **Escapes inside a string** (0x5c at a character boundary; SJIS trail bytes never reach 0x5c):
  handler table at RAM 0x80010a10, index = byte - 0x58, so only 0x58-0x79 are escapes:
  `n` newline (y += 14), `f` end of page, `h` half line (y += 7), `i`/`x`/`X`/`Y`/`u`/`t`/`c`/`e` take a decimal
  number parsed by 0x800120f0 (set x/indent/colour...), any other letter ends the box. Counts over 0x3b strings:
  `\n` 4383, `\f` 2872, `\i` 2, `\x` 1, raw tab 0x09 4. The renderer (0x80051a78) also turns a **double ASCII
  space into one full-width space** (0x80055698) - useful later for English indents.
- **Message window x and the display ops** (read off 0x80054f8c / 0x800546b8, issue #2): `3b` only appends to the
  buffer (0x80090348, 512 bytes, write pointer 0x80088c9c); `37` = show with x/y cleared, `39` = show with x/y
  from a width measurement, `38` = clear. Each show resets the buffer. The measurement walks the string and
  stops at the first `\f` (x = `wrap*12/2 - width/2`, y = `height/2 - 6`: the JP's single centred line) **or at a
  `\n`, where the original returns leaving x/y as the previous message set them** - fine for the JP, whose
  one-line ops start at the x=0 `37` left, but our English is one block that wraps, so a wrapped book title
  inherited the last message's x and hung low in the box. `tools/asm/msgwin.asm` makes `\n` set x = y = 0 (the
  box's text origin, the same state a `37` leaves) and return; the 5 instructions sit in the padding after
  0x800691e4 (nothing branches there). Window geometry is table entry `0x80080270 + id*20`
  (u16 x, y, w, h, ?, ?, wrap, lines, ?, ?) where `wrap` is the text width in 12 px units; id 2 = the area-name
  plate, 0 = the big message box. The `\x<decimal>` escape adds to x (`addu s4, s4, v0` at 0x80051c80), and
  `ff 06` (= `37`) draws with x/y cleared, so a place-name banner is centred by its own `\x` lead: insert recomputes
  it for the 272 px English plate (`insert.banner_lead`), where the JP's value was the 132 px JP text width.
- Inline text means a longer line shifts every later byte: `tools/scn.py rebuild()` re-lays the file (ops in
  address order, gaps verbatim), relocates every address operand and every data-table u16 that points at a
  moved block, and `tests/test_extract.py::test_rebuild_relocates` proves the result still walks cleanly.
- Sizes: largest SCN 12,923 bytes (25TOU). Load slots (measured from RAM in phase 5): area 0x80168000,
  map 0x8016a000, 99CMN 0x8016c000, event 0x8016d000, each file copied whole to its slot; sizes were never
  proven to have room to grow, which is why the marker build keeps every SCN file at its own length
  (`tools/insert.py`, phase 5).

## Insertion (phase 5, `tools/insert.py`, `tests/test_insert.py`)
- English is written as **ASCII bytes**: the field/message renderer draws them at 8 px/char (docs/re/font.md);
  a message page wraps by itself (28 chars in a standard box, measured).
- A message op is `3b 02 <text> 00`. Two modes:
  - **marker / in place** (the marker build, `build.py --marker`): the text is cut or space-padded to the op's
    original payload length, so no file changes size and no pointer moves.
  - **relocate** (the English insert, `relocate=True`): the op may grow; `scn.rebuild()` relocates every address
    operand and the u16 data tables that point at moved blocks. The build then re-walks the file and falls back
    to in-place when a new walk error appears. Growing files was **not** safe at phase 5: with relocation every
    SCN file at once the intro hung on "Now Loading" (a pointer form the codec misses), so a whole-file
    relocation needs that walk gate plus an in-game tour before it can be trusted.
- **Text that has no message op** (choice-option lists, place-name banners like `\x18港町オールバイン`) is a data
  run referenced by tables the codec does not relocate, and its leading control byte matters: the marker build
  leaves those runs alone (`DATA_RUNS = 0`) and reports them. Three of the phase-4 "strings" are not text at
  all: e.g. `02OLB:159` is the op `01 2024` plus the jump `06 018a`; a file scan for kana still matches it, and
  writing there hangs the intro. `insert.scn_insert()` skips any entry whose bytes overlap a walked op block
  unless it is a message payload.
- MES (VIS captions) and SMX (item/skill pools) have fixed offsets, so their strings keep their byte length.
  MES text cannot be ASCII at all until the VIS renderer is patched (docs/re/font.md).

## English insert (phase 7, `tools/insert.py`)  **verified by disassembly; in-game: see status**
- **No bytecode moves.** Op 3b (handler 0x8002d460) reads its string with 0x8002c33c: type byte 2 = inline,
  any other type = a value (0x8002c194: type 0 + u16 literal) turned into a pointer by 0x8002bb14
  (0x80168000 + address). So `3b 00 lo hi` (4 bytes) prints a string stored anywhere in the loaded slots.
- Per file (`scn_place`): each unit's English is laid out in pages (28/27 chars, 4 lines, `\f` between pages,
  the page line carried over units whose JP ends mid-page with `\n`) and given to its first message op.
  Contiguous message ops merge into a **run**; a run is rewritten as `3b 02 text 00` + `06 <run end>` when the
  text fits, else `3b 00 <addr>` + `06 <run end>`; the rest of the run is zeroed and becomes free space. Strings
  go into free space (best fit) or the file tail up to the slot size (`SLOT_CAP`; an area with no map script
  may run into slot 1, as 25TOU does). A run breaks where an op start is a jump target; an op whose payload
  start is held as an address (u16 in gap data, operands of walked ops, other files' addresses into 99CMN)
  keeps its JP size (English cut) - 15 lines, all gap-scan noise on inspection (polish list).
- **Message buffer:** op 3b *appends* the string (0x800545c8 -> strcpy) to a 512-byte buffer at 0x80090348
  (pointer at 0x80088c9c); ops 37/38/39 call 0x80054f8c, which renders it page by page and resets the pointer.
  The original intro never holds more than ~40 bytes there (`tools/debug/msgbuf.lua`).
- Choices: op 7d `b var value(table)`; table = x, y, w, h (u16, x + w = 280 on every JP table) + NUL-separated
  options + an empty one. The English table (w = 8 px a char + 16, right edge kept) goes into free space and
  the 7d's address operand is repointed (`choices`).
- MES: u16 at 0 = page table offset (always 4), u16 at 2 = directive table; both tables hold u16 offsets into the
  NUL-separated pool (directive pointers may point 1 byte into a `\x01V...` cue). `mes_insert` rebuilds the pool
  (speaker line from the glossary, balanced wrap at 62, centred when the JP centres) and remaps both tables.
- SMX: 0x50-byte records from 0x58; u16 name / description offsets at +0 / +2 into the pool. `smx_insert`
  rebuilds the pool and remaps them. Field menu description box (issue #6): `0x8002b958` copies the description
  to 0x80089c50 in **2-byte (SJIS) steps**, turning `\n` (seen only at an even offset) into full-width-space
  padding up to width*2 = 36 bytes, `\f` into one full-width space, and dropping an odd last byte; `0x800572fc`
  then cuts at byte 36 and draws the rest as line 2. So `insert.desc_even` pads each line before a `\n` and the
  whole string to even length, and English `\f` becomes `\n`. The shop box draws the string whole (no cut).
  RAM (issue #8): 0x8002a930 loads ITEM to 0x8009b870, KIES to 0x8009a570, SHINOBU to 0x8009ab50 (pointers at
  0x800945e8/d8/dc), fixed and packed: the battle slot ends at KIES, enemy data (pointer table 0x8007f74c) starts
  at 0x8009f770. A longer file loses its tail (v1.8: Red Crystal's description read "Once the core ofEM", the item
  menu froze on Claw Lapis). `smx.asm` moves SHINOBU to 0x8009ab78; `insert.SMX_SLOT` = the sizes, gated.
- EXE labels: the same string can sit in two places (強さ at 0x78c0c **and** 0x78dec); both are extracted and
  written, and the field menu in the marker build still showed Japanese, so at least one more copy (or an image)
  feeds the menu - check with `jp_left.py` and the phase-8 tour.

## 2. Visual-scene text: VIS.MPS/*.MES (23 files, largest 2,347 bytes)  **verified**
u16 table at 0: [0] = 4 (header), then growing absolute offsets of the first string of each page; the strings
themselves start at the first of those offsets and are NUL-separated **lines**. Inside a line 0x0d is a line
break and the lines are centred with full-width spaces (8140). The first line of a page is the speaker
(`シノブ\r「...」\r`). Directives share the pool: a line starting 0x01/0x02 + an id (`\x01V13010`, `\x02`) is a
voice/sound cue, not text (no Japanese in it, so the extractor skips it). 374 captions in `script/mes/`.

## 3. Item / skill tables: SYS.MPS/*.SMX (2 files with text)  **verified**
`ITEM.SMX` (15,753 B), `KIES.SMX` (1,495), `SHINOBU.SMX` (3,357). Fixed records holding u16 offsets into a
NUL-separated pool at the end (ITEM pool starts 0x28eb with `Ｄｕｍｍｙ`); record size/other fields still guess.
The pool also holds resource names (`d\_sho_va3.bca`), which the extractor skips. 296 strings in `script/smx/`.

## 4. EXE strings (SLPS_010.30)  **verified**
- file 0x800-0x17e0 (RAM 0x80010000-): menus, status labels, save/load/memory-card messages, option labels
  (`ステレオ　　モノラル`, `遅い　普通　速い`), battle results, learned-technique lines, shop (`買う`/`売る`).
- file 0x78c0c-0x79030: 2-4 byte fixed-slot labels (記録 設定 魔法 装備 道具 強さ, 攻撃 防御 魔法 剣技 撤退,
  買う 売る, セーブ ロード, status names 痺 眠 黙 禁 …). English must fit the slot or the strings move
  (lui/addiu refs, find with `disasm.py xref`).
- The region between the two ranges is code and tables; segment-level roundtrip filtering leaves 112 labels.
- Quirk: the 記録 menu label is stored as `8b 4c e6 5d` = 記 **訃** in cp932 where 記録 is meant - the disc's
  own bytes; the English ("Save") removes the question.

## Free space
- Disc: files can grow on rebuild (mkpsxiso relayout) if the game finds them by name (guess, `archives.md`).
- EXE: t_addr 0x80010000, t_size 0x79000 (ends 0x80089000); BSS/heap above, stack top 0x801fff00. No free
  RAM region proven yet. Candidates for moved strings: grow the EXE (if the region after 0x80089000 is unused
  BSS; check in phase 5 with a RAM watch) or put text in the data files themselves.
- SCN/MES/SMX: rebuilt whole by our tools, so they grow freely up to the game's load buffer (size unknown).

## Not found as text
- Boot prologue on red (`はるか昔 この...`, frames ~1500-2400): no SJIS match in any file. **guess:** part of
  LOGO.STR FMV. Confirm in phase 5 (jPSXdec decode; running its jar here needs the user's permission rule).

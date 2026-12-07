# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **v1.9 published 2026-12-08 (user asked), issue #8:** release
  [v1.9](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.9), notes credit the
  reporter (@luffymib). Gates: 48 tests, lint 0, extract 12,050 / 0 problems, smoke ok, fresh tour 175/175
  (27 changed sheets re-verdicted `chunk_53e3664e8965_000/001.tsv`, all ok), visual 180/180, story 12/12. Patch
  SHA-1 `10f4b00e7526a5f885aa30053973777b797bab96`; patched .bin size 387,404,976 CRC32 `dc8d20bd` SHA-1
  `f2ef4eecd6b32b0471a75cb1257d1fa656ee3cf9`. Replied on #8. battle_boss ST row blank: same on the JP disc
  (`work/qa/st_jp/proof.png`), not a bug. Chest line with a name checked: new scene
  `item_get_name` (99CMN 0x4bc0, longest name "(Conqueror Vambrace) found." one line, proof `work/qa/i8_chest18`;
  Sword of Damocles `i8_chest`); next tour needs its verdict. Was open: tour `item_get` shows " found." without a name.
- **Issue #8 (2026-12-08, fixed in v1.9):** (1) item menu froze on Claw Lapis (page 6/7) and Red Crystal's
  description read "Once the core ofEM": ITEM.SMX loads into a fixed 0x3f00-byte RAM buffer and the English was
  0x4079; enemy data overwrote the tail (proven on the reporter's DuckStation state, `work/issue6/ram.py`). KIES
  (0x617 in 0x5e0) also lost its last names to SHINOBU's load. Fix (D20): `smx_insert` shares identical/suffix
  strings, `tools/asm/smx.asm` moves SHINOBU to 0x8009ab78, 64 ITEM descriptions tightened; gate fails an SMX
  past `insert.SMX_SLOT` (ITEM now 0x3ef5, 11 B spare). Proof: cold boot + battle_boss RAM dump, all three
  tables intact (`work/issue8/ramcheck.py`). (2) chest "(Moonlit Dried Fish) obtained." wrapped mid-word: 99CMN
  " obtained." -> " found." (not seen in emulator). (3) equip box cursor cut the 17th char, 18th past the frame:
  window + cursor widened (menus.asm), proof `work/qa/i8_equip2` (18-char QA name), `i8_list`. Later comments
  (saves 3/4: Sword of Damocles chest/equip, Shinobu Item1 page 5 freeze) are the same bugs: in save 4 RAM items
  109-124 (Wing Lapis..Shinobu's Armor, Knight's Cloak) have descriptions at 0x3f11+, past the slot
  (`work/issue8/save4.py`). 48 tests, lint
  0, smoke ok. Next release needs a fresh tour (descriptions, equip page re-shot); Claw Lapis menu not reached
  in the emulator (no save with it in PCSX).
- **v1.8 published 2026-12-07 (user asked), issue #6 follow-up:** release
  [v1.8](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.8), notes credit the
  reporter (@luffymib). Gates: 48 tests, lint 0, extract 12,050 / 0 problems, smoke ok, fresh tour 175/175
  (1 new sheet `hik_miner`, verdict `i6b_000.tsv` ok), visual 180/180, story 12/12. Patch SHA-1
  `9f8bbfe3af158dbaa76de2b8153a07b7912a44ed`; patched .bin size 387,407,328 CRC32 `4ef43eb8` SHA-1
  `20b440dd9c37298eae31c1fe2277185d3daee28b`. Replied on #6.
- **Issue #6 follow-up (2026-12-07, fixed in v1.8):** the 09HIK old miner's first page ("You folks came
  from outside...") showed twice in one talk (reporter's video). Cause: the JP unit holds a display op `37` after
  line 1 (its own page, key wait); the EN had one page, given to display group 1, so the 2nd `37` showed it again.
  Only 2 units have more JP displays than EN pages (09HIK01A:2e, 28KDI:100b). Fix: `en` may carry `\f` (SCN
  only; `insert.unit_text` flows each page; lint allows it), both units broken where the JP pauses; insert now
  notes any unit with more displays than pages (fails `insert.py check`). Scene `hik_miner` (scenes.lua) runs his
  talk; proof `work/qa/i6b_fix` vs `i6b_en` (bug) / `i6b_jp`. 28KDI not seen in the emulator. 48 tests, lint 0.
  Released in v1.8.
- **v1.7 published 2026-12-06 (user asked), issue #6:** release
  [v1.7](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.7) with
  `KuroNoKen_EN_v1.7.zip` (5,531,136 B, SHA-1 `0faa86d5..`). Gates: 48 tests, lint 0 errors, extract 12,050 / 0
  problems, smoke ok, fresh tour 174/174 (no sheet changed since its verdict: no tour scene shows a changed
  description), visual 179/179, story 12/12. Patch SHA-1 `467ffe4b8997be647155d7c54a16a3d24dcaf032`; patched .bin
  CRC32 `7b63555a` SHA-1 `e0fa351787bf7572c86efb9e87689b722afd1f73`. Issue #6 follow-up comment (old miner in
  09HIK "loops"): EN script logic = JP (story once via flag 0x1c2, then the yes/no nibble question every talk,
  checked in both builds); asked the reporter which part repeats. Their DuckStation state's RAM: `work/issue6/ram.py`.
- **Issue #6 (2026-12-06, fixed in v1.7):** field-menu item descriptions garbled on line 2 / last char
  lost (Silver Bell, Silver Blade, Breastplate, Gold Armor, Leather Gloves). Cause: the menu reads descriptions
  in 2-byte steps (docs/re/text.md SMX): an odd-offset `\n` went unseen, the 36-byte cut fell mid-line 2 and the
  tail overprinted it; an odd length dropped the final `.`. Fix: `insert.desc_even` (space to even length per
  line + whole string) and description `\f` -> `\n`; no EXE change (an always-draw-whole patch was tried and
  dropped: it breaks even-offset breaks). Proofs `work/qa/i6_{qa6,qa6b,qa6c,shop}/proof.png` (QA builds, Herb
  carrying those texts; menu + shop). 48 tests, lint 0. Next release needs a fresh tour (descriptions re-shot).

- **v1.6 published 2026-12-06 (user asked), issues #4 + #5:** release
  [v1.6](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.6) with
  `KuroNoKen_EN_v1.6.zip` (5,530,848 B, SHA-1 `6917ea5b..`). Gates: 47 tests, lint 0 errors, extract 12,050 / 0
  problems, smoke ok, fresh cold-boot tour (179 sheets: 3 new, 24 re-shot), visual gate 179/179 (`i45_000.tsv`,
  `i45_001.tsv`; its 2 cosmetic one-word-last-line notes, book_title + statue_mage, passed in `i45_lead.tsv` under
  the STUB = 6 rule), story 12/12 (no `en` text changed), polish 0 unticked. Patch `KuroNoKen_EN_v1.6.xdelta`
  SHA-1 `4d7f6855eeb0c1e6a7e46a443b888721ff0e22d6`; patched .bin size 387,407,328 CRC32 `5fc108b2` SHA-1
  `5851a86ff9916b3c6a7b3b8ab6745ba134cfb1a2`.
- **Issues #4 + #5 (2026-12-06, fixed in v1.6):** three insert bugs, all in `tools/insert.py`.
  *#4 Mage (15MKR01B:1635)*: a label op kept at its JP byte length was space padded AFTER its `\n`
  (`Mage\n    `), so the next line started 4 cells in and the game hard-wrapped it mid-word. `pad()` now puts the
  spaces before trailing `\n`/`\f`; 3 sites changed (this one, 05SKS04 + 27KKI01 `Caius`).
  *#4 Vii (26KKR02A:3c1+3d4)*: the JP continues one line across two ops (`「その通り・・・` + `　剣士カイエスよ、`),
  and `flow()` started the 2nd unit at column 0 -> a 39-char line. `flow()`/`unit_text()` now carry the column,
  only into the op directly after (every non-adjacent case is a choice prompt or banner: the box closes). That was
  the only such pair in the script. *#5*: SMX descriptions had no line breaks; the renderer wraps only at ~32
  chars, past the 22-char shop box. `smx_insert` now wraps a description at 22 with `\n` (`batches.wrap`, the lint's
  own rule; entries with their own JP escapes are kept as written). Built SCN diff vs before: exactly those 4
  strings; all 750 SMX strings fit 22 x 2. Tests: 3 new in `test_english_build.py`. New tour scenes
  `statue_mage` (warp.lua got a `loop` override: 15MKR's idle loop body is 0x50 bytes), `cave_vii`, `shop_desc`.
  Proofs: `work/qa/i45/{statue_mage,cave_vii}/proof.png`, `work/qa/i5_shop/shop_desc/proof.png` (QA build with the
  chestguard text on Herb). Next release needs a fresh tour + verdicts for the 3 new scenes.

- **v1.5 published 2026-12-05 (user asked), issue #3:** both reported items fixed (mechanisms in the two bullets
  below). Release [v1.5](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.5) with
  `KuroNoKen_EN_v1.5.zip` (5,492,281 B, SHA-1 `fd4a54ad..`). Gates on this build: 44 tests, lint 0 errors, extract
  12,050 strings / 0 problems, smoke ok, fresh cold-boot tour 171/171 proofs (2 new scenes `bar_caius`/`bar_girl`),
  visual gate 176/176 (both new sheets verdicted `i5_000.tsv`; nothing else changed), story 12/12 (c01 + c04
  re-checked after the text change, `i5_recheck.tsv`), polish 0 unticked, patch re-applied = build. Patch
  `KuroNoKen_EN_v1.5.xdelta` SHA-1 `239c8824dd8814c3331509bab9b48033566a009b`; patched .bin size 387,404,976 CRC32
  `ad635064` SHA-1 `df2bf603213d90dd16c9b843376bf0b27ae1ccfd`. Still owed (not a release gate): an in-game shot of
  the fixed victory banner.

- **Issue #3 (2026-12-05, fixed; not released):** the bar's Caius label read "Caius / Girl" and the girl's own
  label was blank. Cause: `batches.units()` treated a label as continuous with the next line when only 4 bytes
  separated them, so 06BLK02B:395 `カイエス\n` (its block ends in `04`) and :3a3 `娘\n` became ONE unit; the
  translator wrote "Caius / Girl" into 395 and 3a3 stayed a `box` entry, so the game drew the merged line for
  Caius and nothing for the girl. Fix: a label closes its own box when an op (the `04` return) sits between it and
  the next line (`tools/batches.py units`, test `test_label_blocks_split_at_a_return_but_keep_a_two_line_label`);
  adjacent labels (no op between, 06BLK02E:93f+94c = name + role) stay one two-line unit, as before. Text:
  395 `Caius`, 3a3 `Girl` (glossary speaker label). Verified cold-ish with new scenes `bar_caius` (06BLK02B 0x5310
  -> label block 0x538f + the line) and `bar_girl` (0x50bf -> 0x53a1): `work/qa/i3b_caius/proof.png`,
  `i3b_girl/proof.png`; JP for comparison `work/qa/i3_orig/proof.png`, `i3_orig_girl/proof.png`. The reporter's
  DuckStation .sav cannot be loaded by PCSX-Redux (and the attached .mcd is past the fight), so the bar scene was
  reached with the debug tool instead. The tour now has 2 more scenes, so the next release needs a fresh tour +
  verdicts for them.
- **Issue #3, EXP spacing (2026-12-05, fixed; in-game shot still owed):** the victory banner read
  "Caiusis18pts of EXP gained." The EXE builds the line by strcat: `<name>` + 0x79000 `は ` + `<number>` + 0x16a4
  `pts の経験値を得た` (`0x8005d354`: strcat jal 0x80011f3c at file 0x4db58 / 0x4db68). Our 0x79000 was `is`
  (both spaces dropped), so name and number ran together. Now 0x79000 ` gained ` and 0x16a4 `pts of EXP.` ->
  "Caius gained 18pts of EXP." (the story re-check rejected "Caius is 18pts of EXP gained.": は is not a copula
  and 0x16a4 already carries the verb). `check_unit` allows a trailing space only when the JP has one. Verified in
  the built EXE: `" gained \x00"` packs at file 0x78ff8 with the code's lui/addiu rewritten to it (test
  `test_english_build.py::test_exp_suffix_keeps_the_space_on_both_sides`). Not seen on screen yet: the reachable
  QA fights at the new-game state either cannot be won (21KTI random encounter: enemies with 1782 HP, the party
  hits for ~300 - the fight never ends) or cannot be started from the idle loop (the 03YSK01A Zephudol fight).
  A victory shot needs a mid-game save or a stat cheat.
- **HP record layout corrected (2026-12-05):** battle actor records are u16 HP cur at +0x14, max +0x18, MP
  +0x1c/+0x20 (the old "u32 HP" note made `pin_hp.lua` pin garbage and the party died in every QA fight). The
  enemy of a 2-member party is slot 2 (0x80094828), not slot 3. `pin_hp.lua` now uses u16 and has `KILL` (zero the
  non-party records) for reaching a result screen.

- **v1.4 published 2026-12-05 (user asked), issue #2 follow-up:** both v1.3 reports fixed (mechanism below).
  Release [v1.4](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.4) with
  `KuroNoKen_EN_v1.4.zip` (5,492,267 B, SHA-1 `5c9e0638..`). Release gates on this build: 41 tests, lint 0 errors,
  extract 12,050 strings / 0 problems, smoke ok, tour 169/169 proofs (cold boot; the tour ran on `81d97094` before
  the last 6 px banner-inset tweak, then only `banner_entry` was re-shot - `qa_gate init` reported 1 sheet changed,
  all others byte-identical), visual gate 174/174 (new verdicts `v1.4_book_banner.tsv`, banner_entry re-verdicted
  after the tweak), story 12/12, polish 0 unticked, patch re-applied = build. Patch `KuroNoKen_EN_v1.4.xdelta`
  SHA-1 `399322af66007b400ba7462426e979e6907db1a7`; patched .bin size 387,404,976 CRC32 `5abfdda1` SHA-1
  `4fdeab0baacda0dc3cf88e028717acaf9c64f680`.
- **Issue #2 v1.3 follow-up detail (2026-12-05):** the reporter's second look at v1.3 found wrapped
  book titles one char left (the "empress" that looked like a typo was a clipped `E`) and low in the box, plus
  every area-name banner left of centre. Causes and fixes (D18):
  *Books*: the D17 `\n` hook jumped into the `\f` centre path, but v0 at that point is the 0x66 it compared, not
  `wrap/2`, so x = 102 - width/2 (about -10 px: the first char of each wrapped line was clipped) and y =
  height/2 - 6 (a 2-3-line title sat in the middle). `tools/asm/msgwin.asm` now sets x = y = 0 (the box's text
  origin, the state a `37` leaves) and returns; the 5 instructions sit in the padding after the `jr ra` at
  0x800691e4 (6 nops, no branch target), allowed range `599ec-599ff` in `data/exe_allowed.txt`. Test
  `test_asm.py::test_msgwin_wrapped_line_starts_at_the_box_origin` (unicorn, exact PC). Verified cold boot:
  `work/qa/i4w` = "The Conqueror and the / Empress'" at the box top with the leading `'` and the `E` intact (scene
  `book_title`, 06BLK00A 0x880 + `39`), where v1.3 drew "mpress'" at x -10.
  *Banners*: the x was not inherited from the previous message (the v1.3 note was wrong): `ff 06` clears x/y, and
  the name's JP `\x` lead is a centring offset for the old 144 px plate (`\x20` for 8 full-width chars, i.e.
  66 - 6n = centring inside the plate less its 6 px inset). `insert.banner_lead` recomputes it as
  `(272 - 12 - 8*chars)/2` for the 272 px plate (one line, 28-char lint cap), so names now centre without an EXE
  change. Test
  `test_insert.py::test_banner_lead_is_recentred_for_the_wider_plate`. Verified cold boot with the real area-entry
  block: `work/qa/i4y` (scene `banner_entry`, 06BLK 0x1db -> 99CMN 0x4012) shows "Balkrutha, the Capital" centred
  within 2 px in the plate. Both new scenes added to `tools/debug/scenes.lua` for the tour.
  `insert: 6816 strings, 5905 message ops relocated, 0 problems`, gate ok, 41 tests + lint 0 errors.
- **v1.3 published 2026-12-03 (user asked), issue #2:** both halves fixed (mechanisms in the two bullets below).
  Release [v1.3](https://github.com/mtlgames/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.3) with
  `KuroNoKen_EN_v1.3.zip` (5,492,033 B, SHA-1 `fa19fa5a..`). Release gates on this build: 39 tests, lint 0 errors, extract 12,050 strings / 0 problems, smoke ok, tour
  167/167 proofs, visual gate 172/172 (26 new verdicts: `c23_000/001/002.tsv`; the two new QA scenes `banner_blk`
  and `book_blk` were re-shot after the first tour missed their boxes), story 12/12 (c08 re-checked after the two
  banner renames: `work/qa/story/verdicts/c08_recheck13.tsv`), polish 0 unticked, patch re-applied = build.
  Zip `KuroNoKen_EN_v1.3.zip` (5,492,033 B, SHA-1 `fa19fa5a..`) holds patch + README.txt only; patch
  `KuroNoKen_EN_v1.3.xdelta` SHA-1 `09cc216664abbd5925951f17c8c1de3d01a1d9cb`; patched .bin size 387,404,976
  CRC32 `fcca37d3` SHA-1 `e9cf1c1612850e83bd35daabc32942d97bacfda6`. Minor (visual QA ok): a banner's text x is
  inherited from the previous message, so a long name can sit right-of-centre in the plate. (Causes wrong - see
  the 2026-12-05 bullet/D18: the x came from the banner's own `\x` lead; fixed in the tree.)
- **Issue #2, the library books (2026-12-03, fixed):** two symptoms, one mechanism each.
  *Loop / lost page*: the JP appends one text line per `3b` and puts a display op (`37`/`39`) between groups, so
  each display carries one screen of text. `insert.scn_place` gave the whole unit to its first `3b`, so the next
  display ran on an empty buffer: page 2 of a book never reached the screen and the flow ran on into the next
  block (a3, `06BLK00A:360` = 2 pages in 5 ops / 2 display groups). Fix: the unit's English is split at its page
  breaks and page i goes to the first op of display group i (a group = message ops with no `0x37/0x38/0x39`
  between them), falling back to in-box paging when there are more pages than displays (370 units rely on that);
  test `test_insert.py::test_multipage_unit_splits_at_its_display_ops`.
  *Alignment*: the renderer sets a message's x from the width of its first line and, when that line ends in `\n`,
  returns without setting x at all (0x800547ec), so a wrapped message inherits the previous message's x (`a4`: the
  3-line book title drew at x 111 instead of 44). Fix: `tools/asm/msgwin.asm` sends `\n` down the `\f` path, so x
  comes from the window's own wrap width = the box's text origin, which is where the JP's boxes sit. Every
  wrapped field message moves ~2 px left (x 2 -> 0); single-line messages (banners, item pickups) unchanged.
  Verified on a cold boot with the new `book_blk` scene (loads 06blk00a into slot 0x5000 and jumps to 06BLK00A
  0x535e): `work/qa/b5` = page 1 (4 lines), then page 2 (3 lines), both at the box origin; the JP original for
  comparison is `work/qa/b2` (two boxes, line 1 then lines 2-5). Build `build/kuro_en.bin` SHA-1 `e9cf1c16..`,
  CRC32 `fcca37d3` (the file is 4,704 bytes shorter: page splits let text stay inline in 06BLK00A and others).
  Minor (visual QA ok, cosmetic): a banner's text x is still inherited from the previous message, so a long name
  can sit right-of-centre in the 272 px plate (`banner_blk`: starts x 112, ~88 px of empty plate at the left;
  the JPEG-real banner `work/qa/i3b` starts x 50). Fixing it means either a per-banner `\x` value or making the
  `ff 06` banner display centre like `39`; not done for v1.3. (Superseded 2026-12-05: no inheritance - the JP
  `\x` lead is a JP-plate offset; insert now recomputes it, D18.)
- **Issue #2, the area-name plate (2026-12-03):** the small purple banner an area entry shows drew the
  English past its frame ("Balkrutha, the Capit / al" cut, "Balkrutha Castle" with "le" outside). Cause: the
  window is table entry 2 at 0x80080270 (style 2 set by 99CMN 0x4012 -> 0x4789 = `ff 08 2`), 20 bytes of u16
  `x,y,w,h,?,?,wrap,lines`: JP x 88 w 144 fits 9 full-width chars = 108 px, which is only **14** English chars at
  8 px, and 16 of the 30 `banner` units are longer (13SLP 30, 14YMM 30, 27KKI 24, 28KDI 23, 06BLK 23, ...).
  Fixed in the engine, not the text (D4): new `tools/asm/plate.asm` sets x 24 y 24 w 272 h 24 wrap 28 (range
  added to `data/exe_allowed.txt`), so 28 chars fit on one line; only 13SLP and 14YMM were over 28 and now read
  "Sleeping Princess Cave" / "Path to the Frontier" (glossary rows updated; lint `banner` cap 30 -> 28, hard,
  because the renderer centres from the first line and a wrapped banner keeps the previous x). Verified cold boot
  (the window table lives in RAM, so a savestate keeps the old geometry): `work/qa/i3a` = 28-char ruler at `\x20`,
  `work/qa/i3b` = the real Balkrutha banner. Banners are only reachable through the area entry block (06BLK 0x122
  for district 2 -> VIS 6 -> `7b #1db`), so the quick repro is `RUN=0x1db` with `tools/debug/warp.lua`.
  Build after the fix: `build/kuro_en.bin` SHA-1 `e9cf1c16..` CRC32 `fcca37d3`, smoke ok, 38 tests + lint 0 errors.
  The published v1.2 zip no longer matches the tree: the plate change is in every area banner, so the next release
  (v1.3) needs a fresh cold-boot tour base (`tour.py` does that itself; never `--keep-base`) plus the visual gate.
- **v1.2 published 2026-12-03 (user asked), issue #1:** the five BSX battle-talk replies with no voice tag are
  English (`script/bsx/`, 3 fights), `extract.bsx_untagged` + the coverage gate cover the form, and `insert.bsx_insert`
  / `gate.py` rewrite and allow it. Release gates all re-run on this build: 38 tests, lint 0 errors, extract 12,050 / 0
  problems, smoke ok, full tour 165/165 proofs then 170/170 sheets re-verdicted (25 sheets differed by tour timing),
  story 12/12 (c09 + c12 re-reviewed: ok, minors listed in `work/qa/story/verdicts/recheck_v1.2_2026-12-03.tsv`),
  polish 0 unticked, patch re-applied = build. Zip `KuroNoKen_EN_v1.2.zip` (5,495,509 B, SHA-1 `bdb10fb2..`), patch
  `KuroNoKen_EN_v1.2.xdelta` SHA-1 `0b0c28ed05a15b3536bcd3867d23e6b8e5150fdb`, patched .bin size 387409680 CRC32
  `b794e041` SHA-1 `90a1d69a637cc67490be97355db3f8ec7f67e6f9`. The v1.2 .bin differs from v1.1 (`bfd4d6df..`) only
  in BSX record bytes (645 bytes, 25 runs), so `BOD.STR` is still the v1.1 re-encode and the patch stays small.
  **Still owed: an in-game shot of the D010_X10 0xaf0 box** — the fight is started from 03YSK01A (map 0x2000,
  event table entry 0x23a9 / the `0x3d 32` + `7f d\d010_x10` block at 0x242f); warping straight into it
  (`SCENE='03ysk_0' RUN=0x242f`) changes the map to the battle field but the fight never starts, so the zone/door
  trigger still has to be found. The lines themselves passed the c12 story review.

- **Issue #1 fix, session detail (2026-12-03):** the reported box (`シノブ / 「・・・？」` after the Zephudol fight) is a
  BSX record a `03` op reaches **directly**, with no `01 B<id>` voice tag; the tag walk never extracted those. 5
  exist in the whole disc (C021_X10 0xb83, D010_X10 0x9b3/0xaf0/0xbba, D060_S21 0xf84), all punctuation-only
  replies. Tests: `test_extract.py::test_bsx_untagged_talk_is_extracted`,
  `test_insert.py::test_bsx_insert_rewrites_untagged_records`.

- **Published 2026-11-02 (user asked):** repo made public, description set to the game title, release
  [v1.0](https://github.com/minhnhattonthat/kuro-no-ken-blade-of-the-darkness-en/releases/tag/v1.0) with
  `KuroNoKen_EN_v1.0.zip` (SHA-1 `c30d5283..`, patch `c75e1c27..`). Next: player bug reports (`gh issue list --label bug`).
- **v1.1 published 2026-11-02 (user asked):** English font -> Terminus 6x12 bold everywhere (D15), white ink +
  black shadow, VIS caption descenders unclipped, battle chosen-command tab widened. release.py full tour: 70
  changed sheets re-verdicted (`work/qa/v8/verdicts/c18_*.tsv`), 170/170 + 12 story ok. Zip `KuroNoKen_EN_v1.1.zip`
  SHA-1 `377a88e8..`, patch `1fe06fc8..`, patched .bin `bfd4d6df..`. Minor (QA ok): status/equip labels sit ~1 px
  from the value after them; palman_label line 1 wraps one word early.

- **Session check 2026-11-02 at HEAD `e1bf318`, nothing to do (release unchanged):** zip SHA-1 `c30d5283..` and
  `build/kuro_en.bin` `6adb9374..` still match; last source change `43e5edd` predates the release cut. Earlier
  check at `71d8d5c`: independent re-verify from the zip itself — `release/KuroNoKen_EN_v1.0.zip` SHA-1 `c30d5283..` lists only `KuroNoKen_EN_v1.0.xdelta`
  (SHA-1 `c75e1c27..`) + `README.txt`; `xdelta3 -d` of that patch against the pinned dump (SHA-1 `c25cc539..`)
  gives `6adb9374..` = `build/kuro_en.bin`; visual gate 168/168, story gate 12/12, `docs/polish.md` 0 unticked.
  No source changes, so the release gates were not re-cut. Not published (the user's call).
- **Phase 9 (release) complete and re-verified at HEAD `2ad9f36` (2026-11-02; no source changes since the AI op-4
  scene):** `tools/release.py 1.0 --force --no-tour` passed 36 tests, lint 0 errors, extract 12,045 strings / 262
  files / 0 problems, identity, archive gate, English build, smoke, EXE `jp_left --orig` 0 runs, visual gate 168/168
  (0 stale verdicts), story gate 12/12, polish 0 unticked, and re-applied the patch = build. `build/kuro_en.bin`
  SHA-1 `6adb93743cbf17f53ca181421713c6c238042197` (CRC32 56e68c0f); `release/KuroNoKen_EN_v1.0.zip` (5,494,817 B,
  SHA-1 `c30d528335ac4e4ddc6701193677ed9aff6d9d1a`) holds only `KuroNoKen_EN_v1.0.xdelta` (5,491,646 B, SHA-1
  `c75e1c27caad4db7187d147238b4176139e2690a`) + README.txt (2,929 B); independent extraction and `xdelta3 -d` of
  the zip's patch against the pinned dump gives `6adb9374..`. The zip SHA-1 changes per rebuild (timestamps); the
  patch SHA-1 is the stable one (earlier zips `42a67a51`, `9d610ee9`, `92f56c01`, `103ed844` were the same
  payload). An independent read-only look over 16 tour shots (status page, equip, shop, choice, battle banner,
  battle talk, VIS caption, save slots, field maps) found no overflow, garble or Japanese. Not published (the
  user's call). **Nothing is left to do but publish when the user asks: don't re-run the release gates unless
  source changes.**
- **AI op 4, the last unseen battle-talk line (2026-11-02):** new scene `battle_talk_ko` shows the KO branch:
  `Zephudol / "Heh, how's the Ravenous Storm taste?"` (C021_X10 AI op-4 record 0x860, talk op 4 → entry 0 0x874 →
  record 0x94e/B06020). The op-4 handler 0x8003cae4 passes when actor 0 (`0x800945f0`, u16 HP at +0x14) is at 0 and
  gp+0xc31 (`0x80088f0d`) is 1, then zeroes gp+0xcb0 and calls the talk interpreter — `tools/debug/ai_probe.lua` logs
  the AI record at frame 1379 and the interpreter call (`04 02 74 08`, cb0 0). The old note that this needs a fight
  Kaies is in was wrong: the fight's two live party records are max 240 and 192 HP and the 240 one is pinned at 0.
  Proof `work/qa/talkko4/proof.png`, tour shot + verdict `work/qa/v8/verdicts/c17_000.tsv` ok; `docs/re/scenes.md`
  updated. `tools/debug/ai_probe.lua` is the promoted probe (AI records, talk calls, op 0/3/4 handler entries).
- **Battle talk, party branch (2026-11-02):** the talk sub-interpreter's op lengths were read off its dispatcher
  (`03` = 4 bytes, `05` = 2, `06` = 3), which dissolves the old "second reader" question: the `02 …` groups are just
  the talk streams handed to AI ops 0/3/4, not a separate condition table (`docs/re/scenes.md` §Talk refs). New scene
  `battle_talk_party` (same Zephudol fight; holds h[0x8008905e]=0 and h[0x800890b8]=5, the AI op-0 gate) shows the
  party line in the right-hand window slot: `Caius / "Looks like we can't escape..."` (record B00000); with
  h[0x8008905e]=1 it shows `Shinobu / "We can't escape?!"` (entry 2), confirming the op-4 index formula. All 337 BSX
  talk records carry a `03` ref (0 without), so none is left Japanese. Proofs `work/qa/talkparty{,2}/`; tour 163/163
  (162 shots byte-identical to the last release tour, only `battle_talk_party` new), verdict
  `work/qa/v8/verdicts/c16_000.tsv` ok.
- **Release re-verified 2026-11-02 at HEAD 0908d2f:** `tools/build.py` reproduces sha1 6adb9374..; the zip
  (sha1 72aaba28..) holds patch + README.txt only; its patch (c75e1c27..) applied to the pinned dump gives 6adb9374..;
  README names dump + patched hashes; visual gate 166/166, story gate 12/12, polish.md 0 unticked. Unpublished
  (the user's call). (Earlier release verifications: git history.)

- **Phase:** 9 (release) done 2026-11-02, **re-cut after the AI op-4 scene** (see the top bullet for the current
  zip hashes): `tools/release.py 1.0 --force` (full tour 164/164 ok), then `--no-tour` after the new shot's verdict:
  36 tests, lint 0 errors, roundtrip, identity, English build, smoke, visual gate 168/168, story gate 12/12.
  Re-applied patch = build sha1 6adb93743cbf17f53ca181421713c6c238042197, CRC32 56e68c0f. Patch sha1
  c75e1c27caad4db7187d147238b4176139e2690a is stable across re-cuts. Not published (the user's call); phase is
  complete.
- **Battle talk seen in-game (2026-11-02):** decoded (`docs/re/scenes.md` §BSX battle talk: AI records `fb fa <op>`,
  talk sub-interpreter 0x8003c4a0); new tour scene `battle_talk` shows Zephudol's line page 1 (verdict
  `work/qa/v8/verdicts/talk_1.tsv`). Found + fixed: the page mark sits in column 25 of a page's 4th row; 5 records
  had a 25-char row there, `insert.bsx_text` now wraps that row at 24 (test-enforced). Other talk triggers (op 0
  party lines, op 4 "Kaies at 0 HP") not shown on screen; same box and wrap, so low risk.
  Done: polish.md all ticked; story pass 12/12 chapters
  (`qa_gate.py check work/qa/story/manifest.tsv work/qa/story/verdicts` exit 0; reports `work/qa/story/reports/`,
  incl. `recheck_2026-11-02.md`); **BSX battle talk** (124 lines, 17 files, `script/bsx/`, chapter c12) extracted,
  translated, inserted (`insert.bsx_insert`: refs `03 01|02|03 <u16>`); `tools/release.py` + `docs/README.template.txt`;
  `jp_left.py` on the EXE text ranges: 0 runs.
  Release tour 2026-11-02 (`work/qa/tour_release/`, 161 scenes ok) copied into `work/qa/v8/scenes`; 34 changed
  shots re-reviewed (verdicts `c14_*.tsv`); `palman_label` now loads its event script first (inject op 36) and
  shows the label (fixed a missing opening quote in 17DRL03A:626).
- **Release re-verified 2026-11-02 at HEAD 0908d2f:** `tools/build.py` reproduces sha1 6adb9374..; the zip
  (sha1 72aaba28..) holds patch + README.txt only; its patch (c75e1c27..) applied to the pinned dump gives 6adb9374..;
  README names dump + patched hashes; visual gate 166/166, story gate 12/12, polish.md 0 unticked. Unpublished
  (the user's call).
- **Next:** nothing required; v1.4 is published. Open: the minor translation notes from the c08 recheck (`15MKR02H:923`
  "theee" vs "reverentlyyy" at `15MKR02A:164/604`, `15MKR01B:82b`, `16MKI01C:25d/277`). Gates: `build.py` =
  `insert: 6816 strings, 5905 message ops relocated, 0 problems`; EXE romdiff gate (`data/exe_allowed.txt` =
  hooks/layout only; strings + pointers via the write journal, 139 writes; EXE sha1 pinned in build.py);
  `tools/gate.py` on every archive (see its docstring); `batches.py lint` 0 errors; `check.py` = 41 tests (incl.
  `tests/test_english_build.py`, a fresh English build in a temp tree) + lint.
- **Phase 7 review (2026-11-02) fixed:** check.py now gates the English build + full lint; archive gate
  `tools/gate.py` (unedited files identical, member lists, SCN walk/slot, MES/SMX/BSX bytes outside text +
  pointer slots, Japanese left beside no English); EXE writes journaled (`romdiff --writes`); `insert.py check`
  = English + gate (was marker, always exit 1); field `flow()` pulls a word down onto a stub last line (< 6 chars,
  same page breaks; 0 left, test-enforced), 19IRE36:111d laugh shortened (a 29-char word was hard-split).
- **BSX closed (2026-11-02):** the non-talk SJIS runs in BSX files are per-enemy AI action labels (1,983 runs, 124
  distinct strings in 274 files: 剣で攻撃, 自爆《禁止》, 同カイエス, enemy spell lists) plus the `CB 90` fill of unused
  action records (decodes as 斥, read as 4-byte records - not text). Proven never displayed: in a complete fight
  (`battle_boss`, which loads `D070_T10.BSX`, 721 bytes; enemy acted, party wiped) `tools/debug/slot_reads.lua` shows
  202 bytes read but never 0x129-0x15b (its labels 呼ぶ 0x147, 《相打ち》 0x14c), and `tools/debug/text_draws.lua`
  shows the text layout drew only its fixed UI set (19 calls: party name, HP/MP/ST, 6 commands, numbers, game-over
  banner), nothing from the slot - also in the marker build, which shows the ids of every other text source. The
  displayed names come from EXE/SMX/SCN; the labels stay Japanese (D14, `docs/re/scenes.md`).
  Battle talk itself was checked at byte level only (337 records in the built BSX files: all English, all referenced,
  every file <= 0x1400); no scene reaches a talk line yet. Tried 2026-11-02: the Zephudol story fight run directly
  (06BLK04 slot 1, `RUN=0x32ba` = file 0x12ba, `5f bac_07` + `7f c021_x10`; party HP pinned at 9999 so the fight
  lasts several rounds) - the fight runs but no talk line is drawn (`text_draws.lua`: 54 draws, none from the BSX
  slot), so the trigger is not battle start or a turn count. The BSX's own "condition table" in front of its
  `03 02 <offset>` refs (C021_X10: `02 9f 07` / `ff`-separated entries) turned out to be the AI ops' own talk
  streams, not a separate table (2026-11-02, docs/re/scenes.md §Talk refs; scene `battle_talk_party` shows one).
  A stale `work/states/base_kuro_en.sstate` (older build) hangs scenes ~frame 500: re-make it with the tour.
- **Phase 8 result:** tour `work/qa/tour11/` 155/155; visual-QA gate `qa_gate.py check work/qa/v8/manifest.tsv
  work/qa/v8/verdicts` exit 0 (159 shots: 155 scenes + `prologue_1..4`; brief `docs/visual-qa-brief.md`). Fixed in
  phase 8: battle name tab + status name ("Shinobu"), config options (coloured by JP byte range) + Text Speed highlight
  rects (0x80080d1c), VIS10 second caption loop ASCII-aware (`vis_ascii.asm`, max 62 columns: 63 wrapped the glyph
  upload past VRAM x 1024), credits + save prompts redrawn (`tools/gfx.py`, D13), **boot prologue FMV** in English
  (`tools/fmv.py`: BOD.STR, jPSXdec partial-replace, Java; in-game `work/qa/prologue/`). Graphics rows
  (`docs/re/graphics.md`): G1 credits English in VRAM during the ending warp (`work/qa/credits_vram/`; the screen
  shows a leftover field layer over them, also on the original), G2 + G4 English in-game, G3 logo kept (D5),
  G5 nothing legible. Game over = EXE banner "The party was wiped out." (fits). Party records 0x80094604 /
  0x80094720 (u32 HP cur, max, MP cur, max). Savestate VRAM: protobuf field 5 -> sub-field 3 (2 MB, first 1 MB =
  1024x512 16bpp).
- **Phase 8 not covered by a scene** (polish.md lines): status detail page, equip, save Overwrite, battle ailments,
  learn banner, area-entry banner. Probe: `tools/debug/win_calls.lua`.
- **Phase 7 so far:** SCN = `insert.scn_place` (runs of message ops: inline if it fits, else `3b 00 <addr>` +
  jump, text in freed bytes / file tail up to the slot; payloads a data u16 may point at keep an inline head +
  `3b 00 <rest>`), choice tables (op 7d) rebuilt and right-anchored for 8 px ASCII, MES/SMX pools rebuilt with
  their u16 tables remapped, EXE strings repacked in their two areas with every data word / lui+lo pointer
  rewritten (`exe_refs`). VIS fix: English caption pages overran the 0x6000-byte GPU packet buffer when skipped
  (field froze after VIS 0, no sprites); `vis_ascii.asm` defers past 0x4000 (docs/re/font.md). Bisect flags
  `build.py --only/--skip/--legacy/--keep-going/--no-grow/--out`. Full English build reaches the inn warp with
  English text and the YES/NO choice (`work/qa/bis_EN/`).
- **Phase 6 result:** every unit translated and merged into `script/` (`batches.py stats`: 6,682/6,682 incl. 1,282
  speaker labels; `check` OK on pilot + b001-b050). Every batch had a reviewer-agent pass, but its reports were
  not kept (`work/tl/reviews/` is empty), so those reviews can't be audited: the phase-9 story pass (every
  chapter, verdicts saved) is the auditable review and must cover the whole script. Repeated NPC lines unified.
  Glossary: D9 names, wave-1 decisions at its end. Batch work files (`work/tl/`) are gitignored; `script/` is
  the source of truth. Phase-6 review (2026-11-02) fixed: 3 『魔』 lines -> 'the demonic', 07CSL01A:aeb
  Yubaum-sama; the glossary check is now binding for every section (terms matched across ` / ` breaks, quoted
  『X』 needs 'X', kanji-compound / kana-verb false hits skipped, plurals ok), reviewed exceptions in
  `data/glossary_ok.tsv` (a test fails on a stale line).
- **Phase 6 tooling:** `tools/batches.py` (units, split, check, merge, fit, pairs, names, story, stats;
  `tests/test_batches.py`). Unit = one message **page** (D8): the English paragraph lives in the box's first entry,
  the other entries get status `box`; speaker-label ops (`カイエス\n`) are filled from glossary.md's Speaker labels
  table by `batches.py names` (1,282 filled). Forms: dlg (name label, 3 lines on page 1), cont (next page of the
  same speech), narration, vis, choice/banner (data runs, byte limit), item/desc/menu/sys. Box geometry 28/27 x 4,
  auto page; check = 3-page hard limit + stub-page warning. Pilot 02OLB01 (59 units) translated by the controller
  and merged; `docs/style-reference.md`, `docs/synopsis.md` (from a four-part read), glossary rebuilt (D9 spellings:
  Black Sword, Leib-Bern, Yubaum, Zephudol, Goetz), `docs/translator-brief.md`, `docs/reviewer-brief.md`.
  Batch files `work/tl/bNNN.tsv` / `.out.tsv` (gitignored work/), terms `build/terms_bNNN.txt`.
- **Phase 6 loop:** per batch `batches.py check bNNN` -> `pairs bNNN` -> reviewer (read-only, report saved to
  `work/tl/reviews/`) -> fix Critical/Important -> `merge bNNN`; Minors to `docs/polish.md`.
- **Phase 7 must do for the English insert:** box distribution in `insert.py` (wrap the box paragraph with
  `batches.pages`, spread the lines over the box's ops, empty ops for the rest; boxes are recomputed with
  `batches.units()`), MES captions = speaker line from JP label table + wrapped text (62, centred), SMX/EXE fit or
  relocate, data runs (choice/banner) in place. The pilot has not been seen in-game yet (D10).
  Also (D11): banner/choice/menu/item/sys text was written in full; the check warns where it exceeds the JP bytes or
  today's window (`batches.py check bNNN | grep warn`) - relocate/widen, else a flagged fit pass. Re-attach JP
  prefix bytes (`\x18` banners, `\x6` choice) and raw tab indents at insert. Desc units keep their JP `\n`/`\f`.
  Three units start with a speaker-label op (polish.md). The SCN relocation-of-every-file hang (phase 5) is the
  first blocker: 2,521 of 4,944 message/caption boxes need more bytes than their JP ops hold (wrapped lines + `\n`).
- **Done:**
  - Step 0: template, decisions D1-D7, dump pinned, PCSX-Redux + BIOS, hooks (see git history).
  - Phase 1: no earlier fan patch exists (PS1 or PC-98). Recon notes in `docs/re/` (index `README.md`):
    disc + PSMG/EM archives (verified, `tests/test_archives.py`), SCN bytecode interpreter + op 0x3b message +
    operand readers + escapes, MES and SMX formats, EXE string ranges, SYSTEM.FNT structure, PAD30 image format,
    static graphics sweep (472 images) with the graphics-text list G1-G5 in `docs/re/graphics.md`.
  - `mkpsxiso -y layout.xml` on the unedited dump already gives the pinned sha1 (phase 3 just wires it as a test).
  - Tools: `tools/mps.py`, `pad.py`, `re.py`, `sjstr.py`, `fnt.py` (draft). mkpsxiso/dumpsxiso 2.30 and armips
    0.11.0 in `tools/` (gitignored).
  - Phase 2: `tools/debug/` warp + tour (commands in AGENTS.md), notes `docs/re/scenes.md`, SCN disassembler
    `tools/scn.py` (+ `tests/test_scn.py`). Scenes: every area x every progress value its dispatcher tests
    (generated from `scenes_data.lua`), VIS 00-16, ending + credits, field menu + 6 sub-menus, item shop, inn,
    random / boss / event fight. Warp = play the intro from cold boot, then set var 3 (the game's own area
    change); tour saves `work/states/base_<cue>.sstate` at the intro's end and starts the other scenes there.
    Tour on the original disc: 150/150 proofs ok; sheets reviewed (menus, shop, inn, 3 fight types, VIS, END
    card all correct). Known limits (`docs/re/scenes.md`): area scenes use entrance 0, so some open on an empty
    corner (02OLB dock, 05SKS black); ending credits show tile garbage over their backdrops in the warp (check
    against a real ending before blaming the build).
  - Phase 3: `tools/build.py` (check dump, unpack once, copy tree to `work/build/tree`, `edit()` hook - empty -
    then mkpsxiso with the dump's layout; ~2 s). `tests/test_build.py`: repack of `work/orig/tree` = pinned sha1.
    Build smoke ok. LBA-shift test (SCN.MPS +16 sectors, every later file shifted): `tools/debug/cd_seeks.lua`
    shows all 122 seeks of boot + intro (XA, STR, MPS) follow the shift; warp tour on that disc 150/150 ok, proofs
    differ from the original tour only in animation/typing timing. So files may grow freely (`docs/re/archives.md`).
  - Phase 4: `tools/sctext.py` (cp932 + escape codec, byte-exact), `tools/scn.py` (walk with op-0x7b thread edges,
    `assemble`/`rebuild` with relocation of every address operand and of data-table u16s), `tools/extract.py`
    (`dump` writes `script/{scn,mes,smx}/*.json` + `script/exe.json`; `check` = roundtrip + coverage gate).
    **12,230 strings in 245 files** (11,916 after phase 5 removed non-text): scn 11,141 (7,300 walked, ~2,500 message ops found by file scan, ~1,200 kana
    runs for choice options/signs/banners), mes 374, smx 296, exe 112. Every entry roundtrips to its original bytes;
    no message op and no kana run is left unextracted (15 % of SCN bytes are data tables/padding, `extract.py gaps`).
    `tests/test_extract.py`: roundtrip + coverage + `test_rebuild_relocates` (grow a message in 5 files, file still
    walks clean and every jump lands on an op). A rebuild-with-an-edit runs over all 218 SCN files:
    215 stay clean, 3 do not (15MKR02A, 15MKR02C, 24UMB57 - a 0x52 handler value pointing into data, the same
    form as the two known cases `tests/test_scn.py` tolerates). Glossary seeded with the
    character/place/term names the script uses.
  - Phase 5 (done 2026-11-02). **Font** (`docs/re/font.md`): full-width glyphs 12 rows x 4 bytes, base-6;
    half-width table 256 x 36 bytes, 8 px of 3 bits, **pixel x in bits 3x** (the first reading was mirrored; fixed).
    The field/menu renderer (`0x80051904`) draws ASCII at 8 px; the build fills the punctuation the disc leaves
    blank (`. , ' " ;` etc., `fnt.patch_ascii`). **VIS/MES captions use the BIOS kanji font** (Krom2RawAdd):
    `tools/asm/vis_ascii.asm` (armips, applied by `build.py`) rewrites the caption parser's tail so a byte < 0x80
    is one 8 px glyph built from the SYSTEM.FNT half-width table; `tests/test_asm.py` runs it under unicorn;
    in-game: VIS00 shows English (`work/qa/vis_ascii/`).
    **Marker build** (`build.py --marker`): tour 150/150 ok (`work/qa/mtour/`) - field boxes, menus, shop, battle
    banners, VIS captions all show ids (the old "menu still Japanese" was a warp from an original-disc state: a
    state keeps that build's EXE). **Non-text removed** from `script/`: 312 SMX record "strings" (`E8 03`),
    a bytecode run (02OLB 0x159), a binary run (25TOU 0x3e); 11,916 strings now (`test_no_binary_entries`).
    **Width gate**: `data/windows.json` (chars/lines per variant, shot, engine flags). Field box 28 x 4 (27 on a
    page's last line, auto-wrap, auto page), VIS 62 x 5 (no wrap), item name 18, description 22 x 2, battle
    banner 26, system message 26, choice 14 in today's window. `@` is a field-renderer control (`@64` = '@').
    Tools: `build.py --qa ID=TEXT [--data-runs]`, `tools/debug/boxes.py`, scene `choice_csl`.
- **Engine items (now phase 7; translators were given the post-engine targets: menu 6, choice = JP bytes,
  item 18, desc 2x22, sys 26)** (`data/windows.json` "engine"): (1) choice window sizing at 8 px per ASCII byte (op 7d handler) - else every
  choice overflows; (2) wider field menu / item+magic tabs / battle command column (3 chars today; English labels
  need ~7); (3) SMX pools keep JP byte lengths (names 4-14 B): relocate the pool's u16 offsets so names and
  descriptions can grow; (4) EXE labels are fixed slots (relocate with lui/addiu refs); (5) SCN data runs
  (24 choice options) are written in place only (`--data-runs`), so options must fit their JP byte length or
  the 7d tables get relocated. Then the translator tooling (batch check/fit against `data/windows.json`) and
  batches per `references/translation.md`. Not measured yet: battle item/magic lists (skill_name is a guess).
- **Later phases, known work:** op 0x7c (2,536 gap messages are found by scanning, not by following 0x7c) and the
  two 0x52 handler values that land inside ops (15MKR02A 0x55f3, 17DRL04 0x2cfc) - decode only if the marker
  build shows text we miss; `DBUGFON.TIM` users not looked for (warp works without a debug menu); credits KRED00-15
  and WIN02 as images; boot prologue probably in LOGO.STR (FMV).
- **Open bugs:** none.
- **Not verified:** GUI keyboard input in `tools/pcsx/`. Seeks beyond the intro (later XA/BOD.STR ending) after an
  LBA shift: same read path (pc 8006A780) and by-name lookup, so expected fine; re-tour every build anyway.
- **Waiting on the user:**
  - BLOCKING: publishing v1.0 (`release/KuroNoKen_EN_v1.0.zip`) is the only step left and only the user can do it
    (agents never run `gh release create`). Sessions since 2026-11-02 found nothing else to do; stop re-dispatching.
  (Resolved: jPSXdec runs via `tools/fmv.py`, prologue FMV is English; title logo kept per D5.)

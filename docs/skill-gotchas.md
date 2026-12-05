# Skill gotchas

One line per gotcha: the reference file it belongs in, then the fact.

- `references/emulator-qa.md` (battle QA): battle actor records (pointer table 0x80094dd8) hold **u16** HP cur at
  +0x14 and max at +0x18, MP +0x1c/+0x20 - a u32 read at +0x14 mixes cur and max, so a pin/HP cheat silently does
  nothing and the party dies in every QA fight. The enemy of a 2-member party is slot 2 (0x80094828), not slot 3.
- `references/translation.md` (SCN units): consecutive `3b` message ops belong to one unit only when nothing
  runs between them; a `04` return (4 bytes between payloads: NUL, 04, 3b 02) starts a new block, so two label
  ops there are two speakers, not one two-line label. `extract`'s `speaker` field is empty for the second one -
  use that, not the byte gap alone, to tell the cases apart (issue #3).
- `references/pipeline.md` (engine-built strings): an EXE suffix the engine appends after a name keeps the JP's
  own leading/trailing space (e.g. 0x79000 `は ` -> ` is `, so `<name> + is + number` does not glue). `flow()`
  drops trailing spaces, but EXE entries do not go through `flow`; `check_unit` must allow a trailing space when
  the JP has one.

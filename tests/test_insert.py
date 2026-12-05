"""Phase 5: insertion (marker build) — the SCN text path a build writes through, and the font codec."""
import struct
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import fnt      # noqa: E402
import insert   # noqa: E402
import mps      # noqa: E402
import scn      # noqa: E402

TREE = ROOT / "work" / "orig" / "tree"
FNT = ROOT / "work" / "orig" / "mps" / "SYS" / "SYSTEM.FNT"
have_data = pytest.mark.skipif(not (TREE / "SCN.MPS").exists(), reason="no unpacked disc tree")


def members(name):
    _start, ents = mps.read((TREE / name).read_bytes())
    return {n: b for n, _o, b in ents}


@have_data
def test_marker_insert_keeps_every_file_the_same_size():
    """Marker mode rewrites text in place: no SCN file may change length, or moved blocks break pointers the
    codec does not relocate (the reason phase 5 first hung on "Now Loading")."""
    before, after = members("SCN.MPS"), {}
    entries = {rel.split("/")[-1][:-5]: e for rel, e in insert.load() if rel.startswith("scn/")}
    for name, blob in before.items():
        stem = name[:-4]
        new, _notes, _moved = insert.scn_insert(blob, scn.base_of(stem), entries.get(stem, []), True,
                                                name=name, relocate=False)
        after[name] = new
        assert len(new) == len(blob), f"{name} changed size in marker mode"
        assert not (set(scn.walk(new, scn.base_of(stem))[1]) - set(scn.walk(blob, scn.base_of(stem))[1])), \
            f"{name} no longer walks cleanly"
    assert sum(1 for n, b in before.items() if b != after[n]) > 100, "too few files got a marker"


@have_data
def test_relocation_grows_a_message_and_keeps_the_walk_clean():
    """A message op on the walked path may grow: the file is rebuilt and every address operand relocated."""
    blob = members("SCN.MPS")["02OLB01A.SCN"]
    base = scn.base_of("02OLB01A")
    entries = [e for rel, es in insert.load() if rel == "scn/02OLB01A.json" for e in es]
    longest = max(entries, key=lambda e: int(e["ptr"], 16))
    grow = longest["jp"] + " (a much longer English line goes here)"
    for e in entries:
        e["en"] = grow if e["id"] == longest["id"] else ""
    new, _notes, moved = insert.scn_insert(blob, base, entries, False, name="02OLB01A.SCN", relocate=True)
    assert moved >= 1
    assert len(new) > len(blob)
    assert not set(scn.walk(new, base)[1]) - set(scn.walk(blob, base)[1])


@have_data
def test_banner_lead_is_recentred_for_the_wider_plate():
    """Issue #2: a place-name banner's JP `\\x` lead is its centring offset in the 144 px JP plate; the English
    plate is 272 px (tools/asm/plate.asm), so insert recomputes the offset (8 px a char) instead of keeping the
    JP's - otherwise every English name sits left of centre (the user's v1.3 report)."""
    import batches
    assert insert.banner_lead("\\x20", "Balkrutha, the Capital") == "\\x42"     # (272 - 176) / 2 - 6 inset
    assert insert.banner_lead("\\x54", "Checkpoint") == "\\x90"                 # (272 - 80) / 2 - 6
    assert insert.banner_lead("\\i5", "x") == "\\i5"                            # only \x is a position
    blob = members("SCN.MPS")["06BLK.SCN"]
    base = scn.base_of("06BLK")
    units = [u for u in batches.units() if u["file"] == "scn/06BLK.json"]
    by_id = {e["id"]: e for rel, es in insert.load() if rel == "scn/06BLK.json" for e in es}
    new, notes, _n = insert.scn_place(blob, base, units, by_id, "06BLK.SCN")
    assert not notes
    # the site is pinned by address, so the name goes inline and the rest follows as a `3b 00 <addr>` append
    i = new.index(b"\\x42Balkrutha\0")
    assert new[i - 2:i] == b"\x3b\x02"
    j = i + len(b"\\x42Balkrutha\0")
    assert new[j:j + 2] == b"\x3b\x00"
    at = struct.unpack_from("<H", new, j + 2)[0] - base
    assert new[at:new.index(b"\0", at)] == b", the Capital"


@have_data
def test_multipage_unit_splits_at_its_display_ops():
    """Issue #2: a unit whose English needs 2 pages must put page 1 in the ops before the display op (37) and
    page 2 after it. With all of the text in the first 3b the next 37 ran on an empty buffer, so a library
    book's second page never reached the screen."""
    import batches
    blob = members("SCN.MPS")["06BLK00A.SCN"]
    base = scn.base_of("06BLK00A")
    units = [u for u in batches.units() if u["file"] == "scn/06BLK00A.json"]
    by_id = {e["id"]: e for rel, es in insert.load() if rel == "scn/06BLK00A.json" for e in es}
    new, notes, _n = insert.scn_place(blob, base, units, by_id, "06BLK00A.SCN")
    assert not notes
    ops, errs = scn.walk(new, base)
    assert not set(errs) - set(scn.walk(blob, base)[1])
    at = {}
    for a, (op, out, _nxt, _i) in ops.items():
        if op != 0x3B or not out:
            continue
        if out[0][0] == "s":
            s = out[0][1]
        elif out[0][0] == "v":
            off = out[0][1][1] - base
            s = new[off:new.index(b"\0", off)]
        else:
            continue
        for tag in (b"It was a one-sided battle", b"tower that was once"):
            if tag in s:
                at[tag] = a
    p1, p2 = at[b"It was a one-sided battle"], at[b"tower that was once"]
    assert p1 < p2, (hex(p1), hex(p2))
    assert 0x37 in {ops[a][0] for a in ops if p1 < a < p2}, "no display op between the two pages"


@have_data
def test_data_runs_inside_the_bytecode_are_not_written():
    """02OLB:159 is an op (and its jump) the file scan mistook for kana text: writing a marker there hangs the
    intro. The extractor no longer takes it (no real Japanese in it), and the marker insert leaves it alone."""
    blob = members("SCN.MPS")["02OLB.SCN"]
    base = scn.base_of("02OLB")
    entries = [e for rel, es in insert.load() if rel == "scn/02OLB.json" for e in es]
    assert "02OLB:159" not in {e["id"] for e in entries}
    for relocate in (True, False):
        new, _notes, _moved = insert.scn_insert(blob, base, entries, True, name="02OLB.SCN", relocate=relocate)
        assert new[0x159:0x160] == blob[0x159:0x160]


@have_data
@pytest.mark.skipif(not FNT.exists(), reason="no SYSTEM.FNT")
def test_font_codec_roundtrip():
    """The half-width rows decode and re-encode byte for byte; the full-width rows are 12 base-6 digits."""
    data = FNT.read_bytes()
    for code in range(0x20, 0x7F):
        rows = fnt.ascii_rows(data, code)
        assert fnt.ascii_bytes(rows) == data[fnt.ASCII + 36 * code:fnt.ASCII + 36 * code + 36]
    i = fnt.codes(data).index(0x88EA)          # 一: one bright row in the middle
    rows = fnt.sjis_rows(data, i)
    lit = [(y, x) for y in range(12) for x in range(12) if rows[y][x]]
    assert {y for y, _x in lit} == {6}, lit


def test_bsx_insert_ref_forms():
    """Battle talk records are reached by `03 01|02|03 <u16>` with any trailing byte; a longer English record
    moves past the end and its ref follows it; a record nothing references keeps its JP."""
    import struct
    jp1, jp2 = "「ああ」".encode("cp932"), "「いい」".encode("cp932")
    head = b"\x03\x02\x10\x00\x05" + b"\xff" * 11                  # ref to 0x10, trailing 05
    rec1 = b"\x01B00010\x00" + jp1 + b"\x00"
    rec2 = b"\x01B00020\x00" + jp2 + b"\x00"                       # no ref
    out, notes, n = insert.bsx_insert(head + rec1 + rec2, {jp1: b"Long English line", jp2: b"x"}, "T")
    assert n == 1 and any("no reference" in s for s in notes)
    at = struct.unpack_from("<H", out, 2)[0]
    assert out[at:at + 7] == b"\x01B00010" and b"Long English line\x00" in out[at:]
    assert rec2 in out


def test_bsx_insert_rewrites_untagged_records():
    """Issue #1: a record a `03` op points at directly (no `01 B<id>` voice tag) is rewritten too, in its slot,
    and the op keeps pointing at it; the tail of the old record is zeroed."""
    import struct
    jp = "シノブ\\n「・・・？」\\n".encode("cp932")
    en = b'Shinobu\\n"...?"\\n'
    rec = b"\x03\x02\x10\x00\x05" + bytes(11) + jp + b"\x00"      # op at 0, record at 0x10
    assert rec[0x10:0x10 + len(jp)] == jp and rec[0xF] == 0
    out, notes, n = insert.bsx_insert(rec, {jp: en}, "T")
    assert n == 1 and notes == []
    assert struct.unpack_from("<H", out, 2)[0] == 0x10
    assert out[0x10:0x10 + len(en)] == en
    assert jp not in out                                     # freed bytes zeroed: no Japanese left behind


def test_bsx_text_keeps_the_page_mark_column_free():
    """Battle talk box: 25 columns, 4 rows a page; the page mark sits in column 25 of each page's 4th row."""
    import json
    seen = 0
    for f in sorted((ROOT / "script" / "bsx").glob("*.json")):
        for e in json.loads(f.read_text(encoding="utf8"))["entries"]:
            rows = insert.bsx_text(e, "Zephudol").split("\\n")
            seen += 1
            for i, r in enumerate(rows):
                assert len(r) <= insert.BSX_W - (i % 4 == 3), (e["id"], i, r)
    assert seen > 100

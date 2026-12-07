"""Phase 7: the English build from the current script/, into a temp tree (never build/ or work/build/).

build.edit() raises on any string that does not fit, on an EXE byte outside the allowed ranges or the write
journal (romdiff.py --writes), and on a tools/gate.py problem in the archives; the tests below also show the gate
catching what it claims to."""
import re
import shutil
import struct
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import build    # noqa: E402
import gate     # noqa: E402
import insert   # noqa: E402
import mps      # noqa: E402

TREE = build.ORIG / "tree"
pytestmark = pytest.mark.skipif(not (TREE / "SCN.MPS").is_file() or not build.ARMIPS.is_file(),
                                reason="no unpacked dump (run tools/build.py once) or no armips")


@pytest.fixture(scope="module")
def built(tmp_path_factory):
    tree = tmp_path_factory.mktemp("en") / "tree"
    shutil.copytree(TREE, tree)
    argv, sys.argv = sys.argv, ["build.py"]          # edit() reads its flags from argv
    try:
        build.edit(tree)
    finally:
        sys.argv = argv
    return tree


def members(path):
    return {n: b for n, _o, b in mps.read(Path(path).read_bytes())[1]}


def test_english_build_passes_every_gate(built):
    assert gate.check(TREE, built) == []
    assert len(insert.EXE_WRITES) > 100              # the EXE strings and their pointers went through the journal
    assert insert.WIDOWS == [], "field paragraphs ending in a stub line (< insert.STUB chars): rephrase them"


def test_flow_pulls_a_word_down_onto_a_stub_last_line():
    """02OLB01:90d ended `...was\\nI?"` (greedy wrap); same line count, so the page breaks do not move."""
    text, line, col = insert.flow('"...So I was your decoy, was I?"', 1)
    assert text == '"...So I was your decoy,\\nwas I?"' and line == 2 and col == 7


def test_flow_continues_a_line_the_op_before_left_open():
    """Issue #4: 26KKR02A `"Just so...` (no break in the JP) + the next op's English ran 39 chars on one line."""
    text, line, col = insert.flow("Caius the swordsman, if you turn back now and leave this land,", 1, 11)
    assert text == " Caius the\\nswordsman, if you turn back\\nnow and leave this land," and (line, col) == (3, 24)
    assert insert.flow("swordsman", 1, 25)[0] == "\\nswordsman"     # no room left: the word starts the next line


def test_pad_keeps_a_trailing_break_last():
    """Issue #4: `Mage\\n` padded to the JP's 8 bytes was `Mage\\n    `, which indented the next line."""
    assert insert.pad(b"Mage\\n", 10, "scn") == b"Mage    \\n"
    assert insert.pad(b"Hi", 4, "scn") == b"Hi  "


def test_shop_descriptions_break_at_the_box_width(built):
    """Issue #5: the renderer wraps a description only at ~32 chars, past the 22-char shop box."""
    smx = members(built / "SYS.MPS")["ITEM.SMX"]
    assert b"Chestguard studded\\nwith plain crystals." in smx
    assert len(smx) <= insert.SMX_SLOT["ITEM.SMX"]      # issue #8: past its RAM buffer the tail is overwritten
    for s in smx.split(b"\0"):
        if s.isascii() and b"\\" in s:
            assert all(len(x.rstrip()) <= 22 for x in re.split(rb"\\[nf]", s)), s


def test_descriptions_keep_their_breaks_on_even_bytes(built):
    """Issue #6: the field menu reads a description in 2-byte steps: an odd `\\n` was cut mid-line 2."""
    assert insert.desc_even(b"Seals the foe's power\\nto nullify attacks.") == \
        b"Seals the foe's power \\nto nullify attacks. "
    assert insert.desc_even(b"Restores 200 HP.") == b"Restores 200 HP."
    smx = members(built / "SYS.MPS")["ITEM.SMX"]
    assert b"Pure gold, noble-made.  \\nUtterly impractical.\0" in smx
    assert b"Chain of hard zircon. \\nRaises attack.\0" in smx      # a JP `\f` is a break in English
    for s in smx.split(b"\0"):
        if s.isascii() and b"\\n" in s:
            assert len(s) % 2 == 0 and all(len(x) % 2 == 0 for x in s.split(b"\\n")[:-1]), s


def test_exp_suffix_keeps_the_space_on_both_sides(built):
    """The battle result concatenates <name> + `は ` (EXE 0x79000) + <number> + "pts of EXP gained."
    (0x8005d354..: strcat calls at 0x4db58/0x4db68), so the English particle must pack a word with the JP's
    own trailing space on both sides - " gained " gives "Caius gained 18pts of EXP." - and the code's
    lui+addiu at 0x4db60/0x4db64 must still point at it (issue #3: it read "Caiusis18pts of EXP gained.")."""
    b = (built / "SLPS_010.30").read_bytes()
    hits = [m.start() for m in re.finditer(rb" gained \x00", b)]
    assert len(hits) >= 1, hits
    ram = 0x80010000 + hits[0] - 0x800
    lui, addiu = struct.unpack_from("<II", b, 0x4DB60)
    assert (lui >> 26) == 0x0F and (lui & 0xFFFF) == ((ram + 0x8000) >> 16)
    assert (addiu >> 26) in (0x09, 0x0D) and (addiu & 0xFFFF) == (ram & 0xFFFF)


def test_gate_flags_a_file_the_build_does_not_edit(built):
    p = built / "SYSTEM.CNF"
    keep = p.read_bytes()
    try:
        p.write_bytes(keep + b" ")
        assert any("SYSTEM.CNF: changed" in e for e in gate.check(TREE, built))
    finally:
        p.write_bytes(keep)


def test_gate_flags_member_damage(built):
    orig, new = members(TREE / "SYS.MPS"), members(built / "SYS.MPS")
    x, y = orig["ITEM.SMX"], bytearray(new["ITEM.SMX"])
    y[insert.SMX_REC + 8] ^= 1                       # a record byte that is not a string slot
    assert gate.member("smx", "ITEM.SMX", x, bytes(y), []), "SMX record damage not seen"
    b = members(built / "BSX.MPS")
    name = next(n for n, blob in members(TREE / "BSX.MPS").items() if blob != b[n])
    x, y = members(TREE / "BSX.MPS")[name], bytearray(b[name])
    y[0] ^= 1                                        # the file header, outside every talk record
    assert gate.member("bsx", name, x, bytes(y), []), "BSX damage outside talk records not seen"
    x = members(TREE / "VIS.MPS")
    name = next(iter(x))
    y = bytearray(x[name])
    struct.pack_into("<H", y, 0, struct.unpack_from("<H", y, 0)[0] + 2)
    assert gate.member("mes", name, x[name], bytes(y), []), "MES header change not seen"


def test_gate_flags_japanese_left_behind():
    """An entry whose Japanese is still in its file, with no English beside it, is reported."""
    e = next(e for rel, es in insert.load() if rel.startswith("scn/") for e in es
             if insert.text_of(e, False) and len(insert.encode(e["jp"], "scn")) >= 8)
    jp = insert.encode(e["jp"], "scn")
    assert gate.jp_left("scn", b"\0" + jp + b"\0", [e]) == [e["id"]]
    assert gate.jp_left("scn", b"\0", [e]) == []

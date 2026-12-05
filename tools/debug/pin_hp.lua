-- Fight helper. Actor records: pointer table at 0x80094dd8 (6 x u32: party 0x800945f0, 0x8009470c, then the
-- enemy/member slots 0x80094828, 0x80094944, ...); per record u16 HP cur at +0x14, max at +0x18, MP cur +0x1c,
-- max +0x20 (verified 2026-12-05 in work/qa/i3b_rec: Caius 240/240 + MP 180/180, Shinobu 0/192 + 225, the 21KTI
-- enemy 1782/1782 + MP 445; the earlier "u32 HP at +0x14" reading mixed the two u16 fields).
-- PIN (default 1): every frame, the two party records' HP cur = max (keeps the party alive).
-- KILL = 1: from SET_AT frames on, hold the four other records' HP cur at 0 every frame, so the fight's next
-- alive check ends it and a victory result screen (EXP / Gold / level-up) can be reached for QA.
-- HP_AT = "addr" (u16, e.g. 0x80094604 = Kaies' HP cur) + HP = value: from SET_AT frames on, write it once
-- (cross a BSX talk trigger such as AI op 4 "actor 0 HP == 0", docs/re/scenes.md §BSX talk refs).
local mem = PCSX.getMemPtr()
local function rd16(a) a = a % 0x200000; return mem[a] + mem[a + 1] * 256 end
local function wr16(a, v) a = a % 0x200000; mem[a] = v % 256; mem[a + 1] = math.floor(v / 256) % 256 end
local PARTY = { 0x80094604, 0x80094720 }
local done = false
L.on_frame(function(n)
  if (PIN or 1) ~= 0 then
    for _, p in ipairs((PIN or 1) > 1 and { PIN } or PARTY) do   -- PIN = an HP address pins only that record
      local mx = rd16(p + 4)
      if mx > 0 and mx < 100000 and rd16(p) < mx then wr16(p, mx) end
    end
  end
  if HP_AT and not done and n >= (SET_AT or 0) then
    wr16(HP_AT, HP or 1); done = true
    L.log(string.format("%d hp %08x -> %d", n, HP_AT, HP or 1))
  end
  if KILL and n >= (SET_AT or 0) then
    for _, e in ipairs({ 0x8009483c, 0x80094958, 0x80094a74, 0x80094b90 }) do wr16(e, 0) end
  end
  -- BYTE_AT + BYTE: hold one byte from SET_AT on, e.g. BYTE_AT=0x80088f4a (gp+0xc6e) BYTE=1 fires AI op 3's talk
  if BYTE_AT and n >= (SET_AT or 0) and mem[BYTE_AT % 0x200000] ~= (BYTE or 1) then
    mem[BYTE_AT % 0x200000] = BYTE or 1
    L.log(string.format("%d byte %08x -> %d", n, BYTE_AT, BYTE or 1))
  end
end)

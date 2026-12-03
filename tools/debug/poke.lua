-- Recon probe: write RAM bytes once, from SET_AT frames on. Run beside warp.lua:
--   --script tools/debug/warp.lua --script tools/debug/poke.lua --var "POKE=8008029c:e800"
-- POKE = "addr:hexbytes" pairs separated by ',' (addr and bytes hex, no 0x). Use it to try a patched
-- constant (a window geometry, a ROM table read into RAM once) before the same write goes into tools/asm/.
local mem = PCSX.getMemPtr()
local done = false
L.on_frame(function(n)
  if done or n < (SET_AT or 0) or not POKE or POKE == "" then return end
  done = true
  for step in POKE:gmatch("[^,]+") do
    local a, h = step:match("^%s*(%x+):(%x+)")
    assert(a and h, "POKE needs addr:hexbytes, got " .. step)
    a = tonumber(a, 16)
    for i = 1, #h, 2 do
      mem[(a + math.floor((i - 1) / 2)) % 0x200000] = tonumber(h:sub(i, i + 1), 16)
    end
    L.log(string.format("%d poke %08x %s", n, a, h))
  end
end)

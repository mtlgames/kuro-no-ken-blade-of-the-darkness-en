-- Scene list for tools/debug/warp.lua (docs/re/scenes.md). Each scene: area (5-char area script), vars and
-- flags to hold until it loads, optional from (previous area, default 1 = world map), pos {x, y}, map/event
-- (expected script names; map = false for areas without a map script), settle (frames to the proof shot).
-- Generated scenes: "<area>_<n>" for every value n of the area's progress variable (0x82 + area number) that
-- its dispatcher tests (scenes_data.lua, from gen_scenes.py), entered the normal way (flag 2 = in game).
local D = dofile("../debug/scenes_data.lua")
local S = { data = D, scenes = {} }
local ORDER = {}
local function add(name, sc) S.scenes[name] = sc; ORDER[#ORDER + 1] = name end

for _, area in ipairs(D.area_order) do
  local a = D.areas[area]
  local vals = #a.vals > 0 and a.vals or { 0 }
  for _, v in ipairs(vals) do   -- areas with no progress switch run their map in the area script (map = false)
    if area ~= "31end" then   -- the ending scene below
      -- entrance 0 keeps the player's old coordinates (docs/re/scenes.md: some maps open on an empty corner)
      local sc = { area = area, vars = { [a.var] = v }, flags = { [2] = 1 } }
      if #a.vals == 0 then sc.map = false end
      add(string.format("%s_%d", area, v), sc)
    end
  end
end
-- Visual scenes (VIS.MPS pictures + MES text): ext op `ff 27 00 <index> 00 03`, indexes 0x00-0x16
-- (docs/re/scenes.md), injected at the idle loop of 02OLB and paged through with circle.
local TOWN = { area = "02olb", vars = { [0x84] = 0 }, flags = { [2] = 1 } }
local function town(t) for k, v in pairs(TOWN) do if t[k] == nil then t[k] = v end end; return t end
for i = 0, 0x16 do
  add(string.format("vis_%02x", i), town({ run = true, inject = { 0xff, 0x27, 0, i, 0, 3 }, mash = 20,
    settle = 6000, shots = 400 }))
end
-- Ending: area 31end (VIS 01, then the credits pictures KRED00-15 through ff 2e)
add("ending", { area = "31end", map = false, mash = 30, settle = 30000, shots = 600 })
-- Field menu: cross opens it; commands 強さ 魔法 / 道具 設定 / 装備 記録 (2 columns), circle confirms
local MENU = { status = "", magic = "6 right;30 -;", items = "6 down;30 -;", config = "6 right;30 -;6 down;30 -;",
  equip = "6 down;30 -;6 down;30 -;", save = "6 right;30 -;6 down;30 -;6 down;30 -;" }
add("menu", town({ keys = "6 cross;90 -", settle = 600 }))
-- save/load slot screens (WIN02.PAD prompts, tools/gfx.py): 記録 -> Save / Load -> the slot list
add("save_slot", town({ keys = "6 cross;60 -;" .. MENU.save .. "6 circle;120 -;6 circle;180 -", settle = 900 }))
add("load_slot", town({ keys = "6 cross;60 -;" .. MENU.save .. "6 circle;120 -;6 down;30 -;6 circle;180 -",
  settle = 900 }))
-- config with every option moved right (Fast / Off / Off / Mono): the renderer colours options by byte range
add("menu_config_alt", town({ keys = "6 cross;60 -;" .. MENU.config .. "6 circle;120 -;" ..
  "6 right;30 -;6 down;30 -;6 right;30 -;6 down;30 -;6 right;30 -;6 down;30 -;6 right;60 -", settle = 1100 }))
-- the credits pictures (KRED00-15) at a shot every 60 frames
add("ending_credits", { area = "31end", map = false, mash = 30, settle = 16000, shots = 60 })
for _, k in ipairs({ "status", "magic", "items", "config", "equip", "save" }) do
  add("menu_" .. k, town({ keys = "6 cross;60 -;" .. MENU[k] .. "6 circle;120 -", settle = 700 }))
end
-- the character pages behind Status / Equip (circle picks the party member), and an equip slot's item list
add("menu_status_page", town({ keys = "6 cross;60 -;" .. MENU.status .. "6 circle;120 -;6 circle;180 -", settle = 900 }))
add("menu_magic_page", town({ keys = "6 cross;60 -;" .. MENU.magic .. "6 circle;120 -;6 circle;180 -", settle = 900 }))
add("menu_equip_page", town({ keys = "6 cross;60 -;" .. MENU.equip .. "6 circle;120 -;6 circle;180 -", settle = 900 }))
add("menu_equip_list", town({ keys = "6 cross;60 -;" .. MENU.equip .. "6 circle;120 -;6 circle;180 -;6 circle;180 -",
  settle = 1000 }))
-- Shops and inn of 02OLB01 (map script jump table 0x2042..: 0x38d6 inn, 0x39a0 item shop)
add("shop_items", town({ run = 0x39a0, keys = "6 circle;120 -", keys_at = 650, settle = 900, shots = 100 }))
-- issue #5: past the greeting into Buy, so the list and the shop description box (x 22..209, 22 chars x 2) show
add("shop_desc", town({ run = 0x39a0, keys = "6 circle;120 -;6 circle;120 -;6 circle;120 -", keys_at = 650,
  settle = 1300, shots = 100 }))
-- issue #6: the old miner of 09HIK (09HIK01 0x2b22 loads 09HIK01A; story once via flag 0x1c2): page 1 shows once
add("hik_miner", { area = "09hik", flags = { [2] = 1 }, run = 0x2b22, keys = string.rep("6 circle;200 -;", 4),
  keys_at = 650, settle = 1800, shots = 15 })
add("inn", town({ run = 0x38d6, keys = "6 circle;120 -", keys_at = 650, settle = 900, shots = 100 }))
-- A choice window (op 7d at 07CSL05B 0x033d, options = data run 0xde5..): the event runs by itself on entry at
-- this progress; 7 pages (\f + op 37) come before the choice, which then stays open for the proof (width gate).
add("choice_csl", { area = "07csl", vars = { [0x89] = 5 }, flags = { [2] = 1 },
  keys = string.rep("6 circle;400 -;", 8), keys_at = 1300, settle = 5000, shots = 300 })   -- a press while a
  -- page still types only finishes it, so the presses wait for each page
-- Battles: random encounter (walk in the 21KTI cave), scripted fights (`5f 'd\bac_NN'` background,
-- `7f 'd\<enemy>'`, `81 var` = fight, result in var)
add("battle_random", { area = "21kti", map = false, flags = { [2] = 1 }, settle = 2600, shots = 200,
  keys = "200 left;200 right;200 left;200 right;200 up;200 down;200 left;200 right;200 left;200 right" })
add("battle_boss", { area = "13slp", map = false, flags = { [2] = 1 }, run = 0x04c7, settle = 1200, shots = 200 })
-- Fight chosen: the chosen-command tab (menus.asm 0x8005ca44) over the target cursor
add("battle_fight", { area = "13slp", map = false, flags = { [2] = 1 }, run = 0x04c7, settle = 1300, shots = 50,
  keys = "6 circle;60 -", keys_at = 1150 })
add("battle_event", { area = "06blk", vars = { [0x88] = 3 }, flags = { [2] = 1 }, map = "06blk04", run = 0x287f,
  settle = 1200, shots = 200 })
-- Battle talk (BSX, docs/re/scenes.md §BSX talk refs): the Zephudol fight (06BLK04 0x32ba, C021_X10.BSX) with
-- gp+0xc6e (0x80088f4a) held at 1, the condition of its AI op 3 block, so his talk line shows; Shinobu's HP
-- (0x80094720) pinned so the party isn't wiped first. pin_hp.lua does the same as a --script.
add("battle_talk", { area = "06blk", vars = { [0x88] = 3 }, flags = { [2] = 1 }, map = "06blk04", run = 0x32ba,
  mash = 40, mash_for = 900, settle = 1600, shots = 50, frame_fn = function(n, mem)
    if n < 1000 then return end   -- the fight starts ~800 frames after the area loads; its init clears the byte
    mem[0x88f4a] = 1
    local hp = 0x94720
    for i = 0, 3 do mem[hp + i] = mem[hp + 4 + i] end   -- HP cur = max
  end })
-- Battle talk, the party-line branch: AI op 0 (C021_X10 0x68e) is `04 04 9c06 a606 b006 ba06` - a talk op-4
-- index into its 4 entries, picked by gp+0xcb0 = (h[0x8008905e] != 0) * 2 + byte[0x8007f5fc + w[0x80088f70]], and
-- gated on h[0x8008905e] < 2 and h[0x800890b8] == 5 (0x8003c950). Held at 0 and 5 here (the fight's init writes
-- both), so the first entry shows: names (none, kies_m5), record 0x6d4 -> the right-hand window slot, unlike the
-- op-3 line of battle_talk.
add("battle_talk_party", { area = "06blk", vars = { [0x88] = 3 }, flags = { [2] = 1 }, map = "06blk04",
  run = 0x32ba, mash = 40, mash_for = 1500, settle = 2800, shots = 40, frame_fn = function(n, mem)
    if n < 1000 then return end
    mem[0x8905e], mem[0x8905f] = 0, 0     -- h[0x8008905e] < 2, entry 0 of the op-4 table
    mem[0x890b8], mem[0x890b9] = 5, 0     -- h[0x800890b8] == 5
    local hp = 0x94720
    for i = 0, 3 do mem[hp + i] = mem[hp + 4 + i] end
  end })
-- Battle talk, the KO branch: AI op 4 (C021_X10 0x860, slot 11 of the file's header table, handler 0x8003cae4) needs
-- actor 0 (pointer table 0x80094dd8, record 0x800945f0: u16 HP at +0x14) at HP 0 and gp+0xc31 (0x80088f0d) == 1; it
-- zeroes gp+0xcb0 and hands `04 02 74 08 6a 08` (talk op 4) to the talk interpreter, so entry 0 (0x874) shows:
-- names zefy_m5 + none, record 0x94e = voice B06020 + "へっ、《餓嵐》の味はどうだ？" (text 0x956) in the left window.
-- Held: actor 0 at 0 HP, gp+0xc31 = 1 (the op-3 handler clears it), actor 1 alive, the op-0 gate at
-- h[0x8008905e] < 2 / h[0x800890b8] == 5. Reached in-game 2026-11-02 with tools/debug/ai_probe.lua: the AI
-- dispatcher runs the op-04 record at frame 1379 and the proof shot is that page (docs/re/scenes.md).
add("battle_talk_ko", { area = "06blk", vars = { [0x88] = 3 }, flags = { [2] = 1 }, map = "06blk04",
  run = 0x32ba, mash = 40, mash_for = 1500, settle = 1200, shots = 20, frame_fn = function(n, mem)
    if n < 1000 then return end
    mem[0x8905e], mem[0x8905f] = 0, 0     -- h[0x8008905e] < 2, entry 0 of the op-0 table
    mem[0x890b8], mem[0x890b9] = 5, 0     -- h[0x800890b8] == 5
    mem[0x88f0d] = 1                      -- gp+0xc31: the op-4 gate
    local hp = 0x94720
    for i = 0, 3 do mem[hp + i] = mem[hp + 4 + i] end   -- actor 1 alive, so the fight goes on
    mem[0x94604], mem[0x94605] = 0, 0     -- actor 0 (the party's 240-HP member record) at 0 HP
  end })
-- 99CMN item pickup (jump table 0x401e -> 0x4bcb): "<item> obtained." centred; the name comes from state this
-- inject does not set (blank in the JP too), so it shows the suffix line only
add("item_get", town({ run = true, inject = { 0x1d, 0x0b, 0, 2, 0, 0x01, 0x1e, 0x40 }, settle = 900, shots = 100 }))
-- chest line with the name: 99CMN 0x4bc0 prints item varb (87 Conqueror Vambrace, 18 chars: the longest) then
-- " found." (issue #8; the tour's item_get enters at 0x401e -> 0x4bcb, past the name)
add("item_get_name", town({ run = true, inject = { 0x1d, 0x0b, 0, 87, 0, 0x01, 0xc0, 0x4b }, settle = 900, shots = 100 }))
-- 17DRL03A event 0x614: Palman's label + line written as one unit (label break is an explicit \n in the English)
-- 17DRL03A:626 Palman's label + line: load the event script into slot 0x5000 (op 36, as 17DRL03 0xbab does), then
-- jump to its message at 0x614 (a bare run = 0x5614 lands in an empty slot)
local load_evt = { 0x36, 0, 0, 0x50, 0x02 }
for c in ("17drl03a"):gmatch(".") do load_evt[#load_evt + 1] = c:byte() end
for _, v in ipairs({ 0, 0x06, 0x14, 0x56 }) do load_evt[#load_evt + 1] = v end
add("palman_label", { area = "17drl", vars = { [0x93] = 2 }, flags = { [2] = 1 }, map = "17drl03", run = true,
  inject = load_evt, settle = 900, shots = 100 })
-- Area-name plate, width gate (issue #2): the plate is window style 2 (99CMN 0x4012 -> ff 08 2), 272 px wide
-- since tools/asm/plate.asm, one line, 28 chars. The real banner only shows in the district-2 entry block
-- (06BLK 0x122 -> VIS 6, which then leaves for 02OLB), so the scene draws the longest banner name in the plate
-- directly: `ff 08 2` + `3b <text>` + `39` (display with centring), injected into the map script's idle loop.
local plate = { 0xff, 0x08, 0x00, 0x02, 0x00, 0x3b, 0x02 }
for c in ("\\x12Black Dragon Cave Ruins"):gmatch(".") do plate[#plate + 1] = c:byte() end
plate[#plate + 1] = 0
plate[#plate + 1] = 0x39
add("banner_blk", { area = "06blk", vars = { [0x88] = 0 }, flags = { [2] = 1 }, run = true, inject = plate,
  settle = 900, shots = 100 })
-- Library books (issue #2): load the 06BLK library event script into slot 0x5000 and jump to the
-- "It was a one-sided battle" unit at 06BLK00A 0x535e (page 1 of 2; the display op then shows page 2). No mash:
-- the proof stays on page 1 with its page mark; work/qa/b5 has the page-2 shot from a manual run.
local book_evt = { 0x36, 0, 0, 0x50, 0x02 }
for c in ("06blk00a"):gmatch(".") do book_evt[#book_evt + 1] = c:byte() end
for _, v in ipairs({ 0, 0x06, 0x5e, 0x53 }) do book_evt[#book_evt + 1] = v end
add("book_blk", { area = "06blk", vars = { [0x88] = 0 }, flags = { [2] = 1 }, run = true, inject = book_evt,
  settle = 1400, shots = 100 })
-- Library book title (issue #2, v1.3 follow-up): the 2nd-floor "Conqueror and the Empress" title block at
-- 06BLK00A 0x880 is `3b <title>` + `39` (show with a width measurement). A wrapped English title is the one place
-- the measured x/y went wrong, so this scene stops on the title page: 2 lines, left-aligned at the box's top
-- (the JP title is a single centred line).
local book_title = { 0x36, 0, 0, 0x50, 0x02 }
for c in ("06blk00a"):gmatch(".") do book_title[#book_title + 1] = c:byte() end
for _, v in ipairs({ 0, 0x06, 0x80, 0x58 }) do book_title[#book_title + 1] = v end
add("book_title", { area = "06blk", vars = { [0x88] = 0 }, flags = { [2] = 1 }, run = true, inject = book_title,
  settle = 1400, shots = 100 })
-- Bar speaker label (issue #3): 06BLK02B 0x5310 calls the Caius label block at 0x538f (`7e d\kies_m5` + `3b
-- カイエス\n`) and then shows his line at 0x531c. Load the event script into slot 0x5000 and jump there, the way
-- the bar scene's own flow does (book_blk / palman_label use the same inject). Proof = the label line + his line.
local bar_evt = { 0x36, 0, 0, 0x50, 0x02 }
for c in ("06blk02b"):gmatch(".") do bar_evt[#bar_evt + 1] = c:byte() end
for _, v in ipairs({ 0, 0x06, 0x10, 0x53 }) do bar_evt[#bar_evt + 1] = v end
add("bar_caius", { area = "06blk", vars = { [0x88] = 1 }, flags = { [2] = 1 }, run = true, inject = bar_evt,
  settle = 900, shots = 100 })
-- The girl's label block (06BLK02B 0x53a1, a bare `3b 娘\n` after a 04 return): the sentence at 0x50c2 follows it.
local girl_evt = { 0x36, 0, 0, 0x50, 0x02 }
for c in ("06blk02b"):gmatch(".") do girl_evt[#girl_evt + 1] = c:byte() end
for _, v in ipairs({ 0, 0x06, 0xbf, 0x50 }) do girl_evt[#girl_evt + 1] = v end
add("bar_girl", { area = "06blk", vars = { [0x88] = 1 }, flags = { [2] = 1 }, run = true, inject = girl_evt,
  settle = 900, shots = 100 })
-- Issue #4: a label padded to its JP byte length (`Mage\n    ` indented the next line) and a line the JP continues
-- across two ops (26KKR02A 「その通り・・・ + 　剣士カイエスよ、). Same inject: load the event script, jump to the
-- `7e` portrait op before the label (15MKR01B 0x1626 Mage at the statue, 26KKR02A 0x3a7 Vii in the cave).
local function evt(script, at)
  local t = { 0x36, 0, 0, 0x50, 0x02 }
  for c in script:gmatch(".") do t[#t + 1] = c:byte() end
  for _, v in ipairs({ 0, 0x06, (0x5000 + at) % 256, math.floor((0x5000 + at) / 256) }) do t[#t + 1] = v end
  return t
end
add("statue_mage", { area = "15mkr", vars = { [0x91] = 2 }, flags = { [2] = 1 }, run = true, loop = 0x196, inject = evt("15mkr01b", 0x1626),
  settle = 900, shots = 100 })
add("cave_vii", { area = "26kkr", vars = { [0x9c] = 1 }, flags = { [2] = 1 }, run = true,
  inject = evt("26kkr02a", 0x3a7), settle = 900, shots = 100 })
-- The real area-entry banner (issue #2, v1.3 follow-up): 06BLK 0x1db -> 99CMN 0x4012 (the plate) + the area name
-- + `ff 06` (draw with x/y cleared, so the name's `\x` lead is what centres it). This is the path the player sees
-- entering Balkrutha; banner_blk draws the plate from a synthetic `39` show instead.
add("banner_entry", { area = "06blk", vars = { [0x88] = 0 }, flags = { [2] = 1 }, run = 0x1db,
  settle = 700, shots = 100 })
S.order = ORDER
return S

-- Auto Setup (called "Druide Makros" until 1.6; the "DM ..." ids come from that)
-- Sets up a character's macros, action bars and keys. Druids for now, other classes later:
-- Creates German mouseover macros (with Elunes Licht where it can crit) for every
-- druid spell you have learned, puts each one in a fixed slot on the caster, Cat,
-- Prowl, Bear and Moonkin bars plus Action Bars 2 and 3, turns on Action Bars 2-5
-- and binds 1-5 Q E R F X C V (plain, Shift, Ctrl, Alt) to them. All of this happens
-- by itself on the first login; new spells are handled after each trainer visit.
-- Window: click the druid button on the minimap, or /autosetup ui.
-- Commands: /autosetup, /autosetup ui, /autosetup minimap, /autosetup bars,
--           /autosetup bars force, /autosetup bars off, /autosetup keys,
--           /autosetup keys undo, /autosetup rename, /autosetup clean,
--           /autosetup reset, /autosetup delete, /autosetup help

local PREFIX = "|cffff7d0aAuto Setup:|r "
local ICON = 134400 -- question mark: lets #showtooltip show the spell's own icon
local RACIAL = "Elunes Licht"

---------------------------------------------------------------------------
-- Macro bodies (same text as in the doc)
---------------------------------------------------------------------------

local HELP = "[@mouseover,help,nodead][help,nodead][@player]"
local DEAD = "[@mouseover,help,dead][help,dead]"
local HARM = "[@mouseover,harm,nodead][]"

local function tip(spell) return "#showtooltip " .. spell .. "\n" end

-- Direct heal that can crit: racial in combat, leave form, mouseover heal
local function heal(spell)
  return tip(spell) .. "/cast [combat] " .. RACIAL .. "\n/cancelform [form]\n/cast " .. HELP .. " " .. spell
end

-- Buff, HoT or cleanse on a friend: no racial
local function help(spell)
  return tip(spell) .. "/cancelform [form]\n/cast " .. HELP .. " " .. spell
end

-- Resurrection on a dead friend
local function dead(spell)
  return tip(spell) .. "/cancelform [form]\n/cast " .. DEAD .. " " .. spell
end

-- Ranged damage that can crit: racial whenever you attack a living enemy
local function nuke(spell)
  return tip(spell) .. "/cast [@mouseover,harm,nodead][harm,nodead] " .. RACIAL .. "\n/cast " .. HARM .. " " .. spell
end

-- Like nuke, but first leaves Cat or Bear Form (action bar pages 1-3), so the same
-- button also works on the Cat and Bear bars. Moonkin Form (page 4) is kept.
local function nukeAnyForm(spell)
  return tip(spell) .. "/cast [@mouseover,harm,nodead][harm,nodead] " .. RACIAL
    .. "\n/cancelform [bonusbar:1/2/3]\n/cast " .. HARM .. " " .. spell
end

-- Ranged spell on an enemy without the racial (DoT, crowd control, taunt, debuff)
local function harm(spell)
  return tip(spell) .. "/cast " .. HARM .. " " .. spell
end

-- Melee attack that can crit
local function melee(spell)
  return tip(spell) .. "/cast [harm,nodead] " .. RACIAL .. "\n/startattack\n/cast " .. spell
end

-- Melee attack without the racial (bleed)
local function bleed(spell)
  return tip(spell) .. "/startattack\n/cast " .. spell
end

local function plain(spell)
  return tip(spell) .. "/cast " .. spell
end

-- Shapeshift form; pressing it again while in the form shifts you back to caster form
local function form(spell)
  return tip(spell) .. "/cast " .. spell
end

local function fixed(text)
  return function() return text end
end

---------------------------------------------------------------------------
-- Macro list, in the order the spells are learned
-- { level, macro name (max 16 letters), spell that must be in your spellbook,
--   body builder, optional }
-- optional = talents and spells that get replaced; never reported as missing
---------------------------------------------------------------------------

local MACROS = {
  { 1,  "DM Zorn",         "Zorn",                       nuke },
  { 1,  "DM HeilBeruehr",  "Heilende Berührung",         heal },
  { 1,  "DM MalWildnis",   "Mal der Wildnis",            help },
  { 4,  "DM Mondfeuer",    "Mondfeuer",                  nukeAnyForm },
  { 4,  "DM Verjuengung",  "Verjüngung",                 help },
  { 6,  "DM Dornen",       "Dornen",                     help },
  { 8,  "DM Wucherwurz",   "Wucherwurzeln",              harm },
  { 10, "DM GriffNatur",   "Griff der Natur",            plain },
  { 10, "DM Baer",         "Bärengestalt",               form, true },
  { 10, "DM DemoGebr",     "Demoralisierendes Gebrüll",  plain },
  { 10, "DM Knurren",      "Knurren",                    harm },
  { 10, "DM Zermalmen",    "Zermalmen",                  melee },
  { 12, "DM Wutanfall",    "Wutanfall",                  plain },
  { 12, "DM Nachwachsen",  "Nachwachsen",                heal },
  { 12, "DM Wiederbeleb",  "Wiederbelebung",             dead },
  { 14, "DM Hieb",         "Hieb",                       plain },
  { 14, "DM VergHeilen",   "Vergiftung heilen",          help },
  { 16, "DM Wasser",       "Wassergestalt",              form },
  { 16, "DM Prankenhieb",  "Prankenhieb",                melee },
  { 18, "DM Feenfeuer",    "Feenfeuer",                  harm },
  { 18, "DM Winterschlaf", "Winterschlaf",               harm },
  { 20, "DM Sternenfeuer", "Sternenfeuer",               nuke },
  { 20, "DM Katze",        "Katzengestalt",              form },
  { 20, "DM Klaue",        "Klaue",                      melee },
  { 20, "DM Schleichen",   "Schleichen",
    fixed("#showtooltip Schleichen\n/cast !Katzengestalt\n/cast [nostealth] Schleichen") },
  { 20, "DM Zerfetzen",    "Zerfetzen",                  bleed },
  { 20, "DM Schreddern",   "Schreddern",                 melee },
  { 20, "DM Wiedergeburt", "Wiedergeburt",               dead },
  { 20, "DM WildeAttacke", "Wilde Attacke",              plain, true },
  { 22, "DM TierBesaenft", "Tier besänftigen",           harm },
  { 24, "DM WilderBiss",   "Wilder Biss",                melee },
  { 24, "DM Krallenhieb",  "Krallenhieb",                melee },
  { 24, "DM FluchAufheb",  "Fluch aufheben",             help },
  { 25, "DM Insekten",     "Insektenschwarm",            harm, true },
  { 25, "DM Aufschlitzen", "Aufschlitzen",               melee, true },
  { 25, "DM RascheHeil",   "Rasche Heilung",             heal, true },
  { 26, "DM Spurt",        "Spurt",
    fixed("#showtooltip Spurt\n/cast !Katzengestalt\n/cast Spurt") },
  { 26, "DM VergAufheben", "Vergiftung aufheben",        help },
  { 28, "DM HerausGebr",   "Herausforderndes Gebrüll",   plain },
  { 28, "DM Ducken",       "Ducken",                     plain },
  { 30, "DM Reise",        "Reisegestalt",               form },
  { 30, "DM Gelassenh",    "Gelassenheit",
    fixed("#showtooltip Gelassenheit\n/cancelform [form]\n/cast Gelassenheit") },
  { 30, "DM SchnellNatur", "Schnelligkeit der Natur",
    fixed("#showtooltip Heilende Berührung\n/cast [combat] Elunes Licht\n/cancelform [form]\n"
      .. "/cast Schnelligkeit der Natur\n/cast " .. HELP .. " Heilende Berührung"), true },
  { 32, "DM Verheeren",    "Verheeren",
    fixed("#showtooltip Verheeren\n/cast [harm,nodead] Elunes Licht\n/cast Verheeren") },
  { 36, "DM RasendeRegen", "Rasende Regeneration",       plain },
  { 36, "DM Anspringen",   "Anspringen",                 plain },
  { 40, "DM Hurrikan",     "Hurrikan",                   plain },
  { 40, "DM Terrorbaer",   "Terrorbärengestalt",         form },
  { 40, "DM Anregen",      "Anregen",                    help },
  { 40, "DM Mondkin",      "Mondkingestalt",             form, true },
  { 40, "DM Wildwuchs",    "Wildwuchs",                  help, true },
  { 40, "DM UrtBiss",      "Urtümlicher Biss",           melee, true },
  { 44, "DM Baumrinde",    "Baumrinde",                  plain },
  { 50, "DM GabeWildnis",  "Gabe der Wildnis",           help },
}

---------------------------------------------------------------------------
-- Action bar layout: macro name -> action slots
--   1-12    Action Bar 1, caster form      109-120 Action Bar 1, Moonkin Form
--   73-84   Action Bar 1, Cat Form         85-96   Action Bar 1, Cat Form + Prowl
--   97-108  Action Bar 1, Bear Form
--   61-72   Action Bar 2 (Shift): heals, cleanses, resurrection, defensives
--   49-60   Action Bar 3 (Ctrl): buffs, Cat and Bear extras
--   25-36   Action Bar 4 (Alt+Q to Alt+V): left free for your items and mounts
--   37-48   Action Bar 5: left free, no keys
-- Button n of a bar is key n of 1 2 3 4 5 Q E R F X C V (see KEYS below).
-- replaces = an older macro of ours that this one takes the slot from
---------------------------------------------------------------------------

-- Layout 3: built around the keys. On Action Bar 1 every form uses the same key
-- for the same job: 1 main attack, 2 DoT/bleed, 3 big hit/finisher, 4 second DoT
-- or debuff, 5 extra; Q E R F (the keys you hit without looking) control and
-- reactive buttons; X C V heals that work in every form (Mondfeuer instead of
-- Heilende Berührung in Cat and Bear Form, the macros leave the form first).
-- No button appears twice on the bars you see at the same time.
-- Forms are not placed: the game's stance bar has them, bound to Alt+1-5.
local LAYOUT_VERSION = 3
local LAYOUT = {
  -- Bar 1 caster (1-12) and Moonkin (109-120)
  ["DM Zorn"]         = { 1, 109 },                 -- 1
  ["DM Mondfeuer"]    = { 2, 110, 82, 94, 106 },    -- 2, and X on the Cat, Prowl and Bear bars
  ["DM Sternenfeuer"] = { 3, 111 },                 -- 3
  ["DM Insekten"]     = { 4, 112 },                 -- 4
  ["DM Hurrikan"]     = { 5, 113 },                 -- 5
  ["DM Feenfeuer"]    = { 6, 114 },                 -- Q
  ["DM Wucherwurz"]   = { 7, 115 },                 -- E
  ["DM Winterschlaf"] = { 8, 116 },                 -- R
  ["DM TierBesaenft"] = { 9, 117 },                 -- F
  ["DM HeilBeruehr"]  = { 10, 118 },                -- X
  ["DM Verjuengung"]  = { 11, 119, 83, 95, 107 },   -- C in every form
  ["DM Nachwachsen"]  = { 12, 120, 84, 96, 108 },   -- V in every form
  -- Bar 1 Cat Form (73-84) and Cat Form + Prowl (85-96)
  ["DM Klaue"]        = { 73, 85 },                 -- 1
  ["DM Krallenhieb"]  = { 74, 86 },                 -- 2
  ["DM WilderBiss"]   = { 75, 87 },                 -- 3
  ["DM Zerfetzen"]    = { 76, 88 },                 -- 4
  ["DM UrtBiss"]      = { 77, 89 },                 -- 5
  ["DM Schreddern"]   = { 78, 90 },                 -- Q
  ["DM Verheeren"]    = { 79, 91 },                 -- E
  ["DM Anspringen"]   = { 80, 92 },                 -- R
  ["DM Schleichen"]   = { 81, 93 },                 -- F
  -- Bar 1 Bear Form (97-108)
  ["DM Zermalmen"]    = { 97 },                     -- 1
  ["DM Aufschlitzen"] = { 98 },                     -- 2
  ["DM Prankenhieb"]  = { 99 },                     -- 3
  ["DM DemoGebr"]     = { 100 },                    -- 4
  ["DM Wutanfall"]    = { 101 },                    -- 5
  ["DM Knurren"]      = { 102 },                    -- Q
  ["DM Hieb"]         = { 103 },                    -- E
  ["DM WildeAttacke"] = { 104 },                    -- R
  ["DM RasendeRegen"] = { 105 },                    -- F
  -- Bar 2 (61-72, Shift, same in every form): heals, cleanses, resurrection, defensives
  ["DM Anregen"]      = { 61 },                     -- Shift-1
  ["DM Gelassenh"]    = { 62 },                     -- Shift-2
  ["DM Wiedergeburt"] = { 63 },                     -- Shift-3
  ["DM Wiederbeleb"]  = { 64 },                     -- Shift-4
  ["DM VergHeilen"]   = { 66 },                     -- Shift-Q
  ["DM VergAufheben"] = { 66, replaces = { "DM VergHeilen" } },
  ["DM FluchAufheb"]  = { 67 },                     -- Shift-E
  ["DM Baumrinde"]    = { 68 },                     -- Shift-R
  ["DM GriffNatur"]   = { 69 },                     -- Shift-F
  ["DM SchnellNatur"] = { 70 },                     -- Shift-X: instant Heilende Berührung (X)
  ["DM RascheHeil"]   = { 71 },                     -- Shift-C: eats the Verjüngung on C
  ["DM Wildwuchs"]    = { 72 },                     -- Shift-V: group HoT next to Nachwachsen (V)
  -- Bar 3 (49-60, Ctrl, same in every form): buffs, Cat and Bear extras
  ["DM MalWildnis"]   = { 49 },                     -- Ctrl-1
  ["DM GabeWildnis"]  = { 50 },                     -- Ctrl-2
  ["DM Dornen"]       = { 51 },                     -- Ctrl-3
  ["DM Spurt"]        = { 54 },                     -- Ctrl-Q
  ["DM Ducken"]       = { 55 },                     -- Ctrl-E
  ["DM HerausGebr"]   = { 56 },                     -- Ctrl-R
}

-- Earlier layouts, used once to move existing buttons to the current one.
-- Layout 1 (versions 1.1-1.5) lists only the slots that differ from layout 2.
local OLD_LAYOUTS = {
  [1] = {
    ["DM HeilBeruehr"] = { 10, 61 }, ["DM Verjuengung"] = { 11, 62 }, ["DM Nachwachsen"] = { 12, 63 },
    ["DM RascheHeil"] = { 64 }, ["DM Wildwuchs"] = { 65 }, ["DM SchnellNatur"] = { 66 },
    ["DM Gelassenh"] = { 67 }, ["DM Anregen"] = { 68 }, ["DM Wiedergeburt"] = { 69 },
    ["DM Wiederbeleb"] = { 70 }, ["DM VergHeilen"] = { 71 }, ["DM VergAufheben"] = { 71 },
    ["DM FluchAufheb"] = { 72 }, ["DM Spurt"] = { 82, 94 }, ["DM Ducken"] = { 83, 95 },
    ["DM HerausGebr"] = { 106 }, ["DM Baer"] = { 54 }, ["DM Terrorbaer"] = { 54 },
    ["DM Katze"] = { 55 }, ["DM Mondkin"] = { 56 }, ["DM Reise"] = { 57 }, ["DM Wasser"] = { 58 },
    ["DM Mondfeuer"] = { 2, 110 },
  },
  -- Layout 2 (version 1.6), complete
  [2] = {
    ["DM Zorn"] = { 1, 109 }, ["DM Mondfeuer"] = { 2, 110, 82, 94, 106 }, ["DM Sternenfeuer"] = { 3, 111 },
    ["DM Insekten"] = { 4, 112 }, ["DM Hurrikan"] = { 5, 113 }, ["DM Feenfeuer"] = { 6, 114 },
    ["DM Wucherwurz"] = { 7, 115 }, ["DM Winterschlaf"] = { 8, 116 }, ["DM TierBesaenft"] = { 9, 117 },
    ["DM HeilBeruehr"] = { 10, 118 }, ["DM Verjuengung"] = { 11, 119, 83, 95, 107 },
    ["DM Nachwachsen"] = { 12, 120, 84, 96, 108 },
    ["DM Klaue"] = { 73, 85 }, ["DM Schreddern"] = { 74, 86 }, ["DM Krallenhieb"] = { 75, 87 },
    ["DM Zerfetzen"] = { 76, 88 }, ["DM WilderBiss"] = { 77, 89 }, ["DM UrtBiss"] = { 78, 90 },
    ["DM Verheeren"] = { 79, 91 }, ["DM Anspringen"] = { 80, 92 }, ["DM Schleichen"] = { 81, 93 },
    ["DM Zermalmen"] = { 97 }, ["DM Prankenhieb"] = { 98 }, ["DM Aufschlitzen"] = { 99 },
    ["DM Knurren"] = { 100 }, ["DM DemoGebr"] = { 101 }, ["DM Hieb"] = { 102 },
    ["DM WildeAttacke"] = { 103 }, ["DM Wutanfall"] = { 104 }, ["DM RasendeRegen"] = { 105 },
    ["DM RascheHeil"] = { 61 }, ["DM Wildwuchs"] = { 62 }, ["DM SchnellNatur"] = { 63 },
    ["DM Gelassenh"] = { 64 }, ["DM Anregen"] = { 65 }, ["DM Wiedergeburt"] = { 66 },
    ["DM Wiederbeleb"] = { 67 }, ["DM VergHeilen"] = { 68 }, ["DM VergAufheben"] = { 68 },
    ["DM FluchAufheb"] = { 69 },
    ["DM MalWildnis"] = { 49 }, ["DM GabeWildnis"] = { 50 }, ["DM Dornen"] = { 51 },
    ["DM GriffNatur"] = { 52 }, ["DM Baumrinde"] = { 53 }, ["DM Spurt"] = { 54 },
    ["DM Ducken"] = { 55 }, ["DM HerausGebr"] = { 56 },
  },
}

---------------------------------------------------------------------------
-- Key bindings: button n of each bar gets key n of KEYS, one bar per modifier.
-- Action Bar 1 changes with the form, so the plain keys follow the form.
-- Druids: Alt+1-5 go to the stance bar instead (FORM_KEYS, found by spell name,
-- so the order doesn't depend on the order the game lists the forms in).
-- Not druid-specific except FORM_KEYS: other classes get Alt+1-5 on Bar 4.
---------------------------------------------------------------------------

local KEYS = { "1", "2", "3", "4", "5", "Q", "E", "R", "F", "X", "C", "V" }
local KEY_BARS = {
  { mod = "",       command = "ACTIONBUTTON",          bar = "Action Bar 1" },
  { mod = "SHIFT-", command = "MULTIACTIONBAR1BUTTON", bar = "Action Bar 2" }, -- slots 61-72
  { mod = "CTRL-",  command = "MULTIACTIONBAR2BUTTON", bar = "Action Bar 3" }, -- slots 49-60
  { mod = "ALT-",   command = "MULTIACTIONBAR3BUTTON", bar = "Action Bar 4" }, -- slots 25-36
}
local FORM_KEYS = {
  DRUID = {
    { "Bärengestalt", "Terrorbärengestalt" }, -- Alt+1
    { "Katzengestalt" },                      -- Alt+2
    { "Reisegestalt" },                       -- Alt+3
    { "Mondkingestalt" },                     -- Alt+4
    { "Wassergestalt" },                      -- Alt+5
  },
}
local KEYS_VERSION = 1

-- Earlier default texts, upgraded automatically when you haven't edited them
local OLD_BODIES = {
  ["DM Mondfeuer"] = { "#showtooltip Mondfeuer\n/cast [@mouseover,harm,nodead][harm,nodead] Elunes Licht\n"
    .. "/cast [@mouseover,harm,nodead][] Mondfeuer" },
}
for _, entry in ipairs(MACROS) do
  if entry[4] == form then -- forms had "!" before version 1.2
    OLD_BODIES[entry[2]] = { "#showtooltip " .. entry[3] .. "\n/cast !" .. entry[3] }
  end
end

-- Spells this addon manages: a plain copy of one of these in a reserved slot
-- gets swapped for the macro version
local MANAGED_SPELLS = {}
for _, entry in ipairs(MACROS) do MANAGED_SPELLS[entry[3]] = true end

---------------------------------------------------------------------------
-- Macro names: each macro is named after its spell. The game allows 16
-- characters, so these few are shortened. (The "DM ..." keys above are only
-- internal ids; macros from version 1.0-1.2 with those names get renamed.)
---------------------------------------------------------------------------

local SHORT_NAMES = {
  ["DM HeilBeruehr"]  = "Heil. Berührung",   -- Heilende Berührung
  ["DM DemoGebr"]     = "Demo. Gebrüll",     -- Demoralisierendes Gebrüll
  ["DM VergHeilen"]   = "Vergiftung heil.",  -- Vergiftung heilen
  ["DM TierBesaenft"] = "Tier besänftig.",   -- Tier besänftigen
  ["DM VergAufheben"] = "Vergiftung aufh.",  -- Vergiftung aufheben
  ["DM HerausGebr"]   = "Heraus. Gebrüll",   -- Herausforderndes Gebrüll
  ["DM SchnellNatur"] = "Schnelligkeit",     -- Schnelligkeit der Natur + Heilende Berührung
  ["DM RasendeRegen"] = "Rasende Regen.",    -- Rasende Regeneration
  ["DM Terrorbaer"]   = "Terrorbär",         -- Terrorbärengestalt
  ["DM UrtBiss"]      = "Urtüml. Biss",      -- Urtümlicher Biss
}

local NAME = {} -- internal id -> macro name in the game
for _, entry in ipairs(MACROS) do
  NAME[entry[2]] = SHORT_NAMES[entry[2]] or entry[3]
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
end

local function IsDruid()
  local _, class = UnitClass("player")
  return class == "DRUID"
end

-- Names of every spell in your spellbook (modern API first, Classic API as fallback)
local function KnownSpells()
  local known = {}
  if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
      local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
      if info then
        for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
          local name = C_SpellBook.GetSpellBookItemName(slot, bank)
          if name then known[name] = true end
        end
      end
    end
  elseif GetNumSpellTabs then
    for tab = 1, GetNumSpellTabs() do
      local _, _, offset, count = GetSpellTabInfo(tab)
      for slot = offset + 1, offset + count do
        local name = GetSpellBookItemName(slot, BOOKTYPE_SPELL or "spell")
        if name then known[name] = true end
      end
    end
  end
  return known
end

local function FreeSlots()
  local numGlobal, numChar = GetNumMacros()
  local maxGlobal = MAX_ACCOUNT_MACROS or 120
  local maxChar = MAX_CHARACTER_MACROS or 18
  return maxGlobal - numGlobal, maxChar - numChar
end

local pendingAfterCombat = false
local db -- AutoSetupCharDB (per character), set at login
local Dedupe, MigrateLayout -- defined further down

---------------------------------------------------------------------------
-- Create missing macros (and with overwrite, reset changed ones)
---------------------------------------------------------------------------

local function Sync(verbose, overwrite)
  if not IsDruid() then
    if verbose then Print("This character is not a druid, so nothing was created.") end
    return
  end
  if InCombatLockdown() then
    pendingAfterCombat = true
    if verbose then Print("In combat. The macros will be set up when combat ends.") end
    return
  end

  local known = KnownSpells()
  local level = UnitLevel("player") or 1
  local created, updated, upgraded, noRoom, failed = {}, 0, 0, {}, {}
  local missing = {}

  -- Rename macros from older versions ("DM Zorn" -> "Zorn"); bar buttons follow the macro
  local renamed = 0
  for _, entry in ipairs(MACROS) do
    local id, name = entry[2], NAME[entry[2]]
    local oldIndex = GetMacroIndexByName(id)
    if oldIndex and oldIndex > 0 and GetMacroIndexByName(name) == 0 then
      local _, icon, oldBody = GetMacroInfo(oldIndex)
      local ok = pcall(EditMacro, oldIndex, name, icon or ICON, oldBody)
      if ok and GetMacroIndexByName(name) > 0 then renamed = renamed + 1 end
    end
  end
  if renamed > 0 then Print("Renamed " .. renamed .. " macro(s) to their spell names.") end

  for _, entry in ipairs(MACROS) do
    local reqLevel, spell, build, optional = entry[1], entry[3], entry[4], entry[5]
    local name = NAME[entry[2]]
    if known[spell] then
      local body = build(spell)
      local index = GetMacroIndexByName(name)
      if index and index > 0 then
        local _, icon, oldBody = GetMacroInfo(index)
        oldBody = (oldBody or ""):gsub("%s+$", "")
        local outdated = false
        for _, old in ipairs(OLD_BODIES[entry[2]] or {}) do
          if oldBody == old then outdated = true end
        end
        if (overwrite or outdated) and oldBody ~= body then
          local ok = pcall(EditMacro, index, name, icon or ICON, body)
          if not ok then
            failed[#failed + 1] = name
          elseif overwrite then
            updated = updated + 1
          else
            upgraded = upgraded + 1
          end
        end
      else
        local freeGlobal, freeChar = FreeSlots()
        local perCharacter
        if freeChar > 0 then
          perCharacter = true
        elseif freeGlobal > 0 then
          perCharacter = false
        end
        if perCharacter == nil then
          noRoom[#noRoom + 1] = name
        else
          local ok = pcall(CreateMacro, name, ICON, body, perCharacter)
          if ok and GetMacroIndexByName(name) > 0 then
            created[#created + 1] = spell
          else
            failed[#failed + 1] = name
          end
        end
      end
    elseif not optional and level >= reqLevel then
      missing[#missing + 1] = spell
    end
  end

  if #created > 0 then
    local hint = (db and db.barsEnabled) and "" or " Open /m to drag them onto your bars, or type /autosetup bars."
    Print(#created .. " new macro(s): " .. table.concat(created, ", ") .. "." .. hint)
  end
  if updated > 0 then
    Print(updated .. " macro(s) reset to the default text.")
  end
  if upgraded > 0 then
    Print(upgraded .. " macro(s) you hadn't edited were updated to the new text.")
  end
  if #noRoom > 0 then
    Print("|cffff4040No free macro slots|r for: " .. table.concat(noRoom, ", ") .. ". Delete some macros and type /autosetup.")
  end
  if #failed > 0 then
    Print("|cffff4040Could not save|r: " .. table.concat(failed, ", ") .. ".")
  end
  if verbose then
    if #created == 0 and updated == 0 and #noRoom == 0 and #failed == 0 then
      Print("All macros for the spells you know are already there.")
    end
    if #missing > 0 then
      Print("Not in your spellbook yet (visit the trainer, or the German name differs): "
        .. table.concat(missing, ", "))
    end
  end
end

local function DeleteAll()
  if InCombatLockdown() then
    Print("Can't delete macros in combat.")
    return
  end
  local count = 0
  for _, entry in ipairs(MACROS) do
    for _, name in ipairs({ NAME[entry[2]], entry[2] }) do -- current and pre-1.3 name
      local index = GetMacroIndexByName(name)
      if index and index > 0 then
        DeleteMacro(index)
        count = count + 1
      end
    end
  end
  if db then db.placed = {} end
  Print(count .. " macro(s) deleted.")
end

---------------------------------------------------------------------------
-- Action bar placement
---------------------------------------------------------------------------

local function SlotLabel(slot)
  local n = (slot - 1) % 12 + 1
  if slot <= 12 then return "Bar 1 button " .. n
  elseif slot >= 25 and slot <= 36 then return "Bar 4 button " .. n
  elseif slot >= 37 and slot <= 48 then return "Bar 5 button " .. n
  elseif slot >= 49 and slot <= 60 then return "Bar 3 button " .. n
  elseif slot >= 61 and slot <= 72 then return "Bar 2 button " .. n
  elseif slot >= 73 and slot <= 84 then return "Cat bar button " .. n
  elseif slot >= 85 and slot <= 96 then return "Prowl bar button " .. n
  elseif slot >= 97 and slot <= 108 then return "Bear bar button " .. n
  elseif slot >= 109 and slot <= 120 then return "Moonkin bar button " .. n
  end
  return "slot " .. slot
end

local function SpellNameFromID(id)
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
end

-- What sits in a slot: nil (empty), "macro" + name, "spell" + name, or another type
local function SlotContent(slot)
  local has = HasAction or (C_ActionBar and C_ActionBar.HasAction)
  if not has(slot) then return nil end
  local actionType, id = GetActionInfo(slot)
  if actionType == "macro" then return "macro", GetActionText(slot) end
  if actionType == "spell" then return "spell", SpellNameFromID(id) end
  return actionType or "something", nil
end

-- true = may place, "same" = already there, false + holder = something of yours
-- id = internal id, layout = its LAYOUT entry
local function SlotFree(slot, id, layout)
  local kind, what = SlotContent(slot)
  if kind == nil then return true end
  if kind == "macro" then
    if what == NAME[id] then return "same" end
    if what == id then return true end -- this macro under its pre-1.3 name
    if layout.replaces then
      for _, old in ipairs(layout.replaces) do
        if what == NAME[old] or what == old then return true end
      end
    end
    return false, what or "a macro"
  end
  if kind == "spell" and what and MANAGED_SPELLS[what] then return true end
  return false, what or kind
end

local function PutMacro(name, slot)
  if GetCursorInfo() then return false end -- don't drop what you're holding
  local ok = pcall(function()
    PickupMacro(name)
    PlaceAction(slot)
    ClearCursor()
  end)
  if not ok then ClearCursor() end
  return ok
end

local function PlaceAll(explicit, force)
  if not IsDruid() or not db then return end
  if InCombatLockdown() then
    pendingAfterCombat = true
    if explicit then Print("In combat. Your bars will be set up when combat ends.") end
    return
  end

  local known = KnownSpells()
  local usable = {}
  for _, entry in ipairs(MACROS) do
    if known[entry[3]] and GetMacroIndexByName(NAME[entry[2]]) > 0 then usable[entry[2]] = true end
  end
  -- An older macro whose successor you know (Vergiftung heilen -> aufheben, Bär -> Terrorbär)
  local superseded = {}
  for id, layout in pairs(LAYOUT) do
    if usable[id] and layout.replaces then
      for _, old in ipairs(layout.replaces) do superseded[old] = true end
    end
  end

  local placed, taken, busyCursor = 0, {}, false
  for _, entry in ipairs(MACROS) do
    local id = entry[2]
    local layout = LAYOUT[id]
    if layout and usable[id] and not superseded[id] and (explicit or not db.placed[id]) then
      local done = true
      for _, slot in ipairs(layout) do
        local free, holder = SlotFree(slot, id, layout)
        if free == false and force then free = true end
        if free == true then
          if PutMacro(NAME[id], slot) then
            placed = placed + 1
          else
            done, busyCursor = false, true
          end
        elseif free == false then
          taken[#taken + 1] = SlotLabel(slot) .. " (" .. tostring(holder) .. ")"
        end
      end
      if done then db.placed[id] = true end
    end
  end

  if placed > 0 then Print("Put " .. placed .. " macro button(s) on your action bars.") end
  if #taken > 0 then
    Print("Left alone because something of yours is there: " .. table.concat(taken, ", ")
      .. ". Use /autosetup bars force to overwrite those slots.")
  end
  if busyCursor then Print("You were holding something on the cursor, so some buttons wait until next time.") end
  if explicit and placed == 0 and #taken == 0 and not busyCursor then
    Print("Your bars already have every macro for the spells you know.")
  end
end

-- Stop the game from dropping plain spell copies onto your bars when you learn a spell
local function StopAutoPush()
  if not GetCVar then return end
  local ok, value = pcall(GetCVar, "AutoPushSpellToActionBar")
  if ok and value ~= nil and value ~= "0" then
    if db.autoPushWas == nil then db.autoPushWas = value end
    pcall(SetCVar, "AutoPushSpellToActionBar", "0")
  end
end

local function ReportRemoved(removed, what)
  if #removed > 0 then
    Print("Removed " .. #removed .. " " .. what .. ": " .. table.concat(removed, ", ") .. ".")
  end
end

---------------------------------------------------------------------------
-- Action Bars 2-5 on (same as ticking them in Options > Gameplay > Action Bars)
---------------------------------------------------------------------------

local unpack = unpack or table.unpack

-- true = Bars 2-5 are on, false = some are off, nil = the game can't tell us
local function BarsShown()
  if not GetActionBarToggles then return nil end
  local b2, b3, b4, b5 = GetActionBarToggles()
  return (b2 and b3 and b4 and b5) and true or false
end

-- Returns whether they're on now, and whether they had to be turned on
local function ShowBars()
  local before = BarsShown()
  if before ~= false or InCombatLockdown() then return before, false end
  -- The options panel's own settings keep its checkboxes in step
  if Settings and Settings.SetValue then
    for n = 2, 5 do pcall(Settings.SetValue, "PROXY_SHOW_ACTIONBAR_" .. n, true) end
  end
  if not BarsShown() and SetActionBarToggles then
    local count = select("#", GetActionBarToggles())
    local toggles = { GetActionBarToggles() }
    for i = 1, 4 do toggles[i] = true end
    if count == 4 and GetCVar then -- Classic: the 5th argument is "always show action bars"
      toggles[5] = GetCVar("alwaysShowActionBars") == "1"
      count = 5
    end
    pcall(SetActionBarToggles, unpack(toggles, 1, math.max(count, 4)))
    if MultiActionBar_Update then pcall(MultiActionBar_Update) end
  end
  return BarsShown(), true
end

local function ReportBars(shown, tried)
  if not tried then return end
  if shown then
    Print("Turned on Action Bars 2-5.")
  else
    Print("|cffff4040Couldn't turn on Action Bars 2-5.|r Tick them in Options > Gameplay > Action Bars.")
  end
end

---------------------------------------------------------------------------
-- Key bindings (see KEYS above). Saved as this character's own key set, so
-- your other characters keep theirs. The keys' old actions are remembered and
-- /autosetup keys undo puts them back. A key you rebind yourself is left alone.
---------------------------------------------------------------------------

local function PlayerClass()
  local _, class = UnitClass("player")
  return class
end

local function StanceIndex(names)
  if not (GetNumShapeshiftForms and GetShapeshiftFormInfo) then return nil end
  for i = 1, GetNumShapeshiftForms() or 0 do
    local _, _, _, spellID = GetShapeshiftFormInfo(i)
    local name = spellID and SpellNameFromID(spellID)
    for _, wanted in ipairs(names) do
      if name == wanted then return i end
    end
  end
end

-- Every key this addon binds, in order, and the action it should have now
local function KeyPlan()
  local plan, order = {}, {}
  for _, bar in ipairs(KEY_BARS) do
    for i, key in ipairs(KEYS) do
      local combo = bar.mod .. key
      plan[combo] = bar.command .. i
      order[#order + 1] = combo
    end
  end
  -- A form you haven't learned yet keeps its Bar 4 button until you learn it
  local forms = FORM_KEYS[PlayerClass()]
  if forms then
    local claimed, free = {}, {}
    for i, names in ipairs(forms) do
      local index = StanceIndex(names)
      if index then
        plan["ALT-" .. KEYS[i]] = "SHAPESHIFTBUTTON" .. index
        claimed[index] = true
      else
        free[#free + 1] = i
      end
    end
    -- A form under a name we don't know (German name differs, new form) gets the next free Alt key
    for index = 1, (GetNumShapeshiftForms and GetNumShapeshiftForms() or 0) do
      if not claimed[index] and #free > 0 then
        plan["ALT-" .. KEYS[table.remove(free, 1)]] = "SHAPESHIFTBUTTON" .. index
      end
    end
  end
  return plan, order
end

local function Bind(combo, command)
  local ok, result
  if command then ok, result = pcall(SetBinding, combo, command) else ok, result = pcall(SetBinding, combo) end
  return ok and result ~= false
end

local function KeysAvailable()
  return SetBinding and GetBindingAction and SaveBindings and true or false
end

local function SaveKeys()
  pcall(SaveBindings, CHARACTER_BINDINGS or 2)
end

local function KeyLabel(combo)
  local ok, text = pcall(GetBindingText, combo)
  return (ok and type(text) == "string" and text ~= "") and text or combo
end

local function ActionLabel(command)
  return _G["BINDING_NAME_" .. command] or command
end

-- Bar buttons, bar pages and the pet/stance bars: not worth listing one by one
local function IsBarCommand(command)
  return command:match("^ACTIONBUTTON%d") or command:match("^MULTIACTIONBAR%d") or command:match("^ACTIONPAGE%d")
    or command:match("^BONUSACTIONBUTTON%d") or command:match("^SHAPESHIFTBUTTON%d")
end

local function PrintKeyMap()
  local forms = FORM_KEYS[PlayerClass()]
  Print("Keys: 1-5 Q E R F X C V = Action Bar 1 (changes with your form). Shift = Action Bar 2"
    .. (forms and " (heals, cleanses, rez)" or "") .. ". Ctrl = Action Bar 3"
    .. (forms and " (buffs, Cat and Bear extras)" or "") .. ".")
  if forms then
    Print("Alt+1-5 = Bear, Cat, Travel, Moonkin, Aquatic Form. Alt+Q to Alt+V = Action Bar 4, free for your items and mounts.")
  else
    Print("Alt = Action Bar 4.")
  end
end

local function SetupKeys(explicit)
  if not db then return end
  if not KeysAvailable() then
    if explicit then Print("This game version doesn't let addons change key bindings.") end
    return
  end
  if InCombatLockdown() then
    pendingAfterCombat = true
    db.keysWanted = true
    if explicit then Print("In combat. Your keys will be set up when combat ends.") end
    return
  end
  db.keysWanted = nil
  local keys = type(db.keys) == "table" and db.keys or { backup = {}, set = {} }
  db.keys = keys
  local plan, order = KeyPlan()
  local changed, moved, movedBars = 0, {}, 0
  for _, combo in ipairs(order) do
    local want = plan[combo]
    local have = GetBindingAction(combo) or ""
    if keys.backup[combo] == nil then keys.backup[combo] = have end
    if have == want then
      keys.set[combo] = want
    elseif Bind(combo, want) then
      changed = changed + 1
      if have ~= "" and not keys.set[combo] then
        if IsBarCommand(have) then
          movedBars = movedBars + 1
        else
          moved[#moved + 1] = KeyLabel(combo) .. " (" .. ActionLabel(have) .. ")"
        end
      end
      keys.set[combo] = want
    end
  end
  keys.version = KEYS_VERSION
  SaveKeys()
  if changed > 0 then
    PrintKeyMap()
    if #moved > 0 then
      Print("These keys did something else before: " .. table.concat(moved, ", ")
        .. (movedBars > 0 and (", and " .. movedBars .. " key(s) for bar pages or other bars") or "")
        .. ". Rebind those actions in Options > Keybindings if you need them.")
    end
    if (keys.backup["Q"] or ""):match("^STRAFE") then
      Print("Q and E no longer strafe: hold the right mouse button and use A and D.")
    end
    Print("These keys are saved for this character only. /autosetup keys undo puts your old keys back.")
  elseif explicit then
    PrintKeyMap()
    Print("Your keys were already set up like this.")
  end
end

-- After learning a form: move its Alt key from Bar 4 to the stance bar
local function RefreshKeys()
  if not db or type(db.keys) ~= "table" or not KeysAvailable() or InCombatLockdown() then return end
  local plan = KeyPlan()
  local changed = false
  for combo, want in pairs(plan) do
    local set = db.keys.set[combo]
    if set and set ~= want and (GetBindingAction(combo) or "") == set then
      if Bind(combo, want) then
        db.keys.set[combo] = want
        changed = true
      end
    end
  end
  if changed then SaveKeys() end
end

local function UndoKeys()
  if not db or type(db.keys) ~= "table" then
    Print("Auto Setup hasn't changed your keys.")
    if db then db.keys = false end
    return
  end
  if not KeysAvailable() then return end
  if InCombatLockdown() then
    Print("Can't change key bindings in combat. Try again after the fight.")
    return
  end
  local restored, kept = 0, {}
  for combo, old in pairs(db.keys.backup) do
    local now = GetBindingAction(combo) or ""
    if now == (db.keys.set[combo] or "") then
      if Bind(combo, old ~= "" and old or nil) and old ~= now then restored = restored + 1 end
    else
      kept[#kept + 1] = KeyLabel(combo)
    end
  end
  SaveKeys()
  db.keys = false -- don't set them up again by itself; /autosetup keys does
  Print("Your old keys are back (" .. restored .. " key(s) changed).")
  if #kept > 0 then
    table.sort(kept)
    Print("Left alone because you changed them yourself: " .. table.concat(kept, ", ") .. ".")
  end
end

local function EnableBars(force)
  db.barsEnabled = true
  StopAutoPush()
  ReportBars(ShowBars())
  if not InCombatLockdown() then db.barsShown = true end -- in combat: AutoSetup does it afterwards
  if db.keys == nil then SetupKeys(false) end
  if (db.layoutVersion or 1) < LAYOUT_VERSION then MigrateLayout() end
  Sync(true, false)
  PlaceAll(true, force)
  ReportRemoved(Dedupe(false), "plain spell button(s) whose macro is already on your bars")
  Print("Auto-placing is on for this character.")
end

-- Bars 2-5 and keys, once per character, without being asked. Skipped if you
-- turned auto-placing off (/autosetup bars off); keys also if you undid them.
local function AutoSetup()
  if not db or not db.barsEnabled or not IsDruid() or InCombatLockdown() then return end
  if not db.barsShown then
    StopAutoPush()
    ReportBars(ShowBars())
    db.barsShown = true -- once: if you hide a bar later, it stays hidden
  end
  if db.keys == nil then SetupKeys(false) end
end

local function DisableBars()
  db.barsEnabled = false
  if db.autoPushWas ~= nil then
    pcall(SetCVar, "AutoPushSpellToActionBar", db.autoPushWas)
    db.autoPushWas = nil
  end
  Print("Auto-placing is off. Your bars stay as they are.")
end

---------------------------------------------------------------------------
-- /autosetup rename: give your own macros (e.g. one called "f") the name of
-- the spell they cast. Your macro's text stays; if the addon already made a
-- macro for that spell, the addon's copy is deleted and yours takes its buttons.
---------------------------------------------------------------------------

local SPELL_TO_ID = {}
for _, entry in ipairs(MACROS) do SPELL_TO_ID[entry[3]] = entry[2] end

local OUR_NAMES = {}
for id, name in pairs(NAME) do OUR_NAMES[id], OUR_NAMES[name] = true, true end

local FORMS = {
  ["Bärengestalt"] = true, ["Terrorbärengestalt"] = true, ["Katzengestalt"] = true,
  ["Wassergestalt"] = true, ["Reisegestalt"] = true, ["Mondkingestalt"] = true,
}

local MACRO_COMMANDS = {
  ["#showtooltip"] = true, ["/cast"] = true, ["/use"] = true,
  ["/castsequence"] = true, ["/castrandom"] = true,
}

-- Druid spells a macro casts (in order) and the spell named after #showtooltip
local function SpellsInBody(body)
  local order, found, tooltip = {}, {}, nil
  for line in (body .. "\n"):gmatch("([^\n]*)\n") do
    local cmd, rest = line:match("^%s*([#/]%S+)%s*(.*)$")
    if cmd and MACRO_COMMANDS[cmd:lower()] then
      rest = rest:gsub("%b[]", ""):gsub("reset=%S+", "")
      for part in rest:gmatch("[^;,]+") do
        local spell = part:gsub("^%s*!?", ""):gsub("%(.-%)%s*$", ""):match("^%s*(.-)%s*$")
        if SPELL_TO_ID[spell] then
          if cmd:lower() == "#showtooltip" then
            tooltip = spell
          elseif not found[spell] then
            found[spell] = true
            order[#order + 1] = spell
          end
        end
      end
    end
  end
  return order, found, tooltip
end

-- Which spell the macro is "for"; nil + candidates when it can't tell
local function PickSpell(order, found, tooltip)
  if found["Schnelligkeit der Natur"] then return "Schnelligkeit der Natur" end
  local cands = {}
  for _, spell in ipairs(order) do
    if not FORMS[spell] then cands[#cands + 1] = spell end -- "/cast !Katzengestalt" is only a helper line
  end
  if #cands == 0 then cands = order end
  if #cands == 1 then return cands[1] end
  if tooltip then
    for _, spell in ipairs(cands) do if spell == tooltip then return spell end end
    if #cands == 0 then return tooltip end
  end
  return nil, cands
end

-- Account macros are 1-120, character macros come after; scan generously
local MAX_MACRO_INDEX = (MAX_ACCOUNT_MACROS or 120) + math.max(MAX_CHARACTER_MACROS or 0, 30)

local function AllMacros()
  local list = {}
  for index = 1, MAX_MACRO_INDEX do
    local name, icon, body = GetMacroInfo(index)
    if name then list[#list + 1] = { name = name, icon = icon, body = body or "" } end
  end
  return list
end

local function FindMacro(name, body)
  for index = 1, MAX_MACRO_INDEX do
    local n, _, b = GetMacroInfo(index)
    if n == name and (b or "") == body then return index end
  end
end

local function MacroSlots(name)
  local list = {}
  for slot = 1, 120 do
    local kind, what = SlotContent(slot)
    if kind == "macro" and what == name then list[#list + 1] = slot end
  end
  return list
end

local function RenameOwn()
  if not IsDruid() then return end
  if InCombatLockdown() then
    Print("Can't rename macros in combat. Try again after the fight.")
    return
  end
  local claimed, renamed, unclear = {}, {}, {}
  for _, m in ipairs(AllMacros()) do
    if not OUR_NAMES[m.name] then
      local order, found, tooltip = SpellsInBody(m.body)
      if #order > 0 or tooltip then
        local spell, cands = PickSpell(order, found, tooltip)
        local id = spell and SPELL_TO_ID[spell]
        if not id then
          unclear[#unclear + 1] = m.name .. " (casts " .. table.concat(cands, ", ") .. ")"
        elseif claimed[id] then
          unclear[#unclear + 1] = m.name .. " (another macro of yours is already " .. NAME[id] .. ")"
        else
          claimed[id] = true
          local target = NAME[id]
          local buttons = {}
          local ourIndex = GetMacroIndexByName(target)
          if ourIndex > 0 then
            buttons = MacroSlots(target) -- the addon's copy: yours takes over its buttons
            DeleteMacro(ourIndex)
          end
          local index = FindMacro(m.name, m.body)
          if index and pcall(EditMacro, index, target, m.icon or ICON, m.body) then
            renamed[#renamed + 1] = m.name .. " -> " .. target
            for _, slot in ipairs(buttons) do PutMacro(target, slot) end
            -- Already on a bar somewhere: don't add a second button in the addon's layout
            if db and #MacroSlots(target) > 0 then db.placed[id] = true end
          end
        end
      end
    end
  end
  if #renamed > 0 then
    Print("Renamed " .. #renamed .. " of your macros: " .. table.concat(renamed, ", ") .. ".")
  else
    Print("None of your own macros needed a new name.")
  end
  if #unclear > 0 then
    Print("Not renamed, rename these yourself: " .. table.concat(unclear, "; ") .. ".")
  end
end

---------------------------------------------------------------------------
-- Duplicate buttons
-- Action Bar 1 shows a different page per form; Action Bars 2-5 (slots 25-72)
-- are the same in every form. A button is a duplicate only if, in every form
-- where you can see it, the addon's macro for that spell is on another button
-- you can see too. Copies that are the only way to cast a spell in some form stay.
---------------------------------------------------------------------------

local PAGES = { { 1, 12 }, { 73, 84 }, { 85, 96 }, { 97, 108 }, { 109, 120 } } -- caster, Cat, Prowl, Bear, Moonkin

local function IsShared(slot) return slot >= 25 and slot <= 72 end
local function PageOf(slot)
  for page, range in ipairs(PAGES) do
    if slot >= range[1] and slot <= range[2] then return page end
  end
end
local function VisibleOn(slot, page) return IsShared(slot) or PageOf(slot) == page end

local function RemoveAction(slot)
  if GetCursorInfo() then return false end
  local ok = pcall(function()
    PickupAction(slot)
    ClearCursor()
  end)
  if not ok then ClearCursor() end
  return ok
end

local MACRO_TO_ID, SPELL_OF = {}, {}
for id, name in pairs(NAME) do MACRO_TO_ID[name], MACRO_TO_ID[id] = id, id end
for _, entry in ipairs(MACROS) do SPELL_OF[entry[2]] = entry[3] end

-- macros = false: only plain spells; true: also extra copies of the addon's macros
Dedupe = function(macros)
  if not IsDruid() or InCombatLockdown() or GetCursorInfo() then return {} end
  local copies = {}
  for slot = 1, 120 do
    if IsShared(slot) or PageOf(slot) then
      local kind, what = SlotContent(slot)
      local id
      if kind == "macro" and what then id = MACRO_TO_ID[what]
      elseif kind == "spell" and what then id = SPELL_TO_ID[what] end
      if id and not FORMS[SPELL_OF[id]] then
        local inLayout = false
        if kind == "macro" and what == NAME[id] then
          for _, s in ipairs(LAYOUT[id] or {}) do
            if s == slot then inLayout = true end
          end
        end
        copies[id] = copies[id] or {}
        table.insert(copies[id], { slot = slot, kind = inLayout and "layout" or kind })
      end
    end
  end

  local removed = {}
  for id, list in pairs(copies) do
    if #list > 1 then
      local candidates = {}
      for _, c in ipairs(list) do
        if c.kind == "spell" then candidates[#candidates + 1] = c end
      end
      if macros then
        for i = #list, 1, -1 do
          if list[i].kind == "macro" then candidates[#candidates + 1] = list[i] end
        end
      end
      for _, c in ipairs(candidates) do
        local redundant
        if c.kind == "spell" then
          -- A plain spell next to its macro adds nothing: the macro does the same
          -- and more, and Cat/Bear abilities can't be cast from the caster bar anyway
          redundant = false
          for _, other in ipairs(list) do
            if other.kind ~= "spell" and not other.gone then redundant = true end
          end
        else
          -- An extra macro copy goes only if every form that shows it shows another copy too
          redundant = true
          local pages = IsShared(c.slot) and { 1, 2, 3, 4, 5 } or { PageOf(c.slot) }
          for _, page in ipairs(pages) do
            local covered = false
            for _, other in ipairs(list) do
              if other ~= c and not other.gone and other.kind ~= "spell" and VisibleOn(other.slot, page) then
                covered = true
                break
              end
            end
            if not covered then redundant = false break end
          end
        end
        if redundant and RemoveAction(c.slot) then
          c.gone = true
          removed[#removed + 1] = SlotLabel(c.slot) .. " (" .. NAME[id] .. ")"
        end
      end
    end
  end
  return removed
end

-- One-time move from an older layout (db.layoutVersion) to the current one:
-- our macros leave the slots they had in every layout since then (unless the
-- current layout keeps them there) and are placed again in their new slots.
MigrateLayout = function()
  if not db or not db.barsEnabled or (db.layoutVersion or 1) >= LAYOUT_VERSION then return end
  if InCombatLockdown() or GetCursorInfo() then
    pendingAfterCombat = true
    return
  end
  local moved = 0
  for version = db.layoutVersion or 1, LAYOUT_VERSION - 1 do
    for id, oldSlots in pairs(OLD_LAYOUTS[version] or {}) do
      local keep = {}
      for _, s in ipairs(LAYOUT[id] or {}) do keep[s] = true end
      for _, slot in ipairs(oldSlots) do
        local kind, what = SlotContent(slot)
        if kind == "macro" and (what == NAME[id] or what == id) and not keep[slot] then
          if RemoveAction(slot) then moved = moved + 1 end
        end
      end
      db.placed[id] = nil -- placed again in its new spot
    end
  end
  db.layoutVersion = LAYOUT_VERSION
  PlaceAll(false, false)
  local removed = Dedupe(true)
  if moved > 0 then
    Print("Moved your buttons to the new layout: on Action Bar 1, keys 1-5 are each form's attacks, "
      .. "Q E R F its control and reactive buttons, X C V heals in every form; Action Bar 2 (Shift) holds heals, "
      .. "cleanses and rez, Action Bar 3 (Ctrl) buffs and Cat/Bear extras. Forms stay on the stance bar.")
  end
  ReportRemoved(removed, "duplicate button(s)")
end

---------------------------------------------------------------------------
-- Window and minimap button
---------------------------------------------------------------------------

local store -- AutoSetupDB (account-wide): minimap button position and visibility
local window, listRows, RefreshWindow
local atan2 = math.atan2 or math.atan

local function Confirm(text, onYes)
  if not (StaticPopupDialogs and StaticPopup_Show) then onYes() return end
  if not StaticPopupDialogs["AUTOSETUP_CONFIRM"] then
    StaticPopupDialogs["AUTOSETUP_CONFIRM"] = {
      text = "%s", button1 = YES or "Yes", button2 = NO or "No",
      OnAccept = function(_, data) if data then data() end end,
      timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
  end
  StaticPopup_Show("AUTOSETUP_CONFIRM", text, nil, onYes)
end

local function OpenMacroWindow()
  if ShowMacroFrame then
    ShowMacroFrame()
  else
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    if load then pcall(load, "Blizzard_MacroUI") end
    if MacroFrame and ShowUIPanel then ShowUIPanel(MacroFrame) end
  end
end

local function EntryStatus(entry, known, level)
  local name = NAME[entry[2]]
  if FORMS[entry[3]] and known[entry[3]] then return "|cff80c0ffon the stance bar|r" end
  if not known[entry[3]] then
    if level < entry[1] then return "|cff808080from level " .. entry[1] .. "|r" end
    if entry[5] then return "|cff808080talent / replaced|r" end
    return "|cffff6060not in spellbook|r"
  end
  if GetMacroIndexByName(name) == 0 then return "|cffff8000no macro yet|r" end
  if #MacroSlots(name) > 0 then return "|cff40ff40on your bars|r" end
  return "|cffffff00macro, not on a bar|r"
end

local refreshQueued = false
local function QueueRefresh()
  if refreshQueued then return end
  refreshQueued = true
  C_Timer.After(0.2, function()
    refreshQueued = false
    if window and window:IsShown() then RefreshWindow() end
  end)
end

local function AddTooltip(widget, title, text)
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(title)
    GameTooltip:AddLine(text, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function CreateWindow()
  local ok, f = pcall(CreateFrame, "Frame", nil, UIParent, "BasicFrameTemplateWithInset")
  if not ok or not f then
    f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    if f.SetBackdrop then
      f:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
      })
    end
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
  end
  _G["AutoSetupFrame"] = f
  if UISpecialFrames then table.insert(UISpecialFrames, "AutoSetupFrame") end -- Esc closes it

  f:SetSize(580, 470)
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:Hide()

  local title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -6)
  title:SetText("Auto Setup")

  f.status = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.status:SetPoint("TOPLEFT", 18, -36)
  f.status:SetWidth(544)
  f.status:SetJustifyH("LEFT")

  -- Left column: actions
  local actions = {
    { "Create missing macros", "Makes a macro for every spell you know that doesn't have one yet.",
      function() Sync(true, false) end },
    { "Put macros on bars", "Turns on Action Bars 2-5, puts every macro on its button on the caster, Cat, Bear and Moonkin bars and Action Bars 2 and 3, and keeps doing it for new spells. Your items, mounts and other macros stay.",
      function() EnableBars(false) end },
    { "auto", "Turns automatic placing on the bars on or off for this character.",
      function() if db.barsEnabled then DisableBars() else EnableBars(false) end end },
    { "keys", "1-5 Q E R F X C V: Action Bar 1, which changes with your form. With Shift: Action Bar 2 (heals). With Ctrl: Action Bar 3 (buffs). Alt+1-5: your forms. Alt+Q to Alt+V: Action Bar 4, free for your items. Saved for this character only; undo puts your old keys back.",
      function() if type(db.keys) == "table" then UndoKeys() else SetupKeys(true) end end },
    { "Rename my own macros", "Gives your own macros (e.g. one called f) the name of the spell they cast. Their text stays.",
      function() RenameOwn() end },
    { "Remove duplicates", "Removes plain spells the game put on your bars and extra copies of the addon's macros, when the same spell is already on another button you can see in that form. A copy that's the only way to cast a spell in some form stays.",
      function()
        local removed = Dedupe(true)
        if #removed == 0 then Print("No duplicate buttons found.") end
        ReportRemoved(removed, "duplicate button(s)")
      end },
    { "Overwrite bar slots", "Puts the macros on their buttons even where something of yours is.",
      function() Confirm("Overwrite whatever is on the addon's buttons with its macros?", function() EnableBars(true); RefreshWindow() end) end },
    { "Reset macro text", "Puts the addon's text back into every macro it manages, including your renamed ones.",
      function() Confirm("Replace the text of all addon macros with the default text?", function() Sync(true, true); RefreshWindow() end) end },
    { "Delete addon macros", "Deletes every macro this addon manages, including your renamed ones. Create missing macros brings them back.",
      function() Confirm("Delete all macros made or renamed by Auto Setup?", function() DeleteAll(); RefreshWindow() end) end },
    { "Open macro window", "Opens the game's macro window (/m).",
      function() OpenMacroWindow() end },
  }
  local y = -66
  for _, a in ipairs(actions) do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(190, 26)
    b:SetPoint("TOPLEFT", 16, y)
    b:SetText(a[1])
    b:SetScript("OnClick", function()
      a[3]()
      RefreshWindow()
    end)
    AddTooltip(b, a[1] == "auto" and "Auto-placing" or a[1] == "keys" and "Keybinds" or a[1], a[2])
    if a[1] == "auto" then f.autoButton = b end
    if a[1] == "keys" then f.keysButton = b end
    y = y - 32
  end

  local check = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
  check:SetSize(24, 24)
  check:SetPoint("TOPLEFT", 16, y - 6)
  check:SetScript("OnClick", function(self)
    store.hideMinimap = not self:GetChecked()
    if AutoSetupMinimapButton then
      if store.hideMinimap then AutoSetupMinimapButton:Hide() else AutoSetupMinimapButton:Show() end
    end
  end)
  local checkLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  checkLabel:SetPoint("LEFT", check, "RIGHT", 2, 0)
  checkLabel:SetText("Show minimap button")
  f.minimapCheck = check

  -- Right column: every spell in the order you learn it
  local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  header:SetPoint("TOPLEFT", 226, -66)
  header:SetText("Lvl   Spell                                    Status")

  local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 222, -84)
  scroll:SetPoint("BOTTOMRIGHT", -34, 16)
  local content = CreateFrame("Frame", nil, scroll)
  content:SetSize(320, #MACROS * 18)
  scroll:SetScrollChild(content)

  listRows = {}
  for i, entry in ipairs(MACROS) do
    local rowY = -(i - 1) * 18
    local lvl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lvl:SetPoint("TOPLEFT", 4, rowY)
    lvl:SetWidth(24)
    lvl:SetJustifyH("RIGHT")
    lvl:SetText(entry[1])
    local spell = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    spell:SetPoint("TOPLEFT", 36, rowY)
    spell:SetWidth(170)
    spell:SetJustifyH("LEFT")
    spell:SetText(entry[3])
    local status = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOPLEFT", 210, rowY)
    status:SetWidth(110)
    status:SetJustifyH("LEFT")
    listRows[i] = { status = status }
  end

  f:SetScript("OnShow", function() RefreshWindow() end)
  f:RegisterEvent("UPDATE_MACROS")
  f:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
  f:RegisterEvent("SPELLS_CHANGED")
  f:SetScript("OnEvent", QueueRefresh)
  return f
end

RefreshWindow = function()
  if not window then return end
  local known = KnownSpells()
  local level = UnitLevel("player") or 1
  local learned, withMacro = 0, 0
  for i, entry in ipairs(MACROS) do
    listRows[i].status:SetText(EntryStatus(entry, known, level))
    if known[entry[3]] then
      learned = learned + 1
      if GetMacroIndexByName(NAME[entry[2]]) > 0 then withMacro = withMacro + 1 end
    end
  end
  local auto = db and db.barsEnabled
  local keys = db and type(db.keys) == "table"
  local function onOff(v) return v and "|cff40ff40On|r" or "|cffff4040Off|r" end
  window.status:SetText(("Macros: %d of the %d spells you know.    Auto-placing: %s    Keybinds: %s")
    :format(withMacro, learned, onOff(auto), onOff(keys)))
  window.autoButton:SetText(auto and "Turn auto-placing off" or "Turn auto-placing on")
  window.keysButton:SetText(keys and "Restore my old keys" or "Set up keybinds")
  window.minimapCheck:SetChecked(not (store and store.hideMinimap))
end

local function ToggleWindow()
  if not IsDruid() then
    Print("This character is not a druid.")
    return
  end
  if not window then window = CreateWindow() end
  if window:IsShown() then window:Hide() else window:Show() end
end

local minimapButton
local function UpdateMinimapPosition()
  local angle = math.rad(store.minimapAngle or 200)
  local radius = (Minimap:GetWidth() / 2) + 5
  minimapButton:ClearAllPoints()
  minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function CreateMinimapButton()
  if minimapButton or not Minimap then return end
  local b = CreateFrame("Button", "AutoSetupMinimapButton", Minimap)
  b:SetSize(31, 31)
  b:SetFrameStrata("MEDIUM")
  b:SetFrameLevel(8)
  b:RegisterForClicks("AnyUp")
  b:RegisterForDrag("LeftButton")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local background = b:CreateTexture(nil, "BACKGROUND")
  background:SetSize(20, 20)
  background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  background:SetPoint("TOPLEFT", 7, -5)
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetSize(17, 17)
  icon:SetTexture("Interface\\Icons\\ClassIcon_Druid")
  icon:SetPoint("TOPLEFT", 7, -6)
  local border = b:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetPoint("TOPLEFT")

  b:SetScript("OnClick", function() ToggleWindow() end)
  AddTooltip(b, "Auto Setup", "Click: open or close the window.\nDrag: move this button around the minimap.")
  b:SetScript("OnDragStart", function(self)
    GameTooltip:Hide()
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local scale = Minimap:GetEffectiveScale()
      store.minimapAngle = math.deg(atan2(cy / scale - my, cx / scale - mx))
      UpdateMinimapPosition()
    end)
  end)
  b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

  minimapButton = b
  UpdateMinimapPosition()
  if store.hideMinimap then b:Hide() end
end

---------------------------------------------------------------------------
-- Events: run at login and whenever your spellbook changes (trainer, talents)
---------------------------------------------------------------------------

-- The same addon under its old name: both would place buttons, so we wait until it's gone
local OLD_ADDON = "DruideMakros"
local oldAddonLoaded = false

local scheduled = false
local function Schedule()
  if scheduled then return end
  scheduled = true
  C_Timer.After(2, function()
    scheduled = false
    if not db or oldAddonLoaded then return end
    if InCombatLockdown() then
      pendingAfterCombat = true
      return
    end
    -- First login with this addon: everything is set up without being asked.
    -- Layout version 1 = also clear our buttons from every older layout, in case the
    -- character used "Druide Makros" (its saved settings don't carry over).
    local first = false
    if IsDruid() and db.barsEnabled == nil then
      db.barsEnabled = true
      db.layoutVersion = db.layoutVersion or 1
      first = true
    end
    Sync(false, false)
    if db.barsEnabled and IsDruid() then
      AutoSetup()
      if (db.layoutVersion or 1) < LAYOUT_VERSION then
        MigrateLayout()
      else
        PlaceAll(false, false)
      end
      ReportRemoved(Dedupe(false), "plain spell button(s) the game added; the macro is already on your bars")
    end
    if db.keysWanted then SetupKeys(true) end -- /autosetup keys was typed in combat
    RefreshKeys()
    if first then
      Print("Your macros, bars and keys are set up. Click the druid button on your minimap (or /autosetup ui) "
        .. "to change that; /autosetup bars off stops placing buttons.")
    end
  end)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
pcall(frame.RegisterEvent, frame, "SPELL_PUSHED_TO_ACTIONBAR") -- the game put a new spell on a bar
pcall(frame.RegisterEvent, frame, "UPDATE_SHAPESHIFT_FORMS")   -- a new form on the stance bar
frame:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    AutoSetupCharDB = AutoSetupCharDB or {}
    db = AutoSetupCharDB
    db.placed = db.placed or {}
    AutoSetupDB = AutoSetupDB or {}
    store = AutoSetupDB
    local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    oldAddonLoaded = isLoaded and isLoaded(OLD_ADDON) and true or false
    if oldAddonLoaded then
      C_Timer.After(5, function()
        Print("|cffff4040Druide Makros, the old version of this addon, is still installed.|r Delete the folder "
          .. "Interface\\AddOns\\" .. OLD_ADDON .. " and log in again. Until then Auto Setup does nothing by itself.")
      end)
    end
    if IsDruid() then CreateMinimapButton() end
    if IsDruid() and db.barsEnabled then StopAutoPush() end
    Schedule()
  elseif event == "PLAYER_REGEN_ENABLED" then
    if pendingAfterCombat then
      pendingAfterCombat = false
      Schedule()
    end
  else
    Schedule()
  end
end)

---------------------------------------------------------------------------
-- Slash command
---------------------------------------------------------------------------

SLASH_AUTOSETUP1 = "/autosetup"
SLASH_AUTOSETUP2 = "/dmakros" -- the name before 1.7
SlashCmdList["AUTOSETUP"] = function(msg)
  msg = (msg or ""):lower():match("^%s*(.-)%s*$")
  if msg == "reset" then
    Sync(true, true)
  elseif msg == "delete" then
    DeleteAll()
  elseif msg == "bars" then
    EnableBars(false)
  elseif msg == "bars force" then
    EnableBars(true)
  elseif msg == "bars off" then
    DisableBars()
  elseif msg == "keys" then
    SetupKeys(true)
  elseif msg == "keys undo" or msg == "keys off" then
    UndoKeys()
  elseif msg == "rename" then
    RenameOwn()
  elseif msg == "ui" then
    ToggleWindow()
  elseif msg == "clean" then
    local removed = Dedupe(true)
    if #removed == 0 then Print("No duplicate buttons found.") end
    ReportRemoved(removed, "duplicate button(s)")
  elseif msg == "minimap" then
    store.hideMinimap = not store.hideMinimap
    if minimapButton then
      if store.hideMinimap then minimapButton:Hide() else minimapButton:Show() end
    end
    Print(store.hideMinimap and "Minimap button hidden. /autosetup minimap brings it back."
      or "Minimap button shown.")
  elseif msg == "help" then
    Print("/autosetup ui - open or close the window (same as the minimap button)")
    Print("/autosetup minimap - hide or show the minimap button")
    Print("/autosetup - create macros for newly learned spells and list what's missing")
    Print("/autosetup bars - put the macros on your bars and keep doing it for new spells")
    Print("/autosetup bars force - same, but overwrite whatever is in those slots")
    Print("/autosetup bars off - stop placing buttons")
    Print("/autosetup keys - bind 1-5 Q E R F X C V, with Shift, Ctrl and Alt, to your bars and forms")
    Print("/autosetup keys undo - put back the keys you had before")
    Print("/autosetup rename - name your own macros after the spell they cast")
    Print("/autosetup clean - remove duplicate buttons")
    Print("/autosetup reset - put the default text back into macros you edited")
    Print("/autosetup delete - delete every macro this addon created")
  else
    Sync(true, false)
  end
end

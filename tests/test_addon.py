import sys, lupa
from lupa import LuaRuntime

src = open(sys.argv[1], encoding="utf-8").read()
lua = LuaRuntime(unpack_returned_tuples=True)

stubs = r'''
macros = {}          -- list of {name, icon, body, perChar}
chat = {}
incombat = false
level = 60
spellbook = {}
function UnitClass() return "Druide", "DRUID" end
function UnitLevel() return level end
function InCombatLockdown() return incombat end
DEFAULT_CHAT_FRAME = { AddMessage = function(self, m) table.insert(chat, m) end }
Enum = { SpellBookSpellBank = { Player = 0 } }
C_SpellBook = {
  GetNumSpellBookSkillLines = function() return 1 end,
  GetSpellBookSkillLineInfo = function(i) return { itemIndexOffset = 0, numSpellBookItems = #spellbook } end,
  GetSpellBookItemName = function(slot, bank) return spellbook[slot] end,
}
MAX_ACCOUNT_MACROS = 120
MAX_CHARACTER_MACROS = 18
function GetNumMacros()
  local g, c = 0, 0
  for _, m in ipairs(macros) do if m.perChar then c = c + 1 else g = g + 1 end end
  return g, c
end
function GetMacroIndexByName(n)
  for i, m in ipairs(macros) do if m.name == n then return i end end
  return 0
end
function GetMacroInfo(i) local m = macros[i]; return m.name, m.icon, m.body end
function CreateMacro(name, icon, body, perChar)
  assert(not incombat, "combat")
  assert(#name <= 16, "name too long: " .. name)
  assert(#body <= 255, "body too long: " .. name)
  table.insert(macros, { name = name, icon = icon, body = body, perChar = perChar })
end
function EditMacro(i, name, icon, body) macros[i].body = body end
function DeleteMacro(i) table.remove(macros, i) end
local handlers = {}
function CreateFrame()
  local f = { events = {} }
  function f:RegisterEvent(e) self.events[e] = true end
  function f:SetScript(_, fn) self.fn = fn end
  frameobj = f
  return f
end
C_Timer = { After = function(_, fn) fn() end }
SlashCmdList = {}
function fire(e) frameobj.fn(frameobj, e) end
function slash(msg) SlashCmdList["AUTOSETUP"](msg) end
-- empty action bars: the first login now places buttons by itself
function HasAction() return false end
function GetCursorInfo() end
function PickupMacro() end
function PlaceAction() end
function ClearCursor() end
'''
lua.execute(stubs)
lua.execute(src)
g = lua.globals()

def chat():
    out = list(g.chat.values()); 
    lua.execute("chat = {}")
    return out

# 1) Level 1 character: spellbook has only level-1 spells + racial
lua.execute('level = 1; spellbook = {"Zorn", "Heilende Berührung", "Mal der Wildnis", "Elunes Licht", "Schattenmimik"}')
g.fire("PLAYER_LOGIN")
print("L1 chat:", chat())
print("L1 macros:", [m.name for m in g.macros.values()])

# 2) Learn level 4 spells -> SPELLS_CHANGED creates only new ones
lua.execute('level = 4; table.insert(spellbook, "Mondfeuer"); table.insert(spellbook, "Verjüngung")')
g.fire("SPELLS_CHANGED")
print("L4 chat:", chat())

# 3) In combat: deferred until PLAYER_REGEN_ENABLED
lua.execute('incombat = true; table.insert(spellbook, "Dornen")')
g.fire("SPELLS_CHANGED"); print("combat chat:", chat())
lua.execute('incombat = false'); g.fire("PLAYER_REGEN_ENABLED"); print("after combat:", chat())


# 4) Level 60, full spellbook except Wiederbelebung (simulates a different German name)
import re
entries = re.findall(r'\{\s*(\d+),\s*"([^"]+)",\s*"([^"]+)"', src)
print("entries in list:", len(entries))
spells = [s for _, _, s in entries if s != "Wiederbelebung"] + ["Elunes Licht"]
lua.execute("spellbook = {}; level = 60")
for s in spells:
    g.spellbook[len(g.spellbook) + 1] = s
g.slash("")
for line in chat(): print("L60:", line)
ms = list(g.macros.values())
print("total macros:", len(ms), "per-char:", sum(1 for m in ms if m.perChar), "general:", sum(1 for m in ms if not m.perChar))
print("longest body bytes:", max(len(m.body.encode("utf-8") if isinstance(m.body, str) else m.body) for m in ms))
print("longest name bytes:", max(len(m.name.encode("utf-8")) for m in ms))

# 5) Edit a macro, then reset
idx = g.GetMacroIndexByName("Sternenfeuer")
g.macros[idx].body = "edited"
g.slash("reset"); print("reset:", chat())
print("Sternenfeuer body after reset:\n" + g.macros[g.GetMacroIndexByName("Sternenfeuer")].body)

# 6) Running again does nothing
g.slash(""); print("rerun:", chat())

# 7) Delete
g.slash("delete"); print("delete:", chat(), "left:", len(list(g.macros.values())))

# dump all bodies for review
lua.execute("spellbook = {}")
for s in [s for _, _, s in entries] + ["Elunes Licht"]:
    g.spellbook[len(g.spellbook) + 1] = s
lua.execute("MAX_CHARACTER_MACROS = 100")
g.slash("")
chat()
with open("bodies.txt", "w", encoding="utf-8") as f:
    for m in g.macros.values():
        f.write("== " + m.name + "\n" + m.body + "\n\n")
print("dumped", len(list(g.macros.values())))

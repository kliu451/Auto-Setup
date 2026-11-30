import sys, re
from lupa import LuaRuntime
src = open(sys.argv[1], encoding="utf-8").read()
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute(r'''
macros, chat, incombat, level, spellbook = {}, {}, false, 1, {}
slots = {}      -- slot -> {type=, name=}  (spell or macro or item)
cursor = nil
cvars = { AutoPushSpellToActionBar = "1" }
spellids = {}   -- name -> id ; id -> name
function UnitClass() return "Druide", "DRUID" end
function UnitLevel() return level end
function InCombatLockdown() return incombat end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) table.insert(chat, m) end }
Enum = { SpellBookSpellBank = { Player = 0 } }
C_SpellBook = {
  GetNumSpellBookSkillLines = function() return 1 end,
  GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = #spellbook } end,
  GetSpellBookItemName = function(slot) return spellbook[slot] end,
}
MAX_ACCOUNT_MACROS, MAX_CHARACTER_MACROS = 120, 18
function GetNumMacros() local g,c=0,0 for _,m in ipairs(macros) do if m.perChar then c=c+1 else g=g+1 end end return g,c end
function GetMacroIndexByName(n) for i,m in ipairs(macros) do if m.name==n then return i end end return 0 end
function GetMacroInfo(i) local m=macros[i] if not m then return nil end return m.name,m.icon,m.body end
function CreateMacro(n,i,b,p) assert(not incombat) table.insert(macros,{name=n,icon=i,body=b,perChar=p}) end
function EditMacro(i,n,ic,b) macros[i].body=b end
function DeleteMacro(i) table.remove(macros,i) end
-- action bar API
function HasAction(s) return slots[s] ~= nil end
local nextid = 1000
function spellid(name) if not spellids[name] then nextid=nextid+1 spellids[name]=nextid spellids[nextid]=name end return spellids[name] end
function GetActionInfo(s) local a=slots[s] if not a then return nil end
  if a.type=="spell" then return "spell", spellid(a.name) end
  if a.type=="macro" then return "macro", GetMacroIndexByName(a.name) end
  return a.type, 1 end
function GetActionText(s) local a=slots[s] if a and a.type=="macro" then return a.name end end
C_Spell = { GetSpellName = function(id) return spellids[id] end }
function GetCursorInfo() if cursor then return cursor.type end end
function PickupMacro(n) assert(not incombat, "pickup in combat") if GetMacroIndexByName(n)>0 then cursor={type="macro",name=n} end end
function PlaceAction(s) assert(not incombat) local old=slots[s] slots[s]=cursor cursor=old end
function ClearCursor() cursor=nil end
function GetCVar(k) return cvars[k] end
function SetCVar(k,v) cvars[k]=v end
function CreateFrame() local f={} function f:RegisterEvent() end function f:SetScript(_,fn) self.fn=fn end frameobj=f return f end
C_Timer = { After = function(_, fn) fn() end }
SlashCmdList = {}
function fire(e) frameobj.fn(frameobj, e) end
function slash(m) SlashCmdList["DRUIDEMAKROS"](m) end
function learn(...) for _,n in ipairs({...}) do table.insert(spellbook,n) end end
function unlearn(n) for i,v in ipairs(spellbook) do if v==n then table.remove(spellbook,i) return end end end
function show(s) local a=slots[s] if not a then return "-" end return a.type..":"..a.name end
''')
lua.execute(src)
g = lua.globals()
def chat():
    out = list(g.chat.values()); lua.execute("chat = {}"); return out
def show(*ss): return {s: g.show(s) for s in ss}

# Layout sanity: every macro has a layout entry and vice versa; slot collisions only via replaces
names = re.findall(r'\{\s*\d+,\s*"(DM [^"]+)"', src)
layout = dict(re.findall(r'\["(DM [^"]+)"\]\s*=\s*\{([^}]*)\}', src))
print("macros:", len(names), "layout:", len(layout), "missing layout:", set(names)-set(layout), "extra:", set(layout)-set(names))
used = {}
for n, body in layout.items():
    for s in map(int, re.findall(r'(?<![\w"])(\d+)(?![\w"])', body.split("replaces")[0])):
        used.setdefault(s, []).append(n)
print("shared slots:", {s: v for s, v in used.items() if len(v) > 1})
print("slots out of range:", [s for s in used if not 1 <= s <= 120])

# 1) Fresh level-1 druid, default bar: Zorn in 1, Heilende Berührung in 2
lua.execute('level=1 learn("Zorn","Heilende Berührung","Mal der Wildnis","Elunes Licht") slots[1]={type="spell",name="Zorn"} slots[2]={type="spell",name="Heilende Berührung"} slots[12]={type="item",name="Ruhestein"}')
lua.execute("DruideMakrosCharDB = nil"); g.fire("PLAYER_LOGIN")
print("\n1 login:", chat())
print("  bars untouched:", show(1, 2, 10, 61, 49))
g.slash("bars")
print("1 /dmakros bars:", chat())
print("  ", show(1, 109, 2, 10, 61, 49, 12), "autopush:", g.cvars.AutoPushSpellToActionBar)

# 2) Level 4: learn Moonfire + Rejuvenation -> auto placed
lua.execute('level=4 learn("Mondfeuer","Verjüngung")'); g.fire("SPELLS_CHANGED")
print("\n2 level 4:", chat()); print("  ", show(2, 110, 11, 62))

# 3) Level 10 bear: user put an item on bear bar slot 100 (Knurren's slot)
lua.execute('level=10 slots[100]={type="item",name="Heiltrank"} learn("Dornen","Wucherwurzeln","Griff der Natur","Bärengestalt","Demoralisierendes Gebrüll","Knurren","Zermalmen")')
g.fire("SPELLS_CHANGED"); print("\n3 level 10:", chat()); print("  ", show(97, 100, 101, 54, 51, 52, 7))

# 4) Learning in combat waits for combat end
lua.execute('incombat=true level=14 learn("Hieb","Vergiftung heilen")'); g.fire("SPELLS_CHANGED")
print("\n4 in combat:", chat(), show(102, 71))
lua.execute('incombat=false'); g.fire("PLAYER_REGEN_ENABLED"); print("  after combat:", chat(), show(102, 71))

# 5) Level 26: Abolish Poison takes over Cure Poison's slot
lua.execute('level=26 learn("Vergiftung aufheben")'); g.fire("SPELLS_CHANGED"); print("\n5 level 26:", chat(), show(71))

# 6) Level 40: Dire Bear replaces Bear Form in spellbook and on bar 3
lua.execute('level=40 unlearn("Bärengestalt") learn("Terrorbärengestalt")'); g.fire("SPELLS_CHANGED"); print("\n6 level 40:", chat(), show(54))

# 7) User moves Zorn macro away from slot 1; auto mode must not put it back
lua.execute('slots[1]=nil'); g.fire("SPELLS_CHANGED"); print("\n7 after user cleared slot 1:", chat(), show(1))

# 8) force overwrites the item on slot 100
g.slash("bars force"); print("\n8 force:", chat(), show(100, 1))

# 9) Holding something on the cursor -> waits
lua.execute('learn("Sternenfeuer") cursor={type="item",name="Brot"}'); g.fire("SPELLS_CHANGED"); print("\n9 cursor busy:", chat(), show(3))
lua.execute('cursor=nil'); g.fire("SPELLS_CHANGED"); print("  cursor free:", chat(), show(3, 111))

# 10) bars off restores CVar
g.slash("bars off"); print("\n10 off:", chat(), "autopush:", g.cvars.AutoPushSpellToActionBar)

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
function slash(m) SlashCmdList["AUTOSETUP"](m) end
function learn(...) for _,n in ipairs({...}) do table.insert(spellbook,n) end end
function unlearn(n) for i,v in ipairs(spellbook) do if v==n then table.remove(spellbook,i) return end end end
function show(s) local a=slots[s] if not a then return "-" end return a.type..":"..a.name end
function PickupAction(s) assert(not incombat) cursor=slots[s] slots[s]=nil end
-- key bindings: the game's defaults for the keys the addon uses
bindings = { ["1"]="ACTIONBUTTON1", ["2"]="ACTIONBUTTON2", ["3"]="ACTIONBUTTON3", ["4"]="ACTIONBUTTON4", ["5"]="ACTIONBUTTON5",
  Q="STRAFELEFT", E="STRAFERIGHT", R="REPLY", X="SITORSTAND", C="TOGGLECHARACTER0", V="TOGGLENAMEPLATES",
  ["SHIFT-1"]="ACTIONPAGE1", ["SHIFT-2"]="ACTIONPAGE2", ["SHIFT-3"]="ACTIONPAGE3", ["SHIFT-4"]="ACTIONPAGE4", ["SHIFT-5"]="ACTIONPAGE5",
  ["SHIFT-V"]="ALLNAMEPLATES", ["CTRL-V"]="FRIENDNAMEPLATES", ["CTRL-R"]="TOGGLEFPS",
  ["CTRL-1"]="BONUSACTIONBUTTON1", ["CTRL-2"]="BONUSACTIONBUTTON2", ["CTRL-3"]="BONUSACTIONBUTTON3" }
savedBindingSet = nil
CHARACTER_BINDINGS = 2
BINDING_NAME_STRAFELEFT, BINDING_NAME_STRAFERIGHT = "Seitwärts nach links", "Seitwärts nach rechts"
BINDING_NAME_TOGGLECHARACTER0, BINDING_NAME_TOGGLENAMEPLATES = "Charakterfenster", "Namensplaketten"
function GetBindingAction(k) return bindings[k] or "" end
function SetBinding(k, c) assert(not incombat, "SetBinding in combat") bindings[k] = c return true end
function SaveBindings(w) assert(not incombat) savedBindingSet = w end
function GetBindingText(k) return k end
-- stance bar: spell names in the order the game lists them
stance = {}
function GetNumShapeshiftForms() return #stance end
function GetShapeshiftFormInfo(i) return 1, false, true, spellid(stance[i]) end
-- Options > Action Bars: bars 2-8
bartoggles = { false, false, false, false, false, false, false }
function GetActionBarToggles() return (unpack or table.unpack)(bartoggles, 1, 7) end
function SetActionBarToggles(...) assert(not incombat) bartoggles = { ... } end
''')
lua.execute(src)
g = lua.globals()
def chat():
    out = list(g.chat.values()); lua.execute("chat = {}"); return out
def show(*ss): return {s: g.show(s) for s in ss}

# Layout sanity: every macro has a layout entry and vice versa; slot collisions only via replaces
names = re.findall(r'\{\s*\d+,\s*"(DM [^"]+)"', src)
block = src.split("local LAYOUT = {", 1)[1].split("\n}\n", 1)[0] # the current layout only
layout = dict(re.findall(r'\["(DM [^"]+)"\]\s*=\s*\{([^}]*)\}', block))
forms = {"DM Baer", "DM Terrorbaer", "DM Katze", "DM Wasser", "DM Reise", "DM Mondkin"}
print("macros:", len(names), "layout:", len(layout), "missing layout (forms):", set(names)-set(layout), "extra:", set(layout)-set(names))
assert set(names) - set(layout) == forms and not set(layout) - set(names)
used = {}
for n, body in layout.items():
    for s in map(int, re.findall(r'(?<![\w"])(\d+)(?![\w"])', body.split("replaces")[0])):
        used.setdefault(s, []).append(n)
print("shared slots:", {s: v for s, v in used.items() if len(v) > 1})
assert {s: v for s, v in used.items() if len(v) > 1} == {66: ["DM VergHeilen", "DM VergAufheben"]}
print("slots out of range:", [s for s in used if not 1 <= s <= 120])
assert all(1 <= s <= 120 and not 13 <= s <= 48 for s in used) # bars 4 and 5 stay free for the player
# Each spell once on the bars you can see at the same time (Bar 1 page + Bars 2-5)
for lo, hi in [(1, 12), (73, 84), (85, 96), (97, 108), (109, 120)]:
    seen = [n for s, ns in used.items() if lo <= s <= hi or 25 <= s <= 72 for n in ns if n != "DM VergAufheben"]
    assert len(seen) == len(set(seen)), (lo, sorted(seen))

# 1) Fresh level-1 druid, default bar: Zorn in 1, Heilende Berührung in 2
lua.execute('level=1 learn("Zorn","Heilende Berührung","Mal der Wildnis","Elunes Licht") slots[1]={type="spell",name="Zorn"} slots[2]={type="spell",name="Heilende Berührung"} slots[12]={type="item",name="Ruhestein"}')
lua.execute("AutoSetupCharDB = nil"); g.fire("PLAYER_LOGIN")
print("\n1 login (sets up bars and keys by itself):", chat())
print("  ", show(1, 2, 10, 61, 49), "| bars 2-5 on:", list(g.bartoggles.values())[:4], "| Q:", g.bindings["Q"])
assert g.show(1) == "macro:Zorn" and g.show(10) == "macro:Heil. Berührung" and g.show(12) == "item:Ruhestein"
assert g.show(2) == "-" # the plain Heilende Berührung the game put there: its macro is on button 10
g.slash("bars")
print("1 /autosetup bars:", chat())
print("  ", show(1, 109, 2, 10, 61, 49, 12), "autopush:", g.cvars.AutoPushSpellToActionBar)

# 2) Level 4: learn Moonfire + Rejuvenation -> auto placed
lua.execute('level=4 learn("Mondfeuer","Verjüngung")'); g.fire("SPELLS_CHANGED")
print("\n2 level 4:", chat()); print("  ", show(2, 110, 11, 62))

# 3) Level 10 bear: user put an item on bear bar slot 102 (Knurren's slot)
lua.execute('level=10 slots[102]={type="item",name="Heiltrank"} learn("Dornen","Wucherwurzeln","Griff der Natur","Bärengestalt","Demoralisierendes Gebrüll","Knurren","Zermalmen")')
g.fire("SPELLS_CHANGED"); print("\n3 level 10:", chat()); print("  ", show(97, 100, 102, 51, 69, 7))
assert g.show(102) == "item:Heiltrank" and g.show(97) == "macro:Zermalmen" and g.show(69) == "macro:Griff der Natur"

# 4) Learning in combat waits for combat end
lua.execute('incombat=true level=14 learn("Hieb","Vergiftung heilen")'); g.fire("SPELLS_CHANGED")
print("\n4 in combat:", chat(), show(103, 66))
assert g.show(103) == "-"
lua.execute('incombat=false'); g.fire("PLAYER_REGEN_ENABLED"); print("  after combat:", chat(), show(103, 66))
assert g.show(103) == "macro:Hieb" and g.show(66) == "macro:Vergiftung heil."

# 5) Level 26: Abolish Poison takes over Cure Poison's slot
lua.execute('level=26 learn("Vergiftung aufheben")'); g.fire("SPELLS_CHANGED"); print("\n5 level 26:", chat(), show(66))
assert g.show(66) == "macro:Vergiftung aufh."

# 6) Level 40: Dire Bear replaces Bear Form in the spellbook; forms are never placed (the stance bar has them)
lua.execute('level=40 unlearn("Bärengestalt") learn("Terrorbärengestalt")'); g.fire("SPELLS_CHANGED"); print("\n6 level 40:", chat(), show(54))
assert all(g.show(s) not in ("macro:Terrorbär", "macro:Bärengestalt") for s in range(1, 121))

# 7) User moves Zorn macro away from slot 1; auto mode must not put it back
lua.execute('slots[1]=nil'); g.fire("SPELLS_CHANGED"); print("\n7 after user cleared slot 1:", chat(), show(1))

# 8) force overwrites the item on slot 102
g.slash("bars force"); print("\n8 force:", chat(), show(102, 1))
assert g.show(102) == "macro:Knurren" and g.show(1) == "macro:Zorn"

# 9) Holding something on the cursor -> waits
lua.execute('learn("Sternenfeuer") cursor={type="item",name="Brot"}'); g.fire("SPELLS_CHANGED"); print("\n9 cursor busy:", chat(), show(3))
lua.execute('cursor=nil'); g.fire("SPELLS_CHANGED"); print("  cursor free:", chat(), show(3, 111))

# 10) bars off restores CVar
g.slash("bars off"); print("\n10 off:", chat(), "autopush:", g.cvars.AutoPushSpellToActionBar)

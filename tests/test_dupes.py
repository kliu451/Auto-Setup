import sys, re
from lupa import LuaRuntime
src = open(sys.argv[1], encoding="utf-8").read()
harness = open(sys.argv[2], encoding="utf-8").read()
stubs = harness.split("lua.execute(src)")[0].split("lua = LuaRuntime(unpack_returned_tuples=True)")[1]

def fresh():
    lua = LuaRuntime(unpack_returned_tuples=True)
    exec(stubs, {"lua": lua})
    lua.execute('''
    function PickupAction(s) cursor = slots[s]; slots[s] = nil end
    Minimap = setmetatable({}, {__index = function() return function() return 100 end end})
    local W = {}; W.__index = function(t, k) return W[k] or function() end end
    function W.CreateTexture() return setmetatable({_scripts = {}}, W) end
    function W.CreateFontString() return setmetatable({_scripts = {}}, W) end
    function CreateFrame() local f = setmetatable({_scripts = {}, _ev = {}}, W)
      function f:RegisterEvent(e) self._ev[e] = true; frames = frames or {}; frames[self] = true end
      function f:SetScript(n, fn) self._scripts[n] = fn end
      return f end
    function fire(e) for f in pairs(frames) do if f._ev[e] and f._scripts.OnEvent then f._scripts.OnEvent(f, e) end end end
    ''')
    lua.execute(src)
    return lua

NAMES = {"DM Zorn":"Zorn","DM HeilBeruehr":"Heil. Berührung","DM MalWildnis":"Mal der Wildnis","DM Mondfeuer":"Mondfeuer",
 "DM Verjuengung":"Verjüngung","DM Dornen":"Dornen","DM Wucherwurz":"Wucherwurzeln","DM GriffNatur":"Griff der Natur",
 "DM Baer":"Bärengestalt","DM DemoGebr":"Demo. Gebrüll","DM Knurren":"Knurren","DM Zermalmen":"Zermalmen",
 "DM Wutanfall":"Wutanfall","DM Nachwachsen":"Nachwachsen","DM Wiederbeleb":"Wiederbelebung","DM Hieb":"Hieb",
 "DM VergHeilen":"Vergiftung heil.","DM Wasser":"Wassergestalt","DM Prankenhieb":"Prankenhieb","DM Feenfeuer":"Feenfeuer",
 "DM Winterschlaf":"Winterschlaf","DM Sternenfeuer":"Sternenfeuer","DM Katze":"Katzengestalt","DM Klaue":"Klaue",
 "DM Schleichen":"Schleichen","DM Zerfetzen":"Zerfetzen","DM Schreddern":"Schreddern","DM Wiedergeburt":"Wiedergeburt"}
# Layout 1 exactly as versions 1.1-1.5 placed it (only spells known at level 20)
V1 = {"DM Zorn":[1,109],"DM Mondfeuer":[2,110],"DM Sternenfeuer":[3,111],"DM Feenfeuer":[6,114],"DM Wucherwurz":[7,115],
 "DM Winterschlaf":[8,116],"DM HeilBeruehr":[10,61],"DM Verjuengung":[11,62],"DM Nachwachsen":[12,63],"DM Wiedergeburt":[69],
 "DM Wiederbeleb":[70],"DM VergHeilen":[71],"DM Klaue":[73,85],"DM Schreddern":[74,86],"DM Zerfetzen":[76,88],
 "DM Schleichen":[81,93],"DM Zermalmen":[97],"DM Prankenhieb":[98],"DM Knurren":[100],"DM DemoGebr":[101],"DM Hieb":[102],
 "DM Wutanfall":[104],"DM MalWildnis":[49],"DM Dornen":[51],"DM GriffNatur":[52],"DM Baer":[54],"DM Katze":[55],"DM Wasser":[58]}
SPELLS = ["Zorn","Heilende Berührung","Mal der Wildnis","Mondfeuer","Verjüngung","Dornen","Wucherwurzeln","Griff der Natur",
 "Bärengestalt","Demoralisierendes Gebrüll","Knurren","Zermalmen","Wutanfall","Nachwachsen","Wiederbelebung","Hieb",
 "Vergiftung heilen","Wassergestalt","Prankenhieb","Feenfeuer","Winterschlaf","Sternenfeuer","Katzengestalt","Klaue",
 "Schleichen","Zerfetzen","Schreddern","Wiedergeburt","Elunes Licht"]
PAGES = {"caster":range(1,13),"cat":range(73,85),"prowl":range(85,97),"bear":range(97,109),"moonkin":range(109,121)}

def views(g):
    out = {}
    for page, rng in PAGES.items():
        seen = {}
        for s in list(rng) + list(range(25, 73)):
            a = g.slots[s]
            if a is not None:
                seen.setdefault(a.name, []).append((s, a.type))
        out[page] = {k: v for k, v in seen.items() if len(v) > 1}
    return out

def chat(lua):
    g = lua.globals(); out = list(g.chat.values()); lua.execute("chat = {}"); return out

# ---------- A) Level-20 druid upgrading from 1.5 with layout 1 on the bars ----------
lua = fresh(); g = lua.globals()
lua.execute("level = 20")
for s in SPELLS: g.learn(s)
old_moonfire = "#showtooltip Mondfeuer\n/cast [@mouseover,harm,nodead][harm,nodead] Elunes Licht\n/cast [@mouseover,harm,nodead][] Mondfeuer"
for id_, name in NAMES.items():
    body = old_moonfire if name == "Mondfeuer" else ("#showtooltip x\n/cast " + name)
    g.CreateMacro(name, 1, body, False)
for id_, sl in V1.items():
    for s in sl:
        lua.execute(f'slots[{s}] = {{type="macro", name="{NAMES[id_]}"}}')
# what else the user saw: plain spells the game pushed, and their own extra copies
lua.execute('slots[5] = {type="spell", name="Mondfeuer"}; slots[30] = {type="spell", name="Dornen"}')
lua.execute('slots[25] = {type="macro", name="Heil. Berührung"}; slots[26] = {type="macro", name="Verjüngung"}')
lua.execute('slots[40] = {type="item", name="Ruhestein"}')
lua.execute('DruideMakrosCharDB = { barsEnabled = true, placed = {} }')
for id_ in V1: g.DruideMakrosCharDB.placed[id_] = True
print("A) BEFORE, duplicates you can see at the same time:")
for page, d in views(g).items(): print("  ", page, len(d), sorted(d))
g.fire("PLAYER_LOGIN")
for l in chat(lua): print("   chat:", l)
print("A) AFTER:")
for page, d in views(g).items(): print("  ", page, d)
print("   bar 1 caster  :", [g.show(s) for s in range(1, 13)])
print("   cat bar       :", [g.show(s) for s in range(73, 85)])
print("   bear bar      :", [g.show(s) for s in range(97, 109)])
print("   bar 2         :", [g.show(s) for s in range(61, 73)])
print("   bar 3         :", [g.show(s) for s in range(49, 61)])
print("   kept: item@40", g.show(40), "| HB copy@25", g.show(25), "| layoutVersion", g.DruideMakrosCharDB.layoutVersion)
mf = g.macros[g.GetMacroIndexByName("Mondfeuer")].body
print("   Mondfeuer text upgraded:", "/cancelform [bonusbar:1/2/3]" in mf)

# ---------- B) Fresh level 1 -> 20, the game pushes plain spells onto bar 1 on every level ----------
lua = fresh(); g = lua.globals()
lua.execute('level = 1 learn("Zorn","Heilende Berührung","Mal der Wildnis","Elunes Licht") slots[1]={type="spell",name="Zorn"} slots[2]={type="spell",name="Heilende Berührung"}')
lua.execute("DruideMakrosCharDB = nil"); g.fire("PLAYER_LOGIN"); chat(lua)
g.slash("bars"); chat(lua)
for lvl, new in [(4, ["Mondfeuer","Verjüngung"]), (10, ["Dornen","Bärengestalt","Knurren","Zermalmen"]), (12, ["Nachwachsen"]), (20, ["Katzengestalt","Klaue","Sternenfeuer"])]:
    lua.execute(f"level = {lvl}")
    for s in new:
        g.learn(s)
        # the game drops a plain copy into the first empty button of bar 1
        lua.execute(f'for s = 1, 12 do if not slots[s] then slots[s] = {{type="spell", name="{s}"}} break end end'.replace('name="'+s+'"', 'name="'+s+'"'))
    g.fire("SPELL_PUSHED_TO_ACTIONBAR")
    for l in chat(lua):
        if "Removed" in l: print(f"B) level {lvl}:", l)
print("B) duplicates you can see:", {p: d for p, d in views(g).items() if d})
print("   bar 1 caster:", [g.show(s) for s in range(1, 13)])
print("   cat bar     :", [g.show(s) for s in range(73, 85)])
print("   autopush CVar:", g.cvars.AutoPushSpellToActionBar)

"""Key bindings, Action Bars 2-5 and the first-login setup (with assertions).

python -I tests/test_keys.py AutoSetup.lua tests/test_bars.py
Exits with an error on the first failed check.
"""
import sys
from lupa import LuaRuntime

src = open(sys.argv[1], encoding="utf-8").read()
harness = open(sys.argv[2], encoding="utf-8").read()
stubs = harness.split("lua.execute(src)")[0].split("lua = LuaRuntime(unpack_returned_tuples=True)")[1]

LEVEL20 = ["Zorn", "Heilende Berührung", "Mal der Wildnis", "Mondfeuer", "Verjüngung", "Dornen", "Wucherwurzeln",
           "Griff der Natur", "Bärengestalt", "Demoralisierendes Gebrüll", "Knurren", "Zermalmen", "Wutanfall",
           "Nachwachsen", "Wiederbelebung", "Hieb", "Vergiftung heilen", "Wassergestalt", "Prankenhieb", "Feenfeuer",
           "Winterschlaf", "Sternenfeuer", "Katzengestalt", "Klaue", "Schleichen", "Zerfetzen", "Schreddern",
           "Wiedergeburt", "Elunes Licht"]


def fresh(cls="DRUID"):
    lua = LuaRuntime(unpack_returned_tuples=True)
    exec(stubs, {"lua": lua})
    lua.execute(f'function UnitClass() return "x", "{cls}" end')
    lua.execute(src)
    return lua, lua.globals()


def chat(lua):
    g = lua.globals()
    out = list(g.chat.values())
    lua.execute("chat = {}")
    return out


def level20(lua, g):
    lua.execute("level = 20")
    for s in LEVEL20:
        g.learn(s)
    # the game lists forms in the order you learn them
    lua.execute('stance = { "Bärengestalt", "Wassergestalt", "Katzengestalt" }')


def b(g, key):
    return g.bindings[key] or ""


# ---------- 1) New level-20 druid: one login sets up bars, buttons and keys ----------
lua, g = fresh()
level20(lua, g)
lua.execute("AutoSetupCharDB = nil")
g.fire("PLAYER_LOGIN")
log = chat(lua)
db = g.AutoSetupCharDB
assert db.barsEnabled is True and db.layoutVersion == 3
assert list(g.bartoggles.values()) == [True, True, True, True, False, False, False], "Bars 2-5 on, 6-8 untouched"
expect = {
    "1": "ACTIONBUTTON1", "5": "ACTIONBUTTON5", "Q": "ACTIONBUTTON6", "F": "ACTIONBUTTON9", "V": "ACTIONBUTTON12",
    "SHIFT-1": "MULTIACTIONBAR1BUTTON1", "SHIFT-Q": "MULTIACTIONBAR1BUTTON6", "SHIFT-V": "MULTIACTIONBAR1BUTTON12",
    "CTRL-1": "MULTIACTIONBAR2BUTTON1", "CTRL-R": "MULTIACTIONBAR2BUTTON8", "CTRL-V": "MULTIACTIONBAR2BUTTON12",
    "ALT-1": "SHAPESHIFTBUTTON1",       # Bear: 1st on the stance bar
    "ALT-2": "SHAPESHIFTBUTTON3",       # Cat: 3rd on the stance bar, still Alt+2
    "ALT-3": "MULTIACTIONBAR3BUTTON3",  # Travel Form not learned yet
    "ALT-5": "SHAPESHIFTBUTTON2",       # Aquatic
    "ALT-Q": "MULTIACTIONBAR3BUTTON6", "ALT-V": "MULTIACTIONBAR3BUTTON12",
}
for key, cmd in expect.items():
    assert b(g, key) == cmd, (key, b(g, key), cmd)
assert g.savedBindingSet == 2, "saved as this character's own key set"
assert any("Charakterfenster" in l for l in log) and any("no longer strafe" in l for l in log), log
# Buttons in layout 3
slots = {73: "macro:Klaue", 76: "macro:Zerfetzen", 78: "macro:Schreddern", 81: "macro:Schleichen",
         97: "macro:Zermalmen", 99: "macro:Prankenhieb", 100: "macro:Demo. Gebrüll", 101: "macro:Wutanfall",
         102: "macro:Knurren", 103: "macro:Hieb", 82: "macro:Mondfeuer", 83: "macro:Verjüngung", 84: "macro:Nachwachsen",
         63: "macro:Wiedergeburt", 64: "macro:Wiederbelebung", 66: "macro:Vergiftung heil.", 69: "macro:Griff der Natur",
         49: "macro:Mal der Wildnis", 51: "macro:Dornen", 6: "macro:Feenfeuer", 10: "macro:Heil. Berührung"}
for s, want in slots.items():
    assert g.show(s) == want, (s, g.show(s), want)
assert all(g.show(s) == "-" for s in range(25, 49)), "Bars 4 and 5 stay free for the player"
print("1 ok: first login set up", len(expect), "checked keys and", len(slots), "checked buttons")

# ---------- 2) Learning forms moves their Alt key to the stance bar; your own key stays ----------
lua.execute('bindings["ALT-4"] = "TOGGLEWORLDMAP"')  # the player rebinds Alt+4 themselves
lua.execute('level = 30 learn("Reisegestalt") table.insert(stance, "Reisegestalt")')
g.fire("SPELLS_CHANGED")
assert b(g, "ALT-3") == "SHAPESHIFTBUTTON4", b(g, "ALT-3")
lua.execute('level = 40 learn("Mondkingestalt") table.insert(stance, "Mondkingestalt")')
lua.execute('unlearn("Bärengestalt") learn("Terrorbärengestalt") stance[1] = "Terrorbärengestalt"')
g.fire("UPDATE_SHAPESHIFT_FORMS")
assert b(g, "ALT-4") == "TOGGLEWORLDMAP", "a key you changed is yours"
assert b(g, "ALT-1") == "SHAPESHIFTBUTTON1", "Dire Bear keeps Alt+1"
chat(lua)
print("2 ok: Travel Form on Alt+3, your Alt+4 kept")

# ---------- 3) Next login: nothing is set up twice ----------
before = dict(g.bindings.items())
g.fire("PLAYER_LOGIN")
log = chat(lua)
assert dict(g.bindings.items()) == before and not any("Keys:" in l for l in log), log
print("3 ok: second login leaves keys alone")

# ---------- 4) Undo puts the old keys back and doesn't come back by itself ----------
g.slash("keys undo")
log = chat(lua)
assert b(g, "Q") == "STRAFELEFT" and b(g, "C") == "TOGGLECHARACTER0" and b(g, "SHIFT-1") == "ACTIONPAGE1", log
assert b(g, "CTRL-1") == "BONUSACTIONBUTTON1" and b(g, "ALT-1") == "" and b(g, "1") == "ACTIONBUTTON1"
assert b(g, "ALT-4") == "TOGGLEWORLDMAP", "the player's own key isn't 'restored' over"
assert any("ALT-4" in l for l in log), log
assert g.AutoSetupCharDB["keys"] is False
g.fire("PLAYER_LOGIN"); chat(lua)
assert b(g, "Q") == "STRAFELEFT", "undo sticks across logins"
g.slash("keys")
assert b(g, "Q") == "ACTIONBUTTON6" and b(g, "ALT-3") == "SHAPESHIFTBUTTON4" and b(g, "ALT-4") == "SHAPESHIFTBUTTON5"
chat(lua)
print("4 ok: undo and redo")

# ---------- 5) Logging in during combat: everything waits for the end of combat ----------
lua, g = fresh()
level20(lua, g)
lua.execute("incombat = true AutoSetupCharDB = nil")
g.fire("PLAYER_LOGIN")
assert b(g, "Q") == "STRAFELEFT" and g.bartoggles[1] is False and g.show(73) == "-"
lua.execute("incombat = false")
g.fire("PLAYER_REGEN_ENABLED")
assert b(g, "Q") == "ACTIONBUTTON6" and g.bartoggles[1] is True and g.show(73) == "macro:Klaue"
print("5 ok: combat login waits")

# ---------- 6) A character that turned auto-placing off gets nothing new ----------
lua, g = fresh()
level20(lua, g)
lua.execute("AutoSetupCharDB = { barsEnabled = false, placed = {} }")
g.fire("PLAYER_LOGIN")
assert b(g, "Q") == "STRAFELEFT" and g.bartoggles[1] is False and g.show(73) == "-"
print("6 ok: opted-out character untouched")

# ---------- 7) Upgrade from 1.6 (layout 2 on the bars, bars on, no keys yet) ----------
lua, g = fresh()
level20(lua, g)
lua.execute('learn("Krallenhieb", "Wilder Biss", "Rasche Heilung") level = 26')
LAYOUT2 = {"Klaue": [73, 85], "Schreddern": [74, 86], "Krallenhieb": [75, 87], "Zerfetzen": [76, 88],
           "Wilder Biss": [77, 89], "Zermalmen": [97], "Prankenhieb": [98], "Knurren": [100], "Demo. Gebrüll": [101],
           "Hieb": [102], "Wutanfall": [104], "Rasche Heilung": [61], "Wiedergeburt": [66], "Wiederbelebung": [67],
           "Vergiftung heil.": [68], "Griff der Natur": [52], "Mal der Wildnis": [49], "Dornen": [51]}
for name, sl in LAYOUT2.items():
    g.CreateMacro(name, 1, "#showtooltip\n/cast " + name, True)
    for s in sl:
        lua.execute(f'slots[{s}] = {{type="macro", name="{name}"}}')
lua.execute('slots[70] = {type="item", name="Heiltrank"}')  # a free button in layout 2, Schnelligkeit's now
lua.execute('AutoSetupCharDB = { barsEnabled = true, layoutVersion = 2, placed = {} }')
lua.execute('bartoggles = { true, true, false, false, false, false, false }')
g.fire("PLAYER_LOGIN")
log = chat(lua)
moved = {73: "macro:Klaue", 74: "macro:Krallenhieb", 75: "macro:Wilder Biss", 76: "macro:Zerfetzen",
         78: "macro:Schreddern", 90: "macro:Schreddern", 77: "-", 97: "macro:Zermalmen", 98: "-",
         99: "macro:Prankenhieb", 100: "macro:Demo. Gebrüll", 101: "macro:Wutanfall", 102: "macro:Knurren",
         103: "macro:Hieb", 104: "-", 61: "-", 71: "macro:Rasche Heilung", 63: "macro:Wiedergeburt",
         64: "macro:Wiederbelebung", 66: "macro:Vergiftung heil.", 67: "-", 68: "-", 52: "-",
         69: "macro:Griff der Natur", 49: "macro:Mal der Wildnis", 70: "item:Heiltrank"}
for s, want in moved.items():
    assert g.show(s) == want, (s, g.show(s), want)
assert g.AutoSetupCharDB.layoutVersion == 3 and b(g, "SHIFT-C") == "MULTIACTIONBAR1BUTTON11"
assert list(g.bartoggles.values())[:4] == [True, True, True, True]
assert any("new layout" in l for l in log), log
print("7 ok: 1.6 bars moved to layout 3, your item on Bar 2 button 10 kept")

# ---------- 8) Other classes: no automatic setup; /autosetup keys binds Alt to Bar 4 ----------
lua, g = fresh("WARRIOR")
lua.execute("AutoSetupCharDB = nil")
g.fire("PLAYER_LOGIN")
assert b(g, "Q") == "STRAFELEFT" and g.bartoggles[1] is False
g.slash("keys")
assert b(g, "Q") == "ACTIONBUTTON6" and b(g, "ALT-1") == "MULTIACTIONBAR3BUTTON1" and b(g, "SHIFT-1") == "MULTIACTIONBAR1BUTTON1"
print("8 ok: non-druid only on request")

# ---------- 9) A game without the binding API: no errors ----------
lua, g = fresh()
level20(lua, g)
lua.execute("SetBinding = nil GetActionBarToggles = nil AutoSetupCharDB = nil")
g.fire("PLAYER_LOGIN")
g.slash("keys")
assert any("doesn't let addons change key bindings" in l for l in chat(lua))
print("9 ok: missing APIs are skipped")

# ---------- 10) A form under a name the addon doesn't know still gets a free Alt key ----------
lua, g = fresh()
level20(lua, g)
lua.execute('stance = { "Bärengestalt", "Wassergestalt", "Katzengestalt", "Reiseform (anderer Name)" } AutoSetupCharDB = nil')
g.fire("PLAYER_LOGIN")
assert b(g, "ALT-3") == "SHAPESHIFTBUTTON4", b(g, "ALT-3")  # first Alt key whose named form is missing
assert b(g, "ALT-4") == "MULTIACTIONBAR3BUTTON4"
print("10 ok: unknown form name falls back to the next free Alt key")

# ---------- 11) The old "Druide Makros" folder still installed: warn, do nothing by itself ----------
lua, g = fresh()
level20(lua, g)
lua.execute('C_AddOns = { IsAddOnLoaded = function(n) return n == "DruideMakros" end } AutoSetupCharDB = nil')
g.fire("PLAYER_LOGIN")
log = chat(lua)
assert any("still installed" in l for l in log), log
assert b(g, "Q") == "STRAFELEFT" and g.show(73) == "-" and g.bartoggles[1] is False
print("11 ok: old addon still installed -> warning only")

# ---------- 12) Coming from Druide Makros 1.6: settings are gone, its layout-2 buttons get moved ----------
lua, g = fresh()
level20(lua, g)
for name, sl in {"Klaue": [73, 85], "Schreddern": [74, 86], "Rasche Heilung": [61], "Griff der Natur": [52]}.items():
    g.CreateMacro(name, 1, "#showtooltip\n/cast " + name, True)
    for s in sl:
        lua.execute(f'slots[{s}] = {{type="macro", name="{name}"}}')
lua.execute('learn("Rasche Heilung") AutoSetupCharDB = nil')
g.fire("PLAYER_LOGIN")
for s, want in {73: "macro:Klaue", 74: "-", 78: "macro:Schreddern", 86: "-", 90: "macro:Schreddern",
                61: "-", 71: "macro:Rasche Heilung", 52: "-", 69: "macro:Griff der Natur"}.items():
    assert g.show(s) == want, (s, g.show(s), want)
print("12 ok: first login moves buttons left by Druide Makros 1.6")

print("\nALL KEY TESTS PASSED")

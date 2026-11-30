import sys, re
from lupa import LuaRuntime
src = open(sys.argv[1], encoding="utf-8").read()
harness = open(sys.argv[2], encoding="utf-8").read()
# reuse the bars harness stubs: run everything up to the first test section
stubs = harness.split("lua.execute(src)")[0].split("lua = LuaRuntime(unpack_returned_tuples=True)")[1]
lua = LuaRuntime(unpack_returned_tuples=True)
exec(stubs)  # defines the Lua stubs via lua.execute(...)
# real game: renaming a macro keeps it on the bar -> make the stub do the same
lua.execute('''
function EditMacro(i, n, ic, b)
  local old = macros[i].name
  macros[i].name, macros[i].body = n, b
  for s, a in pairs(slots) do if a.type == "macro" and a.name == old then a.name = n end end
end''')
lua.execute(src)
g = lua.globals()
def chat():
    out = list(g.chat.values()); lua.execute("chat = {}"); return out

# names: <=16 characters AND <=16 bytes, all unique
ids = re.findall(r'\{\s*\d+,\s*"(DM [^"]+)",\s*"([^"]+)"', src)
short = dict(re.findall(r'\["(DM [^"]+)"\]\s*=\s*"([^"]+)",', src))
names = [short.get(i, s) for i, s in ids]
bad = [(n, len(n), len(n.encode())) for n in names if len(n) > 16 or len(n.encode()) > 16]
print("names:", len(names), "unique:", len(set(names)), "too long:", bad)
print(names)

# Migration: a level-20 druid from version 1.2 with DM macros on the bars
lua.execute('''level = 20
learn("Zorn","Heilende Berührung","Mal der Wildnis","Mondfeuer","Elunes Licht","Demoralisierendes Gebrüll")
CreateMacro("DM Zorn", 134400, "#showtooltip Zorn\\n/cast Zorn", true)
CreateMacro("DM HeilBeruehr", 134400, "old body", true)
CreateMacro("DM DemoGebr", 134400, "old demo", true)
CreateMacro("f", 134400, "/say my own macro", true)
slots[1] = {type="macro", name="DM Zorn"}; slots[61] = {type="macro", name="DM HeilBeruehr"}; slots[5] = {type="macro", name="f"}
DruideMakrosCharDB = { barsEnabled = true, placed = { ["DM Zorn"] = true, ["DM HeilBeruehr"] = true } }''')
g.fire("PLAYER_LOGIN")
for line in chat(): print("login:", line)
print("macros now:", [m.name for m in g.macros.values()])
print("slots:", {s: g.show(s) for s in (1, 109, 10, 61, 5, 49, 2, 101)})
body = g.macros[g.GetMacroIndexByName("Heil. Berührung")].body
print("kept your body until reset:", body == "old body")
g.slash("reset"); print("reset:", chat())
g.slash("delete"); print("delete:", chat(), "left:", [m.name for m in g.macros.values()])

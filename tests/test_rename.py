import sys
from lupa import LuaRuntime
src = open(sys.argv[1], encoding="utf-8").read()
harness = open(sys.argv[2], encoding="utf-8").read()
stubs = harness.split("lua.execute(src)")[0].split("lua = LuaRuntime(unpack_returned_tuples=True)")[1]
lua = LuaRuntime(unpack_returned_tuples=True)
exec(stubs)
lua.execute('''
function EditMacro(i, n, ic, b)
  local old = macros[i].name
  macros[i].name, macros[i].body = n, b
  for s, a in pairs(slots) do if a.type == "macro" and a.name == old then a.name = n end end
end
function DeleteMacro(i)
  local old = macros[i].name
  table.remove(macros, i)
  for s, a in pairs(slots) do if a.type == "macro" and a.name == old then slots[s] = nil end end
end''')
lua.execute(src)
g = lua.globals()
def chat():
    out = list(g.chat.values()); lua.execute("chat = {}"); return out

lua.execute('''level = 20
learn("Zorn","Heilende Berührung","Mal der Wildnis","Mondfeuer","Elunes Licht","Schleichen","Katzengestalt","Schnelligkeit der Natur")
DruideMakrosCharDB = { barsEnabled = true, placed = {} }''')
g.fire("PLAYER_LOGIN"); chat()   # addon creates its macros and puts them on the bars
print("before:", {s: g.show(s) for s in (10, 61, 5, 81, 66)})
# Now the user's own macros
lua.execute(r'''
CreateMacro("f", 1, "#showtooltip\n/cast [@mouseover,help][] Heilende Berührung", true)
slots[5] = {type="macro", name="f"}
CreateMacro("q", 1, "/cast !Katzengestalt\n/cast [nostealth] Schleichen", false)
CreateMacro("ns", 1, "/cast Schnelligkeit der Natur\n/cast Heilende Berührung", false)
CreateMacro("seq", 1, "/castsequence reset=5 Mondfeuer, Zorn", false)
CreateMacro("z1", 1, "/cast Zorn(Rang 2)", false)
CreateMacro("z2", 1, "/cast [harm] Zorn", false)
CreateMacro("mount", 1, "/cast Schneller Frostsäbler", false)
''')
g.slash("rename")
for line in chat(): print("rename:", line)
print("macros:", sorted(m.name for m in g.macros.values()))
print("after:", {s: g.show(s) for s in (10, 61, 5, 81, 93, 66)})
hb = g.macros[g.GetMacroIndexByName("Heil. Berührung")].body
print("your text kept:", hb.startswith("#showtooltip\n/cast [@mouseover,help][] Heilende"))
# Next sync must not create duplicates of the adopted macros
g.slash(""); print("sync:", [l for l in chat() if "new macro" in l])
print("count of 'Heil. Berührung':", sum(1 for m in g.macros.values() if m.name == "Heil. Berührung"))

import sys
from lupa import LuaRuntime
src = open(sys.argv[1], encoding="utf-8").read()
harness = open(sys.argv[2], encoding="utf-8").read()
stubs = harness.split("lua.execute(src)")[0].split("lua = LuaRuntime(unpack_returned_tuples=True)")[1]

def run(template_ok):
    lua = LuaRuntime(unpack_returned_tuples=True)
    exec(stubs, {"lua": lua})
    lua.execute(r'''
    registry, all = {}, {}
    local W = {}
    W.__index = function(t, k) return W[k] or function() end end
    function W.Show(s) s._shown = true; if s._scripts.OnShow then s._scripts.OnShow(s) end end
    function W.Hide(s) s._shown = false end
    function W.IsShown(s) return s._shown end
    function W.SetScript(s, n, f) s._scripts[n] = f end
    function W.GetScript(s, n) return s._scripts[n] end
    function W.RegisterEvent(s, e) registry[e] = registry[e] or {}; registry[e][s] = true end
    function W.SetText(s, t) s._text = t end
    function W.GetText(s) return s._text end
    function W.SetChecked(s, v) s._checked = v and true or false end
    function W.GetChecked(s) return s._checked end
    function W.GetWidth() return 140 end
    function W.GetCenter() return 500, 400 end
    function W.GetEffectiveScale() return 1 end
    function W.SetPoint(s, ...) s._point = {...} end
    local function new(kind, name)
      local w = setmetatable({ _kind = kind, _shown = true, _scripts = {} }, W)
      table.insert(all, w)
      if name then _G[name] = w end
      return w
    end
    function W.CreateFontString() return new("FontString") end
    function W.CreateTexture() return new("Texture") end
    TEMPLATE_OK = ''' + ("true" if template_ok else "false") + r'''
    function CreateFrame(kind, name, parent, template)
      if template == "BasicFrameTemplateWithInset" and not TEMPLATE_OK then error("Couldn't find inherited node") end
      return new(kind, name)
    end
    UIParent, Minimap, GameTooltip = new("Frame"), new("Frame"), new("GameTooltip")
    UISpecialFrames, StaticPopupDialogs, YES, NO = {}, {}, "Ja", "Nein"
    function StaticPopup_Show(which, text, _, data) popup = { which = which, text = text, data = data } end
    function GetCursorPosition() return 600, 500 end
    function ShowMacroFrame() macroFrameOpened = true end
    C_Timer = { After = function(_, fn) fn() end }
    function fire(e) for f in pairs(registry[e] or {}) do f._scripts.OnEvent(f, e) end end
    function button(text) for _, w in ipairs(all) do if w._kind == "Button" and w._text == text then return w end end end
    function click(text) local b = button(text); assert(b, "no button " .. text); b._scripts.OnClick(b, "LeftButton") end
    ''')
    lua.execute(src)
    return lua

for template_ok in (True, False):
    lua = run(template_ok)
    g = lua.globals()
    def chat():
        out = list(g.chat.values()); lua.execute("chat = {}"); return out
    print(f"\n===== BasicFrameTemplateWithInset available: {template_ok} =====")
    lua.execute('level = 4; learn("Zorn","Heilende Berührung","Mal der Wildnis","Mondfeuer","Verjüngung","Elunes Licht")')
    lua.execute('slots[1] = {type="spell", name="Zorn"}')
    g.fire("PLAYER_LOGIN")
    print("login:", chat())
    mm = g.AutoSetupMinimapButton
    print("minimap button:", mm is not None, "point:", list(mm._point.values()) if mm else None)
    mm._scripts.OnClick(mm, "LeftButton")
    win = g.AutoSetupFrame
    print("window shown:", win._shown, "| Esc closes:", "AutoSetupFrame" in list(g.UISpecialFrames.values()))
    print("status:", win.status._text)
    rows = lua.eval("(function() local t = {} for _, w in ipairs(all) do if w._kind == 'FontString' and type(w._text) == 'string' and w._text:find('|c', 1, true) then t[#t+1] = w._text end end return t end)()")
    print("first rows:", list(rows.values())[:6])
    g.click("Put macros on bars"); print("bars:", chat()[-2:])
    print("status:", win.status._text, "| auto button:", win.autoButton._text)
    g.click("Turn auto-placing off"); print("off:", chat(), "| auto button:", win.autoButton._text)
    g.click("Delete addon macros"); print("popup:", g.popup.text); g.popup.data(); print("deleted:", chat(), "| macros left:", len(list(g.macros.values())))
    g.click("Create missing macros"); print("create:", chat()[:1])
    g.click("Rename my own macros"); print("rename:", chat())
    g.click("Open macro window"); print("macro window opened:", g.macroFrameOpened)
    assert win.keysButton._text == "Restore my old keys", win.keysButton._text
    g.click("Restore my old keys"); print("keys undo:", chat(), "| Q:", g.bindings["Q"])
    assert win.keysButton._text == "Set up keybinds" and g.bindings["Q"] == "STRAFELEFT"
    g.click("Set up keybinds"); print("keys again:", chat()[:1], "| Q:", g.bindings["Q"])
    assert win.keysButton._text == "Restore my old keys" and g.bindings["Q"] == "ACTIONBUTTON6"
    # Hide minimap via checkbox, then drag the button
    check = win.minimapCheck; check._checked = False; check._scripts.OnClick(check)
    print("minimap hidden:", g.AutoSetupDB.hideMinimap, mm._shown)
    g.slash("minimap"); print("slash minimap:", chat(), mm._shown)
    mm._scripts.OnDragStart(mm); mm._scripts.OnUpdate(mm); mm._scripts.OnDragStop(mm)
    print("dragged angle:", round(g.AutoSetupDB.minimapAngle, 1), "OnUpdate cleared:", mm._scripts.OnUpdate is None)
    lua.execute('learn("Dornen") level = 6'); g.fire("SPELLS_CHANGED"); g.fire("UPDATE_MACROS"); chat()
    print("after learning Dornen:", win.status._text)
    g.slash("ui"); print("slash ui toggles:", win._shown)

local R = {}
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local function split(s, sep)
    local t = {}; sep = sep or ","
    local start=1
    while true do
        local at=s:find(sep,start,true)
        if not at then t[#t+1]=trim(s:sub(start)); break end
        t[#t+1]=trim(s:sub(start,at-1)); start=at+#sep
    end
    return t
end
local function value(s)
    s = trim(s)
    if s == "true" or s == "yes" or s == "on" then return true end
    if s == "false" or s == "no" or s == "off" then return false end
    return tonumber(s) or s
end
local bools = {["animations.enabled"]=true, ["decoration.blur.enabled"]=true}
local removed = { ["misc.on_focus_under_fullscreen"] = true }
local function config(key, val)
    key = key:gsub(":", "."):gsub("tap%-to%-click", "tap_to_click")
    -- Preserve the saved special-workspace scale using supported workspace gaps.
    if key == "dwindle.special_scale_factor" then
        R.special_scale = math.max(0, math.min(1, tonumber(val) or 1))
        return
    end
    if removed[key] then R.notices[#R.notices+1] = "Removed option: " .. key; return end
    local v = value(val)
    if bools[key] and type(v) == "number" then v = v ~= 0 end
    if val:match("deg$") then
        local colors = {}; for c in val:gmatch("rgba?%([^%)]+%)") do colors[#colors+1] = c end
        if #colors > 0 then v = {colors = colors, angle = tonumber(val:match("([%d%.]+)deg$")) or 0} end
    end
    local parts = split(key, "."); local t = {}; local current = t
    for i=1,#parts-1 do current[parts[i]] = {}; current = current[parts[i]] end
    current[parts[#parts]] = v
    hl.config(t)
end
local directions = { l="left", r="right", u="up", d="down" }
local function direction(s) return directions[s] or s end
function R.dispatcher(name, arg)
    arg = trim(arg or "")
    local a = split(arg); local w = a[2]
    local D = hl.dsp
    if name == "exec" then
        local rules, cmd = arg:match("^%[(.-)%]%s*(.*)$")
        if rules then
            local rt = {}
            for _, r in ipairs(split(rules, ";")) do
                local k,v=r:match("^(%S+)%s*(.*)$"); rt[k] = v == "" and true or value(v)
            end
            return D.exec_cmd(cmd, rt)
        end
        return D.exec_cmd(arg)
    elseif name == "exit" then return D.exit()
    elseif name == "killactive" or name == "closewindow" then return D.window.close({window=arg~="" and arg or nil})
    elseif name == "forcekillactive" then return D.window.kill()
    elseif name == "togglefloating" then return D.window.float({window=arg~="" and arg or nil})
    elseif name == "setfloating" then return D.window.float({window=arg~="" and arg or nil,action="enable"})
    elseif name == "settiled" then return D.window.float({window=arg~="" and arg or nil,action="disable"})
    elseif name == "fullscreen" then return D.window.fullscreen({mode=arg=="1" and "maximized" or "fullscreen"})
    elseif name == "workspace" then return D.focus({workspace=arg})
    elseif name == "focuswindow" then return D.focus({window=arg})
    elseif name == "focusmonitor" then return D.focus({monitor=arg})
    elseif name == "movefocus" then return D.focus({direction=direction(arg)})
    elseif name == "movewindow" then return D.window.move({direction=direction(a[1]),window=w})
    elseif name == "swapwindow" then return D.window.swap({direction=direction(arg)})
    elseif name == "movetoworkspace" or name == "movetoworkspacesilent" then
        return D.window.move({workspace=a[1],window=w,follow=name=="movetoworkspace"})
    elseif name == "movecurrentworkspacetomonitor" then return D.workspace.move({monitor=direction(arg)})
    elseif name == "moveworkspacetomonitor" then return D.workspace.move({workspace=a[1],monitor=direction(a[2])})
    elseif name == "togglespecialworkspace" then return D.workspace.toggle_special(arg)
    elseif name == "cyclenext" then return D.window.cycle_next({next=arg~="prev"})
    elseif name == "bringactivetotop" then return D.window.bring_to_top()
    elseif name == "resizeactive" or name == "resizewindowpixel" or name == "movewindowpixel" then
        local pos = a[1]; local exact = pos:match("^exact%s+") ~= nil
        pos = pos:gsub("^exact%s+", ""); local x,y = pos:match("^(%S+)%s+(%S+)$")
        local spec={x=tonumber(x),y=tonumber(y),relative=not exact,window=w}
        return name=="movewindowpixel" and D.window.move(spec) or D.window.resize(spec)
    elseif name == "movewindowmouse" then return D.window.drag()
    elseif name == "resizewindow" then return D.window.resize()
    elseif name == "pseudo" then return D.window.pseudo()
    elseif name == "togglesplit" then return D.layout("togglesplit")
    elseif name == "splitratio" then return D.layout("splitratio " .. arg)
    elseif name == "layoutmsg" then return D.layout(arg)
    elseif name == "togglegroup" then return D.group.toggle()
    elseif name == "changegroupactive" then
        if arg=="b" then return D.group.prev() elseif tonumber(arg) then return D.group.active({index=tonumber(arg)}) end
        return D.group.next()
    elseif name == "moveintogroup" then return D.window.move({into_group=direction(arg)})
    elseif name == "moveoutofgroup" then return D.window.move({out_of_group=true})
    elseif name == "pin" then return D.window.pin({window=arg~="" and arg or nil})
    elseif name == "setprop" then
        local win,prop,v=arg:match("^(%S+)%s+(%S+)%s+(.+)$")
        if win=="active" then win=nil end
        if v=="toggle" then
            return function()
                local active=hl.get_active_window(); if active then hl.dispatch(D.window.set_prop({window=win,prop=prop,value=not active[prop]})) end
            end
        end
        return D.window.set_prop({window=win,prop=prop,value=value(v)})
    elseif name == "global" then return D.global(arg)
    elseif name == "submap" then return D.submap(arg)
    elseif name == "dpms" then return D.dpms({action=a[1],monitor=w})
    elseif name == "focusurgentorlast" then return D.focus({urgent_or_last=true})
    elseif name == "workspaceopt" and arg=="allfloat" then
        return function()
            for _,win in ipairs(hl.get_workspace_windows(hl.get_active_workspace().id)) do
                hl.dispatch(D.window.float({window=win.address}))
            end
        end
    end
    error("Unconverted dispatcher: " .. name .. " " .. arg)
end
local function bind(kind, text)
    if text:lower():find("xf86audioplaypause",1,true) then return end
    local p = split(text); local flags=kind:sub(5); local idx=3; local opts={}
    if flags:find("d") then opts.description=p[3]; idx=4 end
    local fmap={e="repeating",l="locked",r="release",n="non_consuming",t="transparent",i="ignore_mods",p="dont_inhibit",m="mouse"}
    for f,k in pairs(fmap) do if flags:find(f,1,true) then opts[k]=true end end
    local args=table.concat(p,",",idx+1)
    local dispatcher=p[idx]
    if flags:find("m") and dispatcher=="movewindow" then dispatcher="movewindowmouse" end
    local keys=p[1]:gsub("%s+", " + "); if keys~="" then keys=keys .. " + " end; keys=keys .. p[2]
    return hl.bind(keys,R.dispatcher(dispatcher,args),opts)
end
function R.keyword(key, val)
    local name, property = key:match("^device:(.-):([^:]+)$")
    if name then return hl.device({name=name, [property]=value(val)}) end
    if key == "unbind" then
        local parts = split(val)
        local mods = parts[1]:gsub("%s+", " + ")
        return hl.unbind((mods ~= "" and mods .. " + " or "") .. parts[2])
    end
    if key:match("^bind") then return bind(key, val) end
    return config(key, val)
end
return R

local D = hl.dsp

return function(action, address, destination)
    local source = hl.get_window("address:" .. address)
    if not source then return "That window has closed." end

    if action == "focus" then
        if source.group and source.group.size > 1 then
            for index, member in ipairs(source.group.members) do
                if member.address == source.address then
                    hl.dispatch(D.group.active({ window = source, index = index }))
                    break
                end
            end
        end
        hl.dispatch(D.focus({ window = source }))
        return ""
    end

    local old_group = source.group
    if action == "workspace" then
        if source.workspace and source.workspace.addressable_name == destination then return "" end
        if old_group and old_group.locked then return "This tab group is locked." end
        if old_group then old_group:remove(source) end
        hl.dispatch(D.window.move({ window = source, workspace = destination, follow = false }))
        return ""
    end

    local target = hl.get_window("address:" .. destination)
    if not target then return "The destination window has closed." end
    if target.address == source.address then return "" end
    if old_group and old_group == target.group then return "" end
    if (old_group and old_group.locked) or (target.group and target.group.locked) then
        return "One of these tab groups is locked."
    end
    if source.fullscreen ~= 0 or target.fullscreen ~= 0 or source.pinned or target.pinned then
        return "Exit fullscreen or unpin the window before grouping it."
    end
    local created = not target.group
    if created then hl.dispatch(D.group.toggle({ window = target })) end
    local group = target.group
    if not group or group.denied then return "This window cannot accept tabs." end

    local old_index
    if old_group and old_group.size > 1 then
        for index, member in ipairs(old_group.members) do
            if member.address == source.address then old_index = index; break end
        end
        old_group:remove(source)
    end

    local ok = pcall(function() group:add(source) end)
    if ok and source.group == group then return "" end
    if old_index then pcall(function() old_group:add(source, old_index) end) end
    if created and target.group and target.group.size == 1 then
        hl.dispatch(D.group.toggle({ window = target }))
    end
    return "These windows cannot be grouped."
end

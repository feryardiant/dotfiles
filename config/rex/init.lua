---@diagnostic disable: undefined-global, unused-local, unused-function

local terminal = "com.superlogical.terminal"

local function focused_cwd(ctx)
    local pwd = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
    if pwd and pwd.pwd then
        local path = pwd.pwd:match("^file://[^/]*(.*)$")
        if path then
            return (path:gsub("%%(%x%x)", function(hex)
                return string.char(tonumber(hex, 16))
            end))
        end
        return pwd.pwd
    end

    -- Fallback
    local proc = rex.block.call(terminal, "process", { block_id = ctx.block_id })
    return proc and proc.foreground and proc.foreground.cwd
end

local function open_float(ctx, command)
    local _, err = rex.session.new_layer({
        bounds = { 0.05, 0.05, 0.9, 0.9 },
        layout = rex.layout.block({
            flavor = terminal .. ".shell",
            options = { command = command, cwd = focused_cwd(ctx) }
        }),
        focus = true,
    })

    if err then
        error(err)
    end
end

rex.action({
    name = "scratch_float",
    title = "Scratch Terminal",
    keywords = "scratch terminal float",
    run = function (ctx)
        open_float(ctx)
    end
})

rex.bind("cmd+s", "scratch_float")

rex.action({
    name = "lazygit_float",
    title = "Lazygit Terminal",
    keywords = "lazygit terminal float",
    run = function (ctx)
        open_float(ctx, { "lazygit" })
    end
})

rex.bind("cmd+g", "lazygit_float")

rex.bind("alt+.>alt+.", "pane.send_key", { key = "alt+." })
rex.bind("alt+.>r", "client.config.reload")
--
rex.bind("alt+.>shift+\\", "pane.split", { direction = "right" })
rex.bind("alt+.>-", "pane.split", { direction = "down" })
-- rex.bind("alt+.>h", "pane.focus.left")
-- rex.bind("alt+.>j", "pane.focus.down")
-- rex.bind("alt+.>k", "pane.focus.up")
-- rex.bind("alt+.>l", "pane.focus.right")
--
rex.bind("alt+.>]", "client.tab.next")
rex.bind("alt+.>[", "client.tab.previous")

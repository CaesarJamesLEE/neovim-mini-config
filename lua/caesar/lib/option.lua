---@mod caesar.lib.option option management
---
---provide a lightweight option manager
---
---example:
---```lua
---local opt = require("caesar.lib.option")
---
---opt({
---    "number",
---    "relativenumber",
---    "!cursorcolumn",
---    scrolloff = 5,
---})
---
---opt.number = not opt.number
---opt.local_.wrap = true
---opt.append("wildignore", "*.out")
---```

--==================
--|Type Definitions|
--==================

---available option scopes
---@alias Caesar.Option.Scope
---| "default"	#`:set`
---| "global"  	#`:setglobal`
---| "local"   	#`:setlocal`

---supported option values
---@alias Caesar.Option.Value
---| boolean
---| integer
---| string
---| string[]
---| table<string, boolean>
---| table<string, string>

---supported values for option modifier
---@alias Caesar.Option.Modifier
---| string
---| string[]
---| table<string, boolean>
---| table<string, string>

---boolean option shorthand
---use `!` to disable it
---
---examples:
---```lua
---local opt = require("caesar.lib.option")
---
---opt({
---    "number",           --enable line numbers
---    "!relativenumber",  --disable relative line numbers
---})
---```
---@alias Caesar.Option.Flag string

---collection of boolean flags and explicit option assignments
---@alias Caesar.Option.Config table<integer|string, Caesar.Option.Value>

---scoped option accessor supporting direct getters and setters
---@class Caesar.Option.Accessor
---@field [string] Caesar.Option.Value

---public option management interface
---@class Caesar.Option
---@field default Caesar.Option.Accessor standard option accessor
---@field global Caesar.Option.Accessor global option accessor
---@field local_ Caesar.Option.Accessor local option accessor
---@field raw table option interface
---@field [string] Caesar.Option.Value
---@overload fun(options: Caesar.Option.Config, scope?: Caesar.Option.Scope)
local M = {}

--=========
--|Private|
--=========

--===========
--|Constants|
--===========

---option interfaces indexed by scope
---@type table<Caesar.Option.Scope, table>
local scopes = {
    default = vim.opt,
    global = vim.opt_global,
    ["local"] = vim.opt_local,
}

--===========
--|Utilities|
--===========

---resolve an option scope to its interface
---Default is `:set`
---
---@param scope? Caesar.Option.Scope requested option scope
---@return table #target option interface
local function resolve(scope)
    local target = scopes[scope or "default"]

    assert(
        target,
        string.format("Invalid option scope: %s", tostring(scope))
    )

    return target
end

---boolean option shorthand parser
---
---@param flag Caesar.Option.Flag boolean option shorthand
---@return string name parsed option name
---@return boolean enabled desired boolean value
local function parse_flag(flag)
    local enabled = flag:sub(1, 1) ~= "!"
    local name = enabled and flag or flag:sub(2)

    assert(name ~= "", "Option name cannot be empty")

    return name, enabled
end

---normalize boolean flags and explicit assignments into a collection of named option values
---
---rejects invalid boolean shorthand and duplicate declarations
---
---@param options Caesar.Option.Config raw option configuration
---@return table<string, Caesar.Option.Value> #normalized options
local function normalize(options)
    ---@type table<string, Caesar.Option.Value>
    local normalized = {}

    for key, value in pairs(options) do
        ---@type string
        local name

        ---@type Caesar.Option.Value
        local resolved_value

        if type(key) == "number" then
            assert(
                type(value) == "string",
                "Boolean option shorthand must be a string"
            )

            name, resolved_value = parse_flag(value)

            local info = vim.api.nvim_get_option_info2(name, {})

            assert(
                info.type == "boolean",
                string.format("Option \"%s\" is not boolean", name)
            )
        else
            name = key
            resolved_value = value
        end

        assert(
            normalized[name] == nil,
            string.format("Duplicate option: \"%s\"", name)
        )

        normalized[name] = resolved_value
    end

    return normalized
end

---create a scoped option accessor
---read return underlying values
---write are forwarded to the corresponding interface
---
---@param scope Caesar.Option.Scope target option scope
---@return Caesar.Option.Accessor #scoped option accessor
local function create_accessor(scope)
    local target = resolve(scope)

    return setmetatable({}, {
        ---retrieve the underlying option value
        ---
        ---@param _ Caesar.Option.Accessor scoped accessor
        ---@param name string option name
        ---@return Caesar.Option.Value #option value
        __index = function(_, name)
            return target[name]:get()
        end,

        ---assign an option value within the selected scope
        ---
        ---@param _ Caesar.Option.Accessor scoped accessor
        ---@param name string option name
        ---@param value Caesar.Option.Value new option value
        __newindex = function(_, name, value)
            target[name] = value
        end,
    })
end

--========
--|Public|
--========

--===========
--|Constants|
--===========

---standard option accessor (`:set`)
M.default = create_accessor("default")

---Global option accessor (`:setglobal`)
M.global = create_accessor("global")

--- Local option accessor (`:setlocal`)
M.local_ = create_accessor("local")

---native option objects
---preserve native arithmetic operators and modification methods
M.raw = vim.opt

--=========
--|Methods|
--=========

---configure multiple options
---support boolean shorthand and explicit key-value assignments
---
---example:
---```lua
---opt.set({
---    "number",
---    "!showmode",
---    scrolloff = 5,
---})
---```
---
---@param options Caesar.Option.Config configuration options
---@param scope? Caesar.Option.Scope target option scope
function M.set(options, scope)
    local target, normalized = resolve(scope), normalize(options)

    for name, value in pairs(normalized) do
        local ok, err = pcall(function()
            target[name] = value
        end)

        if not ok then
            error(string.format(
                "Failed to set option \"%s\"\nValue: %s\nType: %s\nScope: %s\nReason: %s",
                name,
                vim.inspect(value),
                type(value),
                scope or "default",
                tostring(err)
            ), 2)
        end
    end
end

---retrieve the underlying value of an option
---
---example:
---```lua
---local number = opt.get("number")
---local width = opt.get("shiftwidth", "local")
---```
---
---@param name string option name
---@param scope? Caesar.Option.Scope option scope
---@return Caesar.Option.Value #option value
function M.get(name, scope)
    return resolve(scope)[name]:get()
end

---append (`:set+=`) entries to a supported option
---
---example:
---```lua
---opt.append("wildignore", { "*.o", "*.out" })
---```
---
---@param name string option name
---@param value Caesar.Option.Modifier entries to append
---@param scope? Caesar.Option.Scope option scope
function M.append(name, value, scope)
    resolve(scope)[name]:append(value)
end

---prepend (`:set^=`) entries to a supported Neovim option
---
---example:
---```lua
---opt.prepend("path", "src")
---```
---
---@param name string option name
---@param value Caesar.Option.Modifier entries to prepend
---@param scope? Caesar.Option.Scope option scope
function M.prepend(name, value, scope)
    resolve(scope)[name]:prepend(value)
end

---remove (`:set-=`) entries from a supported option
---
---example:
---```lua
---opt.remove("formatoptions", "o", "local")
---```
---
---@param name string option name
---@param value Caesar.Option.Modifier entries to remove
---@param scope? Caesar.Option.Scope option scope
function M.remove(name, value, scope)
    resolve(scope)[name]:remove(value)
end

---toggle a boolean option
---raises an error if the option is not boolean
---
---example:
---```lua
---local enabled = opt.toggle("wrap", "local")
---```
---
---@param name string boolean option name
---@param scope? Caesar.Option.Scope target option scope
---@return boolean enabled updated boolean value
function M.toggle(name, scope)
    local target = resolve(scope)
    local value = target[name]:get()

    assert(
        type(value) == "boolean",
        string.format("Option \"%s\" is not boolean", name)
    )

    target[name] = not value

    return not value
end

---compare an option value with an expected value
---support structural equality for lists and dictionaries
---
--- Example:
--- ```lua
--- local enabled = opt.equal("number", true)
--- ```
---
---@param name string option name
---@param value Caesar.Option.Value expected option value
---@param scope? Caesar.Option.Scope option scope
---@return boolean #whether both values are equivalent
function M.equal(name, value, scope)
    return vim.deep_equal(M.get(name, scope), value)
end

--=============
--|Metamethods|
--=============

---enable direct option access, assignment, and callable batch configuration
return setmetatable(M, {
    ---retrieve an option through property or indexed access
    ---
    ---example:
    ---```lua
    ---local number = opt.number
    ---local width = opt["shiftwidth"]
    ---```
    ---
    ---@param _ Caesar.Option option module
    ---@param name string option name
    ---@return Caesar.Option.Value #option value
    __index = function(_, name)
        return M.get(name)
    end,

    ---assign an option through property or indexed access
    ---
    ---example:
    ---```lua
    ---opt.number = true
    ---opt["shiftwidth"] = 4
    ---```
    ---
    ---@param _ Caesar.Option option module
    ---@param name string option name
    ---@param value Caesar.Option.Value new option value
    __newindex = function(_, name, value)
        vim.opt[name] = value
    end,

    ---configure multiple options through function-call syntax
    ---
    --- Example:
    --- ```lua
    --- opt({
    ---     "number",
    ---     "!cursorcolumn",
    ---     scrolloff = 5,
    --- })
    --- ```
    ---
    ---@param _ Caesar.Option option module
    ---@param options Caesar.Option.Config configuration options
    ---@param scope? Caesar.Option.Scope option scope
    __call = function(_, options, scope)
        M.set(options, scope)
    end,
})

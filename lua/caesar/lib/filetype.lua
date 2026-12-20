---@mod caesar.lib.filetype filetype option manager
---
---register local options for one or multiple filetypes
---allow multiple option groups to share the same filetype
---
---example:
---```lua
---local ft = require("caesar.lib.filetype")
---
---ft({
---     "markdown",
---     "typst"
---}, {
---     "wrap",
---     "linebreak",
---     shiftwidth = 2
---})
---```

---@type Caesar.Option
local opt = require("caesar.lib.option")

--==================
--|Type Definitions|
--==================

---single filetype or collection of filetypes
---@alias Caesar.Filetype.Pattern string|string[]

---filetype option management interface
---@class Caesar.Filetype
---@overload fun(filetypes: Caesar.Filetype.Pattern, options: Caesar.Option.Config): integer
local M = {}

--=========
--|Private|
--=========

--===========
--|Constants|
--===========

---autocommand group for filetype-specific options
---@type integer
local group = vim.api.nvim_create_augroup(
    "CaesarFiletypeOptions",
    { clear = true }
)

--========
--|Public|
--========

--=========
--|Methods|
--=========

---register local options for one or multiple filetypes
---
---example:
---```lua
---ft.set("markdown", {
---     "wrap",
---     "spell"
---})
---```
---
---@param filetypes Caesar.Filetype.Pattern target filetypes
---@param options Caesar.Option.Config local option configuration
---@return integer #autocommand id
function M.set(filetypes, options)
    return vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = filetypes,
        desc = "apply filetype-specific options",

        ---apply options to the current filetype
        callback = function()
            opt(options, "local")
        end,
    })
end

---register indentation preferences for one or multiple filetypes
---
---example:
---```lua
---ft.indent({
---     "html",
---     "css"
---}, 2)
---```
---
---@param filetypes Caesar.Filetype.Pattern target filetypes
---@param width integer indentation width
---@param expand? boolean insert spaces instead of tabs
---@return integer #autocommand id
function M.indent(filetypes, width, expand)
    assert(
        width > 0 and width % 1 == 0,
        "Indentation width must be a positive integer"
    )

    return M.set(filetypes, {
        expandtab = expand ~= false,
        tabstop = width,
        softtabstop = width,
        shiftwidth = width,
    })
end

---register soft wrapping preferences for one or multiple filetypes
---
---example:
---```lua
---ft.wrap({ "markdown", "typst", "text" })
---```
---
---@param filetypes Caesar.Filetype.Pattern target filetypes
---@param enabled? boolean enable soft wrapping
---@return integer #autocommand id
function M.wrap(filetypes, enabled)
    enabled = enabled ~= false

    return M.set(filetypes, {
        wrap = enabled,
        linebreak = enabled,
        breakindent = enabled,
    })
end

---register spell checking preferences for one or multiple filetypes
---
---example:
---```lua
---ft.spell("markdown", { "en_us" })
---```
---
---@param filetypes Caesar.Filetype.Pattern target filetypes
---@param languages? string[] spell checking languages
---@return integer #autocommand id
function M.spell(filetypes, languages)
    return M.set(filetypes, {
        "spell",
        spelllang = languages or { "en_us" },
    })
end

---register a filetype for one or multiple file extensions
---
---example:
---```lua
---ft.extension("tmd", "tmd")
---```
---
---@param extensions string|string[] file extensions without leading dots
---@param filetype string associated filetype
function M.extension(extensions, filetype)
    if type(extensions) == "string" then
        extensions = { extensions }
    end

    ---@type table<string, string>
    local mapping = {}

    for _, extension in ipairs(extensions) do
        mapping[extension] = filetype
    end

    vim.filetype.add({
        extension = mapping,
    })
end

--=============
--|Metamethods|
--=============

return setmetatable(M, {
    ---register filetype-specific options
    ---
    ---@param _ Caesar.Filetype filetype management module
    ---@param filetypes Caesar.Filetype.Pattern target filetypes
    ---@param options Caesar.Option.Config local option configuration
    ---@return integer #autocommand id
    __call = function(_, filetypes, options)
        return M.set(filetypes, options)
    end,
})

---@mod caesar.core.filetypes filetype preferences
---
---configure filetype detection and local editing preferences

---@type Caesar.Filetype
local ft = require("caesar.lib.filetype")

--===========
--|Constants|
--===========

---filetypes requiring two-space indentation
---@type string[]
local two_spaces = {
    --notes
    "markdown",
    "tmd",
    "typst",
    --markup
    "html",
    "xml",
    "svg",
    --stylesheets
    "css",
    "scss",
    "sass",
    "less",
    --javascript
    "javascript",
    "javascriptreact",
    --typescript
    "typescript",
    "typescriptreact",
    --frontend
    "vue",
    "svelte",
    "astro",
    --mobile
    "dart",
    --structured data
    "json",
    "jsonc",
    "json5",
    "yaml",
    "toml",
    --other
    "graphql",
    "pug",
    "haml"
}

---filetypes requiring soft wrapping
---@type string[]
local text = {
    --notes
    "markdown",
    "tmd",
    "typst",
    --documents
    "text",
    "rst",
    "asciidoc",
    "org",
    --version control
    "gitcommit",
    --communication
    "mail"
}

---filetypes requiring spell checking
---@type string[]
local spell = {
    "markdown",
    "tmd",
    "typst",
    "text",
    "rst",
    "asciidoc",
    "gitcommit",
    "mail"
}

--============
--|Extensions|
--============

ft.extension("tmd", "tmd")

--=============
--|Indentation|
--=============

ft.indent(two_spaces, 2)

--==========
--|Wrapping|
--==========

ft.wrap(text)

--================
--|Spell Checking|
--================

ft.spell(spell, { "en_us" })

--==========
--|Markdown|
--==========

ft("markdown", {
    conceallevel = 2,
    concealcursor = ""
})

--=======
--|Notes|
--=======

ft({
    "markdown",
    "tmd",
    "typst",
}, {
    textwidth = 0,
})

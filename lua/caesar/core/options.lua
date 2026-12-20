---@mod caesar.core.options editor options
---
---configure general editor behavior and appearance
---filetype-specific options are managed by `caesar.core.filetypes`

---@type Caesar.Option
local opt = require("caesar.lib.option")

--=========
--|General|
--=========

opt({
    "confirm",              --confirm operations that discard changes
    "autoread",             --reload externally modified files when safe
    "hidden",               --allow hidden modified buffers
    "!autowrite",           --disable automatic writes
    "!autowriteall",        --disable automatic writes on buffer changes
    "!errorbells",          --disable error bells
    mouse = "a",            --enable mouse support in all modes
    mousemodel = "popup"    --show context menu on right click
})

--============
--|Appearance|
--============

opt({
    "termguicolors",        --enable 24-bit rgb colors
    "number",               --display absolute line numbers
    "relativenumber",       --display relative line numbers
    "cursorline",           --highlight current line
    "cursorcolumn",         --highlight current column
    "!showmode",            --delegate mode display to heirline
    "!ruler",               --delegate cursor position to heirline
    "showcmd",              --display partially entered commands
    "!showmatch",           --disable cursor jumps to matching brackets
    background = "dark",    --prefer dark colorschemes
    winborder = "rounded",  --use rounded floating window borders
    cursorlineopt = "both", --highlight line and line number
    signcolumn = "yes",     --reserve space for signs
    numberwidth = 5,        --minimum line number width
    colorcolumn = "80,120", --highlight columns 80 and 120
    laststatus = 3,         --use a global statusline
    showtabline = 2,        --always reserve space for the bufferline
    cmdheight = 1,          --reserve one command line
    pumheight = 12,         --maximum completion menu height
    pumblend = 0,           --disable completion menu transparency
    winblend = 0            --disable floating window transparency
})

--========
--|Cursor|
--========

opt.guicursor = {
    "n-v-c:block",
    "i-ci-ve:ver25",
    "r-cr-o:hor20",
    "sm:block"
}

--=============
--|Indentation|
--=============

opt({
    "expandtab",            --insert spaces instead of tabs
    "autoindent",           --preserve indentation on new lines
    "smartindent",          --enable basic smart indentation
    "smarttab",             --respect shiftwidth at the beginning of lines
    "shiftround",           --round indentation to shiftwidth
    tabstop = 4,            --display tabs as four columns
    softtabstop = 4,        --use four-column editing steps
    shiftwidth = 4          --indent by four columns
})

--=========
--|Editing|
--=========

opt({
    "!joinspaces",          --insert one space when joining sentences
    "!spell",               --disable spell checking by default
    "startofline",          --move to the first nonblank position
    textwidth = 0,          --disable automatic hard wrapping
    virtualedit = "block",  --allow virtual columns in visual block mode
    selection = "inclusive",
    backspace = {
        "indent",
        "eol",
        "start"
    },
    spelllang = { "en_us" }
})

--========
--|Search|
--========

opt({
    "ignorecase",           --ignore case
    "smartcase",            --respect explicitly typed uppercase letters
    "incsearch",            --preview search results while typing
    "hlsearch",             --highlight search matches
    "wrapscan",             --continue searching from the opposite end
    inccommand = "split"    --preview substitutions in a split
})

--============
--|Navigation|
--============

opt({
    "smoothscroll",         --scroll through wrapped screen lines
    "!wrap",                --disable soft wrapping by default
    "linebreak",            --wrap at word boundaries when enabled
    "breakindent",          --preserve indentation on wrapped lines
    scrolloff = 5,          --reserve vertical cursor context
    sidescrolloff = 9,      --reserve horizontal cursor context
    sidescroll = 1,         --scroll horizontally one column at a time
    showbreak = "󱞪 "        --mark wrapped lines
})

--=========
--|Windows|
--=========

opt({
    "splitbelow",           --open horizontal splits below
    "splitright",           --open vertical splits on the right
    "!equalalways",         --preserve custom window dimensions
    splitkeep = "screen",   --preserve screen position during splits
    winminwidth = 1,        --minimum window width
    winminheight = 1        --minimum window height
})

--============
--|Completion|
--============

opt({
    "wildmenu",             --enable enhanced command completion
    "wildignorecase",       --ignore case during filename completion
    completeopt = {
        "menu",
        "menuone",
        "noselect",
        "popup",
        "fuzzy"
    },
    wildmode = {
        "longest:full",
        "full"
    }
})

--=========
--|Folding|
--=========

opt({
    "foldenable",           --enable code folding
    foldlevel = 99,         --expand nested folds
    foldlevelstart = 99,    --open files with folds expanded
    foldcolumn = "0",       --delegate fold indicators to heirline
    foldmethod = "manual"   --configure treesitter folding separately
})

--============
--|Whitespace|
--============

opt({
    "list",                 --display invisible characters
    listchars = {
        tab = " ",
        trail = "",
        nbsp = "󱁐",
        extends = "",
        precedes = ""
    }
})

--============
--|Characters|
--============

opt.append("fillchars", {
    eob = " ",              --hide end-of-buffer markers
    fold = " ",             --fill closed folds with spaces
    foldopen = "",         --expanded fold
    foldclose = "",        --collapsed fold
    foldsep = " ",          --hide fold separators
    diff = "╱",             --mark deleted diff lines
    vert = "│",
    vertleft = "┤",
    vertright = "├",
    verthoriz = "┼",
    horiz = "─",
    horizup = "┴",
    horizdown = "┬"
})

--=============
--|Persistence|
--=============

opt({
    "undofile",             --preserve undo history across sessions
    "swapfile",             --enable file recovery
    "!backup",              --disable permanent backup files
    "writebackup",          --create temporary backups during writes
    undolevels = 10000,     --maximum number of undo changes
    history = 1000          --maximum command history size
})

--==========
--|Sessions|
--==========

opt.sessionoptions = {
    "buffers",
    "curdir",
    "folds",
    "help",
    "tabpages",
    "winsize",
    "winpos",
    "localoptions",
}

--================
--|Responsiveness|
--================

opt({
    "timeout",              --enable mapping timeouts
    "ttimeout",             --enable terminal keycode timeouts
    "!lazyredraw",          --preserve normal screen updates
    updatetime = 250,       --idle time before `CursorHold` in milliseconds
    timeoutlen = 400,       --mapping timeout in milliseconds
    ttimeoutlen = 50        --terminal keycode timeout in milliseconds
})

--===============
--|Ignored Files|
--===============

opt.append("wildignore", {
    --compiled files
    "*.o",
    "*.obj",
    "*.out",
    "*.class",
    "*.pyc",
    "*.pyo",
    --libraries
    "*.so",
    "*.dll",
    "*.dylib",
    "*.a",
    --temporary files
    "*.swp",
    "*.swo",
    "*.tmp",
    --generated directories
    "*/node_modules/*",
    "*/__pycache__/*"
})

--==========
--|Messages|
--==========

opt.append("shortmess", "I") --hide the introductory message

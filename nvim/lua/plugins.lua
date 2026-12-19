vim.g.loaded_nvim_dir_plugin = 1
vim.cmd.packadd({ args = {'netrw'}, bang = true})
vim.cmd.packadd({ args = {'cfilter'}, bang = true})
vim.cmd.packadd({ args = {'nvim.undotree'}, bang = true})
vim.cmd.packadd({ args = {'nvim.difftool'}, bang = true})

vim.pack.add({
    {
        src = 'https://github.com/catppuccin/nvim',
        name = 'catppuccin',
        version = vim.version.range('2.*'),
    },
    {
        src = 'https://github.com/kylechui/nvim-surround',
        name = 'surround',
        version = vim.version.range('4.*'),
    },
    {
        src = 'https://github.com/neovim/nvim-lspconfig',
        name = 'lspconfig',
        version = vim.version.range('*'),
    },
    {
        src = 'https://github.com/rafamadriz/friendly-snippets',
        version = 'main',
    },
    {
        src = 'https://github.com/nvim-treesitter/nvim-treesitter',
        name = 'treesitter',
        version = 'main',
    },
    {
        src = 'https://github.com/nvim-treesitter/nvim-treesitter-context',
        name = 'treesitter-context',
        version = 'master',
    },
    {
        src = 'https://github.com/saghen/blink.lib',
        version = 'main'
    },
    {
        src = 'https://github.com/saghen/blink.pairs',
        version = vim.version.range('*')
    },
    {
        src = 'https://github.com/saghen/blink.indent',
        version = vim.version.range('2.*'),
    },
    {
        src = 'https://github.com/saghen/blink.cmp',
        version = vim.version.range('1.*'),
    },
})

if os.getenv('COLORTERM') == 'truecolor' then
    require('catppuccin').setup({
        flavour = 'mocha',
        compile_path = vim.fs.joinpath(vim.fn.stdpath('cache'), 'catppuccin'),
        show_end_of_buffer = true,
        default_integrations = false,
        auto_integrations = false,
        integrations = {
            treesitter_context = true,
            nvim_surround = true,
            blink_indent = true,
            blink_pairs = true,
            blink_cmp = true,
        }
    })
    vim.cmd.colorscheme('catppuccin')
end

local highlights = vim.fn.execute('highlight')
local guibg_match = string.match(highlights, '\nNormal [^\n]*guibg=#(%x%x%x%x%x%x)')

for hl_group in string.gmatch(highlights, "\n(%w+) [^\n]*guibg=%#" .. guibg_match) do
    vim.cmd.highlight(hl_group .. " guibg=none")
end

vim.cmd.highlight('link netrwMarkFile Identifier')

require('nvim-surround').setup({
    move_cursor = 'sticky',
})

require('nvim-treesitter').install({
    'c', 'cpp', 'java', 'kotlin',
    'python', 'bash', 'lua', 'vim',
    'typst', 'latex', 'markdown', 'markdown_inline', 'vimdoc',
    'gitignore', 'gitcommit', 'dockerfile', 'query',
    'make', 'cmake', 'xml', 'yaml','json',
    'javascript', 'typescript', 'jsx', 'tsx', 'css', 'html',
})
require('treesitter-context').setup({
    max_lines = '15%',
    multiline_threshold = 2,
})

require('blink.pairs').download():pwait(60000)
require('blink.pairs').setup({
    mappings = {
        enabled = true,
        cmdline = true,
        wrap = {
            ['<C-b>'] = false,
            ['<C-S-b>'] = false,

            ['<C-l>'] = 'motion',
            ['<C-h>'] = 'motion_reverse',
        },
    },
    highlights = {
        enabled = true,
        cmdline = true,
    }
})

require('blink.indent').setup({
    scope = { enabled = false },
})

require('blink.cmp').setup({
    fuzzy = { implementation = "rust" },
    signature = { enabled = true },
    keymap = {
        preset = 'enter',
        ['<C-s>'] = { 'show_signature', 'hide_signature' },
        ['<C-k>'] = false,
    },
    cmdline = {
        enabled = true,
        keymap = {
            ['<CR>'] = { 'accept', 'fallback' },
        },
        completion = { ghost_text = { enabled = false }
        }
    },
    sources = {
        default = { 'lsp', 'path_cwd', 'path', 'snippets', 'buffer' },
        providers = {
            path = {
                opts = { max_entries = 1000 },
                enabled = function()
                    local buf_dir = vim.fn.expand(('#%d:p:h'):format(vim.api.nvim_get_current_buf()))
                    return buf_dir ~= vim.fn.getcwd()
                end,
            },
            path_cwd = {
                name = 'PathCwd',
                module = 'blink.cmp.sources.path',
                score_offset = 4,
                fallbacks = { 'buffer' },
                opts = {
                    max_entries = 1000,
                    get_cwd = function(_) return vim.fn.getcwd() end,
                },
            },
        },
    },
})

-- Plugin management
local function format_version(version)
    if version == nil then return '(default)' end

    local from, to
    if type(version) == 'string' then
        local quoted = version:match("^'(.*)'$")
        if quoted then return quoted end

        local lower, upper = version:match('^(%S+) %- (%S+)$')
        lower = lower or version:match('^>=(%S+)$')
        from = lower and vim.version.parse(lower)
        to = upper and vim.version.parse(upper)
        if not from then return version end
    else
        from, to = version.from, version.to
    end

    if not to then
        if from.major == 0 and from.minor == 0 and from.patch == 0 then return '*' end
        return '>=' .. tostring(from)
    end
    if from == to then return tostring(from) end
    if from.patch == 0 and to.patch == 0 then
        if from.minor == 0 and to.minor == 0 and to.major == from.major + 1 then
            return from.major .. '.*'
        end
        if to.major == from.major and to.minor == from.minor + 1 then
            return from.major .. '.' .. from.minor .. '.*'
        end
    end
    return ('>=%s <%s'):format(tostring(from), tostring(to))
end

local function format_checkout(result)
    if result.code ~= 0 then return '(unknown)' end

    local hash, decorations = result.stdout:match('^(%x+)%z(.-)%s*$')
    local tags = {}
    for ref in vim.gsplit(decorations or '', ', ', { plain = true }) do
        table.insert(tags, ref:match('^tag: (.+)$'))
    end

    table.sort(tags, function(a, b)
        local va, vb = vim.version.parse(a), vim.version.parse(b)
        if va and vb then return va > vb end
        if va or vb then return va ~= nil end
        return a < b
    end)
    return tags[1] or hash or '(unknown)'
end

vim.api.nvim_create_user_command('PlugList', function (_)
    local plugins = vim.pack.get(nil, { info = false })

    local jobs = vim.tbl_map(function(plugin)
        return vim.system(
            { 'git', '-C', plugin.path, 'log', '-1', '--format=%h%x00%D' },
            { text = true }
        )
    end, plugins)

    local rows = {}
    local widths = { 0, 0, 0 }
    for i, plugin in ipairs(plugins) do
        local row = {
            plugin.spec.name,
            format_version(plugin.spec.version),
            format_checkout(jobs[i]:wait()),
        }
        for c, cell in ipairs(row) do
            widths[c] = math.max(widths[c], #cell)
        end
        rows[i] = row
    end

    local index_width = #tostring(#plugins)
    local lines = {}
    for i, plugin in ipairs(plugins) do
        local row = rows[i]
        table.insert(lines, ('%' .. index_width .. 'd) %-10s %-' .. widths[1] .. 's  %-' .. widths[2] .. 's  %s'):format(
            i,
            '[' .. (plugin.active and 'active' or 'inactive') .. ']',
            row[1], row[2], row[3]
        ))
        table.insert(lines, (' '):rep(index_width + 2) .. vim.fn.fnamemodify(plugin.path, ':~'))
    end

    vim.print(table.concat(lines, '\n'))
end, {})

vim.api.nvim_create_user_command('PlugClean', function (_)
    local inactive = vim.iter(vim.pack.get())
        :filter(function(x) return not x.active end)
        :map(function(x) return x.spec.name end)
        :totable()

    vim.ui.select({'yes', 'no'}, {
        prompt = 'Delete inactive plugins? ('.. table.concat(inactive, ', ') ..')',
    }, function (_, idx)
        if idx == 1 then
            vim.pack.del(inactive)
        end
    end
    )
end, {})

vim.api.nvim_create_user_command('PlugUpdate', function (_)
    vim.pack.update()
end, {})

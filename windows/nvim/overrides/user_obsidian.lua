-- Windows override; keep upstream obsidian.lua unchanged.
-- Local config.user_paths must provide obsidian_root; never commit actual paths.
return { "obsidian-nvim/obsidian.nvim", opts = function(_, opts) local paths = require("config.user_paths"); opts.workspaces = { { name = "HK", path = paths.obsidian_root .. "/HK" }, { name = "Proyectos", path = paths.obsidian_root .. "/Proyectos" } }; opts.picker = { name = "snacks.picker" }; return opts end }

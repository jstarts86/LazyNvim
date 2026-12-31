-- nvim-async: 0ms local-latency remote editing with VS Code Remote-SSH style workflow.
-- Installed directly from GitHub via lazy.nvim (works identically on macOS and Linux).
-- Stays completely dormant (0ms overhead) during local editing; activates automatically
-- when launched via `nvim-async <host>:<path>` or via `<leader>AA` / `:AsyncRemote` / `:AsyncConnect`.

return {
  {
    "jstarts86/nvim-async",
    lazy = false,
    priority = 900,
    build = function(plugin)
      local cargo_bin = (vim.env.HOME or "") .. "/.cargo/bin"
      local env_path = cargo_bin .. ":" .. (vim.env.PATH or "")
      local res = vim
        .system({ "cargo", "build", "--release", "-p", "nvim-async-cli" }, {
          cwd = plugin.dir,
          env = { PATH = env_path },
          text = true,
        })
        :wait()
      if res.code ~= 0 then
        error("nvim-async cargo build failed:\n" .. (res.stderr or res.stdout or ""))
      end
    end,
    opts = {
      auto_bootstrap = true,
    },
    config = function(plugin, opts)
      opts = vim.tbl_extend("force", {}, opts or {})
      local built_bin = plugin.dir .. "/target/release/nvim-async"
      if vim.fn.executable(built_bin) == 1 then
        opts.cli_bin = built_bin
      end
      require("nvim-async").setup(opts)
    end,
    keys = {
      {
        "<leader>AA",
        function()
          require("nvim-async").remote_menu()
        end,
        desc = "Remote-SSH Control Menu / Host Picker",
      },
      {
        "<leader>Ac",
        function()
          require("nvim-async").pick_host({ open_after = "files" })
        end,
        desc = "Connect to SSH Host (picker)",
      },
      {
        "<leader>Ad",
        function()
          require("nvim-async").disconnect()
        end,
        desc = "Disconnect Remote Session",
      },
      {
        "<leader>Af",
        function()
          require("nvim-async.picker").find_files({})
        end,
        desc = "Remote Find Files",
      },
      {
        "<leader>Ag",
        function()
          vim.ui.input({ prompt = "Remote Live Grep: " }, function(q)
            if q and vim.trim(q) ~= "" then
              require("nvim-async.picker").live_grep({ query = vim.trim(q) })
            end
          end)
        end,
        desc = "Remote Live Grep",
      },
      {
        "<leader>Ae",
        function()
          require("nvim-async.picker").explorer()
        end,
        desc = "Remote File Explorer",
      },
      {
        "<leader>At",
        function()
          require("nvim-async.terminal").open({})
        end,
        desc = "Remote Terminal (PTY)",
      },
      {
        "<leader>Ar",
        function()
          vim.ui.input({ prompt = "Remote Command: " }, function(cmd)
            if cmd and vim.trim(cmd) ~= "" then
              require("nvim-async.terminal").run(vim.trim(cmd))
            end
          end)
        end,
        desc = "Run Remote Command",
      },
      {
        "<leader>As",
        function()
          require("nvim-async.buffers").status(0)
        end,
        desc = "Remote Sync Status",
      },
      {
        "<leader>Am",
        function()
          require("nvim-async.buffers").resolve_conflict(0, "mine")
        end,
        desc = "Resolve Conflict (Keep Mine)",
      },
      {
        "<leader>Ao",
        function()
          require("nvim-async.buffers").resolve_conflict(0, "remote")
        end,
        desc = "Resolve Conflict (Take Remote)",
      },
    },
  },

  -- Register `<leader>A` group label in which-key
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>A", group = "async remote", icon = "󰢹 " },
      },
    },
  },

  -- VS Code Remote-SSH style statusline badge (hidden when editing locally)
  {
    "nvim-lualine/lualine.nvim",
    optional = true,
    opts = function(_, opts)
      opts.sections = opts.sections or {}
      opts.sections.lualine_a = opts.sections.lualine_a or {}
      table.insert(opts.sections.lualine_a, {
        function()
          local ok, mod = pcall(require, "nvim-async")
          if not ok then
            return ""
          end
          local info = mod.statusline_info()
          if not info.active then
            return ""
          end
          return string.format("󰢹 SSH: %s | %s", info.host or "remote", info.state or "connected")
        end,
        cond = function()
          local ok, mod = pcall(require, "nvim-async")
          return ok and mod.is_active()
        end,
        color = function()
          local ok, mod = pcall(require, "nvim-async")
          if not ok then
            return nil
          end
          local st = mod.statusline_info().state
          if st == "CONFLICT" or st == "offline" then
            return { fg = "#ffffff", bg = "#d73a49", gui = "bold" }
          elseif st == "syncing" or st == "dirty" then
            return { fg = "#1e1e2e", bg = "#f9e2af", gui = "bold" }
          else
            return { fg = "#ffffff", bg = "#007acc", gui = "bold" }
          end
        end,
      })
    end,
  },
}

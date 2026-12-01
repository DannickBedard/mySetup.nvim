return {
  "epwalsh/obsidian.nvim",
  version = "*",  -- recommended, use latest release instead of latest commit
  lazy = true,
   ft = "*",
  -- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
  -- event = {
  --   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
  --   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/**.md"
  --   "BufReadPre path/to/my-vault/**.md",
  --   "BufNewFile path/to/my-vault/**.md",
  -- },
  dependencies = {
    -- Required.
    "nvim-lua/plenary.nvim",

    -- see below for full list of optional dependencies 👇
  },
  config = function ()
    require("obsidian").setup({
      workspaces = {
        {
          name = "notes-home",
          path = vim.fn.expand("~/Documents/Notes"),
        },
      },
      notes_subdir = "3-Resources/Zettelkasten",
      new_notes_location = "notes_subdir",
      -- Optional, completion of wiki links, local markdown links, and tags using nvim-cmp.
      completion = {
        -- Set to false to disable completion.
        nvim_cmp = true,
        -- Trigger completion at 2 chars.
        min_chars = 2,
      },
      preferred_link_style = "markdown", -- wiki or markdown

      templates = {
        subdir = "3-Resources/Obsidian-Template", -- obsidian.nvim 3.7 uses `subdir` (newer versions: `folder`)
        date_format = "%Y-%m-%d",
        time_format = "%H:%M",
        -- Set by the <leader>ip keymap just before the Claude prompt note is created
        substitutions = {
          ticket = function() return vim.g.claude_prompt_ticket or "" end,
          branch = function() return vim.g.claude_prompt_branch or "" end,
          ticket_link = function()
            local t = vim.g.claude_prompt_ticket or ""
            if t == "" then return "" end
            return string.format("[%s](https://jiraloginnove.atlassian.net/browse/%s)", t, t)
          end,
        },
      },

      -- see below for full list of options 👇
      -- Optional, customize how note IDs are generated given an optional title.
      ---@param title string|?
      ---@return string
      note_id_func = function(title)
        -- Create note IDs in a Zettelkasten format with a timestamp and a suffix.
        -- In this case a note with the title 'My new note' will be given an ID that looks
        -- like '1657296016-my-new-note', and therefore the file name '1657296016-my-new-note.md'
        local suffix = ""
        if title ~= nil then
          -- If title is given, transform it into valid file name.
          suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
        else
          -- If title is nil, just add 4 random uppercase letters to the suffix.
          for _ = 1, 4 do
            suffix = suffix .. string.char(math.random(65, 90))
          end
        end
        local date = os.date("%y-%m%d") -- Format: YY-MMDD
        return date .. "-" .. suffix
      end,
    })

    -- New note cmd
    vim.keymap.set("n", "<leader>on", "<CMD>ObsidianNew<CR>", { desc = "Create new obsidian note" })
    vim.keymap.set("n", "<leader>ot", "<CMD>ObsidianToday<CR>", { desc = "Create new obsidian today note" })
    vim.keymap.set("n", "<leader>oex", "<CMD>ObsidianExrtactNote<CR>", { desc = "Extract current text to new obsidian notes" })

    -- New Claude prompt note from template: write the prompt, then send it with <leader>ib
    vim.keymap.set("n", "<leader>ip", function()
      vim.ui.input({ prompt = "Claude prompt title: " }, function(title)
        if title == nil then
          return -- cancelled
        end
        -- Jira key from the title ("BSP-1234 fix export" -> BSP-1234), then the git
        -- branch of the current repo that contains it (bugfix/BSP-1234, feature/BSP-1234-x)
        local ticket = (title:match("%a+%-%d+") or ""):upper()
        local branch = ""
        if ticket ~= "" then
          for _, args in ipairs({ { "--list" }, { "--remotes", "--list" } }) do
            local cmd = { "git", "branch", "--ignore-case", "--format=%(refname:short)" }
            vim.list_extend(cmd, args)
            table.insert(cmd, "*" .. ticket .. "*")
            local out = vim.fn.systemlist(cmd)
            if vim.v.shell_error == 0 and out[1] and out[1] ~= "" then
              branch = out[1]:gsub("^origin/", "")
              break
            end
          end
        end
        vim.g.claude_prompt_ticket = ticket
        vim.g.claude_prompt_branch = branch

        local client = require("obsidian").get_client()
        local note = client:create_note({
          title = title ~= "" and title or nil,
          dir = "3-Resources/Claude-Prompts",
          template = "Claude Prompt - Template",
        })
        client:open_note(note, { sync = true })
        -- Put the cursor on the first empty line of the Goal section
        if vim.fn.search("^## Goal", "w") > 0 then
          vim.fn.search("^\\s*$", "W")
        end
      end)
    end, { desc = "New Claude prompt note from template" })

    -- Search cmd
    vim.keymap.set("n", "<leader>oft", "<CMD>ObsidianTags<CR>", { desc = "Find tags in obsidian" })
    vim.keymap.set("n", "<leader>ofg", "<CMD>ObsidianSearch<CR>", { desc = "Search obsidian note" })
    vim.keymap.set("n", "<leader>od", "<CMD>ObsidianDailies<CR>", { desc = "Create new obsidian today note" })

    -- vim.opt.conceallevel = 1
  end
}

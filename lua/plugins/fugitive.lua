return {
  "tpope/vim-fugitive",
  config = function()
    vim.keymap.set("n", "<leader>gs", "<cmd>0G<CR>")
    vim.keymap.set("n", "<leader>gb", "<cmd>G blame<CR>")

    local Fugitive_buffer_settings = vim.api.nvim_create_augroup("Fugitive_buffer_settings", {})

    local autocmd = vim.api.nvim_create_autocmd
    autocmd("BufWinEnter", {
      group = Fugitive_buffer_settings,
      pattern = "*",
      callback = function()
        -- If current buff is fugitive
        if vim.bo.ft ~= "fugitive" then
          return
        end

        local bufnr = vim.api.nvim_get_current_buf()
        local opts = {buffer = bufnr, remap = false}
        vim.keymap.set("n", "<leader>p", function()
          vim.cmd.Git('push')
        end, opts)

        -- rebase always
        vim.keymap.set("n", "<leader>P", function()
          vim.cmd.Git({'pull',  '--rebase'})
        end, opts)

        -- Does not seem to work... 
        vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

        -- NOTE: It allows me to easily set the branch i am pushing and any tracking
        -- needed if i did not set the branch up correctly
        -- vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts);
      end,
    })


    vim.keymap.set("n", "gu", "<cmd>diffget //2<CR>")
    vim.keymap.set("n", "gh", "<cmd>diffget //3<CR>")

    -- Syntax colors in the status buffer's inline diffs (`=`)
    require("fugitive_diff_syntax").setup()

    -- Better diffs: align changed lines inside hunks, smarter algorithm
    vim.opt.diffopt:append({ "algorithm:histogram", "indent-heuristic", "linematch:60" })

    -- Review mode: one tab per changed file, side-by-side diff with syntax highlight.
    -- gt / gT to move between files, ]c / [c between hunks, <leader>gq to close all review tabs.
    local function review(args)
      local before = {}
      for _, t in ipairs(vim.api.nvim_list_tabpages()) do before[t] = true end
      vim.cmd("Git difftool -y " .. (args or ""))
      local count = 0
      for _, t in ipairs(vim.api.nvim_list_tabpages()) do
        if not before[t] then
          vim.api.nvim_tabpage_set_var(t, "fugitive_review", true)
          count = count + 1
        end
      end
      if count == 0 then
        vim.notify("No changes to review", vim.log.levels.INFO)
      else
        vim.notify(("Reviewing %d file(s) — gt/gT next/prev, <leader>gq to close"):format(count))
      end
    end

    local function close_review()
      for _, t in ipairs(vim.api.nvim_list_tabpages()) do
        local ok, is_review = pcall(vim.api.nvim_tabpage_get_var, t, "fugitive_review")
        if ok and is_review and #vim.api.nvim_list_tabpages() > 1 then
          vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(t))
        end
      end
    end

    vim.keymap.set("n", "<leader>gd", function() review() end, { desc = "Review unstaged changes" })
    vim.keymap.set("n", "<leader>gD", function() review("--cached") end, { desc = "Review staged changes" })
    vim.keymap.set("n", "<leader>gr", function()
      vim.ui.input({ prompt = "Review range: ", default = "origin/main..." }, function(range)
        if range and range ~= "" then review(range) end
      end)
    end, { desc = "Review a branch/range" })
    vim.keymap.set("n", "<leader>gq", close_review, { desc = "Close review tabs" })
  end
}

local opts = { silent = true, remap = false }

local map = vim.keymap.set
-- better up/down
map({ "n", "x" }, { "j", "<Down>" }, "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, { "k", "<Up>" }, "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Move to window using the <ctrl> hjkl keys.
-- Routed through smart-splits.nvim so the same keys cross seamlessly into
-- tmux panes when nvim is running inside a tmux pane (see ~/.tmux.conf).
map("n", "<C-h>", function() require("smart-splits").move_cursor_left() end, { desc = "Go to Left Window" })
map("n", "<C-j>", function() require("smart-splits").move_cursor_down() end, { desc = "Go to Lower Window" })
map("n", "<C-k>", function() require("smart-splits").move_cursor_up() end, { desc = "Go to Upper Window" })
map("n", "<C-l>", function() require("smart-splits").move_cursor_right() end, { desc = "Go to Right Window" })

-- Resize window using <ctrl> arrow keys (also crosses into tmux panes).
map("n", "<C-Up>", function() require("smart-splits").resize_up() end, { desc = "Resize Window Up" })
map("n", "<C-Down>", function() require("smart-splits").resize_down() end, { desc = "Resize Window Down" })
map("n", "<C-Left>", function() require("smart-splits").resize_left() end, { desc = "Resize Window Left" })
map("n", "<C-Right>", function() require("smart-splits").resize_right() end, { desc = "Resize Window Right" })
map("n", "<leader>wo", ":only<CR>", opts)

-- Move Lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- buffers ([b / ]b are builtin since 0.11)
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", { "<leader>bb", "<leader>`" }, "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })

-- Clear search on escape; in Normal mode also clear multicursors (their builtin
-- clear key, CTRL-L, is taken by smart-splits)
local mcursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map({ "i", "n", "s" }, "<esc>", function()
	vim.cmd("noh")
	if vim.fn.mode() == "n" then
		local buf = vim.api.nvim_get_current_buf()
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_clear_namespace(buf, mcursor_ns, 0, -1)
			end
		end)
	end
	return "<esc>"
end, { expr = true, desc = "Escape, clear hlsearch and multicursors" })

-- Add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- better indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- lazy
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- windows
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })

-- save
map("n", "<leader>.", function()
	vim.cmd.update() -- only saves when the file is changed
end, opts)

-- easy quit
-- Snacks' terminal closes its own window on ExitPre, which aborts :qa when run
-- from inside the terminal. Step out to a normal window first, then quit all.
map("n", "<leader>qq", function()
	if vim.bo.buftype == "terminal" then
		for _, win in ipairs(vim.api.nvim_list_wins()) do
			if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" then
				vim.api.nvim_set_current_win(win)
				break
			end
		end
	end
	vim.cmd("qa")
end, opts)
map("n", "<leader>ww", "<cmd>wa<cr>", opts)

-- Yank into system clipboard
map({ "n", "v" }, "<leader>y", '"+y') -- yank motion
map({ "n", "v" }, "<leader>Y", '"+Y') -- yank line

-- Delete into system clipboard
map({ "n", "v" }, "<leader>d", '"+d') -- delete motion
map({ "n", "v" }, "<leader>D", '"+D') -- delete line

-- Paste from system clipboard
map("n", "<leader>p", '"+p') -- paste after cursor
map("n", "<leader>P", '"+P') -- paste before cursor

-- Better control backspace (<C-H> is the fallback for terminals that send Ctrl+H)
map({ "i", "t", "c" }, { "<C-BS>", "<C-H>" }, "<C-w>")


-- diagnostic
local diagnostic_goto = function(next, severity)
	return function()
		vim.diagnostic.jump({
			count = (next and 1 or -1) * vim.v.count1,
			severity = severity and vim.diagnostic.severity[severity] or nil,
			float = true,
		})
	end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

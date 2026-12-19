local keymap = vim.keymap

local opts = { noremap = true, silent = true }

-- Do things without updating the registers
keymap.set("n", "x", '"_x')
keymap.set("n", "<Leader>p", '"0p')
keymap.set("n", "<Leader>P", '"0P')
keymap.set("v", "<Leader>p", '"0p')
keymap.set("n", "<Leader>c", '"_c')
keymap.set("n", "<Leader>C", '"_C')
keymap.set("v", "<Leader>c", '"_c')
keymap.set("v", "<Leader>C", '"_C')
keymap.set("n", "<Leader>d", '"_d')
keymap.set("n", "<Leader>D", '"_D')
keymap.set("v", "<Leader>d", '"_d')
keymap.set("v", "<Leader>D", '"_D')

-- Increment/decrement
keymap.set("n", "+", "<C-a>")
keymap.set("n", "-", "<C-x>")

-- Delete a word backwards
keymap.set("n", "dw", 'vb"_d')


-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G")

-- Disable continuations
keymap.set("n", "<Leader>o", "o<Esc>^Da", opts)
keymap.set("n", "<Leader>O", "O<Esc>^Da", opts)

-- Jumplist
keymap.set("n", "<C-m>", "<C-i>", opts)

-- New tab
keymap.set("n", "te", ":tabedit<CR>")
keymap.set("n", "<tab>", ":tabnext<CR>", opts)
keymap.set("n", "<s-tab>", ":tabprev<CR>", opts)
-- Split window
keymap.set("n", "ss", ":split<Return>", opts)
keymap.set("n", "sv", ":vsplit<Return>", opts)
-- Move window
keymap.set("n", "sh", "<C-w>h")
keymap.set("n", "sk", "<C-w>k")
keymap.set("n", "sj", "<C-w>j")
keymap.set("n", "sl", "<C-w>l")


-- Doom remap.el
keymap.set("n", "<Leader>ww", "<cmd>write<cr>", { desc = "Save" })
keymap.set("n", "<Leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
keymap.set("n", "sq", "<cmd>copen<cr>", { desc = "Quickfix list" })

-- ra / rc: điền sẵn :%s/\<từ tại con trỏ\>//g, con trỏ nằm ở chỗ nhập từ mới
-- (visual: :'<,'>s///g, con trỏ ở chỗ nhập pattern)
-- local function substitute(flags)
-- 	return function()
-- 		if vim.fn.mode():match("[vV\22]") then
-- 			return ":s///" .. flags .. string.rep("<Left>", #flags + 2)
-- 		end
-- 		local word = vim.fn.expand("<cword>")
-- 		if word == "" then
-- 			return ":%s///" .. flags .. string.rep("<Left>", #flags + 2)
-- 		end
-- 		return ":%s/\\<" .. vim.fn.escape(word, [[\/.*$^~[]]) .. "\\>//" .. flags .. string.rep("<Left>", #flags + 1)
-- 	end
-- end
-- keymap.set({ "n", "x" }, "ra", substitute("g"), { expr = true, desc = "Replace all" })
-- keymap.set({ "n", "x" }, "rc", substitute("gc"), { expr = true, desc = "Replace confirm" })

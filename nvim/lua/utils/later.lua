-- Chạy fn sau khi nvim vẽ xong màn hình đầu tiên, để không làm chậm lúc mở file
return function(fn)
	if vim.v.vim_did_enter == 1 then
		return vim.schedule(fn)
	end
	vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = vim.schedule_wrap(fn) })
end

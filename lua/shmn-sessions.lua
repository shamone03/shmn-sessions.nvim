local M = {}

---@class ShmnSessionConfiguration
---@field enabled boolean | nil
---@field save_path string | nil

---@type ShmnSessionConfiguration
local configuration = {
	enabled = true,
	save_path = vim.fn.stdpath("data") .. "/shmn/sessions",
}

local function session_path()
	return configuration.save_path .. "/" .. vim.fn.getcwd():gsub("[/\\:]", "_") .. ".vim"
end

M.save_session = function()
	local save_file = session_path()
	if configuration.enabled and next(vim.fn.argv()) == nil and vim.bo.buftype ~= "nofile" then
		vim.cmd(string.format("mksession! %s", save_file))
	end
	return save_file
end

M.restore_session = function()
	local save_file = session_path()
	if configuration.enabled and next(vim.fn.argv()) == nil then
		if vim.uv.fs_stat(save_file) then
			vim.cmd.source(save_file)
			return true
		else
			return false
		end
	end
	return false
end

---@param user_configuration ShmnSessionConfiguration | nil
M.setup = function(user_configuration)
	configuration = vim.tbl_deep_extend("force", configuration, user_configuration or {})
	if configuration.enabled then
		if not vim.fn.mkdir(configuration.save_path, "p") then
			vim.notify("Could not create sessions directory")
		end

		vim.api.nvim_create_autocmd("VimLeavePre", {
			callback = M.save_session,
		})

		vim.api.nvim_create_user_command("ShmnSaveSession", function()
			M.save_session()
			vim.notify("Saved session")
		end, { desc = "Save current session" })

		vim.api.nvim_create_user_command("ShmnRestoreSession", function()
			if M.restore_session() then
				vim.notify("Restored session")
			else
				vim.notify("No session found")
			end
		end, { desc = "Restore session" })
	end
end

return M

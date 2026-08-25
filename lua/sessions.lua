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
	if configuration.enabled then
		vim.cmd(string.format("mksession! %s", save_file))
	end
	return save_file
end

M.restore_session = function()
	local save_file = session_path()
	if configuration.enabled then
		if vim.uv.fs_stat(save_file) then
			vim.cmd.source(save_file)
            return true
		else
			vim.notify("No session found")
		end
	end
    return false
end

---@param user_configuration ShmnSessionConfiguration | nil
M.setup = function(user_configuration)
	configuration = vim.tbl_deep_extend("force", configuration, user_configuration or {})
	if configuration.enabled then
		vim.uv.fs_mkdir(configuration.save_path, tonumber("755", 8))

		vim.api.nvim_create_autocmd("VimLeavePre", {
			callback = M.save_session,
		})

		vim.api.nvim_create_user_command("ShmnSaveSession", function()
			local save_file = M.save_session()
			vim.notify("Saved session in %s", save_file)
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

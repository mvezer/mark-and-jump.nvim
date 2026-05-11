local M = {}

local MAX_BUFFERS = 10

---@class KeymapConfig
---@field jumpKeys string
---@field markKeys? string
---@field jumpLHSformat string
---@field markLHSformat string

---@class Config
---@field keymapConfig KeymapConfig
---@field verbose boolean

---@type Config
local defaultConfig = {
	keymapConfig = {
		jumpKeys = "0123456789",
		jumpLHSformat = "<A-%s>",
		markLHSformat = "<A-S-%s>",
	},
	verbose = false,
}

---Sets up the keymaps with the provided keymap config
---@param keymapConfig KeymapConfig
local function setupKeymaps(keymapConfig)
	if keymapConfig.markKeys == nil then
		keymapConfig.markKeys = keymapConfig.jumpKeys
	end
	for i = 1, string.len(keymapConfig.jumpKeys) do
		local jumpKey = keymapConfig.jumpKeys:sub(i, i)
		local markKey = keymapConfig.markKeys:sub(i, i)
		vim.keymap.set("n", string.format(keymapConfig.jumpLHSformat, jumpKey), function()
			M.jump(i)
		end, { noremap = true, silent = true })
		vim.keymap.set("n", string.format(keymapConfig.markLHSformat, markKey), function()
			M.mark(i)
		end, { noremap = true, silent = true })
	end
end

-- Finds the index the specified buffer number in the marks table.
-- returns nil if the buffer number does not belong to a marked buffer
-- @param bufferNumber number
-- @return number | nil
local function findMarkedBufferIndex(bufferNumber)
	for i, markedBufferNumber in pairs(M.marks) do
		if markedBufferNumber == bufferNumber then
			return i
		end
	end
	return nil
end

local function setupAutocmds()
	vim.api.nvim_create_autocmd("BufDelete", {
		group = vim.api.nvim_create_augroup("MarkAndJump", {}),
		callback = function()
			local bufferIndex = findMarkedBufferIndex(vim.api.nvim_get_current_buf())
			if bufferIndex == nil then
				return
			end
			M.delMark(bufferIndex)
		end,
	})
end

---@param userConfig Config
function M.setup(userConfig)
	userConfig = userConfig or {}

	M.config = vim.tbl_deep_extend("keep", userConfig, defaultConfig)
	M.marks = {}
	for _ = 1, MAX_BUFFERS do
		table.insert(M.marks, -1)
	end
	M.config = vim.tbl_deep_extend("keep", userConfig, defaultConfig)
	if M.config.keymapConfig ~= nil and M.config.keymapConfig ~= {} then
		setupKeymaps(M.config.keymapConfig)
	end
	setupAutocmds()
	for i = 1, MAX_BUFFERS do
		M["jump_" .. i - 1] = function()
			M.jump(i)
		end
		M["mark_" .. i - 1] = function()
			M.mark(i)
		end
	end
end

---Marks the current buffer at the specified index
---@param bufferIndex number
function M.mark(bufferIndex)
	if bufferIndex < 1 or bufferIndex > MAX_BUFFERS then
		return
	end
	local alreadyMarkedBufferIndex = findMarkedBufferIndex(vim.api.nvim_get_current_buf())
	if alreadyMarkedBufferIndex ~= nil then
		M.delMark(alreadyMarkedBufferIndex)
	end
	M.marks[bufferIndex] = vim.api.nvim_get_current_buf()
	if M.config.verbose then
		print(string.format("buffer marked at index %d", bufferIndex))
	end
end

---Switches to the buffer at the specified index
---@param bufferIndex number
function M.jump(bufferIndex)
	if bufferIndex < 1 or bufferIndex > MAX_BUFFERS then
		return
	end

	local bufferNumber = M.marks[bufferIndex]
	if bufferNumber == -1 then
		if M.config.verbose then
			print(string.format("no buffer marked at index %d", bufferIndex))
		end
	else
		vim.api.nvim_set_current_buf(bufferNumber)
	end
end

---Deletes the mark at the specified index
---@param bufferIndex number
function M.delMark(bufferIndex)
	if bufferIndex < 1 or bufferIndex > MAX_BUFFERS then
		return
	end
	M.marks[bufferIndex] = -1
end

---Gets mark information for the spicified buffer id (tells if it's marked and which index/key used)
---@param bufferId number | nil
function M.info(bufferId)
	local bufferIndex = findMarkedBufferIndex(bufferId or vim.api.nvim_get_current_buf())
	if bufferIndex == nil then
		return nil, nil
	else
		return bufferIndex, M.config.keymapConfig.jumpKeys:sub(bufferIndex, bufferIndex)
	end
end

return M

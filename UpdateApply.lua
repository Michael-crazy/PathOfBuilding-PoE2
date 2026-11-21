#@
-- Path of Building
--
-- Module: Update Apply
-- Applies updates.
--

---@param opFileName string
local function applyUpdate(opFileName)
print("Applying update...")
local opFile = io.open(opFileName, "r")
if not opFile then
	print("No operations list present.\n")
	return
end
	local lines = {}
for line in opFile:lines() do
	table.insert(lines, line)
end
opFile:close()
os.remove(opFileName)
for _, line in ipairs(lines) do
	local op, args = line:match("(%a+) ?(.*)")
	if op == "move" then
		local src, dst = args:match('"(.*)" "(.*)"')
		dst = dst:gsub("{space}", " ")
			print("Updating '" .. dst .. "'")
		local srcFile = io.open(src, "rb")
			assert(srcFile, "couldn't open " .. src)
		local dstFile
		-- PoE2 assistant (R02): wait for a locked file (a process still exiting) for about a
		-- minute, not forever; a file left behind fails the next check's hash and is fetched again.
		local deadline = os.time() + 60
		while not dstFile and os.time() < deadline do
			dstFile = io.open(dst, "w+b")
		end
		if not dstFile then
			print("Couldn't replace '" .. dst .. "' (in use)")
		end
		if dstFile then
			dstFile:write(srcFile:read("*a"))
			dstFile:close()
		end
		srcFile:close()
		os.remove(src)
	elseif op == "delete" then
		local file = args:match('"(.*)"')
			print("Deleting '" .. file .. "'")
		os.remove(file)
	elseif op == "start" then
		local target = args:match('"(.*)"')
		SpawnProcess(target)
	end
end
end

-- this file is used both as a module and as a script depending on the update
-- mode. basic mode will spawn a process, while normal mode will use this as a
-- module.

local opFileName = ...
if opFileName then
	return applyUpdate(opFileName)
end

return applyUpdate

-- PoE2 assistant (B03): repair known import errors in build text before PoB parses it.
--
-- Some builds carry item lines such as "Lightning Resistance is +32%" or
-- "Fire Resistance is -10%" (a mistranslated import of "+32% to Lightning
-- Resistance"). PoB reads "Fire Resistance is -10%" as an override that pins the
-- resistance, and the others as unsupported, so they are rewritten to the normal
-- "+N% to X Resistance" form. Same rule as the assistant's trial engine
-- (scripts/pob_server.py RESIST_IS / correct_build), line by line: leading
-- whitespace and {...} prefixes are kept, the sign defaults to "+", trailing
-- spaces, tabs and \r (Windows line ends) are kept. Real mods such as
-- "Chaos Resistance is Zero" do not match. Only the text in memory changes; it
-- reaches the build file when the user saves.
local fixes = { }

local RESIST = { Fire = true, Cold = true, Lightning = true, Chaos = true }

local function correctLine(line)
	local pos = #line:match("^%s*") + 1
	while true do
		local prefix = line:match("^{[^}\n]*}", pos)
		if not prefix then
			break
		end
		pos = pos + #prefix
	end
	local name, sign, value, tail = line:match("^(%a+) Resistance is ([+-]?)(%d+)%%([ \t\r]*)$", pos)
	if name and RESIST[name] then
		return line:sub(1, pos - 1) .. (sign ~= "" and sign or "+") .. value .. "% to " .. name .. " Resistance" .. tail
	end
end

-- Returns the corrected text and the number of lines rewritten.
function fixes.correctResistLines(text)
	local count = 0
	local out = text:gsub("[^\n]+", function(line)
		local fixed = correctLine(line)
		if fixed then
			count = count + 1
			return fixed
		end
	end)
	return out, count
end

return fixes

-- PoE2 assistant (U02): share the build open in PoB, unsaved edits included,
-- with the in-game assistant. After each recalculation the build is composed
-- exactly as saving would (buildMode:SaveDB) and written to
-- <user dir>/Assistant/live/<pid>.xml; the user's build file is never written.
--
-- File layout: line 1 is <!--poe2-assistant-live {json}--> with the protocol,
-- pid, a per-process sequence number and the build's file, name and unsaved
-- state; then the build XML; the last line is <!--poe2-assistant-live-end N-->
-- with the same sequence number, so a reader can tell a complete file from one
-- being rewritten. Closing the build rewrites the file as {"closed":true}.
local live = { }

local PROTOCOL = "pob-live/1"

local function processId()
	local ok, ffi = pcall(require, "ffi")
	if not ok then
		return nil
	end
	if ffi.os == "Windows" then
		pcall(ffi.cdef, "unsigned long GetCurrentProcessId(void);")
		return tonumber(ffi.C.GetCurrentProcessId())
	end
	pcall(ffi.cdef, "int getpid(void);")
	return tonumber(ffi.C.getpid())
end

-- Only the real application publishes: the headless wrapper (tests and the
-- assistant's own trial engine) defines the SimpleGraphic API in Lua. Tests
-- set the global assistantLiveDir to publish from a headless engine.
local function filePath()
	if live.file == nil then
		local dir = assistantLiveDir
		if not dir and debug.getinfo(GetTime, "S").what == "C" and main.userPath then
			dir = main.userPath .. "Assistant/live/"
			MakeDir(main.userPath .. "Assistant")
			MakeDir(dir)
		end
		local pid = dir and processId()
		live.pid = pid
		live.file = pid and (dir .. pid .. ".xml") or false
	end
	return live.file or nil
end

local function jsonString(value)
	if not value then -- a new build's dbFileName is false
		return "null"
	end
	return '"' .. tostring(value):gsub('[%c"\\]', function(c)
		return string.format("\\u%04x", c:byte())
	end) .. '"'
end

local function write(path, header, body)
	local file = io.open(path, "wb")
	if not file then
		return
	end
	file:write("<!--poe2-assistant-live ", header, "-->\n")
	if body then
		file:write(body, "\n<!--poe2-assistant-live-end ", live.seq, "-->\n")
	end
	file:close()
end

-- Called at the end of every build frame; cheap unless the output changed.
function live.Publish(build)
	local path = filePath()
	local unsaved = build.unsaved and true or false
	if not path or (build == live.build and build.outputRevision == live.revision
			and unsaved == live.unsaved and build.dbFileName == live.dbFileName) then
		return
	end
	live.build, live.revision, live.unsaved, live.dbFileName = build, build.outputRevision, unsaved, build.dbFileName
	local ok, xmlText = pcall(build.SaveDB, build, build.dbFileName or "assistant live build")
	if not ok or not xmlText then
		return
	end
	live.seq = (live.seq or 0) + 1
	write(path, string.format('{"protocol":%s,"pid":%d,"seq":%d,"revision":%d,"unsaved":%s,"path":%s,"name":%s}',
		jsonString(PROTOCOL), live.pid, live.seq, build.outputRevision, tostring(unsaved),
		jsonString(build.dbFileName), jsonString(build.buildName)), xmlText)
end

-- Called when the build closes (back to the build list, another build, or exit).
function live.Close(build)
	local path = filePath()
	if not path or live.build ~= build then
		return
	end
	live.build, live.revision = nil, nil
	live.seq = (live.seq or 0) + 1
	write(path, string.format('{"protocol":%s,"pid":%d,"seq":%d,"closed":true}', jsonString(PROTOCOL), live.pid, live.seq))
end

return live

-- RenVersal: the code lives in src/ (see src/README.md), this file only joins and runs it
local BASE = "https://raw.githubusercontent.com/renersa/renversal/refs/heads/main/src/"
local COUNT = 12

local body, problem = {}, nil
local left = COUNT
for i = 1, COUNT do
	task.spawn(function()
		for attempt = 1, 4 do
			local ok, res = pcall(function() return game:HttpGet(string.format("%s%02d.lua", BASE, i)) end)
			if ok and type(res) == "string" and #res > 0 and res ~= "404: Not Found" then body[i] = res break end
			problem = tostring(res):sub(1, 80)
			task.wait(attempt)
		end
		left -= 1
	end)
end
while left > 0 do task.wait(0.05) end

local function say(text)
	warn("[RV] " .. text)
	pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "RenVersal", Text = text, Duration = 8 }) end)
end
for i = 1, COUNT do
	if not body[i] then say("Download failed on part " .. i .. ": " .. tostring(problem)) return end
end
local run, err = loadstring(table.concat(body), "=RenVersal")
if not run then say("Script error: " .. tostring(err):sub(1, 150)) return end
return run(...)

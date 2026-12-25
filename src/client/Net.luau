-- Gửi / nhận với server. LAG (giây, đi + về) giả lập độ trễ để thử né, đỡ khi mạng chậm.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = { LAG = 0 }
local folder = ReplicatedStorage:WaitForChild("Mang")
local action, event, beat = folder:WaitForChild("HanhDong"), folder:WaitForChild("SuKien"), folder:WaitForChild("NhipBoss")

local function later(fn, ...)
	if Net.LAG <= 0 then
		fn(...)
	else
		task.delay(Net.LAG / 2, fn, ...)
	end
end

function Net.now(): number
	return workspace:GetServerTimeNow()
end

function Net.send(...)
	later(function(...)
		action:FireServer(...)
	end, ...)
end

function Net.setLag(s: number)
	Net.LAG = s
	action:FireServer("lag", s)
end

function Net.onEvent(fn)
	event.OnClientEvent:Connect(function(...)
		later(fn, ...)
	end)
end

function Net.onBeat(fn)
	beat.OnClientEvent:Connect(function(...)
		later(fn, ...)
	end)
end

-- kênh riêng của từng phần (server tạo RemoteEvent / UnreliableRemoteEvent cùng tên trong ReplicatedStorage.Mang)
function Net.channel(name: string)
	local r = folder:WaitForChild(name)
	return {
		send = function(...)
			later(function(...)
				r:FireServer(...)
			end, ...)
		end,
		on = function(fn)
			r.OnClientEvent:Connect(function(...)
				later(fn, ...)
			end)
		end,
	}
end

Net.dev = folder:GetAttribute("Dev") == true
return Net

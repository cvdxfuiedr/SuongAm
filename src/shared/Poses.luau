-- Dáng động tác (đồ họa dạng số): góc xoay từng khớp, đơn vị ĐỘ {x, y, z}. Tay, chân: x dương = đưa ra trước / lên cao.
-- Thân, đầu, chùy: x ÂM = ngả ra trước, dương = ngả ra sau.
-- u: 0 = bắt đầu, 1 = ĐÚNG lúc trúng đòn, 2 = xong. Sửa góc thoải mái; mốc u = 1 phải là lúc vũ khí chạm.
-- "cao": nâng / hạ cả người (stud). Người chơi thì phải kèm khớp Root: Root xoay quanh HÔNG (cách đất 2 stud), không hạ là lơ lửng.
local P = {}

P.BOSS = {
	Dung = { { u = 0, TayPhai = { 35, 0, 6 }, TayTrai = { 8, 0, -8 }, Chuy = { -20, 0, 0 } } },
	BoChuy = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.45, Than = { 14, -10, 0 }, TayPhai = { 165, 0, 4 }, TayTrai = { 120, 0, 20 }, ChanPhai = { -14, 0, 0 }, Chuy = { -149, 0, 0 } },
		{ u = 0.85, Than = { 20, -12, 0 }, TayPhai = { 178, 0, 4 }, TayTrai = { 130, 0, 20 }, ChanPhai = { -18, 0, 0 }, Chuy = { -143, 0, 0 } },
		{ u = 1, cao = -0.6, Than = { -34, 0, 0 }, TayPhai = { 90, 0, 4 }, TayTrai = { 50, 0, 20 }, ChanTrai = { 24, 0, 0 }, Chuy = { -181, 0, 0 } },
		{ u = 1.5, cao = -0.6, Than = { -36, 0, 0 }, TayPhai = { 90, 0, 4 }, TayTrai = { 40, 0, 10 }, ChanTrai = { 24, 0, 0 }, Chuy = { -179, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	QuetVong = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.8, cao = -0.5, Than = { -8, -72, 0 }, TayPhai = { 78, 0, 40 }, TayTrai = { 60, 0, 10 }, Chuy = { -160, 0, 0 } },
		{ u = 1, cao = -0.5, Than = { -10, 10, 0 }, TayPhai = { 84, 0, 20 }, TayTrai = { 20, 0, -30 }, Chuy = { -164, 0, 0 } },
		{ u = 1.25, cao = -0.4, Than = { -8, 88, 0 }, TayPhai = { 80, 0, 0 }, TayTrai = { 0, 0, -45 }, Chuy = { -162, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	DamChan = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.8, cao = 0.7, Than = { 16, 0, 0 }, ChanPhai = { 78, 0, 0 }, TayPhai = { 70, 0, 50 }, TayTrai = { 70, 0, -50 }, Chuy = { -76, 0, 0 } },
		{ u = 1, cao = -0.9, Than = { -18, 0, 0 }, ChanPhai = { 6, 0, 0 }, ChanTrai = { -12, 0, 0 }, TayPhai = { 20, 0, 24 }, TayTrai = { 20, 0, -24 }, Chuy = { -22, 0, 0 } },
		{ u = 1.4, cao = -0.7, Than = { -14, 0, 0 }, TayPhai = { 24, 0, 18 }, TayTrai = { 16, 0, -18 }, Chuy = { -20, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	LaoVai = {
		{ u = 0, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
		{ u = 0.7, cao = -1.2, Than = { -34, 42, 0 }, Dau = { 20, -30, 0 }, TayPhai = { -40, 0, 10 }, TayTrai = { 60, 0, 30 }, ChanTrai = { 30, 0, 0 }, ChanPhai = { -36, 0, 0 }, Chuy = { 134, 0, 0 } },
		{ u = 1, cao = -0.8, Than = { -48, 48, 0 }, Dau = { 30, -30, 0 }, TayPhai = { -60, 0, 10 }, TayTrai = { 70, 0, 40 }, ChanTrai = { -34, 0, 0 }, ChanPhai = { 36, 0, 0 }, Chuy = { 188, 0, 0 } },
		{ u = 1.3, cao = -0.8, Than = { -44, 40, 0 }, TayPhai = { -50, 0, 10 }, TayTrai = { 60, 0, 40 }, ChanTrai = { 34, 0, 0 }, ChanPhai = { -30, 0, 0 }, Chuy = { 169, 0, 0 } },
		{ u = 1.6, cao = -0.5, Than = { -26, 0, 0 }, Dau = { -20, 0, 0 }, Chuy = { 66, 0, 0 } },
		{ u = 2, TayPhai = { 35, 0, 6 }, Chuy = { -20, 0, 0 } },
	},
	Choang = { { u = 0, cao = -2, Than = { -40, 0, 6 }, Dau = { -30, 0, 14 }, TayPhai = { 20, 0, 0 }, TayTrai = { 24, 0, 0 }, ChanTrai = { 62, 0, 0 }, ChanPhai = { -30, 0, 0 }, Chuy = { -80, 0, 0 } } },
	Gam = { { u = 0, cao = -0.3, Than = { 22, 0, 0 }, Dau = { 24, 0, 0 }, TayPhai = { 40, 0, 74 }, TayTrai = { 40, 0, -74 }, Chuy = { -42, 0, 0 } } },
	Nga = { { u = 0, cao = -3.2, Than = { -82, 0, 0 }, Dau = { -20, 0, 0 }, TayPhai = { 120, 0, 30 }, TayTrai = { 120, 0, -30 }, ChanTrai = { -70, 0, 0 }, ChanPhai = { -70, 0, 0 }, Chuy = { -128, 0, 0 } } },
}

-- người chơi (khớp R15). Bộ phận không ghi thì giữ hoạt ảnh gốc của Roblox
P.NGUOI = {
	light1 = {
		{ u = 0, RightWrist = { -30, 0, 0 }, RightShoulder = { 60, 0, 40 }, Waist = { 0, -20, 0 } },
		{ u = 0.6, RightWrist = { -30, 0, 0 }, RightShoulder = { 95, 0, 75 }, RightElbow = { 40, 0, 0 }, Waist = { 0, -42, 0 } },
		{ u = 1, RightWrist = { -85, 0, 0 }, RightShoulder = { 88, 0, -10 }, RightElbow = { 5, 0, 0 }, Waist = { 0, 30, 0 } },
		{ u = 2, RightWrist = { -60, 0, 0 }, RightShoulder = { 50, 0, -35 }, Waist = { 0, 36, 0 } },
	},
	light2 = {
		{ u = 0, RightWrist = { -60, 0, 0 }, RightShoulder = { 70, 0, -45 }, Waist = { 0, 36, 0 } },
		{ u = 0.5, RightWrist = { -30, 0, 0 }, RightShoulder = { 90, 0, -60 }, RightElbow = { 50, 0, 0 }, Waist = { 0, 45, 0 } },
		{ u = 1, RightWrist = { -85, 0, 0 }, RightShoulder = { 88, 0, 20 }, RightElbow = { 5, 0, 0 }, Waist = { 0, -26, 0 } },
		{ u = 2, RightWrist = { -60, 0, 0 }, RightShoulder = { 50, 0, 50 }, Waist = { 0, -30, 0 } },
	},
	light3 = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 100, 0, 20 }, LeftShoulder = { 90, 0, 0 } },
		{ u = 0.6, RightWrist = { 0, 0, 0 }, RightShoulder = { 178, 0, 8 }, LeftShoulder = { 160, 0, 10 }, Waist = { 18, 0, 0 } },
		{ u = 1, RightWrist = { -47, 0, 0 }, RightShoulder = { 62, 0, 0 }, LeftShoulder = { 60, 0, 14 }, Waist = { -30, 0, 0 } },
		{ u = 2, RightWrist = { -30, 0, 0 }, RightShoulder = { 40, 0, 0 }, LeftShoulder = { 30, 0, 0 }, Waist = { -14, 0, 0 } },
	},
	heavy = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 60, 0, 30 }, Waist = { 0, -20, 0 } },
		{ u = 0.7, RightWrist = { 0, 0, 0 }, RightShoulder = { 185, 0, 14 }, LeftShoulder = { 165, 0, 20 }, RightElbow = { 40, 0, 0 }, Waist = { 26, -26, 0 } },
		{ u = 1, RightWrist = { -35, 0, 0 }, RightShoulder = { 55, 0, 0 }, LeftShoulder = { 55, 0, 16 }, RightElbow = { 0, 0, 0 }, Waist = { -42, 8, 0 } },
		{ u = 2, RightWrist = { -20, 0, 0 }, RightShoulder = { 30, 0, 0 }, LeftShoulder = { 20, 0, 0 }, Waist = { -16, 0, 0 } },
	},
	finish = {
		{ u = 0, RightWrist = { 0, 0, 0 }, RightShoulder = { 40, 0, 40 }, Waist = { 0, -40, 0 } },
		{ u = 0.75, RightWrist = { 0, 0, 0 }, RightShoulder = { 190, 0, 10 }, LeftShoulder = { 180, 0, 10 }, Waist = { 34, 0, 0 } },
		{ u = 1, RightWrist = { -20, 0, 0 }, RightShoulder = { 50, 0, 0 }, LeftShoulder = { 50, 0, 14 }, Waist = { -52, 0, 0 } },
		{ u = 1.6, RightWrist = { -20, 0, 0 }, RightShoulder = { 48, 0, 0 }, LeftShoulder = { 48, 0, 14 }, Waist = { -50, 0, 0 } },
		{ u = 2, RightWrist = { 0, 0, 0 }, RightShoulder = { 20, 0, 0 }, Waist = { 0, 0, 0 } },
	},
	heal = {
		{ u = 0, LeftShoulder = { 40, 0, 0 } },
		{ u = 0.4, LeftShoulder = { 100, 0, 30 }, LeftElbow = { 100, 0, 0 }, Neck = { 20, 0, 0 } },
		{ u = 1, LeftShoulder = { 112, 0, 30 }, LeftElbow = { 112, 0, 0 }, Neck = { 28, 0, 0 } },
		{ u = 2, LeftShoulder = { 10, 0, 0 } },
	},
	guard = { { u = 0, RightWrist = { -50, 0, 60 }, RightShoulder = { 82, 0, -30 }, RightElbow = { 60, 0, 0 }, LeftShoulder = { 82, 0, 30 }, LeftElbow = { 50, 0, 0 }, Waist = { -8, 0, 0 } } },
	stun = { { u = 0, RightShoulder = { -20, 0, 30 }, LeftShoulder = { -20, 0, -30 }, Waist = { 18, 0, 0 }, Neck = { -20, 0, 0 } } },
	dead = { { u = 0, cao = -1.4, Root = { -88, 0, 0 }, RightWrist = { -88, 0, 0 }, RightShoulder = { 0, 0, 60 }, LeftShoulder = { 0, 0, -60 } } },
	-- đang gục: bò bằng tay và gối, u chạy vòng 0 -> 2 theo quãng đường bò (u = 2 phải giống u = 0)
	guc = {
		{ u = 0, cao = -0.53, Root = { -74, 6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 104, 0, 8 }, RightElbow = { 6, 0, 0 }, RightWrist = { -20, 0, 0 }, LeftShoulder = { 62, 0, -8 }, LeftElbow = { 14, 0, 0 }, LeftWrist = { 10, 0, 0 }, LeftHip = { 94, 0, 0 }, LeftKnee = { -106, 0, 0 }, RightHip = { 56, 0, 0 }, RightKnee = { -66, 0, 0 } },
		{ u = 1, cao = -0.53, Root = { -74, -6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 62, 0, 8 }, RightElbow = { 14, 0, 0 }, RightWrist = { 10, 0, 0 }, LeftShoulder = { 104, 0, -8 }, LeftElbow = { 6, 0, 0 }, LeftWrist = { -20, 0, 0 }, LeftHip = { 56, 0, 0 }, LeftKnee = { -66, 0, 0 }, RightHip = { 94, 0, 0 }, RightKnee = { -106, 0, 0 } },
		{ u = 2, cao = -0.53, Root = { -74, 6, 0 }, Waist = { -6, 0, 0 }, Neck = { 26, 0, 0 }, RightShoulder = { 104, 0, 8 }, RightElbow = { 6, 0, 0 }, RightWrist = { -20, 0, 0 }, LeftShoulder = { 62, 0, -8 }, LeftElbow = { 14, 0, 0 }, LeftWrist = { 10, 0, 0 }, LeftHip = { 94, 0, 0 }, LeftKnee = { -106, 0, 0 }, RightHip = { 56, 0, 0 }, RightKnee = { -66, 0, 0 } },
	},
}

-- nội suy dáng tại mốc u -> { [khớp] = {x,y,z}, cao = số }
function P.eval(track, u: number)
	local a, b = track[1], track[1]
	for i, k in track do
		b = k
		if k.u >= u then
			break
		end
		a = track[i]
	end
	local span = b.u - a.u
	local w = span > 0 and math.clamp((u - a.u) / span, 0, 1) or 1
	local out = { cao = (a.cao or 0) + ((b.cao or 0) - (a.cao or 0)) * w }
	for _, k in { a, b } do
		for name in k do
			if name ~= "u" and name ~= "cao" and not out[name] then
				local p, q = a[name] or { 0, 0, 0 }, b[name] or { 0, 0, 0 }
				out[name] = { p[1] + (q[1] - p[1]) * w, p[2] + (q[2] - p[2]) * w, p[3] + (q[3] - p[3]) * w }
			end
		end
	end
	return out
end

return P

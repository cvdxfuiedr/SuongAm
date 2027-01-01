-- Cất hình theo map (shared/KhoHinhLogic): không được cất con map đó gọi ra, bản vẽ mới thắng bản cũ, món lẻ đi theo map.
-- Chạy: luau tests/kho-hinh.spec.luau
local K = require("../src/shared/KhoHinhLogic")
local M = require("../src/shared/MobConfig")
local N = require("../src/shared/NightConfig")
local bad = 0
local function check(name, ok, d)
	if not ok then bad += 1 end
	print((ok and "ĐẠT   " or "HỎNG  ") .. name .. (d ~= nil and "  " .. tostring(d) or ""))
end
local KHO = {
	Map1_BossVo = { "KeGacChuong", "VuaGiaSat", "KhongLoDa" }, Map1_Quai = { "LinhDaoNgu", "XaThu", "HiepSiSat" }, Map1_Quai2 = { "ChoTro", "QuaChanSat", "KhongLoDa", "KeSan" },
	Map1_Trum = { "KeGacChuong", "VuaGiaSat" }, Map2_Quai = { "NaiSo", "BaySat", "RiuNem", "KeGaiBay" }, Map2_Trum = { "ChuaNaiBaBong", "BongNai", "PhuThuyTro", "SoiXam", "BaMoiToQua" },
	Map2_DoRong = { "LaiBuonRong", "XeTang" }, Map3_Quai = { "XaThu", "DiaBun" }, Map3_Trum = { "MeDamLay", "LaoLaiDoChim", "OngTho", "KhongLoDa" },
	Quai = { "LinhDaoNgu", "XaThu", "ChoTro" }, SuKien = { "KeSan", "DomDa", "XeTang" }, QuaiMoi = { "BoDeoBua", "PhuThuyTro" },
}
local GOC = { "KeGacChuong", "MeDamLay", "NuHoangGuong", "CongTrinh", "VuKhi", "AmThanh" }
local function chay(map, quai)
	local bo = {}
	for _, o in K.cat(map, K.du(map, K.nhat(quai, {})), KHO, GOC) do
		bo[(o.kho or "") .. "/" .. o.ten] = true
	end
	return bo
end
local a = chay(1, { "LinhDaoNgu", { "XaThu", x = "ChoTro" }, "PhuThuyTro", "SoiXam", "KhongLoDa", "KeSan", "VuaGiaSat" })
check("Map 1: giữ con Map 1 gọi ra, kể cả hình nằm ở kho Map 2", not a["Map1_Quai/LinhDaoNgu"] and not a["Map2_Trum/PhuThuyTro"] and not a["Map2_Trum/SoiXam"])
check("Map 1: cất con của Map 2, Map 3", a["Map2_Quai/NaiSo"] and a["Map2_Trum/ChuaNaiBaBong"] and a["Map3_Quai/DiaBun"] and a["Map3_Trum/LaoLaiDoChim"])
check("Map 1: cất món lẻ của Map 2, Map 3", a["Map2_Quai/BaySat"] and a["Map2_Trum/BongNai"] and a["Map3_Trum/OngTho"] and a["Map2_DoRong/XeTang"])
check("Map 1: cất bản cũ đã có bản vẽ lại", a["Quai/LinhDaoNgu"] and a["QuaiMoi/PhuThuyTro"] and a["SuKien/KeSan"] and a["/KeGacChuong"] and a["Map1_Trum/KeGacChuong"])
check("Map 1: bản đầm của Xạ Thủ, Khổng Lồ không thắng", a["Map3_Quai/XaThu"] and a["Map3_Trum/KhongLoDa"] and not a["Map1_BossVo/KhongLoDa"])
check("Map 1: Mẹ Đầm Lầy dùng bản nằm ngoài", not a["/MeDamLay"] and a["Map3_Trum/MeDamLay"])
check("lái buôn rong, đồ sự kiện, vũ khí, tiếng: map nào cũng giữ", not a["Map2_DoRong/LaiBuonRong"] and not a["SuKien/DomDa"] and not a["SuKien/XeTang"] and not a["/VuKhi"] and not a["/AmThanh"])
check("công trình của bản đồ cũ: cất", a["/CongTrinh"])
local b = chay(2, { "NaiSo", "BaMoiToQua", "KeGaiBay" })
check("Map 2: giữ quái, bẫy, rìu, bóng nai, xe tang của mình", not b["Map2_Quai/NaiSo"] and not b["Map2_Quai/BaySat"] and not b["Map2_Quai/RiuNem"] and not b["Map2_Trum/BongNai"] and not b["Map2_DoRong/XeTang"])
check("Map 2: Bà Mối ném quạ thì giữ cả hình quạ", not b["Map1_Quai2/QuaChanSat"])
check("Map 2: đêm 3 chỉ có Chúa Nai, cất boss đêm 3 chung", a["/NuHoangGuong"] ~= true and b["/NuHoangGuong"] and not b["Map2_Trum/ChuaNaiBaBong"])
local c = chay(3, { "XaThu", "DiaBun", "KhongLoDa" })
check("Map 3: bản đầm thắng", not c["Map3_Quai/XaThu"] and c["Map1_Quai/XaThu"] and not c["Map3_Trum/MeDamLay"] and c["/MeDamLay"] and not c["Map3_Trum/OngTho"])
for map = 1, 3 do -- boss nào có thể ra đêm nào cũng phải còn đúng một bản
	local bo, thieu = chay(map, {}), {}
	for n = 1, 3 do
		for _, id in N.listOf(n, map) do
			local co, con = false, 0
			for kho, list in KHO do
				if table.find(list, id) then co = true con += bo[kho .. "/" .. id] and 0 or 1 end
			end
			if table.find(GOC, id) then co = true con += bo["/" .. id] and 0 or 1 end
			if co and con ~= 1 then table.insert(thieu, id .. " " .. con) end
		end
	end
	check("Map " .. map .. ": mỗi boss đêm còn đúng một bản hình", #thieu == 0, table.concat(thieu, ", "))
end
for kind in M.KINDS do
	assert(K.kem(kind, {})[kind])
end
print(bad == 0 and "TẤT CẢ ĐẠT" or bad .. " mục HỎNG")
assert(bad == 0)

-- Nước lên xuống của Map 3, hàm thuần: server và máy khách cùng tính một công thức theo giờ chung nên server không phải gửi gì liên tục.
-- Server ở server/Nuoc (luật với người, quái, túi), hình và tiếng ở client/NuocView. Giờ giấc duyệt ở docs/map3-mat-bang.md.
local R = script and require(script.Parent.RunConfig) or require("./RunConfig")
local N = {}

N.KIEU, N.TU = "NuocKieu", "NuocTu" -- thuộc tính của workspace: đang chạy bảng giờ nào, tính từ giây nào (giờ chung)
N.THE = { mat = "Map3_MatNuoc", cua = "Map3_CuaNhaTho", chuong = "Map3_ChuongNuoc" }
N.CAO, N.RUT = 4, -29 -- mặt nước lúc đầy, lúc cạn. Đất khô ở 8, đáy Phố Chìm -30. Nước nông 2,5 thì chỉ ngập tới đầu gối, lội qua được
N.SAU = 3 -- ngập quá chừng này stud là chỗ sâu
N.MAU, N.MAU_LAI, N.LAI = 0.08, 0.12, 30 -- bị nước đánh dạt vào bờ mất chừng này phần máu tối đa, lặn lại trong LAI giây thì mất nhiều hơn
N.CHUA = 0.3 -- nước không bao giờ kéo máu xuống dưới phần này: rơi hồ lúc đang yếu không phải là án tử
N.LEN_BO = 1.5 -- vừa lên bờ thì chừng này giây không ai đánh trúng

-- dau: mực lúc bắt đầu. Mỗi lần đổi: chuông lúc nào, bắt đầu chảy lúc nào, chảy trong mấy giây, tới mực nào
N.BANG = {
	cao = { dau = N.CAO },
	rut = { dau = N.RUT },
	ngay1 = { dau = N.CAO, { chuong = 420, at = 440, secs = 20, den = N.RUT }, { chuong = 610, at = 630, secs = 25, den = N.CAO } },
	ngay2 = { dau = N.RUT, { chuong = 430, at = 450, secs = 25, den = N.CAO }, { chuong = 550, at = 570, secs = 20, den = N.RUT } },
	-- trận ngắn: như ngày 1, sớm hơn 90 giây để dâng xong trước khi vòng sương cuối thu
	ngan = { dau = N.CAO, { chuong = 330, at = 350, secs = 20, den = N.RUT }, { chuong = 520, at = 540, secs = 25, den = N.CAO } },
	-- bình minh sau đêm 1: cạn dần cho kịp đầu ngày 2
	lui = { dau = N.CAO, { chuong = 0, at = 0, secs = 10, den = N.RUT } },
}
for ten, b in N.BANG do
	for _, d in ipairs(b) do
		if ten ~= "lui" then -- bình minh không đổi theo NHANH
			d.chuong, d.at, d.secs = d.chuong / R.NHANH, d.at / R.NHANH, d.secs / R.NHANH
		end
	end
end

-- mực nước lúc t (giây từ đầu bảng giờ)
function N.muc(kieu: string, t: number): number
	local b = N.BANG[kieu] or N.BANG.cao
	local y = b.dau
	for _, d in ipairs(b) do
		if t < d.at then
			break
		end
		local k = math.clamp((t - d.at) / d.secs, 0, 1)
		y += (d.den - y) * (k * k * (3 - 2 * k)) -- đầu và cuối chảy chậm
	end
	return y
end

-- lần đổi đang báo chuông hoặc đang chảy, và còn mấy giây nữa thì bắt đầu chảy (âm = đang chảy). nil = đứng yên
function N.sap(kieu: string, t: number)
	for i, d in ipairs(N.BANG[kieu] or N.BANG.cao) do
		if t >= d.chuong and t < d.at + d.secs then
			return d, d.at - t, i
		end
	end
	return nil
end

-- mực phải tính tới khi chọn chỗ khô: đang dâng hoặc chuông đã báo dâng thì coi như nước đã đầy
function N.phong(kieu: string, t: number): number
	local d = N.sap(kieu, t)
	return d and math.max(N.muc(kieu, t), d.den) or N.muc(kieu, t)
end

-- mặt đất phải cao từ đây trở lên mới là chỗ khô. Lúc nước cạn đáy đầm còn xâm xấp nửa bàn chân, vẫn đứng được
function N.kho(kieu: string, t: number): number
	local y = N.phong(kieu, t)
	return y <= N.RUT + 0.5 and N.RUT - N.SAU or y + 0.5
end

-- chỗ cao y có đang ngập sâu không
function N.sau(muc: number, y: number): boolean
	return y < muc - N.SAU
end

-- máu mất khi bị dạt vào bờ. truoc: lần trước cách đây mấy giây (nil = chưa lần nào). Đang ít hơn CHUA thì không mất gì
function N.mat(hp: number, hpMax: number, truoc: number?): number
	local n = math.ceil(hpMax * (truoc and truoc < N.LAI and N.MAU_LAI or N.MAU))
	return math.clamp(n, 0, math.max(0, math.floor(hp - hpMax * N.CHUA)))
end

-- cửa Nhà Thờ Chìm: chặn suốt ngày 1 và trận ngắn, mở từ đầu ngày 2
function N.moCua(day: number, ngan: boolean): boolean
	return day >= 2 and not ngan
end

function N.ngay(day: number, ngan: boolean): string -- bảng giờ của ngày
	return ngan and "ngan" or day <= 1 and "ngay1" or day == 2 and "ngay2" or "rut"
end

return N

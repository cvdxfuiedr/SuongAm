-- Đồ nghề vẽ quái, boss, đồ Map 4: lấy nguyên bộ gọt khối của Map 3, thêm màu băng, gương, nhung, đá tượng và vài hàm băng. Không chạy một mình: phần khác nạp bằng "--@nap quai4-do-nghe.luau".
--@nap ../map3/quai-do-nghe.luau
-- Băng xám nhạt, không dùng xanh ấn (120,190,220), cam than, vàng. Mặt gương TỐI, mép sáng: đọc được cả ban ngày lẫn đêm trăng.
local IC, GL = M.Ice, M.Glass
local BG1, BG2, BG3, BG4 = C3(182,192,196), C3(144,158,168), C3(104,118,132), C3(66,76,90) -- băng
local KG1, KG2, KG3 = C3(204,208,206), C3(52,58,72), C3(120,128,138) -- mép gương, mặt gương, vệt sáng trong gương
local BC1, BC2, BC3 = C3(162,162,158), C3(110,111,116), C3(72,74,80) -- bạc xỉn
local NH1, NH2, NH3 = C3(92,64,84), C3(62,44,60), C3(122,90,108) -- nhung mận của nhà hát
local NG1, NG2, NG3 = C3(194,186,168), C3(156,148,134), C3(114,108,100) -- lụa ngà, ren
local DE1, DE2, DE3 = C3(56,60,74), C3(38,41,51), C3(84,88,102) -- vải đêm
local TG1, TG2, TG3 = C3(152,153,153), C3(116,119,123), C3(82,86,92) -- đá tượng
local TH1, TH2, TH3 = C3(160,154,152), C3(124,119,122), C3(90,86,92) -- thịt đông lạnh
local LO1, LO2, LO3 = C3(172,168,160), C3(128,123,117), C3(88,83,80) -- lông thú
local BO = "t" -- t: bờ Thật, sứt mẻ, đóng băng. g: bờ Gương, nguyên vẹn, mặt là tấm gương trơn, sau đầu có quạt mảnh gương
local function BA_(a, b, r, i, c) CO(a, b, r, r*0.05, c or ({BG1,BG2,BG1,BG3})[(i or 0)%4+1], IC, {n=5+(i or 0)%2,x=i or 0}) end -- một nhũ băng nhọn
local function TUAB(a, b, n, l, r, i0) for i = 0, n-1 do local p = a:Lerp(b, (i+0.5)/n) local k = ({1,0.55,0.8,0.4,0.9})[(i+(i0 or 0))%5+1] BA_(p+V(0,r*0.6,0), p-V(0,l*k,0), r*(0.75+k*0.3), i+(i0 or 0)) end end -- hàng nhũ băng rủ
local function DIA(p, h, rx, ry, day, c, vl, n) h = h.Unit CO(p-h*day*0.5, p+h*day*0.5, rx, rx*0.95, c, vl, {n=n or 10,d=ry/rx,h=V(0,1,0)}) end -- đĩa bầu dục dựng đứng, mặt quay về h
local function GUO(p, h, rx, ry, c) h = h.Unit DIA(p, h, rx, ry, 0.16, c or BC2, ME) DIA(p+h*0.06, h, rx*0.82, ry*0.84, 0.14, KG2, GL) local u = V(0,1,0) local s = u:Cross(h).Unit LA(p+h*0.15-s*rx*0.38-u*ry*0.5, p+h*0.15+s*rx*0.1+u*ry*0.62, rx*0.34, 0.03, KG3, GL, h, "manh") end -- tấm gương có khung, mặt tối, một vệt sáng
local function MG(a, b, w, h, i) LA(a, b, w, 0.1, (i or 0)%2 == 0 and KG1 or BC1, ME, h, "manh") local u = b-a LA(a+u*0.06+h.Unit*0.05, a+u*0.9+h.Unit*0.05, w*0.72, 0.07, (i or 0)%3 == 0 and KG3 or KG2, GL, h, "manh") end -- mảnh gương vỡ
local function QUAT(o, r0, r1, n, a0, a1, w, z) for i = 0, n-1 do local a = rad(a0+(a1-a0)*i/(n-1)) local d = V(sin(a), cos(a), 0) MG(o+d*r0+V(0,0,(i%2)*0.08), o+d*(r1*(i%2 == 0 and 1 or 0.78))+V(0,0,z or 0.25), w, V(0,0,-1), i) end end -- quạt mảnh gương sau đầu
local function NUTB(ds, r) for i = 1, #ds-1 do NOI(ds[i], ds[i+1], r, r, BG4, IC, V(0,0,-1)) end end -- vết nứt
-- tay, chân người: khớp vai (0,9; 4,95), hông (0,42; 2,8), bàn chân y = 0
local function TAYN(c1, c2, da, r) r = r or 1 BU(V(0.9,4.95,0), V(1.32,3.6,0.05), 0.35*r, c1, FB, {n=7}) CO(V(1.3,3.85,0.04), V(1.42,2.5,-0.26), 0.27*r, 0.19*r, c2, FB) BU(V(1.42,2.6,-0.24), V(1.43,2.05,-0.4), 0.22*r, da, LE, {n=6}) for i = 0, 3 do CO(V(1.28+i*0.1,2.25,-0.52), V(1.3+i*0.09,1.95,-0.32), 0.07, 0.05, da, LE, {n=5}) end end
local function CHANN(c1, c2, ung, r) r = r or 1 BU(V(0.42,2.9,0), V(0.52,1.35,-0.06), 0.42*r, c1, FB, {n=7}) CO(V(0.52,1.55,-0.05), V(0.55,0.25,0.05), 0.28*r, 0.21*r, c2, LE) BANCHAN(0.57, 0.3, -0.72, 0.29*r, ung or LO3) end
local function HAIBO(ten, kho, f) for _, b in {"t","g"} do BO = b CON(KHO_(kho), b == "t" and ten or ten.."_g", f()) end BO = "t" end -- dựng cả hai bản

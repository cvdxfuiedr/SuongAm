-- Bốn cầu thang lên nền tháp cao 39 (nam, bắc, đông, tây), lấy vị trí và bề rộng từ BC.duong. Đi lên bằng mặt dốc ẩn nên không vấp bậc
local g = MOI("BacNen") local vc = Instance.new("Folder") vc.Name = "Chan" vc.Parent = g
local CAO, N = 39, 30
local function CHAN(s, cf, lop) return P(vc, s, cf, S.toi, M.Slate, {trong=1,bong=false,va=true,lop=lop}) end
for _, d in BC.duong do local n = #d.diem local a, b = d.diem[n-1], d.diem[n]
	if d.doc and math.abs(b[1]) < 230 and math.abs(b[2]) < 230 then
		local p, q = V(a[1],0,a[2]), V(b[1],0,b[2]) local L, W0 = (q-p).Magnitude, d.rong local B = CFrame.lookAt(p, q) -- -z là hướng đi lên
		local r, h = L/N, CAO/N local goc = math.atan2(CAO,L) local xieng = math.sqrt(L*L+CAO*CAO)
		for i = 1, N do local mau = i%3 == 0 and S.nga or S.tuong
			for k = 1, 3 do local le = W0*0.09*(i%2*2-1) local x1, x2 = k == 1 and -W0/2 or -W0/2+(k-1)*W0/3+le, k == 3 and W0/2 or -W0/2+k*W0/3+le P(g, V(x2-x1-0.1,h+0.5,r+0.9), B*CF((x1+x2)/2,i*h-(h+0.5)/2+0.12+(i*k%4)*0.03,-(i-0.5)*r+0.4), DO(mau,0.8+((i*7+k*5)%5)*0.05), LM, {va=false}) end end
		P(g, V(W0,CAO-1,L), B*CF(0,(CAO-1)/2-0.7,-L/2)*G(0,180,0), S.chan, LM, {lop="WedgePart",va=false})
		CHAN(V(W0,CAO,L), B*CF(0,CAO/2+0.6,-L/2)*G(0,180,0), "WedgePart") CHAN(V(W0,2,12), B*CF(0,CAO-0.9,-L-6))
		for s = -1, 1, 2 do local x = s*(W0/2+1.6) -- lan can đặc hai bên, có trụ chia khúc và chóp nhọn
			P(g, V(3.2,CAO,L), B*CF(x,CAO/2+0.4,-L/2)*G(0,180,0), S.chan, LM, {lop="WedgePart",va=false})
			P(g, V(2.4,4.6,xieng), B*CF(x,CAO/2+2.2,-L/2)*CFrame.Angles(goc,0,0), S.tuong, LM, {va=false})
			P(g, V(3.4,0.8,xieng), B*CF(x,CAO/2+4.7,-L/2)*CFrame.Angles(goc,0,0), S.sang, LM, {va=false})
			CHAN(V(3,9,xieng), B*CF(x,CAO/2+2,-L/2)*CFrame.Angles(goc,0,0))
			for i = 0, 4 do local y, z = CAO*i/4, -L*i/4 local cao = 9+(i == 0 and 3 or 0) CHAN(V(5,y+cao,5), B*CF(x,(y+cao)/2-0.5,z))
				P(g, V(5,y+cao,5), B*CF(x,(y+cao)/2-0.5,z), S.nga, LM, {va=false}) P(g, V(6,1,6), B*CF(x,y+cao,z), S.sang, LM, {va=false}) P(g, V(6.4,3,6.4), B*CF(x,1.2,z), S.chan, LM, {va=false})
				if (i+s)%3 ~= 0 then HA.NON(g, B*CF(x,y+cao+0.5,z), 4.4, 4.4, 0, 0, 9, MAU(S.nga,LM), LM, {va=false}) else P(g, V(3.6,1.6,3), B*CF(x+0.3,y+cao+1,z)*G(8,20,-6), S.nga, LM, {va=false}) end end end
	end end
XONG(g, 3000)
for _, p in g:GetDescendants() do if p:IsA("BasePart") and p.Parent ~= vc then p.CanCollide = false p.CanTouch = false p.CanQuery = false end end

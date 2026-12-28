-- Cầu: cầu dẫn nước hai tầng vòm (gãy hai đoạn), bể chia nước, Cầu Thu Phí, cầu đá phía đông, cầu gỗ bến sông, cầu ván qua hào
--@nap khuon-ngoai.luau
--@nap khuon-ngoai2.luau
KHU("CauDanNuoc", function() local d for _, t in BC.dai do if t.gay then d = t end end local so = 0
	local function CHUA(p) for _, q in d.gay do if (p-V(q[1],0,q[2])).Magnitude < q[3] then return true end end return false end
	for i = 1, #d.diem-1 do local a, b = V(d.diem[i][1],0,d.diem[i][2]), V(d.diem[i+1][1],0,d.diem[i+1][2]) local l, u = (b-a).Magnitude, (b-a).Unit local n = math.floor(l/35+0.5) local buoc = l/n
		local co = {} for k = 1, n do local p = a+u*((k-0.5)*buoc) co[k] = H(p.X,p.Z) < 30 and not CHUA(p) end
		for k = 1, n do local p = a+u*((k-0.5)*buoc) local X = CFrame.fromMatrix(p, u, V(0,1,0)) -- trục X chạy dọc cầu
			if co[k] then DAT((k*3+i)%5 == 0 and "cdnut" or "cdlanh", X) so += 1 if k == n or not co[k+1] then if k < n and H(p.X,p.Z) < 5 then DAT("cdgay", X*CF(buoc,0,0)) else DAT("cdtru", X*CF(buoc/2,0,0)) end end
			elseif k < n and co[k+1] and not (co[k-1]) and H(p.X,p.Z) < 5 then DAT("cdgay", X*G(0,180,0)) end end end print("nhịp", so)
	O("beda", -250, -960, 0) for _, q in {{"nhiproi",-322,-1062,40},{"dongdo",-300,-1010},{"dongdo",-215,-1025},{"dongdo",-345,-1130},{"dongdo",-190,-820},{"dongdo",-225,-760},{"dongdo",-208,-850},{"vun1",-272,-930},{"vun2",-232,-985},{"vun3",-300,-1100},{"vun1",-196,-790},{"tangda2",-370,-980},{"cay1",-350,-900,0,1.1},{"cay3",-130,-1050},{"cay2",-140,-930},{"cocbuoc",-300,-880,40}} do AN(q[1],q[2],q[3],q[4] or (q[2]*3)%360,q[5]) end end)
KHU("CauSong", function()
	local function QUA(ten, a, b, y) local c = V((a[1]+b[1])/2,y or 0,(a[2]+b[2])/2) DAT(ten, CFrame.fromMatrix(c, V(b[1]-a[1],0,b[2]-a[2]).Unit, V(0,1,0))) end
	QUA("cauthuphi", {768,1298}, {898,1278}) QUA("caudong", {1266,370}, {1350,453}, 0.3) QUA("caugo", {955,775}, {1060,775}) QUA("cauvan", {-612,622}, {-546,571}, 0)
	local u = V(130,0,-20).Unit local goc = math.deg(math.atan2(-u.X,-u.Z)) for _, q in {{768,1298,-1},{898,1278,1}} do local p = V(q[1],0,q[2])+u*q[3]*18 DAT("thapthu", CF(p)*G(0,goc+(q[3] < 0 and 180 or 0),0)) if q[3] > 0 then DAT("maithu", CF(p+V(0,49,0))*G(0,goc,0)) end DENO(p.X, 16, p.Z, LUA, 40, 0.8) end
	AN("thuyen",832,1330,30,1,{nuoc=true,doc=6,y=-2.8}) 	for _, q in {{"chong",716,1322,70},{"chong",714,1276,110},{"moc",944,1300,-80},{"thung",738,1330},{"hom",742,1336},{"xe",690,1340,30},{"bao",732,1240},{"cophuon",724,1322,90},{"cophuon",930,1302,-90},{"raogo",702,1330,40},{"xelat",960,1262,20},{"donvo",798,1338,20,0.6},{"cay1",968,1310},{"cay2",690,1230},{"tangda2",800,1256},{"tangda1",868,1322},{"dongdo",860,1246,0,0.8},{"raogo",1252,392,45},{"raogo",1290,346,45},{"tangda2",1330,478},{"tangda1",1376,440},{"cay3",1236,340},{"tangda2",-600,560},{"cocbuoc",-640,628,50}} do AN(q[1],q[2],q[3],q[4],q[5],{doc=4}) end end)
BAY() BAOCAO()

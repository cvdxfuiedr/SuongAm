-- luau tests/lib/do-mau.luau -a <con> <dem|nho> <so nguoi> <mau nhan> <map, mac dinh 3>
local a={...}
local id,dem,n,mult=a[1],tonumber(a[2]),tonumber(a[3]),tonumber(a[4]) or 1
if dem then
	local S=require("./sim-boss")
	local B=require("../../src/shared/BossConfig")
	B.theoMap(tonumber(a[5]) or 3)
	local N=require("../../src/shared/NightConfig")
	local goc=N[dem].who
	for _,g in {{1,"đúng tầm"},{0.6,"đồ kém 40%"}} do for _,sk in {0.5,0.7} do
		N[dem].who={hpMax=math.floor(goc.hpMax*(0.5+g[1]/2)),dmg=goc.dmg*g[1],flasks=goc.flasks}
		local cu=N[dem].hp; N[dem].hp=cu*mult
		local win,ts,ds,run=0,0,0,0
		local H={"TienPhong","ThoSan","ThoKhacAn","KichSi"}
		for h=1,4 do local hs={} for j=1,n do hs[j]=H[(h+j-2)%4+1] end
			local w,t,d=S.rate(dem,sk,n,{stand="tan",runs=6,boss=id,heroes=hs,selfWake=true})
			win+=w/4; ts+=t*w; run+=w; ds+=d/4
		end
		N[dem].hp=cu
		print(("%s đêm %d | %d người | %s né %d%% | thắng %3.0f%% | %3.0f giây | gục %.1f"):format(id,dem,n,g[2],sk*100,win*100,run>0 and ts/run or 0,ds))
	end end
else
	local S=require("./sim-canh")
	local M=require("../../src/shared/MobConfig")
	local K=require("../../src/shared/LootLogic")
	local H={"TienPhong","ThoSan","ThoKhacAn","KichSi"}
	M.theoMap(tonumber(a[5]) or 3)
	local k=M.KINDS[id]; k.hp*=mult
	local ban=id=="ThoLanNang" and "ThoLanNhe" or nil
	if ban then M.KINDS[ban].hp*=mult end
	for _,c in {{1,1,4,2},{1,1,3,1},{2,2,8,3},{2,2,6,2}} do -- ngày, bậc, cấp, bậc vũ khí
		local win,ts,lo,q=0,0,0,0
		for h=1,4 do for i=1,8 do local hs={} for j=1,n do hs[j]=H[(h+j-2)%4+1] end
			local r,t,men=S.fight({kind=id,ban=ban,day=c[1],bac=c[2],heroes=hs,skill=0.5,seed=i*10+h,secs=240,mods=function(x) local s=K.new(x); s.level,s.weapons[1].tier=c[3],c[4]; return K.mods(s) end})
			if r=="thắng" then win+=1; ts+=t end; q+=1
			for _,w in men do lo+=w.lost/w.f.hpMax/#men end
		end end
		print(("%s ngày %d cấp %d đồ %d | %d người | thắng %3.0f%% | %3.0f giây | mất %3.0f%%"):format(id,c[1],c[3],c[4],n,win/q*100,win>0 and ts/win or 0,lo/q*100))
	end
end

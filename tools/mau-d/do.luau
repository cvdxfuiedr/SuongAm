local p=game.Players.LocalPlayer local t0=os.clock() while not (p.Character and p.Character:FindFirstChild("Giap")) and os.clock()-t0<10 do task.wait(.2) end
local S=game:GetService("Stats") local V=Vector3.new local k=workspace.CurrentCamera k.CameraType=Enum.CameraType.Scriptable local ra={}
local g={{"đầu đường",V(2,7,-96),V(2,16,20)},{"sân",V(0,8,-30),V(4,14,40)},{"bàn đồ",V(78,8,-92),V(60,14,0)},{"tượng",V(-2,7,-64),V(-34,13,-18)}}
for l=1,2 do for _,v in g do k.CFrame=CFrame.lookAt(v[2],v[3]) task.wait(l==1 and 2.5 or .5) local d,n=0,0 for _=1,10 do task.wait(.12) d+=S.SceneTriangleCount/10 n+=S.SceneDrawcallCount/10 end if l==2 then ra[#ra+1]=v[1].." "..math.floor(d/1000).."k / "..math.floor(n) end end end
k.CameraType=Enum.CameraType.Custom return table.concat(ra,"\n")

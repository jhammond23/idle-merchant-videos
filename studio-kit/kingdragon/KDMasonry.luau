-- Shared local-coordinate drafting tools. All lengths are in studs.
local G = {}
local V, F, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos = math.rad, math.sin, math.cos
local palette = {
    ash="858895", lilac="9794A0", shadow="4C505E", clay="AF7B63", chalk="DFCCAB", light="F1DAB3",
    oak="78513D", dark="493834", pine="9D6950", honey="C7925C", gold="E7B05F", brass="9D7647",
    teal="337A79", patina="55908A", deep="2F5967", blue="42576E", tile="AC5A48", rose="C77555",
    cream="EFCE96", cherry="A44848", leaf="557747", moss="73905A", grass="839C66", olive="A2AC70",
    river="589597", gravel="B8A58A", basalt="626579", plum="716A7D", ink="333747", glow="FFC278",
    orange="F7894E", mist="A5B1AE", bone="E6D2AC", tooth="FCEDCC", turquoise="89D7CE",
}
G.colors = {}
for k,h in palette do G.colors[k]=Color3.fromHex(h) end
function G.color(c) return G.colors[c] or c end
function G.model(parent,name)
    local m=Instance.new("Model")
    m.Name=name
    m.Parent=parent
    return m
end
local B={}
B.__index=B
function G.at(parent,frame) return setmetatable({m=parent,cf=frame or F()},B) end
function B:space(cf) return G.at(self.m,self.cf*cf) end
function B:group(name,cf)
    local m=G.model(self.m,name)
    local w=self.cf*(cf or F())
    m.WorldPivot=w
    return G.at(m,w)
end
function B:p(name,size,cf,col,mat,kind)
    local p=Instance.new(kind=="wedge" and "WedgePart" or "Part")
    p.Name=name
    p.Anchored=true
    p.CanTouch=false
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
    p.Size=size
    p.CFrame=self.cf*cf
    p.Color=G.color(col)
    p.Material=mat or Enum.Material.SmoothPlastic
    if kind=="ball" then
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Parent=p
    elseif kind=="cylinder" then p.Shape=Enum.PartType.Cylinder end
    p.Parent=self.m
    return p
end
function B:box(n,x,y,z,w,h,d,c,mat) return self:p(n,V(w,h,d),F(x,y,z),c,mat) end
function B:oval(n,x,y,z,w,h,d,c,mat) return self:p(n,V(w,h,d),F(x,y,z),c,mat,"ball") end
function B:disc(n,x,y,z,r,h,c,mat)
    return self:p(n,V(h,2*r,2*r),F(x,y,z)*A(0,0,math.pi/2),c,mat,"cylinder")
end
function B:beam(n,a,b,w,d,c,mat)
    return self:p(n,V(w,d,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),c,mat)
end
-- Two right wedges give sloping triangular planes real edges at grazing angles.
function B:tri(n,a,b,c,col,thick)
    local ab,ac,bc=b-a,c-a,c-b
    if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then c,a=a,c
    elseif ac:Dot(ac)>bc:Dot(bc) then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    local r=ac:Cross(ab).Unit
    local u=bc:Cross(r).Unit
    local back=bc.Unit
    local h=math.abs(ab:Dot(u))
    if h<0.02 then return end
    for i,side in { {a,b,ab,r,back}, {a,c,ac,-r,-back} } do
        local width=math.abs(side[3]:Dot(back))
        if width>0.02 then self:p(n,V(thick or 0.16,h,width),CFrame.fromMatrix((side[1]+side[2])/2,side[4],u,side[5]),col,nil,"wedge") end
    end
end
function B:spire(n,x,y,z,r,h,c1,c2,sides,lean)
    sides=sides or 8
    for i=1,sides do
        local a,b=(i-1)*2*math.pi/sides,i*2*math.pi/sides
        self:tri(n,V(x+r*sin(a),y,z+r*cos(a)),V(x+r*sin(b),y,z+r*cos(b)),V(x+(lean or 0),y+h,z),i%3==0 and c2 or c1)
    end
end
function B:flag(x,y,z,s,c)
    self:box("Pennon staff",x,y+s*1.6,z,.15*s,3.2*s,.15*s,"brass")
    self:oval("Staff finial",x,y+s*3.2,z,.37*s,.43*s,.37*s,"gold")
    self:tri("Wind-folded swallowtail",V(x,y+3*s,z),V(x+2.1*s,y+2.75*s,z+.32*s),V(x,y+1.65*s,z),c,.09)
    self:tri("Pennon tip",V(x+1.55*s,y+2.78*s,z+.23*s),V(x+3.25*s,y+2.96*s,z-.08*s),V(x+1.2*s,y+2.17*s,z+.18*s),c,.08)
end
function B:panel(n,x,y,z,w,h,col,words,ink)
    local p=self:box(n,x,y,z,w,h,.22,col)
    -- Signs read on the +Z face. Front-facing structures and cameras share that convention.
    local gui=Instance.new("SurfaceGui")
    gui.Face=Enum.NormalId.Back
    gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud=64
    gui.LightInfluence=.28
    gui.Parent=p
    local label=Instance.new("TextLabel")
    label.Name="Inscription"
    label.Size=UDim2.fromScale(.91,.82)
    label.Position=UDim2.fromScale(.045,.09)
    label.BackgroundTransparency=1
    label.Font=Enum.Font.Garamond
    label.TextColor3=G.color(ink or "cream")
    label.TextScaled=true
    label.Text=words
    label.Parent=gui
    return p,label
end
function B:lamp(x,y,z,s)
    self:box("Lantern foot",x,y+.16*s,z,.88*s,.32*s,.88*s,"shadow")
    self:box("Iron standard",x,y+1.6*s,z,.22*s,3*s,.22*s,"dark")
    self:box("Lantern sill",x,y+3.05*s,z,.86*s,.2*s,.86*s,"brass")
    local p=self:box("Amber glass",x,y+3.61*s,z,.62*s,1.03*s,.62*s,"glow",Enum.Material.Neon)
    self:spire("Lantern hood",x,y+4.13*s,z,.78*s,.65*s,"deep","teal",4)
    local l=Instance.new("PointLight")
    l.Color=G.colors.glow l.Range=11*s l.Brightness=.7 l.Shadows=false l.Parent=p
end
function B:rosette(x,y,z,s)
    self:p("Gilt sun",V(s,s,.22),F(x,y,z)*A(0,0,rad(45)),"gold")
    self:p("Turquoise enamel",V(.52*s,.52*s,.25),F(x,y,z+.08)*A(0,0,rad(45)),"teal")
end
function B:arch(x,y,z,w,h,d,c)
    local t=w*.12
    for _,k in {-1,1} do self:box("Arch jamb",x+k*(w-t)/2,y+h*.33,z,t,h*.66,d,c) end
    for i=0,8 do
        local a=math.pi*i/8
        self:p("Carved voussoir",V(w*.178,t*1.18,d),F(x+(w-t)*.5*cos(a),y+h*.66+(w-t)*.5*sin(a),z)*A(0,0,a+math.pi/2),i==4 and "light" or c)
    end
end
return G

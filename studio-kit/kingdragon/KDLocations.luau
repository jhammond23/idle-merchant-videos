-- Single-file edition, all five locations.
-- local kit=require(LocationKit).HarborAtDusk; local set=kit.new(workspace, CFrame.new())
-- THE LAST CASTLE • location constructors. Coordinates are local to the supplied origin.
-- set = kit.new(workspace, origin); set:camera(1); local restore = set:applyLighting()
-- set.Shots[1..3] gives names, CFrames, Focus and FOV. Call restore() after filming.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M,pi=Enum.Material,math.pi
local sin,cos,rad=math.sin,math.cos,math.rad
local function part(m,n,sz,cf,col,mat,solid,class)
    local p=Instance.new(class or "Part")
    p.Name,p.Size,p.CFrame,p.Color=n,sz,cf,Color3.fromHex(col)
    p.Material=mat or M.SmoothPlastic;p.Anchored=true
    p.CanCollide=solid==true;p.CanQuery=solid==true;p.CanTouch=false
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    p.Parent=m
    return p
end
local function box(m,n,x,y,z,w,h,d,col,mat,solid,rot)
    if typeof(solid)=="CFrame" then rot,solid=solid,false end
    return part(m,n,V(w,h,d),C(x,y,z)*(rot or C()),col,mat,solid)
end
local function ell(m,n,p,sz,col,mat,turn)
    local b=part(m,n,sz,C(p)*(turn or C()),col,mat)
    local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=b
    return b
end
local function bar(m,n,a,b,w,h,col,mat,solid)
    local v=(b-a).Unit
    return part(m,n,V(w,h,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b,math.abs(v.Y)>.98 and Vector3.zAxis or Vector3.yAxis),col,mat,solid)
end
local function tube(m,n,a,b,r,col,mat,solid)
    local v=(b-a).Unit
    local cf=CFrame.lookAt((a+b)/2,b,math.abs(v.Y)>.98 and Vector3.zAxis or Vector3.yAxis)*A(0,pi/2,0)
    local p=part(m,n,V((b-a).Magnitude,r*2,r*2),cf,col,mat,solid)
    p.Shape=Enum.PartType.Cylinder
    return p
end
local function tri(m,n,a,b,c,col,mat,solid,thick)
    local ab,ac,bc=b-a,c-a,c-b
    if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then a,c=c,a
    elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    if ac:Cross(ab).Magnitude<.001 then return end
    local r=ac:Cross(ab).Unit;local u=bc:Cross(r).Unit;local k=bc.Unit
    for _,v in {{a,b,1},{a,c,-1}} do
        local z=math.abs((v[2]-v[1]):Dot(k))
        if z>.012 then part(m,n,V(thick or .13,math.abs(ab:Dot(u)),z),CFrame.fromMatrix((v[1]+v[2])/2,r*v[3],u,k*v[3]),col,mat,solid,"WedgePart") end
    end
end
local function quad(m,n,a,b,c,d,col,mat,solid)
    tri(m,n,a,b,c,col,mat,solid);tri(m,n,a,c,d,col,mat,solid)
end
local function lantern(m,p,s,cool)
    local metal=cool and "405365" or "594450"
    local glow=cool and "81ECDB" or "FFD389"
    box(m,"Lantern crown",p.X,p.Y+.7*s,p.Z,1.25*s,.24*s,1.25*s,metal,M.Metal)
    box(m,"Lantern foot",p.X,p.Y-.67*s,p.Z,s,.18*s,s,metal,M.Metal)
    local lamp=box(m,"Lit panes",p.X,p.Y,p.Z,.79*s,1.18*s,.79*s,glow,M.Neon)
    for _,a in {-1,1} do for _,b in {-1,1} do
        box(m,"Lantern frame",p.X+a*.43*s,p.Y,p.Z+b*.43*s,.09*s,1.36*s,.09*s,metal,M.Metal)
    end end
    local l=Instance.new("PointLight");l.Color=Color3.fromHex(glow);l.Range=12*s;l.Brightness=1.8;l.Parent=lamp
end
local function barrel(m,x,y,z,s)
    local a=V(x,y,z)
    tube(m,"Coopered cask",a,a+V(0,2.55*s,0),1.08*s,"935A38",M.Wood)
    for _,h in {.28,1.99} do tube(m,"Hoop",a+V(0,h*s,0),a+V(0,(h+.18)*s,0),1.13*s,"4B4B50",M.Metal) end
    tube(m,"Barrel head",a+V(0,2.55*s,0),a+V(0,2.59*s,0),.95*s,"C18A52",M.Wood)
    for i=-1,1 do box(m,"Stave seam",x+i*.45*s,y+2.60*s,z,.031*s,.028*s,(1.75-.21*math.abs(i))*s,"795336") end
end
local function crate(m,x,y,z,s)
    box(m,"Shipping crate",x,y+s/2,z,s,s,s,"A7714C",M.Wood,true)
    for _,k in {-1,1} do
        for _,h in {.13,.87} do box(m,"Crate batten",x,y+h*s,z+k*s*.507,s*1.02,.13*s,.09*s,"CC985E",M.Wood) end
        bar(m,"Diagonal slat",V(x-s*.39,y+s*.2,z+k*s*.54),V(x+s*.39,y+s*.8,z+k*s*.54),.13*s,.09*s,"D5A16B",M.Wood)
    end
end
local function flag(m,a,b,dip,colors,count)
    local prev=a
    for i=1,count do
        local u=i/count;local pt=a:Lerp(b,u)-V(0,sin(pi*u)*dip,0)
        tube(m,"Festival cord",prev,pt,.045,"645148")
        local mid=prev:Lerp(pt,.5)
        tri(m,"Pennant",prev:Lerp(pt,.12),prev:Lerp(pt,.88),mid-V(0,(pt-prev).Magnitude*.90,0)+V(0,0,.18),colors[(i-1)%#colors+1],M.Fabric)
        prev=pt
    end
end
local function pine(m,x,y,z,h,palette)
    local at=V(x,y,z)
    tube(m,"Scented cedar",at,at+V(0,h*.78,0),h*.075,palette[1],M.Wood)
    for tier=0,2 do
        local w=h*(.32-.068*tier);local foot=at+V(0,h*(.23+tier*.21),0)
        local top=foot+V(0,h*(.50-.055*tier),0)
        for k=0,5 do
            local angle=(k+tier*.35)*pi/3
            local a=foot+V(w*sin(angle),k%2*.38,w*cos(angle))
            local b=foot+V(w*sin(angle+pi/3),(k+1)%2*.38,w*cos(angle+pi/3))
            tri(m,"Cedar bough",a,b,top,palette[2+(k+tier)%3],M.SmoothPlastic)
        end
    end
end
local function sea(m,y,rng,colors)
    box(m,"Sea",0,y-.45,0,2048,.8,2048,colors[1],M.SmoothPlastic)
    for i=1,152 do
        local x,z=rng:NextNumber(-140,140),rng:NextNumber(-105,118)
        box(m,"Water glint",x,y,z,rng:NextNumber(1.9,10.1),.06,rng:NextNumber(.09,.33),colors[2+i%2],M.SmoothPlastic)
    end
    for i=1,15 do
        local x=-161+i*21;local z=-74-rng:NextNumber(14,54)
        local h=rng:NextNumber(7,19);local w=rng:NextNumber(10,22)
        local a,b,c=V(x-w,y-.3,z),V(x,y-.3,z+8),V(x+w,y-.3,z)
        local d,e,f=V(x-w*.58,y+h*.66,z-2),V(x-w*.14,y+h,z+2),V(x+w*.54,y+h*.76,z)
        quad(m,"Headland • shade",a,b,e,d,colors[4]);quad(m,"Headland • light",b,c,f,e,colors[5])
        tri(m,"Grass skyline",d,e,f,colors[5])
    end
end
local function loop(m,name,frame,rx,ry,diam,col,mat,segments)
    segments=segments or 16
    for i=0,segments-1 do
        local a=i*2*pi/segments;local b=(i+1)*2*pi/segments
        tube(m,name,frame:PointToWorldSpace(V(rx*cos(a),ry*sin(a),0)),frame:PointToWorldSpace(V(rx*cos(b),ry*sin(b),0)),diam*.5,col,mat)
    end
end
local function profile(m,name,origin,levels,cols,mat,sides)
    for i=1,#levels-1 do
        local low,high=levels[i],levels[i+1]
        for k=0,sides-1 do
            local a=k*pi*2/sides;local b=(k+1)*pi*2/sides
            local function vertex(h,r,ang) return origin+V(r*cos(ang),h,r*sin(ang)) end
            quad(m,name,vertex(low[1],low[2],a),vertex(low[1],low[2],b),vertex(high[1],high[2],b),vertex(high[1],high[2],a),cols[(k+i)%#cols+1],mat)
        end
    end
end
local function sign(m,caption,frame,w,h,board,letters)
    local mount=part(m,caption,V(w,h,.15),frame,board,M.Wood)
    local gui=Instance.new("SurfaceGui",mount);gui.Name="Hand-painted lettering";gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.CanvasSize=Vector2.new(640,math.max(80,math.round(640*h/w)));gui.LightInfluence=.70
    local label=Instance.new("TextLabel",gui);label.BackgroundTransparency=1;label.Position=UDim2.fromScale(.035,.09);label.Size=UDim2.fromScale(.93,.82)
    label.Font=Enum.Font.Garamond;label.Text=caption;label.TextScaled=true;label.TextColor3=Color3.fromHex(letters)
    for _,s in {-1,1} do part(m,"Sign border",V(w*.96,h*.047,.06),frame*C(0,s*h*.43,-.11),letters,M.Metal) end
    return mount
end
local function rope(m,name,points,radius,col)
    for i=1,#points-1 do tube(m,name,points[i],points[i+1],radius,col,M.Fabric) end
end
local function constructor(name,recipe,shots,light)
    local kit={}
    function kit.cameras(origin)
        origin=origin or C();local frames={}
        for _,s in shots do frames[s[1]]=origin*CFrame.lookAt(s[2],s[3]) end
        return frames
    end
    function kit.new(parent,origin)
        origin=origin or C();local model=Instance.new("Model");model.Name=name
        recipe(model,Random.new(317))
        model.WorldPivot=C();model:PivotTo(origin);model.Parent=parent
        local set={Model=model,Cameras=kit.cameras(origin),Shots={}}
        for i,s in shots do set.Shots[i]={Name=s[1],CFrame=set.Cameras[s[1]],Focus=origin*C(s[3]),FieldOfView=s[4]} end
        function set:camera(index,camera)
            local shot=assert(self.Shots[index],"Camera index must be 1 to 3")
            camera=camera or workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
            camera.CFrame,camera.Focus,camera.FieldOfView=shot.CFrame,shot.Focus,shot.FieldOfView
        end
        function set:applyLighting()
            local l=game:GetService("Lighting");local old={}
            for k,v in light do old[k]=l[k];l[k]=v end
            return function() for k,v in old do l[k]=v end end
        end
        function set:destroy() model:Destroy() end
        return set
    end
    return kit
end
local function makeHarborAtDusk()
local function build(m,rng)
    sea(m,-2.85,rng,{"477484","67949D","A2A59A","697D92","8E91A0"})
    -- The quay runs towards the lighthouse. Keep the starboard rail low for the deck camera.
    for i=-9,11 do
        box(m,"Hand-hewn pier deck",0,-.27,i*2.08,9.5,.54,2.01,i%3==0 and "AC7956" or (i%3==1 and "956545" or "BC855D"),M.Wood,true)
        if i%3==0 then for _,x in {-4.55,4.55} do
            tube(m,"Tarred pile",V(x,-8,i*2.08),V(x,1.48,i*2.08),.49,"634D45",M.Wood,true)
            for j=0,2 do tube(m,"Mooring rope wrap",V(x,.48+j*.16,i*2.08),V(x,.60+j*.16,i*2.08),.54,"C4A47B",M.Fabric) end
        end end
    end
    for i=-3,2 do
        local z=i*6.24
        local a,b,c=V(-4.55,1.14,z),V(-4.55,.62,z+3.12),V(-4.55,1.14,z+6.24)
        tube(m,"Safety hawser",a,b,.10,"C3A17B");tube(m,"Safety hawser",b,c,.10,"C3A17B")
    end
    for _,z in {-12,5,19} do
        box(m,"Lamp post",-4.45,2.8,z,.47,5.6,.47,"62463D",M.Wood)
        bar(m,"Lamp bracket",V(-4.45,5.55,z),V(-3.1,5.55,z),.22,.23,"5A4C4D",M.Metal)
        lantern(m,V(-3.12,4.75,z),.83)
    end
    for _,s in {{2.5,0,12,1},{2.9,0,15,.86},{-2.6,0,-14,1.08}} do barrel(m,table.unpack(s)) end
    crate(m,-2.6,0,-9,2.1);crate(m,-2.4,2.1,-9,1.42);crate(m,-2,0,-6.5,1.65)
    -- Cargo sloop, built from a plank-lined faceted hull with a cambered cream sail.
    local x,z=11,-3
    local stations={{-9,.16},{-6.7,2.55},{-2.7,3.05},{3.8,3.08},{7.2,2.3},{8.1,.66}}
    for i=1,#stations-1 do
        local a,b=stations[i],stations[i+1]
        for _,s in {-1,1} do
            local lo1,lo2=V(x+s*a[2]*.62,-2.73,z+a[1]),V(x+s*b[2]*.62,-2.73,z+b[1])
            local hi1,hi2=V(x+s*a[2],.42,z+a[1]),V(x+s*b[2],.42,z+b[1])
            quad(m,"Painted lapstrake",lo1,lo2,hi2,hi1,i%2==0 and "255D69" or "326C74",M.Wood)
            bar(m,"Sheer stripe",hi1-V(0,.38,0),hi2-V(0,.38,0),.16,.35,"E7B76E")
            bar(m,"Gunwale",hi1,hi2,.26,.27,"754934",M.Wood)
        end
        quad(m,"Boat deck",V(x-a[2],.17,z+a[1]),V(x+a[2],.17,z+a[1]),V(x+b[2],.17,z+b[1]),V(x-b[2],.17,z+b[1]),"BF8B5F",M.Wood,true)
    end
    for _,endStation in {stations[1],stations[#stations]} do
        local w,zz=endStation[2],z+endStation[1]
        quad(m,"Transom",V(x-w,.42,zz),V(x+w,.42,zz),V(x+w*.62,-2.73,zz),V(x-w*.62,-2.73,zz),"326C74",M.Wood)
    end
    tube(m,"Mainmast",V(x,0,z-.6),V(x,19.9,z-.6),.24,"92623F",M.Wood)
    tube(m,"Gaff",V(x,12.8,z-1),V(x+.2,17.6,z+6.2),.17,"7C5138",M.Wood)
    tube(m,"Boom",V(x,.8,z-.5),V(x,1.7,z+7.8),.21,"95633F",M.Wood)
    local function sail(u,v) return V(x+.12+1.7*sin(pi*u)*sin(pi*v),2+v*(11.3+4.15*u)+.32*u,z-.52+u*(7.8-v*.82)) end
    for i=0,4 do for j=0,2 do local u,v=i/5,j/3
        quad(m,"Stitched mainsail",sail(u,v),sail(u+.2,v),sail(u+.2,v+1/3),sail(u,v+1/3),j==0 and "C77458" or (i%2==0 and "FADEAB" or "F1CD9A"),M.Fabric)
    end end
    tri(m,"Fore staysail",V(x,16.6,z-.82),V(x,.95,z-8.3),V(x-.75,2.15,z-2.2),"E8C898",M.Fabric)
    tube(m,"Forestay",V(x,18,z-.6),V(x,.78,z-9.5),.07,"6E5449")
    for _,s in {-1,1} do tube(m,"Shroud",V(x,14.1,z-.6),V(x+s*2.8,.45,z+1.5),.07,"6E5449") end
    flag(m,V(x,19.3,z-.6),V(x,18.8,z+4.2),.1,{"BD554C","DD9C54"},3)
    tube(m,"Bow line",V(x-2,.3,z-7),V(4.55,.85,-12.48),.11,"CFAC7A")
    -- Beacon island, storehouse and loading derrick create three distinct depth planes.
    ell(m,"Beacon island",V(-20,-3,-34),V(23,8,18),"68757B",M.Rock)
    for i=0,4 do tube(m,"Beacon masonry",V(-20,.5+i*2.45,-34),V(-20,3+i*2.45,-34),3.1-i*.19,i%2==0 and "EBD5AF" or "AF574F",M.Brick,true) end
    tube(m,"Watch gallery",V(-20,12.6,-34),V(-20,13.1,-34),3.4,"4A555F",M.Metal)
    lantern(m,V(-20,14.7,-34),2.3)
    for j=0,7 do local a=j*pi/4;local b=a+pi/4
        local p1=V(-20+3*cos(a),13.1,-34+3*sin(a));local p2=V(-20+3*cos(b),13.1,-34+3*sin(b))
        tube(m,"Gallery post",p1,p1+V(0,.91,0),.07,"474953")
        bar(m,"Gallery rail",p1+V(0,.91,0),p2+V(0,.91,0),.12,.13,"53515A",M.Metal)
        tri(m,"Beacon copper roof",V(-20+2.1*cos(a),16.45,-34+2.1*sin(a)),V(-20+2.1*cos(b),16.45,-34+2.1*sin(b)),V(-20,18.4,-34),j%2==0 and "597275" or "748786",M.Metal)
    end
    for j=0,2 do box(m,"Watchlight window",-20,3+j*3.4,-31.25-j*.14,.75,1.16,.18,"4F7180",M.Glass) end
    for i=0,7 do box(m,"Warehouse pier",-12.1,-.35,10.5+i*1.78,15.8,.64,1.72,"906F56",M.Wood,true) end
    for _,x2 in {-18.9,-6.1} do for _,z2 in {11,16.4,22.7} do tube(m,"Storehouse piling",V(x2,-7,z2),V(x2,.32,z2),.52,"584A40",M.Wood,true) end end
    for j=0,3 do box(m,"Boardwalk link",-5.1+j*.65,-.28,14,.66,.53,3.4,"A57A52",M.Wood,true) end
    for _,z2 in {-3.0,.1} do box(m,"Sloop thwart",x,.64,z+z2,5.35,.25,.59,"D09D69",M.Wood) end
    crate(m,x+.2,.26,z+4.9,1.24);barrel(m,x-1.48,.24,z+4.46,.49)
    box(m,"Wharf warehouse",-12,3.1,17,12,7.5,12,"C9926C",M.WoodPlanks,true)
    for _,s in {-1,1} do box(m,"Salt roof",-12+s*3.3,8,17,7.55,.52,13.3,"536777",M.Slate,true,A(0,0,-s*.36)) end
    for _,x2 in {-16,-11.8,-7.8} do box(m,"Warehouse timber",x2,3.1,10.88,.4,7.4,.36,"664D42",M.Wood) end
    box(m,"Loading door",-12,2.3,10.65,3.3,4.9,.34,"5A5855",M.WoodPlanks)
    box(m,"Derrick upright",3.9,4.2,21,.65,8.4,.65,"715343",M.Wood)
    bar(m,"Derrick arm",V(3.9,7.9,21),V(10.4,10.1,19),.47,.52,"966F4D",M.Wood)
    bar(m,"Derrick brace",V(3.9,4,21),V(8.4,9.3,19.6),.32,.38,"8C6649",M.Wood)
    tube(m,"Lift cable",V(10.4,10.1,19),V(10.4,3.6,19),.065,"574D46")
    crate(m,10.4,1.9,19,1.7)
    ell(m,"Setting sun",V(-74,15,-88),V(12,12,12),"FFD198",M.Neon)
    -- The painted compass rose is sewn into the cambered sail. Both faces carry the device.
    local function applique(u,v,side)
        return sail(u,v)+V(side*(side==-1 and .30 or .14),0,0)
    end
    for _,side in {-1,1} do for j=0,7 do
        local a=j*pi/4;local r=j%2==0 and 1 or .64
        local function sew(angle,radius) return applique(.54+.26*radius*cos(angle),.55+.17*radius*sin(angle),side) end
        local hub=applique(.54,.55,side)
        tri(m,"Mariner star • indigo",hub,sew(a-.31,.39),sew(a,r),"355A6C",M.Fabric)
        tri(m,"Mariner star • madder",hub,sew(a,r),sew(a+.31,.39),"AD614D",M.Fabric)
    end end
    for j=1,6 do
        local z2=z-5+j*1.50
        for _,d in {-1,1} do
            ell(m,"Gunwale rivet",V(x+d*2.97,-.05,z2),V(.16,.16,.16),"C9A368",M.Metal)
        end
    end
    -- Tackle, hand splices and the net loft give the foreground a working scale.
    for _,which in {{-2.9,6.3},{2.7,-12.3}} do
        for j=0,2 do loop(m,"Coiled hawser",C(which[1],.13+j*.075,which[2])*A(pi/2,0,.19),.68+j*.15,.46+j*.14,.13,"CAB18C",M.Fabric,16) end
    end
    for k=0,5 do
        local a=V(x-2.6,.55,z+2.9-k*.48);local b=V(x,14.1,z-.6)
        if k<5 then tube(m,"Ladder shroud",a,b,.042,"806650",M.Fabric) end
    end
    for k=1,11 do local v=k/13
        tube(m,"Ratline",V(x-2.6,.55,z+.98):Lerp(V(x,14.1,z-.6),v),V(x-2.6,.55,z+2.96):Lerp(V(x,14.1,z-.6),v),.041,"D7BE94",M.Fabric)
    end
    local netX,netZ=-4.55,-2.8
    for _,s in {-1,1} do tube(m,"Net drying fork",V(netX,0,netZ+s*3),V(netX,4.85,netZ+s*3),.16,"806449",M.Wood) end
    local function knot(u,v)return V(netX+.25*sin(pi*u)*sin(pi*v),4.36-2.86*v-.52*sin(pi*u),netZ-3+6*u) end
    for row=0,4 do for col=0,7 do
        local u,v=col/8,row/5;local a=knot(u,v);local b=knot(u+.125,v+.2)
        if (row+col)%2==0 then tube(m,"Knotted net",a,b,.038,"BDA789",M.Fabric) else tube(m,"Knotted net",knot(u+.125,v),knot(u,v+.2),.038,"C5A785",M.Fabric) end
    end end
    for j=0,8 do local p=knot(j/8,1);ell(m,"Cork float",p,V(.24,.28,.28),j%3==0 and "B1664A" or "C19E70",M.Wood) end
    for i=0,1 do
        local cx,cz=-1.1+i*2.25,-14.0
        box(m,"Fish tray",cx,.24,cz,2.05,.39,1.43,"986C49",M.Wood)
        for _,side in {-1,1} do box(m,"Tray edge",cx,.55,cz+side*.71,2.12,.33,.13,"B98E60",M.Wood) end
        for j=0,2 do local fp=V(cx-.59+j*.57,.59,cz)
            ell(m,"Silver herring",fp,V(.30,.27,1.02),j%2==0 and "99B9BC" or "789FA6",M.Metal)
            tri(m,"Forked tail",fp+V(0,0,.37),fp+V(-.18,.02,.76),fp+V(.18,.02,.72),"679195")
            ell(m,"Herring eye",fp+V(.10,.1,-.32),V(.09,.08,.1),"354552")
        end
    end
    sign(m,"AMBERWAKE  •  NET LOFT",C(-12,5.55,10.40),8.75,1.12,"3B5961","F0CD8B")
    for _,s in {-1,1} do
        local wx=-12+s*3.55
        box(m,"Warehouse window",wx,4.1,10.72,2.15,2.35,.24,"557783",M.Glass)
        box(m,"Window muntin",wx,4.1,10.48,.14,2.39,.17,"D9C69D")
        box(m,"Window rail",wx,4.1,10.48,2.23,.12,.17,"D9C69D")
        box(m,"Storm shutter",wx+s*1.44,4.1,10.53,.60,2.45,.21,"4C7478",M.WoodPlanks)
    end
    loop(m,"Derrick sheave",C(9.86,9.7,19.03),.64,.64,.18,"B3915C",M.Metal)
    for i=0,3 do local a=i*pi/2;bar(m,"Sheave spoke",V(9.86,9.7,19.03),V(9.86+.58*cos(a),9.7+.58*sin(a),19.03),.09,.12,"786340",M.Metal) end
    for i=-4,4 do
        local xx=-31+i*6.7;local zz=-64+sin(i)*5;local ht=3.7+(i+4)%4*1.65
        box(m,"Far quay house",xx,-2.82+ht/2,zz,6.1,ht,4.6,({"C9AD97","AC9F96","CCB397"})[i%3+1],M.Plaster)
        for _,s in {-1,1} do box(m,"Harbor tile",xx+s*1.62,-2.75+ht+.64,zz,3.68,.31,5.42,"91615C",M.ClayRoofTiles,A(0,0,-s*.39))
            box(m,"Lit harbor window",xx+s*1.5,-3+ht*.67,zz+2.34,.73,1.02,.15,"E3BC82",M.Neon) end
    end
end
return constructor("Amberwake Harbor",build,{
    {"Along the quay",V(29,16,31),V(1,5,-3),43},
    {"Sails and salt",V(-16,7,5),V(9,8,-3),50},
    {"Lighthouse reverse",V(28,12,-31),V(2,6.8,2),47}
},{ClockTime=17.55,Brightness=2.2,Ambient=Color3.fromHex("958899"),OutdoorAmbient=Color3.fromHex("B0A4A6"),ExposureCompensation=-.06})
end

local function makeSeaCliff()
local function build(m,rng)
    sea(m,-19.2,rng,{"377F8D","65ACAD","A3D3C2","718FA6","96ADB9"})
    local rim={V(-27,1,24),V(-31,1,9),V(-25,1,-2),V(-16,1,-11),V(-11,1,-16),V(-3,1,-16.5),V(6.5,1,-23),V(14,1,-20),V(13,1,-12),V(21,1,-7),V(27,1,1),V(30,1,19),V(19,1,29),V(-4,1,32)}
    for i,a in rim do
        local b=rim[i%#rim+1];local mid=(a+b)/2
        tri(m,"Wind-cut meadow",V(0,1,8),a,b,({"77976D","78976B","829D71"})[i%3+1],M.Grass,true,.42)
        local a1=V(a.X*.99,-.3,a.Z*.99);local b1=V(b.X*.99,-.3,b.Z*.99)
        local a2=V(a.X*.95,-7.4+i%3,a.Z*.94);local b2=V(b.X*.95,-7.4+(i%#rim+1)%3,b.Z*.94)
        local a3=V(a.X*1.12,-22,a.Z*1.12);local b3=V(b.X*1.12,-22,b.Z*1.12)
        quad(m,"Peat cap",a,b,b1,a1,"705B43",M.Ground,true)
        quad(m,"Red sandstone band",a1,b1,b2,a2,i%2==0 and "AF866F" or "A37D6B",M.Sandstone,true)
        quad(m,"Basalt column",a2,b2,b3,a3,i%3==0 and "5D6570" or "6F7076",M.Slate,true)
        if i>=3 and i<=9 then
            local spur=mid+V(rng:NextNumber(-2,2),-14,-4)
            tri(m,"Sea buttress",a2,b2,spur,"878080",M.Slate)
            ell(m,"White breakers",V(spur.X,-19.02,spur.Z-1),V(7,.24,2.1),"D9E7DA")
        end
    end
    -- The inland ridge joins the promontory to the mainland.
    box(m,"Inland moor",0,-8.65,83,91,18.9,115,"718A69",M.Grass,true)
    for i=1,13 do
        local xx=-42+i*6.6;local zz=53+12*sin(i*.84)
        ell(m,"Distant green fell",V(xx,1.15,zz),V(21+i%3*5,9+i%4*3,19),"7B9279",M.Grass)
        pine(m,xx,1,zz-5,8+i%4*1.33,{"635949","526D57","648267","708867"})
    end
    for i=1,22 do
        local ix=i%8+2;local v=rim[ix]:Lerp(rim[ix+1],(i*.617)%1)
        local outer=V(v.X,0,v.Z).Unit
        local q=v+outer*(1.3+i%3*.34)
        local top=-8-i%4*1.15
        local cx,cz=q.X,q.Z
        local r=1.6+i%3*.59
        for k=0,4 do
            local a=k*2*pi/5;local b=(k+1)*2*pi/5
            local p1=V(cx+cos(a)*r,top,cz+sin(a)*r)
            local p2=V(cx+cos(b)*r,top,cz+sin(b)*r)
            quad(m,"Basalt sea column",p1,p2,p2-V(0,13,0),p1-V(0,13,0),({"62717A","728087","8A8987"})[k%3+1],M.Slate)
            tri(m,"Column cap",p1,p2,V(cx,top+.30,cz),"9C9790",M.Slate)
        end
    end
    -- Path stones lead the actor to the signal fire at the end of the headland.
    for i=0,18 do local u=i/18;local x=-9+15*u+.9*sin(u*pi*2);local z=24-40*u
        ell(m,"Worn chalk step",V(x,1.23,z),V(3.95+.4*sin(i),.35,1.72),"C2AB87",M.Sandstone,A(0,-.31+.11*sin(i),0))
    end
    for i=0,7 do local x=-16+i*1.45;local z=15-i*2.75;local p=V(x,1,z)
        tube(m,"Weathered fence post",p,p+V(.12,2.9,0),.23,"7C6651",M.Wood,true)
        if i<7 then for _,h in {1.26,2.13} do bar(m,"Fence rail",p+V(0,h,0),p+V(1.45,h+.09,-2.75),.19,.26,"A18B69",M.Wood) end end
    end
    -- A windswept tree, with an asymmetrical crown reaching towards the sea.
    local foot=V(-14,1,6);local elbow=V(-15.8,6.6,5);local fork=V(-13.6,10,3)
    tube(m,"Wind oak bole",foot,elbow,1.25,"6E5949",M.Wood,true)
    tube(m,"Twisted fork",elbow,fork,.91,"795E49",M.Wood,true)
    ell(m,"Knotted elbow",elbow,V(2.5,2.5,2.5),"6E5949",M.Wood)
    ell(m,"Fork crown",fork,V(1.87,1.87,1.87),"795E49",M.Wood)
    for i=1,13 do
        local endp=fork+V(rng:NextNumber(-1,7),rng:NextNumber(.2,3.8),rng:NextNumber(-5,4))
        tube(m,"Wind-pruned limb",fork,endp,.29,"745B43",M.Wood)
        ell(m,"Oak leaf mass",endp,V(5.4,2.2,3.5),({"768345","84954C","A4AD62","627B48"})[i%4+1],M.Grass,A(0,i*.73,-.15))
    end
    local bx,bz=6.6,-18
    for i=0,2 do tube(m,"Beacon cairn",V(bx,1.17+i*.43,bz),V(bx,1.6+i*.43,bz),2.05-i*.31,"8B8076",M.Slate,true) end
    for i=0,5 do local a=i*pi/3;bar(m,"Beacon brazier",V(bx+.79*cos(a),2.36,bz+.79*sin(a)),V(bx+1.54*cos(a),4.07,bz+1.54*sin(a)),.21,.26,"493F43",M.Metal) end
    tube(m,"Fire bowl",V(bx,2.7,bz),V(bx,3.25,bz),1.1,"574B4B",M.Metal)
    for i=1,5 do local a=i*2.4;ell(m,"Signal flame",V(bx+.41*cos(a),3.8+i%2*.34,bz+.39*sin(a)),V(.66,2.2,.65),i%2==0 and "FFBC46" or "FF813C",M.Neon,A(.13*sin(a),0,.19*cos(a))) end
    for k=0,7 do local a=k*pi/4;local b=a+pi/4
        bar(m,"Forged basket rim",V(bx+1.54*cos(a),4.07,bz+1.54*sin(a)),V(bx+1.54*cos(b),4.07,bz+1.54*sin(b)),.22,.2,"5C4A46",M.Metal)
    end
    for i=1,4 do
        local a=i*pi/2;local p=V(bx+.65*cos(a),3.49,bz+.65*sin(a))
        tri(m,"Windblown flame",p-V(.39,0,0),p+V(.39,0,.18),p+V(.8,1.48+.27*i,-.34),i%2==0 and "FF8F42" or "FFD16A",M.Neon)
    end
    for i=1,4 do
        local p=V(-10+i*5,7.2+1.1*sin(i*1.6),-32-i%2*4);local w=1.2+i%2*.43
        for _,d in {-1,1} do
            tri(m,"Gull wing",p,p+V(d*w,.37,.18),p+V(d*w*.57,.07,.37),"F1EBD9")
            tri(m,"Gull wingtips",p+V(d*w,.37,.18),p+V(d*w*1.37,.03,.36),p+V(d*w*.73,.17,.29),"868D8F")
        end
    end
    local post=V(12,1,-9);tube(m,"Signal pole",post,post+V(0,11,0),.21,"795C44",M.Wood,true)
    quad(m,"Signal pennon",post+V(0,10.3,0),post+V(3.4,10.05,0),post+V(2.8,7.9,-.3),post+V(0,7.5,0),"B9514D",M.Fabric)
    tri(m,"Split pennon",post+V(3.4,10.05,0),post+V(5.85,9.5,-.4),post+V(2.8,8.95,-.2),"E0AB65",M.Fabric)
    for i=1,58 do
        local x,z=rng:NextNumber(-23,19),rng:NextNumber(-7,24)
        if math.abs(x-(-9+(24-z)*.37))>2.8 then
            local y=1.29;local h=rng:NextNumber(.42,1.15)
            for k=-1,1 do tri(m,"Coastal grass",V(x-.11+k*.15,y,z),V(x+.14+k*.15,y,z+.03),V(x+.48+k*.27,y+h*(1-.16*math.abs(k)),z-.12),"87954F",M.Grass) end
            if i%3==0 then ell(m,"Sea thrift",V(x+.27,y+h*.8,z),V(.43,.34,.39),"D69BA4") end
        end
    end
    for i=1,8 do local x=-38+i*10;local z=-42-i%3*8
        local base=V(x,-19.1,z);local h=4+i%4*3
        for k=0,4 do local a=k*2*pi/5;local b=a+2*pi/5
            tri(m,"Sea stack",base+V(4*sin(a),0,4*cos(a)),base+V(4*sin(b),0,4*cos(b)),base+V(1.2,h,0),k%2==0 and "74818B" or "8F9698",M.Slate)
        end
        ell(m,"Foam collar",base+V(0,.06,0),V(11,.17,8),"BFD9CE")
    end
    -- The old fog bell sits beside the path on a stepped apron, with room to pass under it.
    local x,z=-6.2,-8.9
    for i=0,2 do box(m,"Bell-house apron",x,1.22+i*.25,z,8.2-i*.58,.36,5.3-i*.46,i%2==0 and "AC9B85" or "BFB198",M.Limestone,true) end
    for _,s in {-1,1} do
        local bx=x+s*2.75
        for j=0,4 do box(m,"Salt-eaten pillar",bx,2.55+j*1.23,z,1.37+(j%2)*.14,1.17,1.92,j%2==0 and "A49B8F" or "BBB09B",M.Limestone,true) end
        box(m,"Impost stone",bx,7.98,z,2.06,.53,2.45,"C1B29A",M.Limestone,true)
        for k=0,4 do
            local a=k*pi/10;local b=(k+1)*pi/10
            bar(m,"Bell arch voussoir",V(x+s*2.75*cos(a),8.10+2.68*sin(a),z),V(x+s*2.75*cos(b),8.10+2.68*sin(b),z),2.00,.96,k%2==0 and "9F9383" or "BEB09D",M.Sandstone,true)
        end
        for j=0,2 do
            local p=V(bx+s*.78,2.14+j*1.03,z+.58)
            ell(m,"Crust lichen",p,V(.3,.44,.75),"9CA476",M.Grass)
        end
    end
    tube(m,"Bell axle",V(x-2.67,7.98,z),V(x+2.67,7.98,z),.25,"625545",M.Wood)
    box(m,"Oak headstock",x,7.79,z,2.16,.61,.83,"826043",M.Wood)
    profile(m,"Cast bronze bell",V(x,4.79,z),{{0,1.35},{.21,1.40},{.40,1.17},{.84,.94},{1.67,.72},{2.03,.62},{2.29,.28}},{"897253","A98A56","809486","806C51"},M.Metal,12)
    loop(m,"Bell lip",C(x,4.85,z)*A(pi/2,0,0),1.37,1.37,.16,"B19B68",M.Metal,18)
    tube(m,"Clapper rod",V(x,6.18,z),V(x,4.45,z),.09,"514D49",M.Metal)
    ell(m,"Clapper",V(x,4.37,z),V(.45,.53,.45),"594D44",M.Metal)
    rope(m,"Weathered pull",{V(x+1.9,8,z),V(x+2.0,6.4,z+.22),V(x+1.75,4.36,z+.1),V(x+1.92,3.47,z+.38)},.081,"AB9069")
    sign(m,"GULLWATCH",C(x,2.23,z+2.39)*A(0,pi,0),4.12,.75,"536B62","EBDBA9")
    local post2=V(12,1,-9)
    for j=0,2 do local y=8.15+j*.54
        local a=post2+V(.16,y,0);local b=post2+V(2.75,y+.04,-.19)
        bar(m,"Signal flag braid",a,b,.11,.10,j==1 and "F2D78C" or "BA6D51",M.Fabric)
    end
    -- A sea arch is assembled around a real opening; foam follows the bases of its piers.
    local archX,archZ=17.5,-26.2
    for _,s in {-1,1} do
        local foot=V(archX+s*5.15,-19.0,archZ)
        for k=0,2 do
            box(m,"Wave-carved stack",foot.X+s*.25*k,foot.Y+1.75+3.0*k,foot.Z,3.4-k*.35,3.9,5.4-k*.39,k%2==0 and "74818C" or "909397",M.Slate,true,A(.09*s,.13*s,-.05*s))
        end
        for k=0,5 do local a=k*pi/12;local b=(k+1)*pi/12
            bar(m,"Undercut stone span",V(archX+s*5.18*cos(a),-10.68+4.16*sin(a),archZ),V(archX+s*5.18*cos(b),-10.68+4.16*sin(b),archZ),4.95,2.04,k%3==0 and "B2A38F" or "8E8D87",M.Slate,true)
        end
        for j=1,3 do
            for k=0,5 do local a=k*.43+j*.16;local b=a+.33
                local function surf(a) return foot+V(cos(a)*(2.2+j*.65),.12+j*.018,sin(a)*(3.1+j*.78)) end
                bar(m,"Breaking foam",surf(a),surf(b),.12+j*.04,.066,j==1 and "F3E9D2" or "AECEC6")
            end
        end
    end
    for i=1,13 do
        local x2,z2=-14+(i%5)*1.1+rng:NextNumber(-.65,.65),-3+(i%4)*2.1
        for j=0,4 do local a=j*2.4;local stem=V(x2+cos(a)*.37,1.18,z2+sin(a)*.44);local tip=stem+V(.19,.9+(j%3)*.17,-.18)
            tube(m,"Thrift stalk",stem,tip,.035,"627851")
            for k=0,2 do ell(m,"Sea thrift blossom",tip+V(.15*cos(k*2.1),.03,.15*sin(k*2.1)),V(.26,.20,.25),({"D8A5AE","E4B7B6","B7869D"})[k+1]) end
        end
    end
end
return constructor("Gullwatch Headland",build,{
    {"The headland",V(36,11,-47),V(2,-1.2,-10),49},
    {"The signal bell",V(-19.6,6.3,3.9),V(-5.5,6.2,-10.2),48},
    {"Above the breakers",V(32,-10,-45),V(13,-8.1,-23),48}
},{ClockTime=15.6,Brightness=2.65,Ambient=Color3.fromHex("8A91A1"),OutdoorAmbient=Color3.fromHex("B8C5C2"),ExposureCompensation=-.04})
end

local function makeThroneRoom()
local function build(m,rng)
    local stone,pale,shadow="9FA2AE","C3BBAF","686F82"
    local red,darkRed,gold,metal="983F52","582F46","D5AF65","8A683D"
    box(m,"Hall foundation",0,-.52,0,37,1.04,55,"757780",M.Slate,true)
    for i=-4,4 do for j=-6,6 do
        box(m,"Honed flagstone",i*4,.018,j*4,3.95,.11,3.95,({"9B96A0","AAA3A3","A6A1AA"})[1+(i+j)%3],M.Marble,true)
    end end
    box(m,"Runner braid",0,.13,5,5.95,.13,41,gold,M.Fabric)
    box(m,"Velvet runner",0,.22,5,5.51,.09,41,red,M.Fabric)
    for j=-2,6 do box(m,"Woven lozenge",0,.279,j*3.4,.72,.023,.72,"BA7764",M.Fabric,A(0,pi/4,0)) end
    for _,s in {-1,1} do
        box(m,"Buttressed side wall",s*18,8,-.4,1,16.2,54,shadow,M.Slate,true)
        box(m,"Wainscot",s*17.5,2.5,-.4,.8,5,53,"817E8A",M.Slate,true)
        box(m,"Chair rail",s*17,5,-.4,.8,.42,53,pale)
    end
    for _,s in {-1,1} do
        quad(m,"Vault soffit",V(s*18,15.6,-26),V(s*18,15.6,26),V(s*10,20.8,26),V(s*10,20.8,-26),"687792",M.Concrete)
        quad(m,"Painted ceiling",V(s*10,20.8,-26),V(s*10,20.8,26),V(0,24.8,26),V(0,24.8,-26),"596781",M.Concrete)
    end
    box(m,"Entrance wall",0,10,26,37,20,1,shadow,M.Limestone,true)
    tri(m,"Portal gable",V(-14,19.9,25.9),V(14,19.9,25.9),V(0,25.15,25.9),shadow,M.Limestone)
    for _,sx in {-1,1} do
        box(m,"Door gonfalon",sx*8.4,10.25,25.30,2.55,8.6,.2,red,M.Fabric)
        tri(m,"Gonfalon tip",V(sx*8.4-1.28,6,25.3),V(sx*8.4+1.28,6,25.3),V(sx*8.4,4.6,25.3),red,M.Fabric)
    end
    box(m,"Portal surround",0,7,25.4,12.6,14,.54,stone,M.Limestone)
    for _,s in {-1,1} do
        box(m,"Carved oak doors",s*2.72,6.1,24.96,5.28,12.2,.49,"704937",M.WoodPlanks,true)
        for j=1,3 do box(m,"Door strap",s*2.72,2+j*2.6,24.65,4.92,.28,.21,metal,M.Metal) end
    end
    for _,z in {-9,12} do
        tube(m,"Chandelier chain",V(0,16.8,z),V(0,23.7,z),.10,metal,M.Metal)
        for k=0,7 do local a=k*pi/4;local b=a+pi/4
            local p=V(2.35*cos(a),16.2,z+2.35*sin(a))
            bar(m,"Chandelier rim",p,V(2.35*cos(b),16.2,z+2.35*sin(b)),.17,.24,gold,M.Metal)
            if k%2==0 then
                bar(m,"Suspension",p,V(0,18,z),.10,.11,metal,M.Metal)
                local candle=ell(m,"Chandelier flame",p+V(0,.5,0),V(.32,.8,.32),"FFDA9F",M.Neon)
                local l=Instance.new("PointLight",candle);l.Range=22;l.Brightness=.45;l.Color=Color3.fromHex("FFD5A1")
            end
        end
    end
    box(m,"Apse",0,12,-26,37,24,1,shadow,M.Slate,true)
    box(m,"Apse inset",0,11,-25.22,13,20,.52,"404A63",M.Slate)
    for _,z in {-19,-7,5,17} do
        for _,s in {-1,1} do
            local x=14.9*s
            box(m,"Plinth",x,.76,z,3.2,1.52,3.2,stone,M.Limestone,true)
            box(m,"Plinth bevel",x,1.58,z,2.8,.36,2.8,pale)
            tube(m,"Column",V(x,1.7,z),V(x,12.9,z),1.04,stone,M.Limestone,true)
            for _,d in {-1,1} do tube(m,"Cluster shaft",V(x+d*.85,1.7,z),V(x+d*.85,12.7,z),.28,pale,M.Marble) end
            box(m,"Capital",x,13,z,2.85,.8,2.7,pale,M.Marble)
            box(m,"Capital band",x,12.48,z,2.5,.25,2.35,gold,M.Metal)
            local curve={V(x,13.2,z),V(13.95*s,15.9,z),V(11.3*s,18.4,z),V(7.6*s,20.25,z),V(3.1*s,21.43,z),V(0,22.8,z)}
            for k=1,#curve-1 do
                bar(m,"Rib vault",curve[k],curve[k+1],1.17,1.18,pale,M.Limestone)
                bar(m,"Rib gilt",curve[k]-V(0,.59,0),curve[k+1]-V(0,.59,0),.28,.23,gold,M.Metal)
            end
            local wx=s*17.26
            for j=0,2 do box(m,"Lancet glass",wx,8.3+j*.23,z-3.65+j*1.21,.2,5.2-j*.25,1.0,({"6292AB","C09091","669C9E"})[j+1],M.Glass) end
            bar(m,"Sconce arm",V(x,6.7,z),V(x-s*1.6,7.3,z),.23,.24,metal,M.Metal)
            lantern(m,V(x-s*1.65,7.96,z),.85)
        end
    end
    for _,s in {-1,1} do
        local x=8.9*s
        box(m,"Banner pole",x,17.2,-25,4.6,.2,.21,gold,M.Metal)
        box(m,"Royal standard",x,11.7,-24.85,3.65,10.7,.18,red,M.Fabric)
        tri(m,"Swallowtail",V(x-1.82,6.4,-24.85),V(x+1.82,6.4,-24.85),V(x,4.4,-24.85),red,M.Fabric)
        for _,offset in {-1,1} do box(m,"Banner piping",x+offset*1.65,11.8,-24.7,.10,10.35,.12,gold) end
        box(m,"Embroidered crest",x,12.5,-24.65,1.48,1.48,.12,gold,M.Metal,A(0,0,pi/4))
    end
    local center=V(0,16.8,-24.8);local petals={"78C2BC","75A2C2","D9B677","C7828F"}
    for i=0,15 do
        local a,b=i*pi/8,(i+1)*pi/8
        local function v(r,angle) return center+V(r*cos(angle),r*sin(angle),0) end
        tri(m,"Rose window glass",center,v(4.53,a),v(4.53,b),petals[i%4+1],M.Neon)
        bar(m,"Stone window rim",v(4.66,a),v(4.66,b),.36,.43,pale,M.Marble)
        bar(m,"Rose leading",center+V(0,0,.15),v(4.45,a)+V(0,0,.15),.13,.13,metal,M.Metal)
        bar(m,"Inner tracery",v(2.05,a)+V(0,0,.22),v(2.05,b)+V(0,0,.22),.21,.18,gold)
    end
    -- A three-tier dais with a shoulder-high carved back and oversized crown finials.
    for i=0,2 do
        local z=-16.8-i*.55
        box(m,"Dais tread",0,.36+i*.57,z,14.4-i*1.6,.68,9.7-i*.85,i%2==0 and pale or stone,M.Limestone,true)
        box(m,"Dais leading edge",0,.40+i*.57,z+4.85-i*.425,14.35-i*1.6,.14,.18,gold,M.Metal)
    end
    local z=-18.5
    box(m,"Throne seat",0,3.55,z,4.2,.72,3.6,metal,M.Wood,true)
    box(m,"Velvet cushion",0,4,z+.08,3.75,.4,3.2,red,M.Fabric,true)
    box(m,"Carved throne back",0,6.15,z-1.56,4.2,6.42,.73,metal,M.Wood,true)
    box(m,"Padded back",0,6.32,z-1.08,3.36,5.52,.34,darkRed,M.Fabric)
    for i=-1,1 do for j=0,3 do ell(m,"Tufting stud",V(i*.83,4.5+j*1.03,z-.86),V(.18,.18,.09),gold,M.Metal) end end
    for _,s in {-1,1} do
        for _,q in {-1,1} do box(m,"Throne leg",s*1.65,2.55,z+q*1.27,.49,1.84,.51,metal,M.Wood,true) end
        box(m,"Gilt upright",s*1.96,6.18,z-1.08,.34,6.5,.44,gold,M.Metal)
        box(m,"Arm rest",s*2.04,4.83,z,.59,.42,3.44,gold,M.Metal,true)
        tube(m,"Arm support",V(s*2.04,3.82,z+1.18),V(s*2.04,4.75,z+1.18),.21,metal)
        ell(m,"Amber finial",V(s*1.96,9.66,z-1.09),V(.78,.94,.79),gold,M.Metal)
    end
    for i=-2,2 do local x=i*.8
        tri(m,"Crown carving",V(x-.52,9.05,z-1.19),V(x+.52,9.05,z-1.19),V(x,10.5-.24*math.abs(i),z-1.19),gold,M.Metal)
    end
    for _,s in {-1,1} do for _,z2 in {-15,-3,9} do
        local x=7.9*s
        tube(m,"Candelabrum foot",V(x,.1,z2),V(x,.45,z2),.85,metal,M.Metal)
        tube(m,"Candelabrum stem",V(x,.45,z2),V(x,4.25,z2),.16,gold,M.Metal)
        for k=-1,1 do
            bar(m,"Candle branch",V(x,3.35,z2),V(x+k*.85,4.26,z2),.18,.18,gold,M.Metal)
            tube(m,"Beeswax candle",V(x+k*.85,4.22,z2),V(x+k*.85,5.06+.27*(1-math.abs(k)),z2),.13,"F2DFC0")
            ell(m,"Candle flame",V(x+k*.85,5.28+.27*(1-math.abs(k)),z2),V(.22,.43,.22),"FFD68A",M.Neon)
        end
    end end
    -- Baldachin: the front swag hangs freely, side curtains are drawn back at actor height.
    local cz=-18.5
    for _,s in {-1,1} do
        for _,zz in {-21.95,-15.9} do
            local x=s*4.56
            box(m,"Canopy foot",x,2.01,zz,.94,.81,.94,"8C6945",M.Wood,true)
            tube(m,"Turned oak post",V(x,2.33,zz),V(x,12.27,zz),.255,"72503D",M.Wood,true)
            for _,yy in {2.78,3.11,7.78,11.75,12.1} do tube(m,"Gilded collar",V(x,yy,zz),V(x,yy+.14,zz),.335,"D7B36B",M.Metal) end
            ell(m,"Carved pomegranate",V(x,12.81,zz),V(.77,.94,.77),"BE904A",M.Metal)
        end
        box(m,"Canopy rail",s*4.57,12.20,cz-.41,.48,.58,6.52,"B99252",M.Metal)
        for j=0,6 do
            local zz=-21.96+j*.88
            local function drape(zoff,y,q)
                local width=.51+1.08*math.abs(y-6.2)/6.1
                return V(s*(4.72-width*q+.20*sin(q*pi*3)),y,zoff+.27*sin(q*pi*3+j*.46))
            end
            local topA,topB=drape(zz,12.04,1),drape(zz+.88,12.04,1)
            local waistA,waistB=drape(zz,6.75,.23),drape(zz+.88,6.75,.23)
            local skirtA,skirtB=drape(zz,2.29,.64),drape(zz+.88,2.29,.64)
            local col=j%2==0 and "85394C" or "A14D5A"
            quad(m,"Brocade folds",topA,topB,waistB,waistA,col,M.Fabric)
            quad(m,"Brocade skirt",waistA,waistB,skirtB,skirtA,col,M.Fabric)
            bar(m,"Curtain tie braid",waistA,waistB,.14,.16,"E0BC73",M.Fabric)
        end
        for j=0,2 do local x=s*(3.74+j*.17)
            tube(m,"Tassel cord",V(x,6.77,-15.91),V(x,6.14-j*.15,-15.88),.036,"E2BE73",M.Fabric)
            ell(m,"Gilt tassel",V(x,5.99-j*.15,-15.87),V(.20,.45,.21),"CB9F50",M.Fabric)
        end
    end
    box(m,"Canopy cornice",0,12.32,-15.91,9.68,.51,.64,"B28B4C",M.Metal)
    box(m,"Silk canopy",0,12.21,-18.8,8.95,.16,5.91,"82384C",M.Fabric)
    for i=0,17 do local a=i/18;local b=(i+1)/18
        local function hem(u) return V(-4.56+9.12*u,11.57-1.10*math.abs(sin(u*2*pi)),-15.70-.17*sin(u*pi)) end
        local pa,pb=hem(a),hem(b)
        quad(m,"Scalloped valance",V(pa.X,12.14,pa.Z),V(pb.X,12.14,pb.Z),pb,pa,i%4<2 and "9D4655" or "AE5562",M.Fabric)
        bar(m,"Gold scallop braid",pa,pb,.14,.16,"DEBC75",M.Fabric)
    end
    -- Lions on the arm rests have swept manes, muzzles and small inlaid eyes.
    for _,s in {-1,1} do
        local p=V(s*2.04,5.12,cz+1.39)
        ell(m,"Lion mane",p,V(.81,1.09,.71),"987542",M.Metal)
        ell(m,"Lion face",p+V(0,.03,.30),V(.68,.76,.64),"D3A75C",M.Metal)
        for _,q in {-1,1} do
            ell(m,"Lion ear",p+V(q*.28,.40,.13),V(.22,.28,.19),"C49956",M.Metal)
            ell(m,"Lion eye",p+V(q*.16,.11,.59),V(.092,.088,.05),"514637")
            ell(m,"Lion muzzle",p+V(q*.10,-.11,.58),V(.25,.22,.18),"E6C986",M.Metal)
        end
    end
    local rose=V(0,16.8,-24.33)
    for i=0,7 do local a=i*pi/4
        local function petal(r,offset)return rose+V(r*cos(a+offset),r*sin(a+offset),0) end
        local p={petal(.62,0),petal(2.45,-.24),petal(3.78,0),petal(2.45,.24)}
        for j=1,4 do bar(m,"Petal tracery",p[j],p[j%4+1],.15,.16,"C4A76B",M.Metal) end
    end
    ell(m,"Rose boss",rose+V(0,0,.16),V(1.25,1.25,.42),"78BAB1",M.Glass)
    for _,s in {-1,1} do
        for _,zz in {-12,0,12} do
            box(m,"Gallery parapet",s*16.7,7.43,zz,.88,.38,8.0,"B6AC9B",M.Limestone)
            box(m,"Gallery handrail",s*16.61,9.18,zz,.51,.22,8.17,"AF925D",M.Metal)
            for j=-3,3 do
                tube(m,"Stone baluster",V(s*16.65,7.6,zz+j*1.02),V(s*16.65,9.08,zz+j*1.02),.12,"C9BDB0",M.Marble)
                ell(m,"Baluster knop",V(s*16.65,8.18,zz+j*1.02),V(.38,.46,.38),"B8AC9B",M.Limestone)
            end
        end
        local x=s*8.9
        for j=0,2 do
            local y=9.45+j*.69
            for _,q in {-1,1} do
                bar(m,"Standard laurel",V(x+q*.15,y,-24.55),V(x+q*(.74+j*.13),y+.56,-24.55),.16,.18,"D6AF6E",M.Fabric)
            end
        end
    end
    for i=0,11 do local a=i*pi/6;local p=V(8.1*cos(a),.12,7+8.1*sin(a))
        if math.abs(p.X)>3.65 then
            part(m,"Marble compass needle",V(.42,.041,2.06),C(p)*A(0,-a+pi/2,0),"C5AD78",M.Marble)
            box(m,"Inlaid cabochon",p.X,.14,p.Z,.48,.07,.48,"577876",M.Marble,A(0,pi/4,0))
        end
    end
end
return constructor("The Marigold Court",build,{
    {"Audience aisle",V(0,7,23),V(0,7.4,-15),48},
    {"At the throne",V(5.85,7.0,-3.8),V(.15,6.95,-18.6),44},
    {"From the dais",V(-1.5,6.5,-13.6),V(.6,6.9,15),52}
},{ClockTime=13.7,Brightness=2.2,Ambient=Color3.fromHex("A098AB"),OutdoorAmbient=Color3.fromHex("BFB4AD"),ExposureCompensation=-.05})
end

local function makeMarketStreet()
local function build(m,rng)
    box(m,"Street bed",0,-.6,0,46,1.2,72,"958D83",M.Cobblestone,true)
    for j=-11,11 do for i=-3,3 do
        box(m,"Coursed paving",i*3.45+j%2*1.72,.035,j*2.75,3.36,.12,2.65,({"B8AA94","AFA291","C2B39B","B5A89A"})[(i+j)%4+1],M.Concrete,true)
    end end
    local stocks={"C7534B","558C80","D39A4C","85789C","56829A","A86373"}
    local function rowHouse(index,cf)
        local h=Instance.new("Model");h.Name=({"Orchard stall","Blue pottery","The baker","Ribbon merchant","Citrus stall","Rose pottery"})[index];h.Parent=m
        local trim="644A40";local cloth=stocks[index];local cream="F0D9AC"
        local height=10+index%3*1.3
        box(h,"Plaster upper storey",0,height/2,1,10.35,height,7.8,index%2==0 and "D4AC8C" or "E0C19A",M.Plaster,true)
        for _,x in {-4.9,0,4.9} do box(h,"Oak frame",x,height/2,-3.02,.34,height,.3,trim,M.Wood) end
        for _,y in {4.5,height-.18} do box(h,"Storey beam",0,y,-3.1,10.35,.36,.33,trim,M.Wood) end
        for _,s in {-1,1} do
            local x=s*2.45
            box(h,"Leaded glass",x,height-2.35,-3.15,2.12,2.64,.20,"4D6877",M.Glass)
            box(h,"Window crosspiece",x,height-2.3,-3.31,2.15,.18,.19,cream)
            box(h,"Window mullion",x,height-2.35,-3.31,.13,2.68,.19,cream)
            box(h,"Window ledge",x,height-3.72,-3.25,2.7,.27,.49,trim,M.Wood)
            box(h,"Clay roof slope",s*2.76,height+1.14,1,6.35,.51,8.75,index%3==0 and "996D62" or "A76250",M.ClayRoofTiles,true,A(0,0,-s*.42))
            bar(h,"Gable rake",V(s*5.59,height-.05,-3.42),V(0,height+2.54,-3.42),.34,.34,trim,M.Wood)
        end
        tri(h,"Gable plaster",V(-5.12,height,-3.05),V(5.12,height,-3.05),V(0,height+2.4,-3.05),"D8B491",M.Plaster)
        box(h,"Chimney",3.5,height+2.21,2,1.3,3.95,1.4,"AF806C",M.Brick)
        box(h,"Chimney cap",3.5,height+4.2,2,1.65,.37,1.72,"765A54")
        -- Each valance drops to a scallop; leave an open selling counter and aisle in front.
        for k=0,7 do
            local x=-4.3+k*1.23;local col=k%2==0 and cloth or cream
            quad(h,"Striped awning",V(x-.615,6.6,-3.1),V(x+.615,6.6,-3.1),V(x+.615,5.03,-7.05),V(x-.615,5.03,-7.05),col,M.Fabric)
            box(h,"Valance",x,4.84,-7.03,1.23,.44,.13,col,M.Fabric)
            ell(h,"Scallop",V(x,4.67,-7.03),V(1.22,.59,.15),col,M.Fabric)
        end
        for _,x in {-4.62,4.62} do tube(h,"Awning post",V(x,0,-6.85),V(x,5.25,-6.85),.13,"77553E",M.Wood,true) end
        box(h,"Market counter",0,1.26,-5.68,8.5,2.5,2.15,"936A4C",M.WoodPlanks,true)
        box(h,"Stall lip",0,2.52,-5.68,8.75,.23,2.32,"BD936C",M.Wood)
        for k=-1,1 do
            local x=k*2.65
            box(h,"Produce tray",x,2.73,-5.71,2.45,.24,1.8,"825A41",M.Wood)
            for a=-1,1 do for b=0,1 do
                local px,pz=x+a*.68,-6.1+b*.79;local y=3.02
                if index==2 or index==6 then
                    ell(h,"Glazed jug",V(px,y+.24,pz),V(.55,.86,.56),({"75AAA5","BF886D","6996A2"})[k+2],M.Glass)
                    tube(h,"Jug neck",V(px,y+.5,pz),V(px,y+.81,pz),.13,"D6BD9E",M.CeramicTiles)
                elseif index==3 then
                    ell(h,"Baked loaf",V(px,y,pz),V(.68,.46,.88),"D29A56",M.SmoothPlastic,A(0,.22,0))
                    bar(h,"Scored crust",V(px-.12,y+.22,pz-.18),V(px+.12,y+.22,pz+.1),.065,.04,"ECCA90")
                elseif index==4 then
                    tube(h,"Ribbon spool",V(px-.27,y,pz),V(px+.27,y,pz),.27,stocks[(a+b+k+6)%6+1],M.Fabric)
                else
                    ell(h,"Orchard fruit",V(px,y,pz),V(.60,.55,.59),({"C35C48","E5AD45","A2AD53"})[k+2])
                    box(h,"Fruit leaf",px+.08,y+.28,pz,.26,.055,.12,"64805A",M.Grass,A(0,.34,.28))
                end
            end end
        end
        bar(h,"Shop sign bracket",V(4.8,7.8,-3.15),V(4.8,7.8,-5.4),.2,.25,trim,M.Metal)
        tube(h,"Sign chain",V(4.8,7.76,-5.2),V(4.8,7.13,-5.2),.055,"665846")
        box(h,"Hanging trade sign",4.8,6.64,-5.2,1.6,1.05,.21,"755540",M.Wood)
        box(h,"Shop emblem",4.8,6.64,-5.33,.61,.61,.12,cream,M.Metal,A(0,0,pi/4))
        local sx,sy,sz=4.8,6.64,-5.42
        if index==1 or index==5 then
            ell(h,"Enamel apple",V(sx,sy,sz),V(.51,.51,.12),"BF573F")
            box(h,"Apple leaf",sx+.12,sy+.26,sz,.24,.13,.08,"608456",M.SmoothPlastic,A(0,0,.36))
        elseif index==2 or index==6 then
            ell(h,"Enamel jug",V(sx,sy-.05,sz),V(.45,.50,.12),"477F89")
            box(h,"Jug lip",sx,sy+.2,sz,.23,.15,.10,"477F89")
        else
            ell(h,"Trade medallion",V(sx,sy,sz),V(.52,.32,.10),cloth)
        end
        for _,xx in {-2.6,2.6} do
            box(h,"Stock shelf",xx,3.85,-3.43,3.5,.16,.74,"866047",M.Wood)
            for j=-1,1 do ell(h,"Store jars",V(xx+j*.71,4.29,-3.49),V(.49,.76,.48),({"B77959","AC9072","708D86"})[2+j]) end
        end
        local names={"PIP & PIPPIN","TIDEGLASS","DAWN LOAVES","RIBBON HOUSE","SUN ORCHARD","ROSE & CLAY"}
        sign(h,names[index],C(0,5.98,-4.18),5.47,.69,"62473B","F7DCA6")
        -- Flower boxes, shutter hinges and projecting brackets differentiate the upper storeys.
        for _,xs in {-2.44,2.44} do
            box(h,"Balcony box",xs,height-3.59,-3.68,2.35,.53,.76,"956A4C",M.Wood)
            for j=-2,2 do
                local p=V(xs+j*.42,height-3.28+(j%2)*.13,-3.72)
                ell(h,"Herb leaf",p,V(.43,.43,.35),"6E885C",M.Grass,A(0,j*.5,.28))
                ell(h,"Window bloom",p+V(.05,.23,0),V(.29,.23,.29),index%2==0 and "D394A1" or "E2AD70")
            end
            for _,q in {-1,1} do
                box(h,"Painted shutter",xs+q*1.32,height-2.36,-3.20,.52,2.42,.19,cloth,M.WoodPlanks)
                for _,dy in {-.69,.69} do box(h,"Shutter hinge",xs+q*1.32,height-2.36+dy,-3.34,.48,.095,.08,"575052",M.Metal) end
            end
        end
        for j=-3,3 do
            local x2=j*1.13
            tube(h,"Valance tassel",V(x2,4.53,-7.04),V(x2,4.29,-7.04),.032,"D6B482",M.Fabric)
            ell(h,"Knotted tassel",V(x2,4.27,-7.04),V(.13,.23,.13),cream,M.Fabric)
        end
        if index==1 or index==5 then
            for j=0,5 do
                local x2=-3.15+j*.78;local y=4.62+sin(j)*.20
                tube(h,"Herbal twine",V(x2,5.32,-4.14),V(x2,y,-4.14),.026,"947A51",M.Fabric)
                for k=0,3 do ell(h,"Drying pepper",V(x2+(k%2-.5)*.18,y-k*.13,-4.17),V(.17,.36,.15),k%2==0 and "AB493D" or "D57C4F",M.SmoothPlastic,A(0,0,.32*k-.45)) end
            end
        elseif index==3 then
            for j=0,3 do
                local p=V(-3.0+j*1.75,4.74,-3.91)
                loop(h,"Baker's twisted ring",C(p),.32,.36,.15,"C18B55",M.SmoothPlastic,10)
                tube(h,"Baker's hook",p+V(0,.37,0),p+V(0,.69,0),.036,"796452",M.Metal)
            end
        elseif index==4 then
            for j=0,5 do box(h,"Fabric bolt",-.98+j*.39,3.49,-5.64,.32,1.70,.39,stocks[(j+2)%6+1],M.Fabric,A(0,0,.15-j*.041)) end
        else
            for j=-1,1 do
                loop(h,"Glazed jug handle",C(j*2.65+.27,3.39,-6.12),.18,.23,.08,"B69672",M.Glass,9)
            end
        end
        h.WorldPivot=C();h:PivotTo(cf)
    end
    for j=0,2 do for _,s in {-1,1} do rowHouse(j*2+(s==1 and 2 or 1),C(s*13.1,0,13-j*14)*A(0,s*pi/2,0)) end end
    -- Painted wooden townsfolk at the stalls; the central walking lane stays clear for the cast.
    local function shopper(x,z,yaw,coat,skin,hat,lift)
        local h=Instance.new("Model");h.Name="Market regular";h.Parent=m
        for _,s in {-1,1} do
            box(h,"Boot",s*.32,.31,-.10,.52,.62,.82,"504641",M.Leather)
            box(h,"Trouser",s*.32,.97,0,.5,1,.54,"514F57",M.Fabric)
        end
        box(h,"Tunic",0,2.05,0,1.44,1.55,.83,coat,M.Fabric)
        box(h,"Belt",0,1.66,0,1.48,.19,.86,"70533E",M.Leather)
        box(h,"Clasp",0,1.66,-.46,.23,.21,.1,"D8B768",M.Metal)
        ell(h,"Face",V(0,3.22,0),V(1.08,1.13,1.03),skin)
        for _,s in {-1,1} do ell(h,"Eye",V(s*.19,3.26,-.48),V(.086,.13,.05),"3E3038") end
        tube(h,"Hat brim",V(0,3.58,0),V(0,3.73,0),.8,hat,M.Fabric)
        ell(h,"Hat crown",V(0,3.75,.08),V(1.13,.71,1.1),hat,M.Fabric)
        for _,s in {-1,1} do local a=V(s*.78,2.61,0);local b=V(s*1.03,2.05,-.11);local c=V(s*1.12,1.67+(s==1 and lift or 0),s==1 and -.58 or -.14)
            bar(h,"Sleeve",a,b,.44,.46,coat,M.Fabric);bar(h,"Cuff",b,c,.37,.4,coat,M.Fabric);ell(h,"Hand",c,V(.39,.45,.4),skin)
        end
        local hair=skin=="82553D" and "342E32" or (lift>.7 and "694839" or "84634E")
        ell(h,"Hair at nape",V(0,3.27,.23),V(1.09,.76,.65),hair)
        for _,ss in {-1,1} do
            ell(h,"Ear",V(ss*.50,3.18,-.02),V(.19,.26,.17),skin)
            box(h,"Brow",ss*.19,3.39,-.463,.17,.051,.046,hair,M.SmoothPlastic,A(0,0,ss*.15))
        end
        box(h,"Smile",0,3.07,-.48,.16,.045,.055,"804E45",M.SmoothPlastic,A(0,0,.11))
        local apron=math.abs(x)>8
        box(h,apron and "Vendor apron" or "Vest",0,2.13,-.442,apron and .94 or .72,apron and 1.21 or 1.06,.09,apron and "DCCDAA" or "8C6B56",M.Fabric)
        for _,ss in {-1,1} do bar(h,"Crossed straps",V(ss*.42,2.74,-.47),V(ss*.22,2.24,-.49),.09,.095,"735746",M.Leather) end
        if apron then box(h,"Apron pocket",0,1.98,-.51,.42,.28,.06,"B9AB8C",M.Fabric)
        else ell(h,"Belt purse",V(.51,1.59,-.39),V(.40,.47,.29),"8B633F",M.Leather) end
        h.WorldPivot=C();h:PivotTo(C(x,math.abs(x)>8 and .92 or .13,z)*A(0,yaw,0))
    end
    shopper(-4.4,9,1.5,"6B8A77","B98260","C19667",.86)
    shopper(4.3,-2,-1.5,"926873","DEAC85","A18169",.55)
    shopper(-4.45,-11,1.3,"6B7F9A","98694C","B78468",.85)
    shopper(3.9,14,-1.1,"A67F54","CE9770","718E88",.46)
    shopper(-8.65,12.8,-1.53,"985548","AA795A","B88E58",.66)
    shopper(8.65,-1.3,1.55,"668C94","D3A27E","9D7466",.83)
    shopper(-8.68,-14.8,-1.53,"727B9F","82553D","B99274",.48)
    -- The road continues past the arch into an overlapping row of tiled roofs.
    box(m,"Beyond the gate",0,-.4,-43,32,.8,27,"B3A58E",M.Cobblestone,true)
    for j=-2,2 do
        local x=j*6.6;local z=-45+2.2*sin(j);local height=7+(j+2)%3*1.45
        box(m,"Distant plaster house",x,height/2,z,6.57,height,5,j%2==0 and "CAA68E" or "D8BB96",M.Plaster)
        for _,d in {-1,1} do
            box(m,"Tiled roof",x+d*1.77,height+.72,z,3.94,.36,5.57,"9A6A58",M.ClayRoofTiles,false,A(0,0,-d*.41))
            box(m,"Shutter",x+d*1.58,height-2,z+2.57,1.34,1.81,.19,"678181",M.Wood)
        end
    end
    for j=0,3 do flag(m,V(-9.7,9.6+j%2,18-j*12),V(9.7,9.9,14-j*12),2.05,stocks,11) end
    for _,s in {-1,1} do
        box(m,"Gate pier",s*7.5,6.5,-28,5.3,13,4.2,"A09486",M.Sandstone,true)
        for k=0,5 do
            local a=k*pi/12;local b=(k+1)*pi/12
            bar(m,"Gateway voussoir",V(s*5*cos(a),9+5*sin(a),-28),V(s*5*cos(b),9+5*sin(b),-28),1.1,1.17,k%2==0 and "C8B79A" or "B7A58E",M.Sandstone,true)
        end
        box(m,"Gate cap",s*7.5,13.3,-28,5.8,.68,4.7,"986F5B",M.ClayRoofTiles)
        lantern(m,V(s*6.5,6.8,-25.7),.86)
    end
    box(m,"Market square",0,-.45,42,35,.9,20,"AA9D89",M.Cobblestone,true)
    tube(m,"Fountain plinth",V(0,.1,40),V(0,.6,40),3.6,"9F9B93",M.Limestone,true)
    tube(m,"Water basin",V(0,.61,40),V(0,.82,40),3.17,"83B6B2",M.Glass)
    tube(m,"Fountain column",V(0,.68,40),V(0,4.65,40),.56,"ACA694",M.Limestone)
    tube(m,"Upper basin",V(0,3.66,40),V(0,4.14,40),1.74,"C2BCAD",M.Limestone)
    ell(m,"Finial",V(0,4.94,40),V(.91,.91,.91),"C9AE76",M.Metal)
    for j=-2,2 do
        local x=j*7.65
        box(m,"Town square frontage",x,5.2,52,7.58,10.4,5,"C6AE96",M.Plaster)
        box(m,"Terracotta cornice",x,10.6,52,7.86,.65,5.6,"996C5C",M.ClayRoofTiles)
        for _,s in {-1,1} do box(m,"Square window",x+s*1.93,7.4,49.43,1.57,2.14,.16,"708C91",M.Glass) end
    end
    crate(m,-6.8,.1,19,1.65);barrel(m,6.6,.13,21,1);barrel(m,-5.8,.12,-18,.77)
    -- A hand barrow, tilted onto its feet, and goods from the first morning delivery.
    local cart=Instance.new("Model",m);cart.Name="Flower and flour barrow"
    box(cart,"Barrow bed",0,1.30,0,2.46,.32,3.77,"996E4F",M.Wood,true)
    for _,ss in {-1,1} do
        box(cart,"Slatted side",ss*1.19,1.75,0,.16,.78,3.67,"B98A64",M.Wood,true)
        bar(cart,"Barrow handles",V(ss*.88,1.2,1.5),V(ss*.88,1.8,3.79),.17,.21,"856043",M.Wood)
        local cf=C(ss*1.41,1.03,-.23)*A(0,pi/2,0)
        loop(cart,"Iron tyre",cf,.97,.97,.17,"5C5553",M.Metal,16)
        loop(cart,"Wheel felly",cf,.84,.84,.18,"B38A65",M.Wood,12)
        for k=0,7 do local a=k*pi/4;bar(cart,"Wheel spoke",cf.Position,cf:PointToWorldSpace(V(.82*cos(a),.82*sin(a),0)),.09,.11,"A57B55",M.Wood) end
    end
    ell(cart,"Flour sack",V(-.48,2.05,.65),V(1.22,1.32,1.22),"D3B894",M.Fabric,A(.16,0,.08))
    ell(cart,"Tied sack neck",V(-.47,2.82,.59),V(.43,.34,.48),"BD9E79",M.Fabric)
    for k=1,12 do
        local a=k*2.4;local p=V(.40+.46*cos(a),2.63+.31*sin(a*1.4),-.68+.48*sin(a))
        tube(cart,"Flower stem",p-V(.11,.94,.05),p,.029,"748556")
        for j=0,3 do ell(cart,"Dahlia petal",p+V(.14*cos(j*pi/2),.03,.14*sin(j*pi/2)),V(.25,.19,.25),k%2==0 and "C7818D" or "D8A66D") end
        ell(cart,"Dahlia centre",p+V(0,.11,0),V(.14,.1,.14),"E6BE68")
    end
    cart.WorldPivot=C();cart:PivotTo(C(3.22,.17,5.75)*A(0,-.31,0))
    local xx,zz=2,-45
    box(m,"Clock tower",xx,9.1,zz,5.6,18.2,5.1,"BDA58C",M.Plaster,true)
    for _,yy in {8.9,13.2,17.9} do box(m,"Clock cornice",xx,yy,zz,6.02,.37,5.55,"856955",M.Wood) end
    local dial=C(xx,15.5,zz+2.74)
    tube(m,"Clock face",dial.Position-V(0,0,.10),dial.Position+V(0,0,.08),1.67,"D4C5A5",M.Limestone)
    loop(m,"Clock bezel",dial*C(0,0,.12),1.66,1.66,.15,"A28451",M.Metal,20)
    for i=0,11 do local a=i*pi/6;local p=dial.Position+V(cos(a)*1.40,sin(a)*1.40,.20)
        bar(m,"Hour marker",p,p-V(cos(a)*.19,sin(a)*.19,0),.075,.10,"62574A",M.Metal) end
    bar(m,"Minute hand",dial.Position+V(0,0,.25),dial.Position+V(-.64,.99,.25),.11,.14,"4C5552",M.Metal)
    bar(m,"Hour hand",dial.Position+V(0,0,.27),dial.Position+V(.65,.32,.27),.13,.17,"4C5552",M.Metal)
    for k=0,3 do local a=pi/4+k*pi/2;local b=a+pi/2
        tri(m,"Copper clock roof",V(xx+4.55*cos(a),18.25,zz+4.55*sin(a)),V(xx+4.55*cos(b),18.25,zz+4.55*sin(b)),V(xx,22.7,zz),k%2==0 and "59837C" or "739289",M.Metal)
    end
    -- Orchard terraces and a ridge of roofs carry the eyeline beyond the gate.
    for i=-4,4 do
        local zz=-68+3.1*cos(i*1.13);local xx=i*11.7
        ell(m,"Far orchard hill",V(xx,-1.9,zz),V(29,10+i%3*2.7,26),i%2==0 and "879482" or "93A08D",M.Grass)
        if i%2==0 then
            for j=1,3 do local px=xx-3+j*2.7;local pz=zz+2.7*sin(j)
                tube(m,"Orchard trunk",V(px,2.9,pz),V(px,6.1,pz),.38,"77614F",M.Wood)
                ell(m,"Orchard crown",V(px,7.1,pz),V(4.35,3.75,4.51),"789075",M.Grass)
            end
        end
    end
end
return constructor("Saffron Row",build,{
    {"Market procession",V(-.8,5.3,25),V(.8,4.1,-9),57},
    {"At the fruit stall",V(2,4.5,18),V(-6.25,3.55,12.4),53},
    {"The clock above the stalls",V(8.3,17.9,8.6),V(.35,8.6,-13),56}
},{ClockTime=10.35,Brightness=2.8,Ambient=Color3.fromHex("A49496"),OutdoorAmbient=Color3.fromHex("C7BFAF"),ExposureCompensation=-.09})
end

local function makeDarkForestEdge()
local function build(m,rng)
    box(m,"Forest earth",0,-.71,0,91,1.42,85,"414E47",M.Ground,true)
    local path={{-4,28,6.8},{-2.3,19,5.6},{1.1,11,4.65},{2,4,4.15},{.5,-3,3.9},{-1.3,-9,3.65},{-.1,-17,3.25},{2,-28,2.9},{1,-39,2.5}}
    for i=1,#path-1 do
        local a,b=path[i],path[i+1]
        quad(m,"Moss road",V(a[1]-a[3],.09,a[2]),V(a[1]+a[3],.09,a[2]),V(b[1]+b[3],.09,b[2]),V(b[1]-b[3],.09,b[2]),i%2==0 and "788076" or "737C72",M.Ground,true)
        for k=-1,1,2 do
            local x,z=a[1]+k*(a[3]+.6),a[2]
            ell(m,"Moss cushion",V(x,.28,z),V(3.8,.96,2.8),"566F54",M.Grass,A(0,i*.73,0))
        end
    end
    -- Gnarled gate oaks make a proscenium around the blue archway.
    local function oak(x,z,h,s,angle)
        local base=V(x,.1,z);local knee=base+V(-s*1.15,h*.32,.75)
        local fork=base+V(s*.65,h*.62,-.9)
        tube(m,"Elder trunk",base,knee,h*.090,"554E49",M.Wood,true)
        tube(m,"Crooked bole",knee,fork,h*.077,"604F49",M.Wood,true)
        ell(m,"Burled elbow",knee,V(h*.18,h*.18,h*.18),"584E47",M.Wood)
        ell(m,"Knotted fork",fork,V(h*.16,h*.16,h*.16),"5B4C44",M.Wood)
        for k=0,6 do
            local a=angle+k*2*pi/7;local outward=V(cos(a),0,sin(a))
            local b=base+outward*(2.8+h*.10);local p=base+outward*h*.079
            tri(m,"Buttress root",base+V(0,h*.29,0)+outward*.49,b+V(0,.04,0),p+V(-outward.Z*.59,0,outward.X*.59),"66594D",M.Wood)
            bar(m,"Bark ridge",base+outward*h*.085+V(0,.6,0),knee+outward*h*.082,.17,.21,k%2==0 and "766357" or "493F3B",M.Wood)
        end
        for i=1,5 do
            local a=i*2.38+angle
            local mid=fork+V(h*.21*cos(a),h*(.15+.018*(i%2)),h*.17*sin(a))
            local tip=mid+V(h*.17*cos(a),h*.16,h*.16*sin(a))
            tube(m,"Spreading limb",fork,mid,h*.037,"554B47",M.Wood)
            tube(m,"Twisted twig",mid,tip,h*.023,"67564E",M.Wood)
            ell(m,"Canopy",tip,V(h*.49,h*.23,h*.43),({"304D4A","3C5B52","456757","375750","486859"})[i],M.Grass,A(0,a,.16*s))
            if i%2==0 then
                for j=1,3 do
                    local start=mid+V(j*.4,.3,j*.22)
                    bar(m,"Hanging moss",start,start+V(.26,-h*.16-j*.39,.2),.13,.24,"657A59",M.Grass)
                end
            end
        end
    end
    oak(-10,8,17.8,1,.1);oak(12,5,19.2,-1,.7);oak(-12,-10,15.4,1,1.4);oak(13,-14,16.8,-1,2.4)
    for i=1,46 do
        local s=i%2==0 and 1 or -1
        local x=s*rng:NextNumber(11.5,40);local z=rng:NextNumber(-39,23)
        local h=rng:NextNumber(9.8,21)
        pine(m,x,0,z,h,i%3==0 and {"534D45","33594F","45695B","3D6256"} or {"544B44","2E4C4C","3A5A54","42675B"})
    end
    for i=0,31 do
        local a=i*pi/16;local b=(i+1)*pi/16;local r=46
        local a1=V(r*cos(a),-.65,r*sin(a));local b1=V(r*cos(b),-.65,r*sin(b))
        local a2=a1+V(0,4.6+2.2*sin(a*4),0);local b2=b1+V(0,4.6+2.2*sin(b*4),0)
        quad(m,"Distant wooded ridge",a1,b1,b2,a2,i%2==0 and "2C4344" or "314B48",M.Grass)
    end
    for i=-3,3 do pine(m,i*5.4,-.1,-35-i%2*4,14+i%3*2,{"514944","334A4B","3D5552","45605B"}) end
    -- Two battered jambs and a crown of individually jointed arch stones.
    local z=-10.4
    for _,s in {-1,1} do
        for j=0,3 do box(m,"Gate jamb",s*4.05,.78+j*1.48,z,1.73,1.41,2.55,j%2==0 and "72817D" or "86908C",M.Slate,true,A(0,s*.025,0)) end
        box(m,"Gate impost",s*4.04,6.13,z,2.12,.48,2.87,"92A091",M.Slate,true)
        for k=0,5 do
            local a=k*pi/12;local b=(k+1)*pi/12
            local v1=V(s*4.05*cos(a),6.23+4.15*sin(a),z)
            local v2=V(s*4.05*cos(b),6.23+4.15*sin(b),z)
            bar(m,"Arch ring",v1,v2,2.52,1.28,(k+s)%3==0 and "8A968A" or "728182",M.Slate,true)
        end
        local x=s*4.04
        for j=0,2 do box(m,"Weathered rune",x,2.9+j*.54,z+1.31,.12,.41,.07,"87CABB",M.Neon,A(0,0,(j%2==0 and .53 or -.53)*s)) end
        for k=1,3 do box(m,"Tumbled wall",s*(5.5+k*1.45),.55+(3-k)*.17,z-k*.22,1.6,1.28+(3-k)*.4,2.4,"66756E",M.Slate,true,A(.04*k,.12*k,.04*s)) end
        local p=V(s*5.8,0,-5.6)
        box(m,"Way lantern plinth",p.X,.87,p.Z,1.84,1.74,1.88,"748079",M.Slate,true)
        box(m,"Lichen cap",p.X,1.81,p.Z,2.13,.31,2.15,"81927A",M.Grass)
        lantern(m,p+V(0,2.85,0),1.17,true)
    end
    box(m,"Keystone",0,10.51,z,.97,1.69,2.8,"A3A99A",M.Marble,true,A(0,0,-.05))
    box(m,"Moon lozenge",0,10.52,z+1.46,.57,.57,.13,"A5EBD3",M.Neon,A(0,0,pi/4))
    for i=1,75 do
        local s=i%2==0 and 1 or -1;local x=s*rng:NextNumber(5.6,17);local z2=rng:NextNumber(-23,23)
        local p=V(x,.13,z2);local a=rng:NextNumber()*6.28
        if i%3==0 then
            local rr=rng:NextNumber(.28,.57)
            tube(m,"Mushroom stem",p,p+V(0,rr*1.55,0),rr*.23,"CBD4B2")
            ell(m,"Glowcap",p+V(0,rr*1.55,0),V(rr*2,rr*.83,rr*2),i%2==0 and "7ABAA8" or "9DCBBC",M.Neon)
        else
            for j=-1,1 do local d=V(cos(a+j*.64),0,sin(a+j*.64));local q=p+d*.7+V(0,.55,0);local side=V(-d.Z,0,d.X)*.22
                quad(m,"Fern blade",p,q+side,p+d*1.64+V(0,.99,0),q-side,j==0 and "738B62" or "586F56",M.Grass)
            end
        end
        if i%4==0 then ell(m,"Glowfly",p+V(0,rng:NextNumber(1.2,5.1),0),V(.17,.17,.17),"DFE9A1",M.Neon) end
    end
    local moon=ell(m,"Moon through the canopy",V(2.6,16.8,51),V(5.2,5.2,5.2),"D8DFBD",M.Neon)
    moon.CastShadow=false
    for i=1,15 do
        local x=rng:NextNumber(-3.4,3.4);local z2=rng:NextNumber(-26,21)
        ell(m,"Road stone",V(x,.17,z2),V(rng:NextNumber(.55,1.18),.21,.74),"90958A",M.Slate,A(0,i,0))
    end
    -- A wooden hart above the crossing, caught between the cold gate and warm lanterns.
    local crown=V(0,11.1,-8.91)
    ell(m,"Carved hart mask",crown,V(1.46,1.82,.96),"967954",M.Wood,A(-.12,0,0))
    ell(m,"Long carved muzzle",crown+V(0,-.5,.41),V(.86,1.16,.93),"C9AA77",M.Wood,A(-.3,0,0))
    ell(m,"Velvet nose",crown+V(0,-.84,.82),V(.53,.31,.27),"483F3E",M.Slate)
    box(m,"Moonstone on brow",0,11.34,-8.38,.34,.34,.17,"B8FFEA",M.Neon,A(0,0,pi/4))
    for _,s in {-1,1} do
        ell(m,"Hart ear",crown+V(.88*s,.34,-.13),V(.49,.98,.38),"A38463",M.Wood,A(.1,0,-.86*s))
        ell(m,"Amber eye",crown+V(.49*s,.08,.4),V(.21,.17,.16),"FFD287",M.Neon)
        local a=crown+V(.50*s,.6,-.13)
        for i,p in {V(1.12,1.18,0),V(1.94,1.41,-.11),V(2.72,1.99,-.26),V(3.13,2.86,-.11)} do
            local b=crown+V(p.X*s,p.Y,p.Z)
            tube(m,"Weathered antler",a,b,.24-i*.033,i<=2 and "B6976A" or "DBC69A",M.Wood)
            if i>=2 then
                local q=a:Lerp(b,.4);local knee=q+V(-.18*s,.53,.04)
                tube(m,"Tine",q,knee,.114,"CFB68D",M.Wood)
                tube(m,"Tine point",knee,knee+V(.19*s,.52,-.04),.069,"E1CFA6",M.Wood)
            end
            a=b
        end
        -- Separate leaves follow the ivy rather than forming a solid stripe.
        local p=V(s*3.64,.45,-9.05)
        for i=1,15 do
            local u=i/15
            local q=V(s*(4.0+.38*sin(i*.8)-2.45*math.max(0,(u-.67)*3)),.4+9.52*u,-9+.15*cos(i*.6))
            tube(m,"Ivy runner",p,q,.07,"675A42",M.Wood)
            for _,side in {-1,1} do
                local k=p:Lerp(q,side==1 and .3 or .7);local tip=k+V(.44*side,.17+side*.07,.09)
                quad(m,"Heart-shaped ivy",k,k+V(.17*side,.24,.08),tip,k+V(.26*side,-.1,.12),i%3==0 and "94A465" or "617E52",M.Grass)
            end
            p=q
        end
    end
    local pool=V(7.9,.28,.85)
    ell(m,"Spring-lined hollow",pool,V(6.4,.47,4.36),"526463",M.Slate)
    ell(m,"Blackwater spring",pool+V(0,.23,0),V(5.82,.13,3.83),"315F66",M.Glass)
    for i=1,15 do
        local a=i*pi*2/15;local p=pool+V(3.02*cos(a),.14,2.02*sin(a))
        ell(m,"Spring bank",p,V(.91,.48,.63),i%3==0 and "879778" or "637665",M.Slate,A(0,-a,0))
        if i%3==0 then
            for j=1,3 do local foot=p+V(.16*j,0,.12*j);local head=foot+V(.09*j,.84+j*.23,.04*j)
                tube(m,"Rush",foot,head,.035,"8E986D",M.Grass)
                ell(m,"Reed head",head,V(.12,.38,.12),"AD9262",M.Wood)
            end
        end
    end
    for i=1,6 do
        local a=i*2.4;local p=pool+V(1.65*cos(a),.34,1.19*sin(a))
        ell(m,"Lily pad",p,V(.75,.079,.56),"7F9B70",M.Grass,A(0,a,0))
        if i%2==0 then for j=0,4 do local b=j*pi*2/5
            ell(m,"Night lily petal",p+V(.095*cos(b),.07,.095*sin(b)),V(.22,.10,.15),"E9CAB6",M.SmoothPlastic,A(0,-b,.22))
        end end
    end
    for _,tr in {V(-10,0,8),V(12,0,5),V(-12,0,-10),V(13,0,-14)} do
        for i=1,8 do
            local a=.4+i*.54;local p=tr+V(1.3*cos(a),.91+i*.56,1.3*sin(a))
            ell(m,"Bracket fungus underside",p,V(1.02,.24,.88),"D3BB8B",M.Sandstone,A(.12,a,0))
            ell(m,"Amber bracket cap",p+V(0,.12,0),V(.96,.22,.83),"9E694A",M.Wood,A(.12,a,0))
        end
    end
    for i=1,14 do
        local a=i*2.4;local p=V(-6.9+2.8*cos(a),1.5+.26*(i%6),-6.2+3.1*sin(a))
        ell(m,"Lantern beetle",p,V(.13,.19,.14),"FFDD83",M.Neon)
        if i%5==0 then
            local bead=ell(m,"Warm beetle lantern",p+V(0,.14,0),V(.12,.12,.12),"FFD578",M.Neon)
            local l=Instance.new("PointLight");l.Color=Color3.fromHex("FFBF72");l.Range=6;l.Brightness=.55;l.Parent=bead
        end
    end
end
return constructor("The Lanternwood Gate",build,{
    {"Through the oaks",V(-1.8,5.1,17),V(-.3,5.3,-9),52},
    {"Rune at the gate",V(7.3,7.1,6.5),V(-.2,7.05,-10),51},
    {"Beyond the threshold",V(-1.65,4.1,-19.5),V(.45,5.8,10),54}
},{ClockTime=18.65,Brightness=1.9,Ambient=Color3.fromHex("758194"),OutdoorAmbient=Color3.fromHex("849A9D"),ExposureCompensation=.06})
end

return {
    HarborAtDusk=makeHarborAtDusk(),
    SeaCliff=makeSeaCliff(),
    ThroneRoom=makeThroneRoom(),
    MarketStreet=makeMarketStreet(),
    DarkForestEdge=makeDarkForestEdge(),
}


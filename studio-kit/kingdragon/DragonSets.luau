-- Scenery for The King Sold My Dragon. All five constructors accept (parent, origin).
-- Set:camera(i), :seek(seconds), :resume(), :destroy(). Marks stores world-space CFrames.
local RunService=game:GetService("RunService")
local Sets={}

local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M,pi=Enum.Material,math.pi
local sin,cos,rad=math.sin,math.cos,math.rad
local function model(parent,name)
    local m=Instance.new("Model"); m.Name=name; m.Parent=parent; return m
end
local function piece(m,n,size,cf,color,mat,kind)
    local p=Instance.new(kind or "Part")
    p.Name=n; p.Size=size; p.CFrame=cf; p.Color=Color3.fromHex(color)
    p.Material=mat or M.SmoothPlastic; p.Anchored=true
    p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=m; return p
end
local function egg(m,n,pos,sz,col,turn,mat)
    local p=piece(m,n,sz,C(pos)*(turn or C()),col,mat)
    local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=p;return p
end
local function beam(m,n,a,b,d,col,mat,depth)
    local v=b-a
    local f=CFrame.lookAt((a+b)/2,b,math.abs(v.Unit.Y)>.98 and Vector3.zAxis or Vector3.yAxis)
    local p=piece(m,n,V(v.Magnitude,d,depth or d),f*A(0,pi/2,0),col,mat)
    p.Shape=Enum.PartType.Cylinder;return p
end
local function bar(m,n,a,b,w,h,col,mat)
    local v=b-a;return piece(m,n,V(w,h,v.Magnitude),CFrame.lookAt((a+b)/2,b,math.abs(v.Unit.Y)>.98 and Vector3.zAxis or Vector3.yAxis),col,mat)
end
local function slices(a,b,c)
    local ab,ac,bc=b-a,c-a,c-b
    if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then c,a=a,c elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    if ab:Cross(ac).Magnitude<.0001 then return end
    local right=ac:Cross(ab).Unit;local up=bc:Cross(right).Unit;local back=bc.Unit
    local h=math.max(.015,math.abs(ab:Dot(up)))
    return CFrame.fromMatrix((a+b)*.5,right,up,back),V(.11,h,math.max(.015,math.abs(ab:Dot(back)))),CFrame.fromMatrix((a+c)*.5,-right,up,-back),V(.11,h,math.max(.015,math.abs(ac:Dot(back))))
end
local function tri(m,n,a,b,c,col,mat)
    local f,s,g,t=slices(a,b,c);if not f then return end
    piece(m,n,s,f,col,mat,"WedgePart");piece(m,n,t,g,col,mat,"WedgePart")
end
local function quad(m,n,a,b,c,d,col,mat)
    tri(m,n,a,b,c,col,mat);tri(m,n,a,c,d,col,mat)
end
local function horn(m,n,pts,radii,cols,sides,flat)
    local rings={};local direction=(pts[#pts]-pts[1]).Unit
    local guide=math.abs(direction.X)>.77 and Vector3.zAxis or Vector3.xAxis
    for i,p in pts do
        local axis=(pts[math.min(i+1,#pts)]-pts[math.max(i-1,1)]).Unit
        local u=axis:Cross(guide).Unit;local v=axis:Cross(u);rings[i]={}
        for j=1,sides do local a=(j+.25)*2*pi/sides
            rings[i][j]=p+radii[i]*(u*cos(a)+v*sin(a)*(flat or 1))
        end
    end
    for i=1,#rings-1 do for j=1,sides do local k=j%sides+1
        quad(m,n,rings[i][j],rings[i][k],rings[i+1][k],rings[i+1][j],cols[1+(j-1)%#cols])
    end end
end
local function lamp(p,color,range,brightness)
    local l=Instance.new("PointLight");l.Range=range;l.Brightness=brightness
    l.Color=Color3.fromHex(color);l.Shadows=false;l.Parent=p;return l
end
local function ease(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function cubic(a,b,c,d,u)
    local v=1-u;return a*v^3+3*b*v*v*u+3*c*v*u*u+d*u^3
end

local function box(m,n,x,y,z,w,h,d,col,mat,solid,rot)
    local p=piece(m,n,V(w,h,d),C(x,y,z)*(rot or C()),col,mat)
    p.CanCollide=solid==true;p.CanQuery=true;return p
end
local function ring(m,n,cf,rx,ry,diam,col,mat,count)
    count=count or 16
    for i=0,count-1 do local a=i*2*pi/count;local b=(i+1)*2*pi/count
        beam(m,n,cf*V(rx*cos(a),ry*sin(a),0),cf*V(rx*cos(b),ry*sin(b),0),diam,col,mat)
    end
end
local function cyl(m,n,x,y,z,r,h,col,mat,solid)
    local p=beam(m,n,V(x,y-h/2,z),V(x,y+h/2,z),r*2,col,mat)
    p.CanCollide=solid==true;p.CanQuery=true;return p
end
local function banner(m,x,y,z,w,h,col)
    box(m,"Velvet standard",x,y,z,w,h,.18,col,M.Fabric)
    tri(m,"Swallowtail",V(x-w/2,y-h/2,z),V(x,y-h*.73,z),V(x+w/2,y-h/2,z),col,M.Fabric)
    for _,s in {-1,1} do box(m,"Embroidered edge",x+s*w*.43,y,z-.13,.13,h,.09,"DDA95E",M.Fabric) end
    local p=V(x,y+.10*h,z-.20)
    for _,s in {-1,1} do tri(m,"Royal flame",p+V(0,-h*.19,0),p+V(s*w*.24,-.02*h,0),p+V(s*w*.16,.17*h,0),"E8B66C",M.Fabric) end
    beam(m,"Brass rail",V(x-w*.65,y+h*.52,z),V(x+w*.65,y+h*.52,z),.38,"AD8D57",M.Metal)
end
local function window(m,x,y,z,w,h,stone,lit)
    box(m,"Recess",x,y,z,w,h,.26,"443D43",M.Slate)
    box(m,"Window glass",x,y,z-.18,w*.72,h*.82,.13,lit,lit=="FFBE6A" and M.Neon or M.Glass)
    box(m,"Mullion",x,y,z-.31,.15,h*.85,.15,stone,M.Limestone)
    box(m,"Transom",x,y+h*.11,z-.31,w*.85,.17,.15,stone,M.Limestone)
    for _,s in {-1,1} do box(m,"Dressed jamb",x+s*w*.55,y,z-.15,.48,h+.26,.69,stone,M.Limestone) end
    box(m,"Sill",x,y-h*.52,z-.26,w*1.30,.47,.96,stone,M.Limestone)
    for j=0,5 do local a=j*pi/6;local b=(j+1)*pi/6
        bar(m,"Arched window head",V(x+w*.54*cos(a),y+h*.5+w*.38*sin(a),z-.19),V(x+w*.54*cos(b),y+h*.5+w*.38*sin(b),z-.19),.62,.58,stone,M.Limestone)
    end
end
local function roof(m,n,at,rise,r,sides,palette)
    for j=0,sides-1 do local a=(j+.5)*2*pi/sides;local b=(j+1.5)*2*pi/sides
        tri(m,n,at+V(r*cos(a),0,r*sin(a)),at+V(r*cos(b),0,r*sin(b)),at+V(0,rise,0),palette[1+j%#palette],M.Slate)
    end
end
local function flag(m,foot,height,c1)
    beam(m,"Gilt flagstaff",foot,foot+V(0,height,0),.33,"B48F51",M.Metal)
    local p=foot+V(0,height-.45,0)
    quad(m,"Forked pennon",p,p+V(2.45,.4,.27),p+V(2.45,-1.49,.27),p+V(0,-1.60,0),c1,M.Fabric)
    tri(m,"Pennon fly",p+V(2.45,.40,.27),p+V(5.1,-.17,-.11),p+V(2.45,-1.49,.27),c1,M.Fabric)
end
local function flameShape(m,name,p,h,r,phase)
    local tone={"F28A41","E6883E","F69C45","F6A84C"}
    local base={};local neck={};local bend=V(cos(phase)*r*.48,0,sin(phase)*r*.48)
    for i=1,4 do local a=i*pi/2+phase
        base[i]=p+V(cos(a)*r,0,sin(a)*r)
        neck[i]=p+bend*.64+V(cos(a+.16)*r*.68,h*.44,sin(a+.16)*r*.68)
    end
    for j=1,4 do local k=j%4+1
        quad(m,name,base[j],base[k],neck[k],neck[j],tone[j],M.Neon)
        tri(m,name,neck[j],neck[k],p+V(0,h,0)+bend*1.9,tone[k],M.Neon)
    end
    local hot=p+V(0,.04,-r*.66)
    tri(m,"Gold fire heart",hot+V(-r*.49,0,0),hot+V(r*.57,0,0),hot+V(r*.16,h*.67,-r*.15),"FFD478",M.Neon)
end
local function scon(m,p,intensity)
    box(m,"Wrought mounting plate",p.X,p.Y-.65,p.Z+.73,.68,1.65,.26,"49424A",M.Metal)
    beam(m,"Sconce arm",p+V(0,-.93,.65),p+V(0,-.40,0),.30,"5A4A45",M.Metal)
    cyl(m,"Torch basket",p.X,p.Y,p.Z,.68,.51,"826849",M.Metal)
    local flame=egg(m,"Torch amber",p+V(0,.91,0),V(.95,1.87,.93),"FFAD51",A(.14,0,.08),M.Neon)
    egg(m,"Torch heart",p+V(0,.64,-.25),V(.56,1.03,.56),"FFDA81",nil,M.Neon)
    lamp(flame,"FFAC60",15,intensity or 1.6)
end
local function construct(parent,origin,title,build)
    origin=origin or C();local m=model(nil,title)
    local set={Model=m,Marks={},Shots={},Duration=0};local watch={};local localShots={}
    local function mark(n,cf) set.Marks[n]=origin*cf end
    local function shot(n,p,q,fov) table.insert(localShots,{n,p,q,fov}) end
    local function animate(fn) table.insert(watch,fn) end
    build(m,set,mark,shot,animate,origin)
    m.WorldPivot=C();m:PivotTo(origin);m.Parent=parent
    for i,s in localShots do set.Shots[i]={Name=s[1],CFrame=origin*CFrame.lookAt(s[2],s[3],math.abs((s[3]-s[2]).Unit.Y)>.985 and Vector3.zAxis or Vector3.yAxis),Focus=origin*C(s[3]),FieldOfView=s[4]} end
    function set:camera(i,camera)
        local s=assert(self.Shots[i],"Unknown camera mark");camera=camera or workspace.CurrentCamera
        camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=s.CFrame;camera.Focus=s.Focus;camera.FieldOfView=s.FieldOfView
    end
    local clock,hold,connection=0,false,nil
    local function draw() for _,fn in watch do fn(clock) end end
    function set:seek(t) clock=math.max(0,t);hold=true;draw();return self end
    function set:resume() hold=false;return self end
    function set:destroy() if connection then connection:Disconnect() end;m:Destroy() end
    if #watch>0 then local delta=0
        connection=RunService.Heartbeat:Connect(function(dt) if hold or not m.Parent then return end;delta+=dt;if delta>=1/30 then clock+=delta;delta=0;draw() end end)
        m.Destroying:Once(function() connection:Disconnect() end);draw()
    end
    return set
end

function Sets.castleCutaway(parent,origin)
    return construct(parent,origin,"Hearthkeep • castle cutaway",function(m,set,mark,shot,animate,base)
        local stone={"9F998B","A9A18F","B6AA96","A49581"};local dark={"3F4049","48464C","50494D","45434C"}
        box(m,"Furnace floor",0,-1.15,0,130,2.3,96,"4D4D54",M.Slate,true)
        -- The exposed strata frame a genuine open room. The section faces the camera at -Z.
        box(m,"Bedrock plinth",0,-5.25,0,139,7,102,"5D5054",M.Slate,true)
        box(m,"Chalk shelf",0,-8.62,3,155,2.15,109,"82726A",M.Sandstone,true)
        for i=0,15 do local x=-63+i*8.6
            egg(m,"Exposed rock",V(x,-7.35,-48.3+.68*sin(i)),V(8.7,2.04,4.2),i%2==0 and "8D7A6B" or "7B6B65",A(0,i*.81,.16),M.Slate)
        end
        for side=-1,1,2 do
            box(m,"Earth cheek",side*66,17,0,8,37,97,"69574F",M.Ground,true)
            for j=0,6 do local x=side*(64.5+.9*cos(j))
                box(m,"Cut sediment",x,1+j*5.57,-48.7,9+.8*cos(j),4.92,1.65,({"866850","79604E","986F52","6B5D58"})[j%4+1],M.Sandstone)
            end
        end
        box(m,"Rear wall",0,17.5,43.0,129,36,4.2,"3A3943",M.Slate,true)
        for j=0,5 do for k=-5,5 do local x=k*11.5+j%2*5.66
            if math.abs(x)<61 then box(m,"Old furnace ashlar",x,2.85+j*5.62,40.7,11.27,5.32,.78,dark[(j+k)%4+1],M.Slate) end
        end end
        for _,sx in {-1,1} do
            box(m,"Cell side wall",sx*61.7,17.8,.2,2.95,36.8,88,"45444B",M.Slate,true)
            for j=-1,1 do local z=j*29.5
                box(m,"Vault pier",sx*58.4,16.1,z,4.7,32.2,5.5,"56535A",M.Basalt)
                box(m,"Squared pier capital",sx*58.4,31.9,z,7.0,2.4,7.0,"6D6462",M.Limestone)
                for k=0,4 do box(m,"Pier joint",sx*58.4,2+k*6.15,z,4.99,.53,5.83,"756961",M.Slate) end
            end
        end
        for j=-2,2 do local x=j*23.6
            box(m,"Furnace buttress",x,17.4,37.4,4.3,34.9,5.4,"55515A",M.Basalt)
            for k=0,4 do box(m,"Buttress course",x,2+k*7.5,37.4,4.72,.55,5.9,"6D6663",M.Slate) end
            for _,s in {-1,1} do bar(m,"Vault spring",V(x,24.8,37.3),V(x+s*7.6,35.5,37.3),3.4,2.8,"625C5F",M.Slate) end
        end
        for k=-5,5 do box(m,"Floor paver",k*10.9,.09,-34.5,10.5,.18,10.2,k%2==0 and "5D5757" or "55545A",M.Cobblestone,true) end
        -- Coal chutes, pressure gauge, feed bucket and a child's drawings establish the furnace's keeper.
        for _,s in {-1,1} do
            local x=s*41;local z=37
            box(m,"Duct housing",x,19.3,z,9.5,15.1,4.6,"363C45",M.DiamondPlate)
            for k=0,5 do box(m,"Vent slots",x,14.1+k*2.01,z-2.51,7.3,.54,.34,"A67A57",M.Metal) end
            for k=0,2 do beam(m,"Copper flue",V(x-2+k*2,25.6,35),V(x-2+k*2,37.2,35),1.15,"9F6C4E",M.Metal) end
        end
        local paperColors={"D7BE84","E1C99A","DAB788"}
        for j=1,3 do local x=-32+j*4.8;local p=box(m,"Drawing",x,8.2+(j%2)*.6,39.7,4.35,3.72,.12,paperColors[j],M.Fabric)
            if j==1 then egg(m,"Crayon sun",p.Position+V(0,.18,-.14),V(1.31,1.35,.13),"DB9646")
                for k=0,7 do local a=k*pi/4;beam(m,"Crayon ray",p.Position+V(.82*cos(a),.18+.82*sin(a),-.12),p.Position+V(1.22*cos(a),.18+1.22*sin(a),-.12),.11,"BD8341") end
            elseif j==2 then for k=0,5 do local a=V(-1.60+k*.56,-.25+.27*sin(k*2),-.15);local b=V(-1.04+k*.56,-.25+.27*sin((k+1)*2),-.15);beam(m,"Blue crayon",p.Position+a,p.Position+b,.16,"5F90A6") end
            else for k=0,2 do egg(m,"Crayon cloud",p.Position+V(-.68+k*.62,.29+.12*(k%2),-.13),V(1.37,.81,.13),"A0B8BC") end end
        end
        local pail=V(-15,1.23,-30)
        cyl(m,"Fish bucket",pail.X,pail.Y,pail.Z,1.45,2.32,"756351",M.Wood)
        for k=0,1 do ring(m,"Pail hoops",C(pail+V(0,-.68+k*1.35,0))*A(pi/2,0,0),1.49,1.49,.16,"B69A6C",M.Metal,12) end
        for k=1,3 do local q=pail+V((k-2)*.60,1.37,(k%2)*.49)
            egg(m,"Silver fish",q,V(.65,.52,1.84),"9AAFA4",A(0,k*.6,.2));end
        box(m,"Vault ceiling",0,36.8,.3,136,3.5,94,"6C605F",M.Slate,true)
        box(m,"Grassy castle court",0,39.5,.4,140,3.4,98,"718454",M.Grass,true)
        for s=-1,1,2 do box(m,"Foundation reveal",0,38.41,s*48.3,139,1.1,1.12,"9E8266",M.Sandstone) end
        for j=0,16 do local x=-65.5+j*8.1
            box(m,"Cut foundation stone",x,36.55,-47.6,7.92,2.7,1.75,stone[j%4+1],M.Limestone)
        end
        local function tower(x,z,bottom,h,r,cap)
            local top=bottom+h
            cyl(m,"Round tower",x,bottom+h/2,z,r,h,"A99D89",M.Limestone,true)
            for i=0,3 do cyl(m,"Tower stringcourse",x,bottom+1+i*(h-2)/3,z,r+.45,.73,"CEBBA0",M.Limestone) end
            for k=0,8 do local a=k*2*pi/9
                box(m,"Tower corbel",x+(r-.12)*cos(a),top-.61,z+(r-.12)*sin(a),1.34,2.6,1.61,"C4AE90",M.Sandstone)
            end
            cyl(m,"Eaves",x,top+.6,z,r+1.07,1.5,"817B74",M.Slate)
            roof(m,"Slate helm",V(x,top+1.25,z),cap,r+1.75,10,{"526978","425566","66838C","536E7E"})
            window(m,x,bottom+h*.61,z-r-.14,1.95,4.06,"CCBDA4","718D97")
            flag(m,V(x,top+cap+1,z),3.71,"A34940")
        end
        box(m,"Great hall",0,52.25,13,48,22,28,"B8AA92",M.Limestone,true)
        box(m,"Hall string course",0,49.4,13,49.3,.99,29.4,"D0C0A2",M.Limestone)
        for s=-1,1,2 do
            quad(m,"Hall slate roof",V(-25,64,13+s*15.3),V(25,64,13+s*15.3),V(25,74,13),V(-25,74,13),"586875",M.Slate)
            tri(m,"Hall gable",V(s*24,64,-2),V(s*24,64,28),V(s*24,74,13),"B5A58B",M.Limestone)
        end
        for i=-2,2 do window(m,i*8.6,55.35,-1.14,3.12,7.03,"DDCCAB","7B969E") end
        for _,s in {-1,1} do
            tower(s*27,18,41,27.7,6.25,13.9);tower(s*52,-20,41,17.1,5.7,10.4)
            box(m,"Court wall",s*51.8,45.1,.1,3.6,8.1,43.4,"B1A28A",M.Limestone,true)
            for k=0,9 do box(m,"Side merlon",s*51.8,50.1,-18+k*4.4,3.9,2.8,2.9,"C5B498",M.Limestone) end
            box(m,"Gate curtain",s*34,45.1,-20,30.4,8.0,3.5,"B5A58A",M.Limestone,true)
            for k=0,5 do box(m,"Merlon",s*(22.1+k*4.7),50.1,-20,2.8,2.7,3.6,"CCB99B",M.Limestone) end
            tower(s*12.6,-25.1,41,14.2,4.69,7.19)
            banner(m,s*12.6,48.0,-29.9,3.1,5.6,"884137")
        end
        tower(6.5,30,41,39.9,6.44,13.3)
        for k=0,6 do box(m,"Courtyard path",0,41.36,-44+k*5.7,11,.22,5.51,"B5A993",M.Cobblestone,true) end
        for _,s in {-1,1} do for k=0,3 do local x=s*(29+k*5.4);local z=-32.5+2*sin(k)
            cyl(m,"Pear tree trunk",x,43.9,z,.68,5.3,"77614B",M.Wood)
            egg(m,"Pear topiary",V(x,47.7,z),V(5.9,8.0,5.5),k%2==0 and "71875E" or "829566",nil,M.Grass)
        end end
        -- The translucent warm ribbons end at floor grilles and can be scrubbed in Edit.
        local vents={}
        for _,s in {-1,1} do local x=s*32;local z=-26
            box(m,"Heat grille surround",x,41.27,z,7.7,.32,6.7,"5E5B55",M.Metal)
            for j=-2,2 do box(m,"Grille bar",x+j*1.2,41.51,z,.45,.35,6.19,"A48B65",M.Metal) end
            for i=1,3 do local p=piece(m,"Heat shimmer",V(.08,.08,.08),C(x,0,z),"DBAD78");p.Transparency=1
                local a,b=Instance.new("Attachment",p),Instance.new("Attachment",p)
                local line=Instance.new("Beam",p);line.Attachment0=a;line.Attachment1=b;line.FaceCamera=true;line.Segments=10;line.Width0=.37;line.Width1=.12;line.Color=ColorSequence.new(Color3.fromHex("E7A064"),Color3.fromHex("F7D19C"));line.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.94),NumberSequenceKeypoint.new(.45,.70),NumberSequenceKeypoint.new(1,1)})
                table.insert(vents,{a,b,line,i,s})
            end
        end
        animate(function(t) for _,v in vents do local k,s=v[4],v[5];local y=32+k*1.81
            v[1].Position=V((k-2)*1.6+.26*sin(t*1.6+k),y,0);v[2].Position=V((k-2)*1.6+.61*sin(t*1.5+k+1),y+11.0,0)
            v[3].CurveSize0=s*(1+.6*cos(t*1.6+k));v[3].CurveSize1=-s*(1+.5*sin(t*1.1+k))
        end end)
        mark("Ember",C(0,.26,0));mark("Kid",C(3,.30,-44));mark("FishBucket",C(pail));mark("ThroneWindow",C(0,55.2,-2.2));mark("Court",C(0,41.6,-13))
        shot("The furnace under the palace",V(-9,40,-208),V(0,42.7,0),38)
        shot("Keeper at the threshold",V(-34,12,-48),V(4,10,-18),48)
        shot("The royal windows",V(-36,62,-62),V(0,55,5),42)
    end)
end

local function hull(m,length,width,height,iron)
    local stations={{-.50,.035,.54},{-.43,.50,.24},{-.31,.86,.04},{-.13,.99,0},{.15,1,0},{.36,.88,.08},{.48,.71,.25},{.50,.67,.36}}
    local sections={}
    for i,st in stations do local z=st[1]*length;local w=st[2]*width/2;local rise=st[3]*height
        sections[i]={port={},star={}}
        for k,s in {-1,1} do local row=k==1 and sections[i].port or sections[i].star
            for j,rr in {{.08,-.81},{.51,-.57},{.87,-.19},{1,.52},{.98,.69}} do row[j]=V(s*w*rr[1],height*rr[2]+rise,z) end
        end
    end
    local plate=iron and {"373B47","4D4C53","424650","74635D"} or {"79513E","996948","AD7850","D29B64"}
    for i=1,#sections-1 do local a,b=sections[i],sections[i+1]
        for _,key in {"port","star"} do local left,right=a[key],b[key]
            for j=1,4 do quad(m,"Hull strake",left[j],right[j],right[j+1],left[j+1],plate[j],iron and M.Metal or M.WoodPlanks) end
            beam(m,"Gunwale",left[5],right[5],iron and 1.40 or .57,iron and "8C7562" or "A47B52",iron and M.Metal or M.Wood)
            if iron then
                for k=0,4 do local u=(k+.3)/5;local p=left[3]:Lerp(right[3],u):Lerp(left[4]:Lerp(right[4],u),.68)
                    egg(m,"Hull rivet",p,V(.67,.67,.67),"9D8871",nil,M.Metal)
                end
            end
        end
        quad(m,"Planked deck",a.port[5],a.star[5],b.star[5],b.port[5],iron and "7E6655" or "B78756",M.WoodPlanks)
        for k=0,3 do local u=(k+.2)/4
            beam(m,"Deck seam",a.port[5]:Lerp(b.port[5],u)+V(0,.09,0),a.star[5]:Lerp(b.star[5],u)+V(0,.09,0),.115,"665441",M.Wood)
        end
    end
    for _,i in {1,#sections} do local s=sections[i]
        for j=1,4 do quad(m,"Transom",s.port[j],s.star[j],s.star[j+1],s.port[j+1],plate[j],iron and M.Metal or M.Wood) end
    end
    box(m,"Walkable middle deck",0,height*.69-.30,0,width*.83,.55,length*.63,iron and "806B59" or "AC8056",M.WoodPlanks,true)
    return height*.69
end
function Sets.ironShip(parent,origin)
    return construct(parent,origin,"The Iron Vesper • transport ship",function(m,set,mark,shot,animate,base)
        local deck=hull(m,162,79,13.0,true)
        for _,s in {-1,1} do
            for j=-4,4 do local z=j*12.5;local x=s*(38.7-math.max(0,math.abs(j)-2)*2.35)
                beam(m,"Bulwark post",V(x,deck,z),V(x,deck+3.32,z),.65,"50505A",M.Metal)
                if j<4 then local nx=s*(38.7-math.max(0,math.abs(j+1)-2)*2.35)
                    for k=1,2 do beam(m,"Pipe rail",V(x,deck+k*1.45,z),V(nx,deck+k*1.45,z+12.5),.46,"746A69",M.Metal) end
                end
            end
        end
        local half=27.9;local fore=-41;local aft=32;local crown=deck+67.9
        local iron,edge="424650","786D63"
        box(m,"Cage sole",0,deck+.58,(fore+aft)/2,2*half+3,1.17,aft-fore+2.6,"5D5859",M.DiamondPlate,true)
        local function arch(x,y,z,s) return V(s*x,y,z) end
        for j=0,4 do local z=fore+(aft-fore)*j/4
            for _,s in {-1,1} do
                local x=half*s
                box(m,"Ribbed cage pier",x,deck+21.7,z,1.40,43.3,1.85,iron,M.Metal,true)
                for k=0,2 do box(m,"Forged collar",x,deck+2+k*19.4,z,2.29,1.06,2.51,edge,M.Metal) end
                local arc={V(x,deck+42.9,z),arch(24,deck+52,z,s),arch(14.3,deck+61,z,s),V(0,crown,z)}
                for i=1,3 do bar(m,"Cathedral rib",arc[i],arc[i+1],1.46,1.81,iron,M.Metal) end
                if j<4 then
                    for k=1,4 do local zz=z+k*(aft-fore)/20
                        box(m,"Cage bars",x,deck+21.9,zz,.62,43.3,.67,"545762",M.Metal,true)
                        bar(m,"Curved roof bars",V(x,deck+43.1,zz),V(s*15.1,deck+59.5,zz),.57,.68,"62636A",M.Metal)
                        bar(m,"Vault bar",V(s*15.1,deck+59.5,zz),V(0,crown-.68,zz),.57,.68,"62636A",M.Metal)
                    end
                end
            end
            if j%2==0 then
                local cap=V(0,crown,z);horn(m,"Cage finial",{cap,cap+V(0,2.2,0),cap+V(0,5.7,0)},{1.2,.73,.08},{"69616A","8D7765"},4)
            end
        end
        for _,s in {-1,1} do
            for _,hh in {1,18.3,41.8} do bar(m,"Horizontal cage rail",V(s*half,deck+hh,fore),V(s*half,deck+hh,aft),1.10,1.26,edge,M.Metal) end
            bar(m,"Ridge rail",V(s*14.4,deck+60,fore),V(s*14.4,deck+60,aft),.74,.88,edge,M.Metal)
        end
        bar(m,"Roof spine",V(0,crown,fore-1.1),V(0,crown,aft+1.1),1.34,1.59,"8B796A",M.Metal)
        local gate=model(m,"Twin cage doors");local doors={}
        for _,s in {-1,1} do
            local leaf=model(gate,"Gate leaf "..s);local hinge=C(s*half,deck,fore)
            local outer=s*half
            for j=0,6 do local x=outer*(j/6);local h=41+10*(1-j/6)
                box(leaf,"Gate bar",x,deck+h/2+.82,fore,.81,h,1.02,iron,M.Metal,true) end
            for _,h in {3,19.5,39.8} do bar(leaf,"Gate strap",V(outer,deck+h,fore),V(s*.64,deck+h,fore),1.29,1.07,edge,M.Metal) end
            bar(leaf,"Gate brace",V(outer,deck+2,fore),V(s*.86,deck+38,fore),.95,.92,"68646A",M.Metal)
            box(leaf,"Escutcheon",s*2.12,deck+18.9,fore-.77,3.5,4.75,.73,"A3825C",M.Metal)
            leaf.WorldPivot=hinge;doors[s]={leaf,hinge}
            for j=0,8 do local x=outer*(j/8);local h=42+(1-j/8)*22
                box(m,"Aft bars",x,deck+h/2,aft,.71,h,.82,iron,M.Metal,true) end
        end
        function set:openGate(amount)
            local u=math.clamp(amount or 1,0,1)
            for s,v in doors do v[1]:PivotTo(base*v[2]*A(0,-s*1.48*u,0)) end;return self
        end
        for _,s in {-1,1} do for j=1,3 do local z=45+j*4.5
            cyl(m,"Coal bunker drum",s*16,deck+2.6,z,2.19,5.1,"575458",M.DiamondPlate,true)
        end end
        local prow=V(0,deck+4,-69)
        beam(m,"Bowsprit",prow,prow+V(0,7,-17),1.12,"504C53",M.Metal)
        for s=-1,1,2 do beam(m,"Bow chain",prow+V(s*13,-1,6),prow+V(0,6,-13),.37,"A29579",M.Metal) end
        box(m,"Aft wheelhouse",0,deck+4.18,59,19,8.3,13,"54535B",M.Metal,true)
        box(m,"Wheelhouse roof",0,deck+8.71,59,20.8,.8,15.4,"806D5B",M.Metal,true)
        for k=-1,1 do window(m,k*5.0,deck+5.35,52.4,3.15,2.85,"A18B6E","7998A3") end
        flag(m,V(0,deck+9.1,60),9.4,"823D38")
        mark("CageFloor",C(0,deck+1.2,0));mark("Gate",C(0,deck+1.2,fore-2))
        mark("Bow",C(0,deck+3,-66));shot("A cage like a cathedral",V(136,31,-64),V(-3,30,-1),48)
        shot("The captain’s gate",V(-34,21,-80),V(0,29,-30),51)
    end)
end
function Sets.firewoodBoat(parent,origin)
    return construct(parent,origin,"The king’s winter fuel",function(m,set,mark,shot,animate,base)
        local deck=hull(m,41,16,4.4,false)
        local logs={"82513B","77503B","A16642","97633F"};local ends={"D6A16B","BA8A59","CD9968"}
        for layer=0,10 do local ct=5-math.floor(layer/4)
            for j=1,ct do local x=(j-(ct+1)/2)*2.45+.3*sin(layer);local y=deck+1.55+layer*1.91
                local len=19.3+4.45*sin(layer*1.4+j*2.82);local z=-.6+.79*cos(j*2.18)
                local r=1.38+.07*sin(j+layer);local a,b=V(x,y,z-len*.5),V(x,y,z+len*.5)
                local log=beam(m,"Firewood log",a,b,r*2,logs[(j+layer)%4+1],M.Wood);log.CanQuery=true
                for _,s in {-1,1} do local tip=(s==-1 and a or b);local n=V(0,0,s*.12)
                    beam(m,"End grain",tip-n,tip+n,r*1.86,ends[(j+layer)%3+1],M.Wood)
                    if (j+layer)%2==0 then ring(m,"Growth ring",C(tip+n*1.12),r*.54,r*.53,.068,"977047",M.Wood,8) end
                end
            end
        end
        for _,x in {-6.87,6.87} do for _,z in {-8.8,6.6} do
            beam(m,"Cargo stake",V(x,deck,z),V(x*1.04,deck+17.6,z),.57,"71503F",M.Wood)
        end end
        for _,z in {-6.9,5.4} do for _,s in {-1,1} do
            beam(m,"Cargo lash",V(s*6.7,deck+.3,z),V(s*4.16,deck+21.2,z+.43),.33,"C8A975",M.Fabric)
            beam(m,"Rope across logs",V(s*4.16,deck+21.2,z+.43),V(0,deck+22.1,z),.33,"C8A975",M.Fabric)
        end end
        local heat=model(m,"Object-only campfire");local tongues={};local rng=Random.new(91)
        for i=1,28 do local col=({"F47832","FFBE4E","F78F36","FFD36C"})[i%4+1];local p=egg(heat,"Painted flame",V(0,0,0),V(1,1,1),col,nil,M.Neon)
            local a=rng:NextNumber()*2*pi;local r=rng:NextNumber(.5,6.45)
            table.insert(tongues,{p,V(r*cos(a),deck+2+rng:NextNumber(0,15),r*sin(a)*1.45),rng:NextNumber(3.7,7.4),rng:NextNumber(11,25),a})
        end
        local crowns={}
        for i=1,11 do local ph=i*2.4;local q=V(cos(ph)*4.2,deck+12+(i%3)*2.8,sin(ph)*6.4)
            local f=model(heat,"Rising tongue");flameShape(f,"Windblown flame",V(0,0,0),12+i%4*2.35,2.25+i%3*.42,ph)
            local bits={};for _,p in f:GetChildren() do p.CastShadow=false;table.insert(bits,{p,p.CFrame}) end
            crowns[i]={q,ph,bits}
        end
        local glow=lamp(tongues[1][1],"FF993E",42,0);local igniteTime=nil
        function set:ignite() igniteTime=0;self:seek(0);self:resume();return self end
        function set:extinguish() igniteTime=nil;self:seek(0);return self end
        animate(function(t) local f=igniteTime and ease(t/.79) or 0
            glow.Brightness=f*(3.6+.65*sin(t*5.7))
            local pieces,frames={},{}
            for _,v in crowns do local pp,ph,bits=table.unpack(v)
                local cf=base*C(pp+V(0,(f-1)*11+sin(t*4+ph)*1.15,0))*A(.095*sin(t*3.9+ph),.16*sin(t*2.7+ph),.13*cos(t*4.2+ph))
                for _,b in bits do b[1].Transparency=1-f;table.insert(pieces,b[1]);table.insert(frames,cf*b[2]) end
            end
            if m:IsDescendantOf(workspace) then workspace:BulkMoveTo(pieces,frames,Enum.BulkMoveMode.FireCFrameChanged) else for i,p in pieces do p.CFrame=frames[i] end end
            for i,v in tongues do local p,pos,r,h,ph=table.unpack(v)
                if f==0 then p.Transparency=1;p.CFrame=base*C(pos) else
                    local wave=sin(t*4.5+ph);local height=h*f*(.94+.19*wave)
                    p.Transparency=.04+.15*(i%3);p.Size=V(r*f+.03,height*.69+.03,r*.94*f+.03)
                    p.CFrame=base*C(pos+V(.70*wave,height*.44,.6*sin(t*3+ph)))*A(sin(t*2.9+ph)*.16,0,.21*cos(t*3.5+ph))
                end
            end
        end)
        set.Duration=1.1;mark("Firewood",C(0,deck+14,-7));mark("Bow",C(0,deck+1,-17))
        shot("The king’s purchase",V(35,18,-40),V(0,12,0),45)
    end)
end

function Sets.forge(parent,origin)
    return construct(parent,origin,"The royal chain forge",function(m,set,mark,shot,animate,base)
        local brick={"774F46","895C4A","7C5144","936450"}
        box(m,"Forge flagstones",0,-.52,0,49,1.04,40,"625D60",M.Cobblestone,true)
        box(m,"Back wall",0,8.55,17.9,49,17.1,1.65,"655C58",M.Limestone,true)
        for _,s in {-1,1} do box(m,"Side return",s*23.6,5.0,5,1.8,10,27.4,"6D645C",M.Limestone,true)
            for k=0,2 do box(m,"Timber",s*22.5,6,-5+k*10,.95,12,1.2,"56463E",M.Wood) end end
        for x=-20,20,10 do box(m,"Wall upright",x,8.3,16.8,1.05,16.6,1.12,"5D4940",M.Wood)
            bar(m,"Knee brace",V(x,11.9,16.65),V(x+3.4,15.7,16.65),.77,.88,"725441",M.Wood) end
        box(m,"Hearth",0,1.21,11.2,16.1,2.42,8.85,"755E55",M.Basalt,true)
        box(m,"Forge mouth",0,5.25,14.5,11.4,7.8,3.2,"413C42",M.Slate)
        for _,s in {-1,1} do for j=0,3 do box(m,"Firebrick",s*6.39,2.62+j*1.22,11.45,2.41,1.14,6.51,brick[(j+s)%4+1],M.Brick) end end
        for j=0,10 do local a=j*pi/11;local b=(j+1)*pi/11
            bar(m,"Firebrick arch",V(6.56*cos(a),7.15+4.64*sin(a),9.05),V(6.56*cos(b),7.15+4.64*sin(b),9.05),4.15,1.72,brick[j%4+1],M.Brick)
        end
        box(m,"Smoke hood",0,12.8,13.1,13.4,3.3,7.5,"5A5153",M.DiamondPlate)
        box(m,"Chimney",0,18.2,13.4,6.7,9.7,5.8,"695753",M.Brick)
        box(m,"Soot in the firebox",0,6.11,11.71,10.76,7.16,.77,"4E4041",M.Basalt)
        for i=1,22 do local x=4.81*sin(i*2.4);local z=9.2+1.49*cos(i*1.7);local h=1.5+2.53*(.5+.5*sin(i*3))
            local p=egg(m,"Forge flame",V(x,2.48+h*.45,z),V(1.44,h*.80,1.34),i%3==0 and "FFB052" or "C86239",A(.11,0,.18*sin(i)),i%3==0 and M.Neon or M.SmoothPlastic)
            if i==1 or i==10 then lamp(p,"FF9C55",25,2.35) end
        end
        for i=1,9 do flameShape(m,"Forge flame",V(4.43*sin(i*2.4),2.75,9.22+1.22*cos(i*1.7)),2.02+(i%4)*.77,.75,i) end
        for i=1,17 do egg(m,"Coals",V(5.33*sin(i*1.8),2.68,9.14+1.51*cos(i*2.3)),V(1.27,.66,1.13),i%4==0 and "EC7142" or "5E4645",nil,i%4==0 and M.Neon or M.Slate) end
        cyl(m,"Anvil stump",0,1.13,-.85,2.85,2.26,"856246",M.Wood,true)
        for _,y in {.48,1.72} do ring(m,"Stump hoop",C(0,y,-.85)*A(pi/2,0,0),2.87,2.87,.23,"504D53",M.Metal) end
        box(m,"Anvil foot",0,2.46,-.85,6.83,.68,3.95,"51505A",M.Metal,true)
        box(m,"Anvil waist",0,3.42,-.85,3.81,1.42,2.62,"56545C",M.Metal,true)
        box(m,"Dressed face",-.20,4.42,-.85,7.41,.84,3.51,"7C7980",M.Metal,true)
        horn(m,"Anvil beak",{V(-3,4.24,-.85),V(-4.71,4.17,-.85),V(-6.61,4.38,-.85)},{1.19,.79,.09},{"756F71","69676D"},5,.75)
        local linkY=5.24;local linkZ=-.9
        ring(m,"Cartwheel-sized hot link",C(0,linkY,linkZ)*A(pi/2,0,0),3.60,1.62,.77,"5D5660",M.Metal,20)
        for j=0,3 do local a=j*pi/15;local b=(j+1)*pi/15
            beam(m,"Hot scarf joint",V(-3.6*cos(a),linkY,linkZ+1.62*sin(a)),V(-3.6*cos(b),linkY,linkZ+1.62*sin(b)),.78,"ED8148",M.Neon)
            beam(m,"Yellow-hot weld",V(3.6*cos(a),linkY,linkZ+1.62*sin(a)),V(3.6*cos(b),linkY,linkZ+1.62*sin(b)),.79,"FFBC67",M.Neon) end
        for _,s in {-1,1} do
            local x=s*16.5;local z=7.8
            cyl(m,"Quench barrel",x,1.84,z,2.06,3.68,"82644B",M.Wood,true)
            cyl(m,"Quench water",x,3.72,z,1.87,.08,"607D85",M.Glass)
            for _,h in {.78,2.92} do ring(m,"Cooper’s hoop",C(x,h,z)*A(pi/2,0,0),2.10,2.10,.25,"605C60",M.Metal) end
            box(m,"Tool rail",x,7.26,16.25,8.40,.39,.55,"8F7964",M.Wood)
            for k=-2,2 do local q=V(x+k*1.37,6.99,15.85)
                beam(m,"Hanging tool",q,q+V(.18,-2.88-.22*(k%2),0),.21,"C1AA82",M.Metal)
                if k%2==0 then box(m,"Tool head",q.X+.13,4.27,q.Z,1.07,.63,.52,"77757A",M.Metal) end
            end
        end
        local smiths={}
        for _,s in {-1,1} do
            local f=model(m,s==-1 and "Mara • striker" or "Tomas • striker")
            box(m,"Striker's platform",s*5.50,.46,1.30,4.9,.92,5.56,"726966",M.Cobblestone,true)
            local pos=V(s*5.46,.93,1.23);local facing=CFrame.lookAt(pos,V(s*.90,.93,-1.1))
            local skin=s==-1 and "A97051" or "D7A17A";local shirt=s==-1 and "69818A" or "9E5947"
            local function block(n,sz,off,col,mat) return piece(f,n,sz,facing*off,col,mat) end
            for _,k in {-1,1} do
                block("Boot",V(.94,.77,1.64),C(k*.63,.39,-.14-k*.13),"453F42")
                block("Work trousers",V(.91,1.87,1.0),C(k*.62,1.58,.13*k),"505463",M.Fabric)
            end
            block("Rolled work shirt",V(2.64,2.51,1.29),C(0,3.55,0),shirt,M.Fabric)
            block("Leather apron",V(2.09,2.85,.23),C(0,3.22,-.73),"75523F",M.Fabric)
            block("Apron pocket",V(1.03,.65,.19),C(.22,2.91,-.90),"91674A",M.Fabric)
            for _,k in {-1,1} do block("Buckle",V(.33,.36,.14),C(.78*k,4.41,-.87),"C99F65",M.Metal) end
            block("Face",V(1.56,1.57,1.52),C(0,5.58,0),skin)
            block("Hair",V(1.70,.59,1.63),C(0,6.26,.05),s==-1 and "473D3B" or "6C4B39")
            block("Headband",V(1.74,.31,1.65),C(0,6.08,.03),s==-1 and "CB8960" or "667881",M.Fabric)
            for _,k in {-1,1} do block("Eye",V(.17,.21,.10),C(.33*k,5.68,-.77),"3D3535")
                block("Resolute brow",V(.38,.11,.11),C(.34*k,5.88,-.79)*A(0,0,.13*k),"664C40") end
            block("Mouth",V(.47,.09,.1),C(0,5.24,-.78),"825649")
            local h={s=s,f=facing,arms={}}
            for _,k in {-1,1} do
                h.arms[k]={piece(f,"Shirtsleeve",V(.78,1,1),C(),shirt,M.Fabric),piece(f,"Forearm",V(.62,1,1),C(),skin),piece(f,"Glove",V(.72,.75,.79),C(),"70523D")}
            end
            h.handle=piece(f,"Ash handle",V(.31,.31,2),C(),"B38A5D",M.Wood)
            h.head=piece(f,"Sledge head",V(1.66,1.07,1.13),C(),"67666E",M.Metal)
            h.tip=piece(f,"Polished hammer face",V(.26,1.10,1.16),C(),"A5A2A0",M.Metal);smiths[s]=h
        end
        local sparks={}
        for i=1,24 do local p=piece(m,"Strike spark",V(.12,.12,.72),C(),"FFBD60",M.Neon);p.CastShadow=false;sparks[i]=p end
        local function limb(p,a,b,w,h)
            p.Size=V(w,h,(b-a).Magnitude+.11);p.CFrame=base*CFrame.lookAt((a+b)*.5,b)
        end
        animate(function(t)
            for s,v in smiths do
                local u=(t/1.72+(s==1 and .5 or 0))%1
                local swing
                if u<.48 then swing=ease(u/.48) elseif u<.67 then swing=1-ease((u-.48)/.19) else swing=.11*sin(pi*math.clamp((u-.67)/.33,0,1)) end
                local strike=V(s*3.19,5.94,-.61);local top=v.f*V(.48*s,8.48,-.02)
                local face=strike:Lerp(top,swing)+V(0,.78*sin(pi*swing),0)
                local grip=v.f*V(.14*s,3.92+swing*1.92,-1.02-.71*(1-swing))
                local shaft=(face-grip).Unit;local butt=grip-shaft*.77
                limb(v.handle,butt,face,.31,.31)
                local headCF=CFrame.lookAt(face,face+shaft)*A(0,0,.13*s)
                v.head.CFrame=base*headCF;v.tip.CFrame=base*headCF*C(-.78*s,0,0)
                for k,arm in v.arms do
                    local sh=v.f*V(k*1.24,4.36,.04);local hand=grip+shaft*(k*s*.26)
                    local elbow=(sh+hand)*.5+v.f:VectorToWorldSpace(V(k*.39,-.55,.21))
                    limb(arm[1],sh,elbow,.83,.82);limb(arm[2],elbow,hand,.65,.67);arm[3].CFrame=base*C(hand)
                end
                for j=1,12 do local p=sparks[j+(s==1 and 12 or 0)];local a=j*2.4
                    local age=(u-.67)*1.72
                    if age<0 or age>.42 then p.Transparency=1;p.CFrame=base*C(strike)
                    else local speed=4+j%5;local vel=V(cos(a)*speed,4.8+j%6,sin(a)*speed)
                        local q=strike+V(0,-.4,0)+vel*age-V(0,15*age*age,0)
                        p.CFrame=base*CFrame.lookAt(q,q+vel-V(0,30*age,0));p.Transparency=ease(age/.42)
                    end
                end
            end
        end)
        set.Duration=1.72;mark("Anvil",C(0,linkY,-.9));shot("The king orders another chain",V(-2.5,12.6,-19.2),V(0,5.45,1.4),43)
        shot("The weld",V(3.2,7.9,-10),V(.5,5.1,-.65),45)
    end)
end

function Sets.spiralStairs(parent,origin)
    return construct(parent,origin,"Spiral stair to the furnace",function(m,set,mark,shot)
        local inner,outer=6.9,16.8;local steps=63;local da=2*pi/29;local rise=.68
        local function radial(r,y,a) return V(r*cos(a),y,r*sin(a)) end
        box(m,"Stone beneath the stair",0,-1.56,0,69,1.73,66,"575256",M.Cobblestone,true)
        local stones={"847A76","95897F","A39485","8A807D","998B80"}
        cyl(m,"Cellar landing",0,-.59,0,18.8,1.18,"655F60",M.Cobblestone,true)
        cyl(m,"Newel",0,20.9,0,1.5,42.1,"736D6A",M.Limestone,true)
        for j=0,7 do cyl(m,"Newel drum",0,2+j*5.49,0,1.73,.73,"998A79",M.Limestone) end
        for i=0,steps-1 do
            local a=i*da;local b=a+da+.003;local y=.42+i*rise;local co=stones[i%5+1]
            local p,q,r,s=radial(inner,y,a),radial(outer,y,a),radial(outer,y,b),radial(inner,y,b)
            quad(m,"Stone tread",p,q,r,s,co,M.Limestone)
            -- A hidden, broad collision tread bridges the decorative wedge seams.
            local mid=(a+b)/2;local tile=piece(m,"Tread collision",V(outer-inner,.72,2*((inner+outer)/2)*sin(da/2)),C(radial((outer+inner)*.5,y-.37,mid))*A(0,-mid,0),"817B74")
            tile.Transparency=1;tile.CanCollide=true;tile.CanQuery=true
            quad(m,"Riser",p,q,q-V(0,rise+.14,0),p-V(0,rise+.14,0),"786F69",M.Limestone)
            quad(m,"Outer string",q,r,r-V(0,1.24,0),q-V(0,1.24,0),"706969",M.Slate)
            beam(m,"Inner handrail",radial(inner+.24,y+3.31,a),radial(inner+.24,y+rise+3.31,b),.36,"A08461",M.Metal)
            if i%2==0 then beam(m,"Iron baluster",radial(inner+.24,y+.01,a),radial(inner+.24,y+3.31,a),.28,"4C4B52",M.Metal) end
            if i%4==0 then bar(m,"Stone cantilever",radial(2,y-.72,mid),radial(12.4,y-.72,mid),1.06,.94,"756F70",M.Slate) end
        end
        -- Open quarter reveals the helix in profile. A slotted back wall takes the torches.
        for j=0,19 do local a=-.20+j*(pi*1.34/20);local b=a+pi*1.34/20
            local p,q=radial(18.25,0,a),radial(18.25,0,b)
            for k=0,6 do
                local h=6.54;local y=h*k
                quad(m,"Stairwell ashlar",p+V(0,y,0),q+V(0,y,0),q+V(0,y+h-.16,0),p+V(0,y+h-.16,0),({"58575C","625E60","6B6562"})[(j+k)%3+1],M.Slate)
            end
            if j%4==0 then bar(m,"Wall rib",p,p+V(0,46,0),1.17,.96,"746C64",M.Limestone) end
        end
        for i=0,6 do local idx=4+i*9;local a=idx*da;local p=radial(15.7,idx*rise+2.85,a)
            cyl(m,"Torch pedestal",p.X,p.Y-1.38,p.Z,.48,2.71,"625752",M.Slate)
            scon(m,p,1.7)
        end
        for i=0,3 do local k=7+i*15;local a=k*da;local p=radial(inner+.32,k*rise+3.32,a)
            local floor=radial(inner+.30,k*rise,a);beam(m,"Lamp standard",floor,p+V(0,.47,0),.30,"4C4C53",M.Metal)
            local glass=egg(m,"Stair lamp",p+V(0,.99,0),V(.79,1.12,.79),"FFBD63",nil,M.Neon)
            cyl(m,"Lamp roof",p.X,p.Y+1.63,p.Z,.62,.23,"815F45",M.Metal);lamp(glass,"FFB572",9,.95)
        end
        local top=steps*rise+.39
        box(m,"Upper gallery",15.91,top-.55,11.66,13.2,1.1,8,"8F8379",M.Cobblestone,true)
        local hatch=V(15.8,top+.07,12.8)
        for k=0,3 do box(m,"Gallery flagstone",hatch.X-4.8+k*3.15,hatch.Y,hatch.Z,3.05,.23,6.6,"A29481",M.Limestone,true) end
        mark("BasementDoor",C(12,.5,0));mark("TopLanding",C(hatch+V(0,.18,0)))
        shot("Down to the furnace",V(8.3,74,-8.7),V(.3,19,1.3),48)
        shot("The descending keeper",V(31,27,-37),V(0,21,1.2),48)
    end)
end
function Sets.harbor(parent,origin)
    return construct(parent,origin,"Harbor of the second king",function(m,set,mark,shot)
        box(m,"Harbor water",0,-1.32,0,1100,2.14,900,"537C89",M.SmoothPlastic,true)
        local rng=Random.new(172)
        for i=1,116 do local x=rng:NextNumber(-255,255);local z=rng:NextNumber(-215,200)
            box(m,"Sea glint",x,-.19,z,rng:NextNumber(2.2,10.5),.06,rng:NextNumber(.17,.49),i%3==0 and "80A7AB" or "688F99")
        end
        box(m,"Stone quay",-83,2.49,4,43,5.5,194,"81786E",M.Cobblestone,true)
        box(m,"Quayside paving",-82,5.53,4,41.8,.73,194,"AAA090",M.Cobblestone,true)
        for k=0,12 do local z=-81+k*14
            box(m,"Sea wall coping",-62.4,5.68,z,2.83,.91,13.70,"B2A28A",M.Limestone,true)
            if k%2==0 then
                cyl(m,"Quay bollard",-64.5,7.08,z,.89,2.79,"464850",M.Metal,true)
                cyl(m,"Bollard head",-64.5,8.36,z,1.18,.46,"857669",M.Metal)
            end
        end
        for j=0,6 do local z=-66+j*21.0;local x=-99+j%2*4;local y=7;local h=12+j%3*2.5
            box(m,"Customhouse",x,y+h/2,z,14,h,16.5,({"BEA38B","AC9182","B8A790"})[j%3+1],M.Plaster,true)
            for _,s in {-1,1} do
                quad(m,"Tiled roof",V(x+s*8,y+h,z-9),V(x+s*8,y+h,z+9),V(x,y+h+5.2,z+9),V(x,y+h+5.2,z-9),s==1 and "8A665A" or "9B7260",M.ClayRoofTiles)
                tri(m,"Gable",V(x-7,y+h,z+s*8.25),V(x+7,y+h,z+s*8.25),V(x,y+h+4.9,z+s*8.25),"B59C87",M.Plaster)
            end
            for k=-1,1 do box(m,"Wharf shutter",x+7.09,y+h*.57,z+k*4,.25,3.28,1.88,"5C777A",M.Wood) end
        end
        box(m,"Dragon loading apron",-44,2.48,-132,111,5.55,88,"827971",M.Limestone,true)
        box(m,"Dragon quay flagstones",-44,5.54,-132,112,.70,88.5,"A69A8A",M.Cobblestone,true)
        for j=0,10 do
            local x=-94+j*10
            box(m,"Quay capstone",x,5.94,-176.0,9.76,.40,1.84,"C1B196",M.Limestone,true)
            if j%3==0 then cyl(m,"Mooring pin",x,6.61,-173.1,.75,1.55,"5B5557",M.Metal,true) end
        end
        for j=0,5 do box(m,"Pier support",10.76,1.4,-169+j*15.0,3.3,5.7,4.2,"706961",M.Slate,true) end
        mark("DragonQuay",C(-44,5.92,-126))
        local x,z=-103,94
        box(m,"Harbor chapel",x,17,z,21,24,29,"AFABA0",M.Limestone,true)
        box(m,"Chapel belfry",x,32.7,z-8,8.9,26,8.9,"BCB19E",M.Limestone,true)
        roof(m,"Chapel steeple",V(x,45.8,z-8),16.7,7.06,4,{"526B74","627C82"})
        window(m,x,40.5,z-12.65,2.18,4.56,"D6C5A3","667F86")
        for k=0,9 do local q=V(-143+k*31,-2.7,169+sin(k)*14)
            egg(m,"Distant headland",q,V(56,10+k%3*3,38),"788B83",nil,M.Grass)
        end
        mark("Ship",C(0,0,20));mark("Firewood",C(40,0,-68)*A(0,-.37,0));mark("Quay",C(-79,5.93,-45))
        shot("The ships in harbor",V(97,33,-161),V(-12,26,5),47)
    end)
end
return Sets


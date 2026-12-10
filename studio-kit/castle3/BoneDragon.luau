-- THE LAST CASTLE / Day 3. Local foot origin, forward is -Z; span ~120 studs.
-- local d = require(BoneDragon).new(workspace, rimCF)
-- d:climbOut(); d:lookAt(pebble); d:roar(); d:flap(1.25); d:land(landingCF); d:idle()
-- CFrame, Vector3, Model or BasePart targets. lookAt(nil) releases the eyeline.
-- Optional matching ruin: BoneDragon.crackedTower(workspace, rimCF).
-- d:seek(seconds) holds the current cue for a still. d:resume() restarts its clock.
local RunService = game:GetService("RunService")
local Dragon = {}
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, rad = math.sin, math.cos, math.pi, math.rad
local hex = Color3.fromHex
local bone, old, light, seam = hex("DABB88"), hex("AD8964"), hex("FFE7B4"), hex("765A48")
local ink, horn, hornTip = hex("252937"), hex("745E64"), hex("C5A9A0")
local wingColors = {hex("393448"),hex("514153"),hex("624B59"),hex("443949")}
local cyan, ice = hex("14D6DF"), hex("BEFFED")
local function group(parent,name)
    local m=Instance.new("Model")
    m.Name,m.Parent=name,parent
    return m
end
local function part(m,name,size,cf,col,kind,mat)
    local p=Instance.new(kind or "Part")
    p.Name,p.Size,p.CFrame,p.Color=name,size,cf,col
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    p.Material=mat or ((col==light or col==bone or col==old) and Enum.Material.Limestone or Enum.Material.SmoothPlastic)
    p.Parent=m
    return p
end
local function oval(m,n,at,size,col,turn,mat)
    local p=part(m,n,size,C(at)*(turn or C()),col,nil,mat)
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType,mesh.Parent=Enum.MeshType.Sphere,p
    return p
end
local function rod(m,n,a,b,width,col,depth)
    local delta=b-a
    local aim=CFrame.lookAt((a+b)/2,b,math.abs(delta.Unit.Y)>.97 and Vector3.zAxis or Vector3.yAxis)
    local p=part(m,n,V(delta.Magnitude,width,depth or width),aim*A(0,pi/2,0),col)
    p.Shape=Enum.PartType.Cylinder
    return p
end
local function shaft(m,n,a,b,w,col)
    rod(m,n,a,b,w,col or bone,w*.85)
    for _,p in {a,b} do oval(m,n.." condyle",p,V(w*1.42,w*1.15,w*1.24),col or light) end
end
-- Split a plane on its longest edge so both engine wedges have a positive altitude.
local function tri(m,n,a,b,c,col,thick)
    local ab,ac,bc=b-a,c-a,c-b
    if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then c,a=a,c
    elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    if ab:Cross(ac).Magnitude<.001 then return end
    local right=ac:Cross(ab).Unit
    local up=bc:Cross(right).Unit
    local back=bc.Unit
    local h=math.abs(ab:Dot(up))
    local function slice(p,q,side)
        local z=math.abs((q-p):Dot(back))
        if z>.008 and h>.008 then
            part(m,n,V(thick or .12,h,z),CFrame.fromMatrix((p+q)/2,side*right,up,side*back),col,"WedgePart")
        end
    end
    slice(a,b,1)
    slice(a,c,-1)
end
local function tine(m,n,base,tip,r,col)
    local axis=(tip-base).Unit
    local u=axis:Cross(math.abs(axis.Y)>.93 and Vector3.zAxis or Vector3.yAxis).Unit
    local v=axis:Cross(u)
    for i=0,3 do
        local q=i*pi/2
        tri(m,n,base+r*(u*cos(q)+v*sin(q)),base+r*(u*cos(q+pi/2)+v*sin(q+pi/2)),tip,col,.06)
    end
end
-- A segmented, shaded sweep. Shared ring vertices keep horns and carved mouldings continuous.
local function sweep(m,name,points,widths,tones,sides,flatten)
    local rings={}
    local guide=Vector3.xAxis
    if math.abs((points[#points]-points[1]).Unit:Dot(guide))>.86 then guide=Vector3.zAxis end
    for i,p in points do
        local axis=(points[math.min(i+1,#points)]-points[math.max(i-1,1)]).Unit
        local u=axis:Cross(guide).Unit
        local v=axis:Cross(u)
        rings[i]={}
        for k=0,sides-1 do
            local a=(k+.5)*2*pi/sides
            rings[i][k+1]=p+(u*cos(a)+v*sin(a)*(flatten or 1))*widths[i]
        end
    end
    for i=1,#rings-1 do
        for k=1,sides do
            local n=k%sides+1
            local col=tones[1+(k-1)%#tones]
            tri(m,name,rings[i][k],rings[i][n],rings[i+1][n],col,.045)
            tri(m,name,rings[i][k],rings[i+1][n],rings[i+1][k],col,.045)
        end
    end
end
local function relief(m,name,loop,peak,tones)
    for i,p in loop do tri(m,name,p,loop[i%#loop+1],peak,tones[1+(i-1)%#tones],.07) end
end
local function stroke(m,name,points,width,col)
    for i=1,#points-1 do rod(m,name,points[i],points[i+1],width,col) end
end
local brass,patina,umber=hex("B69459"),hex("4D8A86"),hex("695044")
local function targetFrame(t)
    if typeof(t)=="CFrame" then return t end
    if typeof(t)=="Vector3" then return C(t) end
    if typeof(t)=="Instance" and (t:IsA("BasePart") or t:IsA("Model")) then return t:GetPivot() end
    error("Expected a CFrame, Vector3, BasePart or Model")
end
local function smooth(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end

function Dragon.crackedTower(parent,rimCF)
    local m=group(nil,"Day 3 • Broken Watchtower")
    local shades={hex("505569"),hex("61677A"),hex("74788A"),hex("5E6274")}
    local rng=Random.new(301)
    for row=0,5 do
        for i=0,15 do
            local theta=(i+(row%2)*.38)*pi/8
            local gap=math.abs(math.atan2(sin(theta-pi),cos(theta-pi)))
            if not ((row>=4 and gap<.44) or (row==5 and (i%3==0 or gap<.79))) then
                local radius=15.7+(row==4 and .65 or 0)
                local cf=C(sin(theta)*radius,-24+row*4.15,cos(theta)*radius)*A(0,theta,0)
                local p=part(m,"Broken ashlar",V(6.42,4.02,3.8),cf,shades[rng:NextInteger(1,4)],nil,Enum.Material.Slate)
                p.CanCollide=true
                if row==5 then
                    part(m,"Weather cap",V(6.78,.7,4.24),cf*C(0,2.22,0),shades[3])
                end
            end
        end
    end
    for _,s in {-1,1} do
        for i=0,3 do
            local slab=part(m,"Fractured landing",V(6.8,.92,6.9),C(s*7.3,-.87,-10.35+i*6.8)*A(0,s*.026,0),shades[2+i%3],nil,Enum.Material.Slate)
            slab.CanCollide=true
        end
        part(m,"Cracked corbel",V(5,3.6,19),C(s*8.2,-3,0),shades[1],nil,Enum.Material.Slate)
    end
    -- Broken lancets occupy the exterior faces, with a visible reveal and separate voussoirs.
    for i=0,7 do
        local angle=i*pi/4
        local face=C(sin(angle)*17.75,-13.2,cos(angle)*17.75)*A(0,angle,0)
        local function localPoint(x,y,z) return face:PointToWorldSpace(V(x,y,z)) end
        part(m,"Lancet recess",V(3.5,5.2,.23),face*C(0,0,.02),hex("242F40"))
        tri(m,"Pointed recess",localPoint(-1.75,2.5,.14),localPoint(1.75,2.5,.14),localPoint(0,4.15,.14),hex("242F40"))
        for _,s in {-1,1} do
            for j=0,2 do part(m,"Carved jamb",V(.72,1.65,.80),face*C(s*2,-1.78+j*1.7,.25),shades[2+j%2],nil,Enum.Material.Limestone) end
            stroke(m,"Archivolt",{localPoint(s*2,2.54,.50),localPoint(s*1.66,3.36,.5),localPoint(s*.9,4.05,.5),localPoint(0,4.58,.5)},.55,shades[3])
            rod(m,"Rose tracery",localPoint(0,.75,.32),localPoint(s*1.18,2.1,.32),.18,brass)
            rod(m,"Stone mullion",localPoint(s*.95,-2.45,.27),localPoint(s*.95,1.83,.27),.19,shades[3])
        end
        part(m,"Deep drip sill",V(5.35,.52,1.54),face*C(0,-2.85,.37),shades[3],nil,Enum.Material.Limestone)
        if i%2==0 then
            for _,s in {-1,1} do
                local rib={localPoint(s*3.34,-11,2.9),localPoint(s*3.3,-5.1,1.48),localPoint(s*3.25,1.9,.7)}
                sweep(m,"Tapered buttress",rib,{1.16,.87,.55},{shades[1],shades[2],shades[3]},4)
            end
        end
        if i==3 or i==4 or i==5 then
            local pts={localPoint(-2.9,9.1,.22),localPoint(-1.5,7.9,.48),localPoint(-1.9,6.85,.54),localPoint(-.35,5.2,.58),localPoint(-.65,4.52,.52)}
            stroke(m,"Split mortar",pts,.48,hex("29313B"))
            stroke(m,"Blue light in the split",pts,.15,hex("59CDD0"))
        end
    end
    for i=0,15 do
        local a=i*pi/8
        local cf=C(sin(a)*16.65,-7,cos(a)*16.65)*A(0,a,0)
        part(m,"Chamfered belt course",V(6.72,.62,2.15),cf,shades[3],nil,Enum.Material.Limestone)
        if i%3==1 then
            local face=cf*C(0,-1.5,1.18)
            part(m,"Relic enamel",V(1.35,1.35,.28),face*A(0,0,pi/4),patina)
            part(m,"Relic lozenge",V(.58,.58,.34),face*C(0,0,.08)*A(0,0,pi/4),brass)
        end
    end
    m.WorldPivot=C()
    m:PivotTo(rimCF)
    m.Parent=parent
    return m
end

function Dragon.new(parent,origin)
    origin=origin or C()
    local model=group(nil,"Day 3 • Ossuary Wyrm")
    local nodes={}
    local function joint(name,parentNode,point)
        local j={model=group(model,name),parent=parentNode,bind=C(point),pose=C(),parts={}}
        j.offset=parentNode and parentNode.bind:ToObjectSpace(j.bind) or j.bind
        table.insert(nodes,j)
        return j
    end
    local body=joint("Thorax",nil,V(0,14,0))
    local m=body.model
    for i=0,8 do
        local z=-6.5+i*2.05
        local y=16.9-1.2*(i/8)^2
        oval(m,"Intervertebral disc",V(0,y,z),V(3.2,2.25,2.6),seam)
        oval(m,"Saddle vertebra",V(0,y+.16,z-.48),V(4.3,3.25,2.45),bone)
        tine(m,"Neural spine",V(0,y+1,z),V(0,y+4.6-i*.15,z+1.65),1.05,old)
        if i<7 then
            local w=4.6+2.2*sin((i+.45)/7*pi)
            for _,s in {-1,1} do
                local a,b,c,d=V(s*1.4,y,z),V(s*(w-.3),y-.9,z+.35),V(s*w,y-4.1,z+1),V(s*1.0,y-6.3,z+.2)
                shaft(m,"Costal arch",a,b,1.15,light)
                shaft(m,"Costal arch",b,c,1.03,bone)
                shaft(m,"Costal arch",c,d,.88,old)
            end
        end
    end
    shaft(m,"Keel",V(0,10.4,-6.4),V(0,9.8,6.2),2.1,old)
    local necks={}
    local path={V(0,16.4,-6.8),V(0,19.2,-10),V(0,21.1,-14.2),V(0,21.5,-18)}
    local parentJoint=body
    for i=1,3 do
        local j=joint("Neck "..i,parentJoint,path[i])
        necks[i],parentJoint=j,j
        shaft(j.model,"Cervical arch",path[i],path[i+1],3.2-i*.23,bone)
        oval(j.model,"Articulation",path[i],V(3.75,3.6,3.4),old)
        tine(j.model,"Crest",path[i]+V(0,1,0),path[i]+V(0,4,1.8),1.1,light)
    end
    local head=joint("Crown skull",parentJoint,path[4])
    m=head.model
    -- Sculpted faceted shell, from the occiput through the cheekbones to the muzzle.
    local rings={}
    for _,spec in {{-15.9,22,3.1,2.1},{-18.7,22.3,4.45,3.5},{-22.1,21.8,4.1,2.9},{-24.6,20.6,2.7,1.7},{-28.1,20.45,2.35,1.35}} do
        local z,y,w,h=table.unpack(spec)
        local ring={}
        for _,xy in {{-.62,1},{.62,1},{1,.43},{.98,-.35},{.54,-1},{-.54,-1},{-.98,-.35},{-1,.43}} do
            table.insert(ring,V(w*xy[1],y+h*xy[2],z))
        end
        table.insert(rings,ring)
    end
    for i,r in rings do
        for k,a in r do
            local n=k%8+1
            if i<#rings then
                local col=({light,bone,bone,old,old,old,bone,bone})[k]
                tri(m,"Cranial plate",a,r[n],rings[i+1][n],col)
                tri(m,"Cranial plate",a,rings[i+1][n],rings[i+1][k],col)
            else tri(m,"Muzzle plane",a,r[n],V(0,20.45,-28.16),bone) end
        end
    end
    -- Lay each fissure and pore on the actual triangular skull surface, in barycentric coordinates.
    local fossils=Random.new(3203)
    for i=1,#rings-1 do for k=1,8 do
        if k~=4 and k~=5 then
            local n=k%8+1
            local a,b,c=rings[i][k],rings[i][n],rings[i+1][n]
            local normal=(b-a):Cross(c-a).Unit
            if normal:Dot((a+b+c)/3-V(0,21,(a.Z+b.Z+c.Z)/3))<0 then normal=-normal end
            local function surface(u,v) return a+(b-a)*u+(c-a)*v+normal*.11 end
            if (i+k)%3~=1 then
                local p=surface(.17,.18)
                stroke(m,"Hairline cranial fissure",{p,surface(.30,.29),surface(.25,.40),surface(.36,.48)},.075,hex("876C55"))
                stroke(m,"Fissure spur",{surface(.30,.29),surface(.39,.23)},.06,old)
            end
            for j=1,2 do
                local p=surface(fossils:NextNumber(.09,.34),fossils:NextNumber(.11,.52))
                local cf=CFrame.lookAt(p,p+normal)
                oval(m,"Bone pore",p,V(.10+j*.06,.08+j*.04,.045),hex("AE926F"),cf.Rotation)
            end
        end
    end end
    local jaw=joint("Mandible",head,V(0,19.6,-17.7))
    for _,s in {-1,1} do
        local socket=V(4.04*s,22.24,-21.35)
        local face=A(0,rad(12*s),rad(9*s))
        oval(m,"Recessed orbit",socket,V(.88,3.85,4.75),ink,face)
        oval(m,"Inner orbital shadow",socket+V(.29*s,-.12,-.19),V(.72,2.84,3.68),hex("185E68"),face)
        oval(m,"Witchlight",socket+V(.48*s,-.14,-.36),V(.65,1.92,2.7),cyan,face,Enum.Material.Neon)
        oval(m,"Slit iris",socket+V(.77*s,-.18,-.65),V(.27,1.51,.41),ink,face)
        oval(m,"Iris catchlight",socket+V(.87*s,.22,-.98),V(.22,.48,.50),ice,face,Enum.Material.Neon)
        sweep(m,"Knife-edged supraorbital brow",{V(s*3.15,24.46,-17.91),V(s*4.25,24.47,-19.54),V(s*4.54,23.67,-21.33),V(s*3.89,22.4,-23.51)},{.67,1.20,.84,.14},{light,bone,old},5,.57)
        sweep(m,"Nasal spire",{V(s*1.85,21.58,-26.26),V(s*2.01,22.98,-25.89),V(s*2.29,23.77,-24.94)},{.66,.40,.024},{bone,old,light},5)
        oval(m,"Nostril",V(s*1.18,20.84,-28.22),V(1.08,.86,.28),ink,A(0,0,s*.32))
        shaft(jaw.model,"Jaw rail",V(3.25*s,19.3,-18.2),V(1.95*s,17.97,-27),1.34,bone)
        oval(jaw.model,"Jaw hinge",V(3.4*s,19.5,-18.6),V(1.65,2,2),old)
        for i=0,4 do
            local z=-22.25-i*1.2
            local x=s*(2.6-i*.12)
            tine(m,"Fang",V(x,19.65,z),V(x*.94,18.12-(i%2)*.45,z-.35),.54,light)
            if i%2==0 then tine(jaw.model,"Lower fang",V(x*.86,18.14,z-.5),V(x*.85,19.12,z-.72),.34,light) end
        end
        -- An open temporal cavity and layered zygomatic arch break the old slab silhouette.
        local function side(x,y,z) return V(s*x,y,z) end
        local socketLine={side(4.34,23.9,-19.6),side(4.75,23.43,-20.8),side(4.50,22.98,-22.44),side(3.65,22.27,-23.55)}
        stroke(m,"Orbital lip",socketLine,.68,light)
        stroke(m,"Lower orbital rim",{side(3.98,22.03,-19.4),side(4.34,20.93,-20.1),side(4.24,20.65,-21.7),side(3.76,21.1,-23)},.42,old)
        relief(m,"Temple excavation",{side(3.97,23.64,-18.15),side(3.78,23.57,-16.49),side(3.3,21.03,-16.41),side(3.92,21.18,-18.2)},side(4.13,22.38,-17.43),{ink,umber,seam})
        sweep(m,"Cheek arcade",{side(3.43,20.07,-16.6),side(4.65,20.92,-18.3),side(4.46,20.23,-21.8),side(2.93,19.73,-24.3)},{.59,.80,.57,.19},{old,bone,light},5,.78)
        for k=0,2 do
            local a=side(3.05+k*.38,23.15-k*.64,-17.2+k*.12)
            local b=a+V(s*(2.0+k*.35),1.5-k*.45,2.9+k*.55)
            sweep(m,"Flared occipital blade",{a,a:Lerp(b,.55)+V(0,.25,0),b},{.86-k*.10,.62-k*.08,.035},{bone,old,light},4,.52)
        end
        local muzzle={side(.44,22.04,-27.7),side(1.84,21.97,-26.38),side(2.42,22.21,-24.65),side(1.55,23.67,-22.88)}
        stroke(m,"Nasal ridge",muzzle,.31,light)
        for k=0,2 do
            local p=side(1.35+k*.28,21.64+k*.16,-26.7+k*.93)
            stroke(m,"Nasal suture",{p,p+V(s*.45,-.1,.18),p+V(s*.68,-.37,.37)},.105,seam)
        end
        relief(jaw.model,"Mandibular plate",{side(2.98,19.44,-17.94),side(3.56,19.24,-20.83),side(2.21,18.52,-26.65),side(2.14,17.57,-26.51),side(2.78,17.89,-20.32)},side(3.49,18.6,-21.57),{bone,old,light,old})
        rod(jaw.model,"Hinge washer",side(3.4,19.38,-18.37),side(3.89,19.38,-18.37),1.29,umber)
        rod(jaw.model,"Hinge fossil",side(3.8,19.38,-18.37),side(3.99,19.38,-18.37),.83,brass)
        local roots={side(2.71,24.40,-18.57),side(4.14,27.15,-17.1),side(5.92,28.93,-13.9),side(6.72,29.76,-10.72),side(6.4,30.48,-8.62)}
        if s<0 then roots[5]=side(6.83,30.06,-9.83) end
        sweep(m,"Swept basalt horn",roots,{1.48,1.34,.99,.51,s<0 and .26 or .025},{horn,hex("8C716D"),hex("A38A7C"),horn,hex("5B5360")},6)
        for k=1,3 do
            local q=roots[k]:Lerp(roots[k+1],.53)
            local axis=(roots[k+1]-roots[k]).Unit
            rod(m,"Horn annulus",q-axis*.12,q+axis*.12,3.05-k*.47,old)
        end
        local h1,h2,h3=V(2.7*s,24.25,-18.4),V(4.7*s,27.8,-15.15),V(6*s,29.6,-10.8)
        oval(m,"Coronet boss",h1,V(3.25,2.45,3.1),old)
        for k=0,2 do
            local collar=h1:Lerp(h2,k*.27)
            rod(m,"Horn growth ring",collar,collar+(h2-h1).Unit*.38,2.65-k*.15,old)
        end
        tine(m,"Inner horn spur",h2+V(-s*.55,-.37,.2),h2+V(-s*.85,1.3,2.6),.54,hornTip)
        tine(m,"Cheek prong",V(s*3.6,21.1,-17.8),V(s*6.95,23,-13.6),1.55,bone)
    end
    for _,s in {-1,1} do
        relief(m,"Grooved hard palate",{V(s*2.88,19.34,-20.15),V(s*2.12,19.15,-27.63),V(s*.32,19.15,-27.7),V(0,19.55,-20.3)},V(s*1.26,19.83,-23.26),{umber,seam,old})
        relief(jaw.model,"Dentary shelf",{V(s*2.81,18.74,-19.63),V(s*2.16,18.3,-26.4),V(s*.16,18.08,-27.1),V(s*.68,18.47,-21.1)},V(s*1.33,18.62,-23.85),{old,bone,umber})
        for j=0,4 do
            rod(m,"Palate ridge",V(s*.36,19.48,-21-j*1.28),V(s*1.97,19.39,-21.35-j*1.28),.15,old)
        end
        sweep(m,"Swept crown thorn",{V(s*1.71,24.78,-17.0),V(s*2.05,26.44,-15.57),V(s*2.28,27.05,-13.35)},{.81,.59,.04},{old,bone,light},5)
    end
    shaft(jaw.model,"Chin",V(-1.95,17.97,-27),V(1.95,17.97,-27),1.35,light)
    relief(m,"Frontal shield",{V(0,25.91,-17.66),V(2.85,25.32,-18.73),V(2.10,24.68,-21.46),V(0,23.3,-24.2),V(-2.10,24.68,-21.46),V(-2.85,25.32,-18.73)},V(0,26.01,-19.75),{light,bone,light,bone})
    stroke(m,"Forked frontal suture",{V(0,25.98,-18.35),V(.37,26.08,-19.56),V(-.2,25.64,-20.48),V(.14,24.73,-22.01)},.14,seam)
    oval(body.model,"Heartstone setting",V(0,13.41,-3.65),V(3.8,4.1,3.1),hex("42535D"))
    oval(body.model,"Captive heartstone",V(0,13.71,-4.85),V(2.15,2.83,1.41),hex("59CBD0"),A(0,0,.24),Enum.Material.Neon)
    for _,s in {-1,1} do
        sweep(body.model,"Shoulder blade",{V(s*1.9,16.22,-7.41),V(s*4.2,17.96,-4.7),V(s*5.15,17.14,-1.05)},{.99,2.05,.42},{light,bone,old},5,.58)
        sweep(body.model,"Iliac crest",{V(s*1.1,15.6,6.13),V(s*3.62,16.12,8.24),V(s*4.15,15.93,10.91)},{.85,1.65,.27},{bone,light,old},5,.60)
        stroke(body.model,"Wishbone",{V(0,11.55,-7.7),V(s*2.6,12.8,-7.32),V(s*4.95,15.75,-5.6)},1.02,bone)
    end
    local wings,legs,tails={},{},{}
    for _,s in {-1,1} do
        local a,b,c=V(s*3.8,17,-4.1),V(s*15,22.4,2.7),V(s*28,31.5,-10.8)
        local arm=joint("Wing humerus "..s,body,a)
        local hand=joint("Wing fan "..s,arm,b)
        wings[s]={arm,hand}
        shaft(arm.model,"Humerus",a,b,2.75,light)
        shaft(hand.model,"Radius",b,c,2.03,bone)
        shaft(hand.model,"Ulna",b+V(0,-1,1.4),c+V(0,-.7,1.1),1.05,old)
        local tips={V(s*60,20,1.5),V(s*49,15.8,12.2),V(s*36,13,19.5),V(s*21.5,11,18.5),V(s*12.8,13.7,12.5)}
        local bends={V(s*45,29,-6.4),V(s*40,24.2,3.8),V(s*33,22,9.5),V(s*24.1,19.2,9),b}
        for i,tip in tips do
            local mid=bends[i]
            shaft(hand.model,"Long metacarpal",c,mid,i==1 and 1.83 or 1.15, i==1 and light or bone)
            tine(hand.model,"Finger spar",mid,tip,i==1 and 1.12 or .81,light)
            if i<#tips then
                local nextTip,nextMid=tips[i+1],bends[i+1]
                local scallop=(tip+nextTip)/2
                scallop=scallop:Lerp(c,.26)
                local crease=(mid+nextMid)/2+V(0,-2,0)
                local col=wingColors[i]
                local offset=V(0,.22,0)
                -- Fine webbing follows the camber. One torn cell is an actual opening.
                for j=1,3 do
                    local e=mid:Lerp(nextMid,j/4)
                    local edge=tip:Lerp(nextTip,j/4):Lerp(c,.16+.10*sin(j*pi/4))
                    stroke(hand.model,"Raised membrane vein",{c:Lerp(e,.42)+offset,e+offset,edge+offset},j==2 and .29 or .19,hex("A68A8A"))
                end
                for k=1,2 do
                    local p=mid:Lerp(tip,k*.26)
                    local q=crease:Lerp(scallop,k*.28)
                    stroke(hand.model,"Sail fold",{p+offset,p:Lerp(q,.54)+V(0,.13,0),q+offset},.12,hex("726474"))
                end
                for _,t in {{c,mid,crease},{c,crease,nextMid},{mid,tip,scallop},{mid,scallop,crease},{crease,scallop,nextMid},{nextMid,scallop,nextTip}} do
                    if t[1]==mid and t[2]==tip and (i+s)%2==0 then
                        local center=(t[1]+t[2]+t[3])/3
                        local hole={t[1]:Lerp(center,.68),t[2]:Lerp(center,.49),t[3]:Lerp(center,.77)}
                        for n=1,3 do local j=n%3+1
                            tri(hand.model,"Torn web",t[n],t[j],hole[j],col,.13)
                            tri(hand.model,"Torn web",t[n],hole[j],hole[n],col,.13)
                            rod(hand.model,"Frayed tear",hole[n],hole[j],.15,hex("A49491"))
                        end
                    else tri(hand.model,"Tattered sail",t[1],t[2],t[3],col,.19) end
                end
                rod(hand.model,"Trailing hem",tip,scallop,.26,horn)
                rod(hand.model,"Trailing hem",scallop,nextTip,.26,horn)
            end
        end
        tri(arm.model,"Axillary skin",a,b,V(s*5,14.4,6.1),wingColors[4],.2)
        tine(hand.model,"Wrist talon",c,c+V(s*2,3.6,-3.2),1.1,light)
        for _,rear in {false,true} do
            local z=rear and 8.7 or -4.7
            local hip=V(s*(rear and 3.3 or 4.2),rear and 15.4 or 14.5,z)
            local knee=hip+V(s*2.35,-5.3,rear and -2.9 or 2.8)
            local ankle=V(s*6.5,3.5,z+(rear and 2.4 or -.5))
            local foot=ankle+V(s*.15,-2.65,-.68)
            local j=joint((rear and "Pelvis " or "Scapula ")..s,body,hip)
            local shin=joint("Shin "..s.." "..tostring(rear),j,knee)
            table.insert(legs,{j,shin,s,rear})
            shaft(j.model,"Long bone",hip,knee,rear and 2.65 or 2.0,bone)
            shaft(shin.model,"Tibia",knee,ankle,1.48,light)
            shaft(shin.model,"Fibula",knee+V(s*.85,.23,.3),ankle+V(s*.66,.15,.5),.68,old)
            shaft(shin.model,"Ankle",ankle,foot,1.48,bone)
            for k=-1,1 do
                local knuckle=foot+V(k*1.05,0,-1.1)
                shaft(shin.model,"Toe",foot,knuckle,.72,old)
                tine(shin.model,"Talon",knuckle,knuckle+V(k*.56,-.6,-2.05),.54,light)
            end
        end
    end
    local last=body
    for i=1,9 do
        local at=V(.062*(i-1)^2,15.4-(i-1)*.62,10+(i-1)*3.4)
        local nextAt=V(.062*i^2,15.4-i*.62,10+i*3.4)
        local j=joint("Caudal "..tostring(i),last,at)
        last,tails[i]=j,j
        local w=3.1-i*.225
        shaft(j.model,"Caudal link",at,nextAt,w,bone)
        tine(j.model,"Saw spine",at,at+V(0,3.6+i*.08,1.9),w*.47,old)
        if i==9 then
            for _,s in {-1,1} do sweep(j.model,"Caudal fan blade",{at,nextAt+V(s*1.26,.22,1),nextAt+V(s*3.53,1.16,3),nextAt+V(s*3.08,1.39,4.37)},{.83,1.03,.57,.03},{old,bone,light},4,.51) end
        end
        if i>=6 then for _,s in {-1,1} do tine(j.model,"Tail barb",at,at+V(s*(2.1+i*.12),1.7,2.2),.8,light) end end
    end
    for _,j in nodes do
        for _,p in j.model:GetChildren() do
            if p:IsA("BasePart") then table.insert(j.parts,{p,j.bind:ToObjectSpace(p.CFrame)}) end
        end
    end
    model.WorldPivot=C()
    model:PivotTo(origin)
    model.Parent=parent
    local api={Model=model}
    local base,mode,clock,rate,held=origin,"idle",0,1,false
    local gaze,startCF,goal,currentBase=nil,base,base,base
    local parts,frames={},{}
    for _,j in nodes do for _,pair in j.parts do table.insert(parts,pair[1]) end end
    local function render(t)
        local fly,fold,raise,open,step=0,0,0,.05,0
        local root=base
        local brace,reach,wrist,bank=0,0,0,0
        if mode=="climbOut" then
            local up=smooth(t/2.1)
            local pull=smooth((t-.85)/1.7)
            root=base*C(0,-23+27*up+2*sin(pi*up),5-9*pull)
            fold=1-smooth((t-.65)/1.7)
            reach=sin(pi*smooth(t/.83))+.65*sin(pi*smooth((t-.85)/.72))
            brace=sin(pi*smooth((t-.43)/.94))
            wrist=.31*smooth((t-.66)/.62)*(1-smooth((t-1.42)/.69))
            bank=.045*sin(t*3.4)*sin(pi*up)
            raise=.26*sin(pi*up)
            step=sin(t*5)*sin(pi*up)
            raise+=.19*sin(pi*smooth((t-.2)/1.05))-.13*sin(pi*smooth((t-1.25)/.85))
        elseif mode=="flap" then
            local phase=t*rate*4.7
            fly=.83*sin(phase)+.17*sin(phase*2-.6)
            wrist=.30*sin(phase-.73)
            bank=.025*sin(phase*.5)
            root=base*C(0,1.05*(1-cos(t*rate*4.7)),0)
        elseif mode=="roar" then
            local beat=smooth(t/.55)*(1-smooth((t-1.25)/.8))
            raise,open=.38*beat,.06+.76*beat
            fly=.26*beat
            open+=.025*sin(t*32)*beat
            brace=.64*sin(pi*smooth(t/.59))+.25*beat
            wrist=.16*beat
        elseif mode=="land" then
            local u=math.clamp(t/2.2,0,1)
            root=startCF:Lerp(goal,smooth(u))*C(0,4.3*sin(pi*u),0)
            fly=.45*sin(3*pi*u)*(1-u)
            fold=.22*smooth(u)
            brace=.85*sin(pi*smooth((u-.63)/.36))
            wrist=.23*sin(pi*u)
        end
        currentBase=root
        local breath=.09*sin(2*t)
        body.pose=C(0,breath-.57*brace,0)*A(.008*sin(t*1.65)-.045*brace,0,bank)
        local yaw,pitch=0,0
        if gaze and (typeof(gaze)~="Instance" or gaze.Parent) then
            local v=root:PointToObjectSpace(targetFrame(gaze).Position)-path[1]
            if v.Magnitude>.02 then yaw=math.clamp(math.atan2(-v.X,-v.Z),-1.2,1.2); pitch=math.clamp(math.atan2(v.Y,math.sqrt(v.X*v.X+v.Z*v.Z)),-1.05,.75) end
        end
        for i,j in necks do j.pose=A((pitch+raise)/4+.012*sin(1.7*t-.4*i),yaw/4,0) end
        head.pose=A((pitch+raise)/4,yaw/4,.028*sin(t*.85))
        jaw.pose=A(-open,0,0)
        for s,w in wings do
            w[1].pose=A(0,-s*fold*.83,s*(fly*.36+.028*sin(t*1.4)))
            w[2].pose=A(.11*wrist,-s*(fold*.65+.23*wrist),s*(fly*.22+wrist+.045*sin(t*1.4-.6)))
        end
        for _,l in legs do
            l[1].pose=A(step*l[3]*(l[4] and .33 or -.42)+.13*math.abs(fly)+(l[4] and .16*brace or .52*reach),0,0)
            l[2].pose=A(-step*l[3]*.24-(l[4] and .24*brace or .34*reach),0,0)
        end
        for i,j in tails do j.pose=A(.02*sin(t*1.4-i*.34),.048*sin(t*1.15-i*.39),0) end
        local index=0
        for _,j in nodes do
            j.world=(j.parent and j.parent.world or root)*j.offset*j.pose
            for _,pair in j.parts do
                index+=1;frames[index]=j.world*pair[2]
            end
        end
        if model:IsDescendantOf(workspace) then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
        else for i,p in parts do p.CFrame=frames[i] end end
        model.WorldPivot=root
    end
    local function cue(name)
        base=currentBase
        mode,clock,held=name,0,false
        render(0)
    end
    function api:climbOut() cue("climbOut") end
    function api:flap(speed) rate=math.clamp(speed or 1,.05,8); cue("flap") end
    function api:roar() cue("roar") end
    function api:land(target)
        startCF=currentBase
        goal=targetFrame(target)
        if typeof(target)=="Vector3" then goal=C(target)*currentBase.Rotation end
        cue("land")
    end
    function api:lookAt(target) gaze=target;render(clock) end
    function api:idle() cue("idle") end
    function api:seek(t) clock,held=math.max(0,t),true;render(clock) end
    function api:resume() held=false end
    local conn=RunService.Heartbeat:Connect(function(dt)
        if held or not model.Parent then return end
        clock+=dt
        render(clock)
        if (mode=="land" and clock>=2.2) or (mode=="climbOut" and clock>=2.55) or (mode=="roar" and clock>=2.1) then cue("idle") end
    end)
    model.Destroying:Once(function() conn:Disconnect() end)
    function api:destroy() conn:Disconnect();model:Destroy() end
    render(0)
    return api
end
return Dragon


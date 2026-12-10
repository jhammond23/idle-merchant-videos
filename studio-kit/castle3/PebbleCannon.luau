-- The Last Castle | Pebble's cannon
-- local rig = require(PebbleCannon).new(workspace, CFrame.new(0, 2, 0))
-- rig.aim(12, 0)                 -- degrees; -Z is forward, positive yaw turns left
-- local shot = rig.fire(giantHead) -- Vector3, BasePart or Model; snapshots the mark
-- rig.Impact:Connect(function(position, target) ... end) -- cue the giant's fall
-- For a film frame: shot:seek(0.09). Use shot:resume() to run from that frame.
-- Move the complete actor with rig.Model:PivotTo(cf); the pivot is at the foot.

local RunService = game:GetService("RunService")
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local function hex(s) return Color3.fromHex(s) end
local ivory, honey, caramel = hex("FFF0C6"), hex("F4CE88"), hex("B97238")
local cheek, cocoa, ink = hex("F5A396"), hex("854F3D"), hex("221C25")
local oak, oakLight, endGrain = hex("914727"), hex("BA6935"), hex("E79B56")
local saddle, stitch = hex("63392E"), hex("D99253")
local iron, gunmetal, highlight = hex("293841"), hex("415963"), hex("627B7F")
local bronze, brass, gold = hex("8F5428"), hex("D79943"), hex("FFCC6E")
local ember, sun, white = hex("FF792C"), hex("FFC356"), hex("FFF4CD")
local zAxis = V(0, 0, 1)

local function group(name, parent)
    local m = Instance.new("Model")
    m.Name, m.Parent = name, parent
    return m
end

local function block(parent, name, size, frame, color, material)
    local p = Instance.new("Part")
    p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = name, true, false, false, false
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Size, p.CFrame, p.Color, p.Material = size, frame, color, material or M.SmoothPlastic
    p.Parent = parent
    return p
end

local function oval(parent, name, size, frame, color, material)
    local p = block(parent, name, size, frame, color, material)
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
    return p
end

local function rod(parent, name, a, b, diameter, color, material)
    local axis = b - a
    local frame = CFrame.lookAt((a + b) * 0.5, b, math.abs(axis.Unit.Y) > 0.98 and zAxis or Vector3.yAxis)
    local p = block(parent, name, V(axis.Magnitude, diameter, diameter), frame * rot(0, pi/2, 0), color, material)
    p.Shape = Enum.PartType.Cylinder
    return p
end

local function bar(parent, name, a, b, width, thick, color, up, material)
    return block(parent, name, V(width, thick, (b - a).Magnitude + 0.012),
        CFrame.lookAt((a+b)/2, b, up), color, material)
end

local function roller(parent, name, z1, z2, radius, color)
    return rod(parent, name, V(0,0,z1), V(0,0,z2), radius*2, color, M.Metal)
end

local function nameplate(parent, side)
    local center = V(side*1.326, 3.195, 0.55)
    local face = CFrame.lookAt(center, center + V(side,0,0))
    block(parent, "Plaque bevel", V(1.97,0.50,0.08), face, bronze, M.Metal)
    local plate = block(parent, "KING HURLEY", V(1.90,0.424,0.045), face*CF(0,0,-0.055), gold, M.Metal)
    local gui = Instance.new("SurfaceGui")
    gui.Face, gui.CanvasSize, gui.LightInfluence = Enum.NormalId.Front, Vector2.new(570,126), 0.18
    gui.Parent = plate
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency, label.Size = 1, UDim2.fromScale(0.87,0.96)
    label.Position, label.Font = UDim2.fromScale(0.065,0.02), Enum.Font.GothamBlack
    label.Text, label.TextColor3, label.TextScaled = "KING HURLEY", hex("422E26"), true
    label.Parent = gui
    for _, x in {-0.89, 0.89} do
        oval(parent,"Plate pin", V(0.075,0.075,0.034), face*CF(x,0,-0.082), bronze, M.Metal)
    end
end

local function buildPebble(body, shell)
    -- The castle actor faces -Z. His twin amber whorls, stalk-eye glints and blush
    -- follow CreatureLib.Pebble. The extended foot carries the heavier saddle.
    oval(body,"Foot | honey sole",V(2.23,0.48,5.76),CF(0,0.25,0.14),honey)
    oval(body,"Foot | mantle",V(2.28,0.80,5.50),CF(0,0.48,0.10),ivory)
    oval(body,"Tail",V(1.13,0.49,1.82),CF(0,0.39,2.38)*rot(rad(-7),0,0),ivory)
    oval(body,"Neck",V(1.41,1.85,1.54),CF(0,1.19,-1.69)*rot(rad(-20),0,0),ivory)
    oval(body,"Head",V(1.89,1.50,1.52),CF(0,1.79,-2.14),ivory)
    for _,s in {-1,1} do
        local base, elbow, top = V(s*0.42,2.15,-2.12), V(s*0.60,2.76,-2.19), V(s*0.85,3.54+s*0.10,-2.23-s*0.14)
        rod(body,"Eyestalk",base,elbow,0.27,honey)
        rod(body,"Eyestalk tip",elbow,top,0.245,ivory)
        oval(body,"Stalk joint",V(0.27,0.27,0.27),CF(elbow),ivory)
        oval(body,"Eye cup",V(0.78,0.81,0.74),CF(top),honey)
        oval(body,"Eye",V(0.74,0.75,0.66),CF(top+V(0,0.045,-0.105)),Color3.new(1,0.99,0.95))
        local gaze = CF(top+V(0.085+s*0.025,0.035,-0.388))*rot(0,-0.25-s*0.07,0)
        oval(body,"Iris",V(0.48,0.53,0.15),gaze,cocoa)
        oval(body,"Pupil",V(0.38,0.445,0.12),gaze*CF(0,0.012,-0.055),ink)
        oval(body,"Eye glint",V(0.138,0.145,0.055),gaze*CF(-0.065,0.11,-0.11),Color3.new(1,1,1))
        oval(body,"Eye glint small",V(0.055,0.055,0.028),gaze*CF(0.069,-0.08,-0.115),white)
        oval(body,"Rosy cheek",V(0.42,0.235,0.12),CF(s*0.61,1.71,-2.67)*rot(0,-s*0.58,0),cheek)
        for i=1,3 do
            oval(body,"Foot dapple",V(0.065,0.13-i*0.015,0.19),CF(s*(1.09-i*0.05),0.54,0.45+i*0.47),honey)
        end
    end
    for j=1,10 do
        local function smile(i)
            local t = i/10*2-1
            return V(t*0.37,1.54+0.13*t*t,-2.859+0.068*t*t)
        end
        rod(body,"Smile",smile(j-1),smile(j),0.059,cocoa)
    end
    local sy, sz = 1.65, 0.55
    oval(shell,"Shell | golden biscuit",V(2.48,2.93,3.04),CF(0,sy,sz),honey)
    -- Follow the curved surface, so the spiral is legible from either side.
    for _,s in {-1,1} do
        local function curl(t)
            local r = 0.04+1.18*t
            local a = -1.9+t*pi*3.42
            local dy,dz = sin(a)*r, cos(a)*r
            local x = 1.24*math.sqrt(math.max(0,1-(dy/1.465)^2-(dz/1.52)^2))
            return V(s*(x+0.052),sy+dy,sz+dz)
        end
        for i=1,52 do
            local a,b=curl((i-1)/52),curl(i/52)
            local d=0.105+i*0.0011
            rod(shell,"Amber whorl",a,b,d,caramel)
            oval(shell,"Whorl joint",V(d,d,d),CF(a),caramel)
        end
    end
end

local function buildSaddle(saddleModel)
    -- Two broad girths follow cross-sections of the shell; each has its own keeper.
    for _,dz in {-0.89,0.89} do
        local k=math.sqrt(1-(dz/1.52)^2)
        local function path(a)
            return V((1.24*k+0.042)*cos(a),1.65+(1.465*k+0.035)*sin(a),0.55+dz)
        end
        for i=1,24 do
            local a,b=(i-1)*pi/12,i*pi/12
            local mid=(a+b)*0.5
            local outward=V(cos(mid),sin(mid),0)
            bar(saddleModel,"Shell girth",path(a),path(b),0.26,0.085,saddle,outward,M.Leather)
        end
        for _,s in {-1,1} do
            local cf=CF(s*(1.24*k+0.11),1.72,0.55+dz)
            for _,h in {-1,1} do
                block(saddleModel,"Buckle side",V(0.074,0.37,0.06),cf*CF(0,0,h*0.16),brass,M.Metal)
                block(saddleModel,"Buckle bar",V(0.078,0.063,0.37),cf*CF(0,h*0.17,0),gold,M.Metal)
            end
            block(saddleModel,"Buckle tongue",V(0.086,0.18,0.048),cf*CF(s*0.02,0.04,0),gold,M.Metal)
        end
    end
    oval(saddleModel,"Saddle pad",V(2.69,0.49,3.10),CF(0,2.94,0.54),hex("854936"),M.Leather)
    for i=1,4 do
        block(saddleModel,"Oak bed plank",V(0.605,0.20,2.74),CF((i-2.5)*0.63,3.12,0.54),i%2==0 and oakLight or oak,M.Wood)
    end
    for _,s in {-1,1} do
        block(saddleModel,"Carriage rail",V(0.18,0.54,2.78),CF(s*1.215,3.18,0.54),oak,M.Wood)
        block(saddleModel,"Rail cap",V(0.21,0.085,2.80),CF(s*1.215,3.478,0.54),endGrain,M.Wood)
        for _,z in {-0.69,1.77} do
            block(saddleModel,"Brass corner band",V(0.205,0.54,0.12),CF(s*1.221,3.18,z),brass,M.Metal)
        end
        nameplate(saddleModel,s)
    end
    -- A visible three-ball pyramid sits on a rear outrigger.
    block(saddleModel,"Shot rack",V(1.86,0.14,0.94),CF(0,3.18,2.18),oakLight,M.Wood)
    for _,z in {1.80,2.57} do
        block(saddleModel,"Rack lip",V(1.86,0.17,0.10),CF(0,3.30,z),brass,M.Metal)
    end
    for _,p in {V(-0.29,3.53,2.2),V(0.29,3.53,2.2),V(0,3.99,2.2)} do
        oval(saddleModel,"Spare cannonball",V(0.59,0.59,0.59),CF(p),iron,M.Metal)
    end
end

local function buildTurret(turret, barrel)
    -- Turret and barrel are authored around the trunnion. Only the barrel kicks.
    rod(turret,"Turntable",V(0,-0.93,0),V(0,-0.79,0),1.85,bronze,M.Metal)
    for _,s in {-1,1} do
        local x=s*0.78
        block(turret,"Oak cheek",V(0.23,0.58,1.72),CF(x,-0.56,0.13),oakLight,M.Wood)
        for _,z in {-0.52,0.66} do
            bar(turret,"Carriage bracket",V(x,-0.58,z),V(x,-0.02,0),0.24,0.36,oakLight,Vector3.yAxis,M.Wood)
        end
        rod(turret,"Pivot boss",V(x-s*0.03,0,0),V(x+s*0.18,0,0),0.60,bronze,M.Metal)
        rod(turret,"Pivot rim",V(x+s*0.18,0,0),V(x+s*0.224,0,0),0.47,gold,M.Metal)
        rod(turret,"Enamel pivot medallion",V(x+s*0.22,0,0),V(x+s*0.265,0,0),0.38,hex("1C5258"),M.Metal)
        local seal=CFrame.lookAt(V(x+s*0.271,0,0),V(x+s,0,0))
        block(turret,"Crown seal | base",V(0.22,0.07,0.025),seal*CF(0,-0.034,0),gold,M.Metal)
        for i=-1,1 do
            block(turret,"Crown seal | point",V(0.048,0.12,0.028),seal*CF(i*0.078,0.026,0)*rot(0,0,-i*0.33),gold,M.Metal)
        end
    end
    oval(barrel,"Cast breech",V(1.53,1.53,1.39),CF(0,0,0.55),gunmetal,M.Metal)
    roller(barrel,"Breech reinforce",0.57,-0.40,0.723,gunmetal)
    roller(barrel,"Chase", -0.38,-2.00,0.58,gunmetal)
    roller(barrel,"Chase swell",-1.97,-2.32,0.64,gunmetal)
    -- Low longitudinal ribs catch a highlight along the chase even at phone size.
    for i=0,7 do
        local a=(i+0.5)*pi/4
        local n=V(cos(a),sin(a),0)
        local center=n*0.569
        bar(barrel,"Cast chase flute",center+V(0,0,-0.57),center+V(0,0,-1.48),0.085,0.047,highlight,n,M.Metal)
    end
    for _,band in {{0.70,0.756,0.13},{0.30,0.76,0.095},{-0.40,0.739,0.17},{-1.61,0.634,0.105},{-2.12,0.687,0.12}} do
        local z,r,w=band[1],band[2],band[3]
        roller(barrel,"Reinforcing hoop",z-w/2,z+w/2,r,bronze)
        roller(barrel,"Turned brass edge",z-w/2-0.008,z-w/2+0.035,r+0.015,gold)
    end
    for i=0,9 do
        local a=i*pi/5
        for _,zr in {{-0.40,0.743},{0.70,0.759},{-2.12,0.687}} do
            oval(barrel,"Hoop rivet",V(0.12,0.12,0.12),CF(zr[2]*cos(a),zr[2]*sin(a),zr[1]),brass,M.Metal)
        end
    end
    -- Open flared lip, built as a faceted annulus. The soot-black breech sits behind it.
    roller(barrel,"Bore shadow",-2.323,-2.33,0.603,hex("131B20"))
    for i=1,24 do
        local a=(i-0.5)*pi/12
        local n=V(cos(a),sin(a),0)
        local tangent=V(-sin(a),cos(a),0)
        local p=n*0.602+V(0,0,-2.26)
        local q=n*0.716+V(0,0,-2.65)
        bar(barrel,"Flared bronze bell",p,q,0.198,0.142,brass,n,M.Metal)
        local cf=CFrame.fromMatrix(q,tangent,n,-zAxis)
        block(barrel,"Muzzle | gold lip",V(0.211,0.168,0.105),cf,gold,M.Metal)
    end
    oval(barrel,"Cascabel",V(0.40,0.40,0.45),CF(0,0,1.29),brass,M.Metal)
    block(barrel,"Front sight",V(0.093,0.13,0.19),CF(0,0.713,-2.48),bronze,M.Metal)
    oval(barrel,"Sight bead",V(0.115,0.115,0.115),CF(0,0.804,-2.48),gold,M.Metal)
    local wick={V(0.24,0.60,0.73),V(0.31,0.94,0.88),V(0.40,1.07,1.06),V(0.53,1.03,1.23)}
    rod(barrel,"Fuse collar",wick[1],wick[1]:Lerp(wick[2],0.42),0.24,brass,M.Metal)
    for i=1,#wick-1 do rod(barrel,"Woven fuse",wick[i],wick[i+1],0.095,stitch,M.Fabric) end
    local tip=wick[#wick]
    oval(barrel,"Fuse ember",V(0.21,0.21,0.21),CF(tip),ember,M.Neon)
    oval(barrel,"Fuse spark",V(0.12,0.12,0.12),CF(tip+V(0.035,0.03,0.04)),sun,M.Neon)
    for i=1,5 do
        local n=V(cos(i*2.4),sin(i*2.4),0.28).Unit
        rod(barrel,"Fuse sparks",tip+n*0.14,tip+n*(i%2==0 and 0.27 or 0.21),0.034,sun,M.Neon)
    end
end

local function restParts(m)
    local parts={}
    for _,p in m:GetDescendants() do
        if p:IsA("BasePart") then
            table.insert(parts,{p=p, cf=p.CFrame, size=p.Size})
        end
    end
    return parts
end

local function positioned(parts, frame, scale)
    for _,item in parts do
        item.p.CFrame=frame*(item.cf.Rotation + item.cf.Position*scale)
    end
end

local function markPosition(target)
    if typeof(target)=="Vector3" then return target end
    if typeof(target)=="Instance" then
        if target:IsA("BasePart") then return target.Position end
        if target:IsA("Model") then return target:GetPivot().Position end
    end
    error("fire expects a world Vector3, BasePart or Model",3)
end

local trunnion=V(0,4.16,0.45)
local function new(parent, pivot)
    local model=group("PebbleCannon")
    local root=block(model,"Foot pivot",V(0.1,0.1,0.1),CF(),ivory)
    root.Transparency,model.PrimaryPart=1,root
    local body,shell=group("Pebble",model),group("Spiral shell",model)
    local saddleModel,turret,barrel=group("Saddle carriage",model),group("Swivel",model),group("Recoil barrel",model)
    buildPebble(body,shell)
    buildSaddle(saddleModel)
    buildTurret(turret,barrel)
    local skin,furniture,gun=restParts(body),restParts(turret),restParts(barrel)
    local impact=Instance.new("BindableEvent")
    impact.Name,impact.Parent="Impact",model
    local rig={Model=model,Impact=impact.Event}
    local pitch,yaw,active=16,0,nil
    local function pose(kick,squash)
        local scale=model:GetScale()
        local base=model:GetPivot()
        local mount=base*CF(trunnion*scale)*rot(0,rad(yaw),0)
        local bore=mount*rot(rad(pitch),0,0)*CF(0,0,kick*scale)
        positioned(furniture,mount,scale)
        positioned(gun,bore,scale)
        local shape=V(1+squash*0.49,1-squash,1+squash*0.30)
        for _,item in skin do
            item.p.Size=item.size*shape*scale
            item.p.CFrame=base*(item.cf.Rotation+item.cf.Position*shape*scale)
        end
        return bore*CF(0,0,-2.72*scale)
    end
    model:PivotTo(pivot or CF())
    pose(0,0)
    model.Parent=parent or workspace

    function rig.aim(pitchDegrees,yawDegrees)
        assert(typeof(pitchDegrees)=="number" and typeof(yawDegrees)=="number","aim takes pitch and yaw in degrees")
        pitch,yaw=math.clamp(pitchDegrees,-8,80),yawDegrees%360
        return pose(0,0)
    end
    function rig.fire(target)
        local destination=markPosition(target)
        if active then active:stop() end
        local scale=model:GetScale()
        local delta=model:GetPivot():PointToObjectSpace(destination)-trunnion*scale
        if delta.Magnitude<0.01 then error("target coincides with cannon pivot",2) end
        local muzzle=rig.aim(math.deg(math.atan2(delta.Y,Vector2.new(delta.X,delta.Z).Magnitude)),math.deg(math.atan2(-delta.X,-delta.Z)))
        local origin=muzzle.Position
        local finish=math.clamp((destination-origin).Magnitude/(95*scale),0.27,1.8)
        local control=origin+muzzle.LookVector*(destination-origin).Magnitude*0.42
        local fx=group("Shot",model.Parent)
        local flash=oval(fx,"White hot core",V(1,1,1),muzzle,white,M.Neon)
        local flame={}
        for i=1,6 do
            flame[i]=oval(fx,"Flash petal",V(1,1,1),muzzle,i%2==0 and ember or sun,M.Neon)
        end
        local smoke={}
        for i=1,15 do
            smoke[i]=oval(fx,"Smoke ring",V(1,1,1),muzzle,i%3==0 and hex("BFAE98") or hex("E4D6C0"),M.SmoothPlastic)
        end
        local ball=oval(fx,"Glowing shot",V(0.67,0.67,0.67)*scale,muzzle,hex("EF7634"),M.Metal)
        local halo=oval(fx,"Hot outer rim",V(0.74,0.74,0.74)*scale,muzzle,sun,M.Neon)
        local light=Instance.new("PointLight")
        light.Color,light.Brightness,light.Range,light.Parent=ember,1.35,4*scale,ball
        local streak=oval(fx,"Golden streak",V(1,1,1),muzzle,ember,M.Neon)
        local filament=oval(fx,"White tail core",V(1,1,1),muzzle,white,M.Neon)
        local a,b=Instance.new("Attachment"),Instance.new("Attachment")
        a.Position,b.Position=V(0,0.21,0)*scale,V(0,-0.21,0)*scale
        a.Parent,b.Parent=ball,ball
        local trail=Instance.new("Trail")
        trail.Attachment0,trail.Attachment1=a,b
        trail.Lifetime,trail.LightEmission,trail.FaceCamera=0.14,1,true
        trail.Color=ColorSequence.new(white,ember)
        trail.Transparency=NumberSequence.new(0.12,1)
        trail.WidthScale=NumberSequence.new(1,0)
        trail.Parent=ball
        for _,p in fx:GetChildren() do if p:IsA("BasePart") then p.CastShadow=false end end
        local shot={duration=math.max(finish+0.03,0.82),impactTime=finish}
        local elapsed,connection,stopped,emitted=0,nil,false,false
        local function pause()
            if connection then connection:Disconnect() connection=nil end
        end
        local function path(u)
            return origin:Lerp(control,u):Lerp(control:Lerp(destination,u),u)
        end
        local function frame(t)
            local kick=math.sin(math.min(t/0.22,1)*pi)^0.85
            local settle=t>0.22 and math.sin(math.min((t-0.22)/0.31,1)*pi) or 0
            pose(kick*0.53-settle*0.055,kick*0.19-settle*0.065)
            local bright=math.max(0,1-t/0.22)
            local power=0.02+bright^0.6
            flash.Transparency=1-bright
            flash.Size=V(0.87,0.87,2.50)*scale*power
            flash.CFrame=muzzle*CF(0,0,(0.29*kick-0.75*power)*scale)
            for i,p in flame do
                local angle=i*pi/3
                p.Transparency=1-bright
                p.Size=V(0.27,0.28,1.47+(i%2)*0.43)*scale*power
                p.CFrame=muzzle*rot(0,0,angle)*CF(0.44*scale*power,0,-0.71*scale*power)*rot(0,-0.47,0)
            end
            local progress=math.clamp(t/0.76,0,1)
            for i,p in smoke do
                local a=i*2*pi/#smoke+0.18*progress
                local radius=0.63+progress*1.45+0.04*sin(i*1.8)
                local d=(0.37+0.38*progress)*(1+0.22*sin(i*2.3))
                p.Size=V(d*1.12,d,d*1.25)*scale
                p.CFrame=muzzle*CF(V(cos(a)*radius,sin(a)*radius+progress^2*0.65,-0.78-progress*3.5+0.09*cos(i*1.7))*scale)
                p.Transparency=math.max(1-math.min(t/0.06,1),0.26+0.74*progress^1.4)
            end
            local u=math.clamp(t/finish,0,1)
            local pos,previous=path(u),path(math.max(0,u-0.038/finish))
            ball.CFrame=CF(pos)
            ball.Transparency=t>finish and 1 or 0
            halo.CFrame=ball.CFrame
            halo.Transparency=t>finish and 1 or 0.62
            light.Enabled=t<=finish
            local length=(pos-previous).Magnitude
            streak.Transparency=length<0.01 and 1 or ball.Transparency
            filament.Transparency=streak.Transparency
            if length>=0.01 then
                streak.Size=V(0.26*scale,0.26*scale,length)
                streak.CFrame=CFrame.lookAt((pos+previous)/2,pos)
                filament.Size=V(0.14*scale,0.14*scale,length*0.76)
                filament.CFrame=streak.CFrame*CF(0,0,-length*0.14)
            end
        end
        function shot:stop()
            if stopped then return end
            stopped=true
            pause()
            fx:Destroy()
            if active==self then active=nil end
            if model.Parent then pose(0,0) end
        end
        function shot:seek(seconds)
            if stopped then return end
            pause()
            trail:Clear()
            elapsed=math.clamp(seconds,0,self.duration)
            frame(elapsed)
        end
        function shot:resume()
            if stopped or connection then return end
            connection=RunService.Heartbeat:Connect(function(dt)
                elapsed+=dt
                frame(elapsed)
                if elapsed>=finish and not emitted then
                    emitted=true
                    impact:Fire(destination,target)
                end
                if elapsed>=self.duration then self:stop() end
            end)
        end
        active=shot
        frame(0)
        shot:resume()
        return shot
    end
    model.Destroying:Connect(function()
        if active then active:stop() end
    end)
    return rig
end

return {new=new}

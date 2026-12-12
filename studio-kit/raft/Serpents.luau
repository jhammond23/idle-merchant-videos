-- Fish Food • local -Z is forward. Root marks the emergence point on the water.
local Serpents = {}
local AssetService = game:GetService("AssetService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local content = "rbxasset://FishFoodSerpents/"
local centers = {
    ["cuff"]=V(0,0.258167,0),
    ["cuff-wide"]=V(0,0.257838,0),
    ["eye"]=V(0,0,-0.2),
    ["lid"]=V(0,0,0.03),
    ["socket"]=V(0,-0.03,0.2025823),
    ["tide-crown-skull"]=V(0,2.887627,-0.3237669),
    ["tide-crown-jaw"]=V(0,-0.8191977,-1.72),
    ["tide-lance-skull"]=V(0,2.876976,-0.4734679),
    ["tide-lance-jaw"]=V(0,-0.8191977,-1.72),
    ["tide-lance-wide-skull"]=V(0,2.876976,-0.473773),
    ["tide-lance-wide-jaw"]=V(0,-0.8201176,-1.72),
    ["tide-fan-skull"]=V(0,2.68276,-0.1488876),
    ["tide-fan-jaw"]=V(0,-0.8191977,-1.72),
    ["tide-fan-wide-skull"]=V(0,2.682153,-0.1491519),
    ["tide-fan-wide-jaw"]=V(0,-0.8201176,-1.72),
    ["tide-lyre-skull"]=V(0,2.960558,-0.3732479),
    ["tide-lyre-jaw"]=V(0,-0.8191977,-1.72),
    ["tide-lyre-wide-skull"]=V(0,2.960005,-0.3734932),
    ["tide-lyre-wide-jaw"]=V(0,-0.8201176,-1.72),
    ["tide-atoll-skull"]=V(0,0.8945031,-0.8058941),
    ["tide-atoll-jaw"]=V(0,-0.8191977,-1.72),
    ["reef-cuff"]=V(0,0.1464947,0),
    ["reef-colony"]=V(0,0.1464947,0),
    ["eye-wide"]=V(0,0,-0.2),
    ["lid-wide"]=V(0,0,0.03),
}
local variants = {
    hero = {"crown", 1, 1}, emerald = {"lance", .83, .86}, teal = {"fan", .74, 1.1},
    coral = {"lyre", .70, .96}, gold = {"lance", .88, .86}, pearl = {"fan", .66, 1.1},
    royal = {"lyre", .79, .96}, colossal = {"atoll", 21.42, 1.13},
}
local defaults = {rise=1, arc=0, twist=0, headPitch=0, headYaw=0, jaw=0, blink=0, eyeGlow=0, swim=0}
local templates = {}
local cache = setmetatable({}, {__mode="k"})

local function configure(p)
    p.Anchored = true
    p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
end

local function geometry(model, name, form, texture, scale)
    local base = templates[form]
    if not base then
        base = AssetService:CreateMeshPartAsync(Content.fromUri(content .. form .. ".mesh"),
            {CollisionFidelity=Enum.CollisionFidelity.Box, RenderFidelity=Enum.RenderFidelity.Precise})
        configure(base)
        base.Material = Enum.Material.Glass
        base.Reflectance = .018
        base.Color = Color3.new(1,1,1)
        templates[form] = base
    end
    local p = base:Clone()
    p.Name = name
    p.TextureID = content .. texture .. ".png"
    if form~="eye" and form~="eye-wide" then p.Material=Enum.Material.Marble end
    p.Size = p.MeshSize * scale
    p:SetAttribute("Form", form)
    p.Parent = model
    return p
end

local function frameAt(part, frame, stretch)
    part.CFrame = frame * C(centers[part:GetAttribute("Form")] * stretch)
end

local function attach(part, name)
    local a = Instance.new("Attachment")
    a.Name, a.Parent = name, part
    return a
end

local function invisible(model, name)
    local p = Instance.new("Part")
    configure(p)
    p.Size, p.Name, p.Transparency = V(.1,.1,.1), name, 1
    p.Parent = model
    return p
end

local function resolve(model)
    if cache[model] then return cache[model] end
    local variant = model:GetAttribute("Variant")
    local key = string.gsub(variant, "_lod$", "")
    local s = model:GetAttribute("StudScale")
    local n = model:GetAttribute("LinkCount")
    local d = {key=key,s=s,n=n,head=model.Head,jaw=model.Jaw,paint=model.WarPaint,
        links=table.create(n), eyes={}, params=table.clone(defaults)}
    d.drawing = model:GetAttribute("Painted") == true
    for i=1,n do d.links[i] = model.Body[string.format("Link%02d",i)] end
    for _, group in model.Eyes:GetChildren() do
        table.insert(d.eyes, {name=group.Name, globe=group.Iris, lid=group.Lid, rim=group:FindFirstChild("Rim")})
    end
    -- Recover last controls after a Studio save, replication, or Model:Clone().
    for k in defaults do d.params[k] = model:GetAttribute(k) or defaults[k] end
    d.params.waterY = model:GetAttribute("waterY")
    cache[model] = d
    return d
end

local function folder(parent,name)
    local f=Instance.new("Folder")
    f.Name, f.Parent=name,parent
    return f
end

local function smooth(x)
    x=clamp(x,0,1)
    return x*x*(3-2*x)
end

local function radius(t)
    return .24+7.1*smooth(t/.37)*(1-.51*smooth((t-.47)/.5))*(1-.37*smooth((t-.89)/.11))
end

local function interval(i,n)
    -- Keep most wide-shot joints above the surface.
    local u=i/n
    return u*.58 + .42*(1-(1-u)^2.3)
end

function Serpents.build(variant, scale)
    assert(type(variant)=="string","Expected a serpent variant")
    local key, replacements=string.gsub(variant,"_lod$","")
    local spec=variants[key]
    local lod=replacements==1
    assert(spec and not (lod and (key=="colossal" or key=="hero")), "Unknown serpent variant: "..variant)
    scale=scale or 1
    assert(type(scale)=="number" and scale>0 and scale<math.huge,"Scale must be positive and finite")
    local s=spec[2]*scale
    local m=Instance.new("Model")
    m.Name="Serpent_"..variant
    local root=invisible(m,"Root")
    m.PrimaryPart=root
    local style="tide-"..spec[1]..(lod and "-wide" or "")
    local n=lod and 10 or 38
    m:SetAttribute("Variant",variant)
    m:SetAttribute("StudScale",s)
    m:SetAttribute("LinkCount",n)
    local links=folder(m,"Body")
    for i=1,n do
        local a,b=interval(i-1,n),interval(i,n)
        local r=radius((a+b)*.5)
        local length=206*(b-a)
        local stretch=V(r,r*.94,length+math.min(r*1.12,length*.57))*s
        local form=lod and "cuff-wide" or "cuff"
        if key=="colossal" then form=(i==14 or i==22 or i==28 or i==35) and "reef-colony" or "reef-cuff" end
        local p=geometry(links,string.format("Link%02d",i),form,key.."-hide",stretch)
        p:SetAttribute("Stretch",stretch)
    end
    local head=geometry(m,"Head",style.."-skull",key.."-portrait",Vector3.one*s)
    geometry(m,"Jaw",style.."-jaw",key.."-portrait",Vector3.one*s)
    for _,name in {"RiderSpot","ReinL","ReinR","PaintSpot"} do attach(head,name) end
    local eyes=folder(m,"Eyes")
    for _,name in (key=="colossal" and {"Eye"} or {"EyeL","EyeR"}) do
        attach(head,name)
        local group=folder(eyes,name)
        geometry(group,"Iris",lod and "eye-wide" or "eye",key=="colossal" and "amber-eye" or "tide-eye",Vector3.one*s)
        if not lod then geometry(group,"Rim","socket",key.."-portrait",Vector3.one*s) end
        geometry(group,"Lid",lod and "lid-wide" or "lid",key.."-portrait",Vector3.one*s)
    end
    if key=="colossal" then
        local glow=Instance.new("SpotLight")
        glow.Face=Enum.NormalId.Front
        glow.Angle=80
        glow.Name="AmberLight"
        glow.Color=Color3.fromRGB(255,164,56)
        glow.Range=60
        glow.Parent=eyes.Eye.Iris
    end
    -- A transparent carrier with a real Decal works in bank places without MaterialVariants.
    local paint=invisible(m,"WarPaint")
    local decal=Instance.new("Decal")
    decal.Name, decal.Face="Brushwork",Enum.NormalId.Front
    decal.Texture, decal.Transparency=content.."fish-food-paint.png",1
    decal.Parent=paint
    Serpents.pose(m,{})
    return m
end

-- Integral of a smooth tangent field. Sampling the same curve at two resolutions
-- keeps the tail, waterline and head in the same places during a cut to wide.
local function tangent(t,p)
    local coil=clamp(math.abs(p.twist),0,1)
    local upper=smooth((t-.47)/.27)
    local crown=smooth((t-.81)/.19)
    local pitch=((-4+23*(1-smooth((t-.43)/.12))+121*upper-104*crown)*p.rise - p.arc*(42*upper+32*crown))*(1-.73*coil)
    local yaw=rad(8*sin(t*math.pi*3.8+p.swim)+7*sin(t*math.pi*2-p.swim*.5))+
        p.twist*math.pi*2*(t-.51)*1.64
    local angle=rad(pitch)
    return V(sin(yaw)*cos(angle),sin(angle),-cos(yaw)*cos(angle)), V(cos(yaw),0,sin(yaw))
end

local function curve(n,p)
    local points, rights = table.create(n+1),table.create(n)
    points[1]=Vector3.zero
    local base
    for i=1,n do
        local a,b=interval(i-1,n),interval(i,n)
        local step=(b-a)/4
        local pos=points[i]
        for j=1,4 do
            local t=a+(j-.5)*step
            local dir=tangent(t,p)
            local nextPos=pos+dir*(206*step)
            if t-step*.5<=.50 and t+step*.5>=.50 then
                base=pos:Lerp(nextPos,clamp((.50-(t-step*.5))/step,0,1))
            end
            pos=nextPos
        end
        points[i+1]=pos
        local _,right=tangent((a+b)*.5,p)
        rights[i]=right
    end
    base=base or points[math.ceil(n*.5)]
    local depth=Vector3.yAxis*(8.0-3.3*p.rise)
    for i=1,n+1 do points[i]-=base+depth end
    return points,rights
end

local function axes(center, forward, right)
    local up=right:Cross(forward).Unit
    return CFrame.fromMatrix(center,forward:Cross(up).Unit,up,-forward)
end

local function face(d,headFrame,p,water)
    local s=d.s
    local unitScale=Vector3.one*s
    frameAt(d.head,headFrame,unitScale)
    local pivot=V(0,-.25,2.5)*s
    frameAt(d.jaw,headFrame*C(0,.15*s,0)*C(pivot)*A(-rad(17)*p.jaw,0,0)*C(-pivot),unitScale)
    local hidden=headFrame.Y+8*s<water
    d.head.Transparency=hidden and 1 or 0
    d.jaw.Transparency=d.head.Transparency
    local function mark(name,cf)
        d.head[name].CFrame=d.head.CFrame:ToObjectSpace(headFrame*cf)
    end
    mark("RiderSpot",C(0,3.33*s,.32*s))
    mark("ReinL",C(-2.52*s,-.12*s,-3.5*s))
    mark("ReinR",C(2.52*s,-.12*s,-3.5*s))
    for _,eye in d.eyes do
        local ancient=d.key=="colossal"
        local side=eye.name=="EyeL" and -1 or 1
        local pos=ancient and V(0,2.59,-3.52) or V(side*3.01*variants[d.key][3],1.61,-1.43)
        local normal=ancient and V(0,.39,-.92).Unit or V(side*.89,.21,-.40).Unit
        local localEye=CFrame.lookAt(pos*s,(pos+normal)*s)
        mark(eye.name,localEye)
        local frame=headFrame*localEye
        local eyeScale=(ancient and V(1.98,1.80,1.64) or V(1.19,1.05,.94))*s
        local open=1-p.blink
        -- As the scaly lids meet, the exposed corneal aperture narrows below the brow.
        local aperture=eyeScale*V(1,math.max(.012,open),1)
        local eyeFrame=frame*C(0,-.16*(1-open)*eyeScale.Y,0)
        eye.globe.Size=eye.globe.MeshSize*aperture
        frameAt(eye.globe,eyeFrame,aperture)
        eye.globe.Transparency=(hidden or open<.018) and 1 or 0
        eye.lid.Size=eye.lid.MeshSize*eyeScale
        frameAt(eye.lid,frame,eyeScale)
        eye.lid.Transparency=hidden and 1 or 0
        if eye.rim then
            eye.rim.Size=eye.rim.MeshSize*eyeScale
            frameAt(eye.rim,frame,eyeScale)
            eye.rim.Transparency=eye.lid.Transparency
        end
        if ancient then
            eye.globe.Material=(p.eyeGlow>.02) and Enum.Material.Neon or Enum.Material.Glass
            eye.globe.Color=Color3.new(.73+.27*p.eyeGlow,.67+.33*p.eyeGlow,.53+.47*p.eyeGlow)
            eye.globe.AmberLight.Brightness=4*p.eyeGlow*open
        end
    end
end

function Serpents.pose(model, params)
    local d=resolve(model)
    local p=d.params
    for k,v in params do
        assert(defaults[k]~=nil or k=="waterY","Unknown pose parameter: "..tostring(k))
        assert(type(v)=="number" and math.abs(v)<math.huge,"Pose controls must be finite numbers")
        if k=="rise" or k=="jaw" or k=="blink" or k=="eyeGlow" then v=clamp(v,0,1) end
        p[k]=v
        if model:GetAttribute(k)~=v then model:SetAttribute(k,v) end
    end
    local root=model.PrimaryPart.CFrame
    local water=p.waterY or root.Y
    local points,rights=curve(d.n,p)
    local paintFrame
    local index=math.floor(d.n*.82+.5)
    for i,link in d.links do
        local a,b=points[i],points[i+1]
        local cf=root*axes((a+b)*d.s*.5,(b-a).Unit,rights[i])
        local stretch=link:GetAttribute("Stretch")
        frameAt(link,cf,stretch)
        local depth=water-math.max((root*(a*d.s)).Y,(root*(b*d.s)).Y)
        link.Transparency=clamp((depth-.45*stretch.X)/math.max(.02,stretch.X*1.4),0,1)
        if i==index then
            local normal=cf:VectorToWorldSpace(V(.796,.605,0))
            local pos=cf.Position+cf:VectorToWorldSpace(V(.796*stretch.X,.605*stretch.Y,0))
            paintFrame=CFrame.lookAt(pos,pos+normal,cf.LookVector)
            d.paint.Size=V(stretch.X*1.63,stretch.X*1.26,.018*d.s)
            d.paint.CFrame=paintFrame
            d.paint.Brushwork.Transparency=(d.drawing and model:GetAttribute("UsePaintDecal")==true and paintFrame.Y>water) and 0 or 1
        end
    end
    local endDir,endRight=tangent(1,p)
    local headFrame=root*axes(points[d.n+1]*d.s,endDir,endRight)*A(0,rad(p.headYaw),0)*A(rad(p.headPitch),0,0)*C(0,-.65*d.s,-2.90*d.s)
    face(d,headFrame,p,water)
    d.head.PaintSpot.CFrame=d.head.CFrame:ToObjectSpace(paintFrame)
    return model
end

function Serpents.setPaint(model,enabled)
    local d=resolve(model)
    d.drawing=enabled==true
    model:SetAttribute("Painted",d.drawing)
    local useDecal=model:GetAttribute("UsePaintDecal")==true
    local link=d.links[math.floor(d.n*.82+.5)]
    link.TextureID=content..d.key..(d.drawing and not useDecal and "-ink" or "-hide")..".png"
    d.paint.Brushwork.Transparency=(useDecal and d.drawing and d.paint.Position.Y>(d.params.waterY or model.PrimaryPart.Position.Y)) and 0 or 1
end

function Serpents.splash(model,strength)
    local d=resolve(model)
    strength=clamp(strength or 1,0,2)
    if strength==0 then return end
    local water=d.params.waterY or model.PrimaryPart.Position.Y
    local pos=model.PrimaryPart.Position
    -- Choose the crossing closest to the head if a coil intersects twice.
    for i=2,d.n do
        local a,b=d.links[i-1].Position,d.links[i].Position
        if (a.Y-water)*(b.Y-water)<=0 and math.abs(b.Y-a.Y)>.001 then pos=a:Lerp(b,(water-a.Y)/(b.Y-a.Y)) end
    end
    local ring=invisible(model,"BreakingWater")
    local diameter=d.s*(13+4*strength)
    ring.Size=V(diameter,.06,diameter)
    ring.CFrame=C(pos.X,water+.15*d.s,pos.Z)
    local foam=Instance.new("Decal")
    foam.Name,foam.Face,foam.Texture="Foam",Enum.NormalId.Top,content.."foam.png"
    foam.Parent=ring
    local t=TweenInfo.new(1.36,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
    TweenService:Create(ring,t,{Size=V(diameter*2.7,.06,diameter*2.7)}):Play()
    TweenService:Create(foam,t,{Transparency=1}):Play()
    local function emitter(parent,rain)
        local e=Instance.new("ParticleEmitter")
        e.Texture=content.."spray-bead.png"
        e.Orientation=Enum.ParticleOrientation.VelocityParallel
        e.LightInfluence=.36
        e.Color=ColorSequence.new(Color3.fromRGB(247,255,249),Color3.fromRGB(151,223,235))
        e.Lifetime=NumberRange.new(.36,1.03)
        e.Speed=NumberRange.new(5*d.s,14*d.s)
        e.Acceleration=V(0,-35*d.s,0)
        e.SpreadAngle=Vector2.new(38,38)
        e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.42*d.s),NumberSequenceKeypoint.new(1,.055*d.s)})
        e.Rate=0
        e.EmissionDirection=rain and Enum.NormalId.Bottom or Enum.NormalId.Top
        e.Parent=parent
        e:Emit(math.ceil((rain and 5 or 7)*strength))
        Debris:AddItem(e,1.5)
    end
    for i=1,12 do
        local a=math.pi*i/6
        local origin=attach(ring,"Spray")
        origin.Position=V(cos(a)*diameter*.38,0,sin(a)*diameter*.38)
        emitter(origin,false)
    end
    for i=math.ceil(d.n*.58),d.n,2 do
        if d.links[i].Position.Y>water then emitter(d.links[i],true) end
    end
    Debris:AddItem(ring,1.6)
    return ring
end

return Serpents


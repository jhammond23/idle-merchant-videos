-- The Last Castle • film effects. No asset IDs. Call presets directly, e.g.
-- local fx=require(FilmVFX); local shot=fx.cannonBlast(muzzle.WorldCFrame)
-- fx.starStream(fromCF,toCF); fx.boneCollapse(dragon.Model); fx.eggCrack(eggPart)
-- Each returns a handle: :seek(seconds) freezes a frame; :resume(), :destroy().
-- Finite cues clean themselves up. A held boneCollapse hides the source until released.
-- Optional last table {parent=workspace.FX, scale=1, seed=42}. All distances in studs.
local RunService=game:GetService("RunService")
local FX={}
local V,C,A=Vector3.new, CFrame.new, CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local H=Color3.fromHex
local gold,lemon,amber,orange,white=H("FFCA4D"),H("FFE89C"),H("CD7B26"),H("FF7834"),H("FFF5CE")
local blue,ice,violet,pink=H("29C5E9"),H("C8FFFF"),H("937DFF"),H("FF87C5")
local M=Enum.Material
local function cf(value)
    if typeof(value)=="CFrame" then return value end
    if typeof(value)=="Vector3" then return C(value) end
    if typeof(value)=="Instance" then
        if value:IsA("Attachment") then return value.WorldCFrame end
        if value:IsA("BasePart") or value:IsA("Model") then return value:GetPivot() end
    end
    error("Expected a CFrame, Vector3, attachment, part or model")
end
local function make(c,n,col,mat,shape)
    local p=Instance.new("Part")
    p.Name,p.Color,p.Material=n,col,mat or M.SmoothPlastic
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    if shape=="oval" then
        local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=p
    elseif shape then p.Shape=shape end
    p.Parent=c.model
    return p
end
local function place(c,p,frame,size,alpha)
    p.Size=Vector3.new(math.max(.012,size.X*c.scale),math.max(.012,size.Y*c.scale),math.max(.012,size.Z*c.scale))
    p.CFrame=c.origin*C(frame.Position*c.scale)*frame.Rotation
    p.Transparency=math.clamp(alpha or 0,0,1)
end
local function beam(c,p,a,b,w,alpha)
    local d=b-a
    if d.Magnitude<.005 then p.Transparency=1;return end
    local f=CFrame.lookAt((a+b)/2,b,math.abs(d.Unit.Y)>.98 and Vector3.zAxis or Vector3.yAxis)
    place(c,p,f,V(w,w,d.Magnitude+w*.25),alpha)
end
local serial=0
local function cue(name,origin,duration,opts,build)
    opts=opts or {}
    serial+=1
    local model=Instance.new("Model");model.Name=name
    local c={model=model,origin=cf(origin),scale=math.max(.01,opts.scale or 1),rng=Random.new(opts.seed or (103+serial*31)),steps={},endings={}}
    build(c)
    model.Parent=opts.parent or workspace
    local h={Model=model,Duration=duration}
    local elapsed,paused,ended=0,false,false
    local conn
    local function draw(t)
        for _,fn in c.steps do fn(t) end
    end
    local function cleanup()
        if ended then return end
        ended=true
        if conn then conn:Disconnect() end
        for _,fn in c.endings do fn() end
    end
    model.Destroying:Once(cleanup)
    function h:seek(t) if not ended then paused=true;elapsed=math.clamp(t,0,duration);draw(elapsed) end return self end
    function h:resume() paused=false;return self end
    function h:destroy() cleanup();model:Destroy() end
    draw(0)
    conn=RunService.Heartbeat:Connect(function(dt)
        if paused or ended then return end
        elapsed+=dt
        if elapsed>=duration then h:destroy() else draw(elapsed) end
    end)
    return h
end
local function track(c,fn) table.insert(c.steps,fn) end
local function age(t,start,life) return math.clamp((t-start)/life,0,1) end
local function fade(u,start) return math.clamp((u-start)/(1-start),0,1) end
local function polar(r,a,y) return V(r*cos(a),y,r*sin(a)) end

local function flash(c,pos,size,col,life)
    local p=make(c,"Flash",col,M.Neon,"oval")
    local l=Instance.new("PointLight",p);l.Color=col;l.Range=size*3*c.scale;l.Shadows=false
    track(c,function(t)
        local u=age(t,0,life)
        place(c,p,C(pos),V(1,1,1)*size*(.25+sin(u*pi*.75)),u^.72)
        l.Brightness=3*(1-u)^2
    end)
end
local function ring(c,col,radius,start,life,height,width)
    for i=0,31 do
        local p=make(c,"Shock front",col,M.Neon)
        local a,b=i*pi/16,(i+1)*pi/16
        track(c,function(t)
            local u=age(t,start,life)
            local r=radius*(.07+.93*(1-(1-u)^2))
            beam(c,p,polar(r,a,height),polar(r,b,height),width*(1-.8*u),t<start and 1 or fade(u,.38))
        end)
    end
end
local function mote(c,start,velocity,p0,g,size,col,life,shape)
    local p=make(c,"Scatter",col,shape=="oval" and M.SmoothPlastic or M.Neon,shape)
    local spin=c.rng:NextNumber(-5,5)
    track(c,function(t)
        local dt=math.clamp(t-start,0,life);local u=dt/life
        local v=p0+velocity*dt+V(0,-g*dt*dt/2,0)
        place(c,p,C(v)*A(spin*dt,.5+spin*dt,spin*dt*.8),size*(1-.64*u),t<start and 1 or fade(u,.62))
    end)
end
local function spark(c,n,col)
    local pieces={}
    for i=1,4 do
        local p=Instance.new("WedgePart")
        p.Name,p.Color,p.Material=n,col,M.Neon
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
        p.Parent=c.model;pieces[i]=p
    end
    -- Four narrow diamond blades share a broad centre.
    return function(pos,r,angle,alpha)
        local camera=workspace.CurrentCamera
        local world=c.origin:PointToWorldSpace(pos*c.scale)
        local facing=camera and (camera.CFrame.Position-world).Magnitude>.1 and CFrame.lookAt(world,camera.CFrame.Position).Rotation or c.origin.Rotation
        local f=C(pos)*c.origin.Rotation:Inverse()*facing*A(0,0,angle)
        for i,p in pieces do
            local h=r*(i%2==0 and .65 or 1)
            place(c,p,f*A(0,0,i*pi/2)*C(0,h*.39,0)*A(0,pi/2,0),V(.14*r,h,.31*r),alpha)
        end
    end
end
-- Camera-facing ribbons taper continuously along their length and can be scrubbed backwards.
local function ribbon(c,name,colors)
    local holder=make(c,name.." anchors",colors[1]);holder.Transparency=1;holder.Size=V(.05,.05,.05)
    holder.CFrame=c.origin
    local a=Instance.new("Attachment",holder);local b=Instance.new("Attachment",holder)
    local v=Instance.new("Beam");v.Name=name;v.Attachment0=a;v.Attachment1=b;v.FaceCamera=true
    v.LightEmission=.86;v.LightInfluence=.08;v.Segments=8;v.Color=ColorSequence.new(colors[1],colors[2]);v.Parent=holder
    return function(p,q,w1,w2,alpha)
        v.Enabled=alpha<.995 and (p-q).Magnitude>.007
        if not v.Enabled then return end
        a.Position=p*c.scale;b.Position=q*c.scale
        v.Width0=w1*c.scale;v.Width1=w2*c.scale
        v.Transparency=NumberSequence.new(math.clamp(alpha,0,1))
    end
end
local function arcStroke(c,name,count,palette,shape,style)
    local segments={}
    for i=1,count do segments[i]=ribbon(c,name,palette) end
    track(c,function(t)
        local width,alpha=style(t)
        for i,line in segments do
            local u=(i-1)/count;local v=i/count
            line(shape(t,u),shape(t,v),width*(1-.64*u),width*(1-.64*v),alpha)
        end
    end)
end
local function groundFracture(c,color,radius,start,life,count)
    for i=1,count do
        local a=i*2.39996
        local points={polar(.4,a,.10),polar(radius*.36,a+.17,.12),polar(radius*.59,a-.08,.14),polar(radius,a+.13,.10)}
        for j=1,3 do
            local draw=ribbon(c,"Splitting ground",{color,amber})
            track(c,function(t)
                local delay=start+(j-1)*.045;local u=age(t,delay,life)
                draw(points[j],points[j]:Lerp(points[j+1],age(t,delay,.11)),.21/j,.12/j,t<delay and 1 or fade(u,.5))
            end)
        end
    end
end
function FX.cannonBlast(at,opts)
    return cue("Cannon blast",at,.96,opts,function(c)
        flash(c,V(0,0,-.45),1.9,lemon,.19)
        for i=1,6 do
            local angle=i*pi/3
            arcStroke(c,"Curling flame tongue",5,{i%2==0 and orange or gold,white},function(t,u)
                local ageJet=age(t,0,.31);local r=(.34+u*1.13)*sin(pi*u*.84)
                local a=angle+u*1.85+ageJet
                return V(cos(a)*r,sin(a)*r,-.1-u*(4.5+4.6*ageJet))
            end,function(t) local u=age(t,0,.31);return .49*(1-.68*u),fade(u,.32) end)
        end
        for i=0,1 do local start=.028+i*.071
            arcStroke(c,"Expanding muzzle collar",18,{lemon,orange},function(t,u)
                local k=age(t,start,.38);local a=u*pi*2;local r=.63+2.25*k
                return V(cos(a)*r,sin(a)*r,-.46-4.7*k-i*.42)
            end,function(t) local u=age(t,start,.38);return .20*(1-.7*u),t<start and 1 or .18+.82*fade(u,.23) end)
        end
        local core=make(c,"White-hot jet",white,M.Neon,"oval")
        local mantle=make(c,"Amber jet",gold,M.Neon,"oval")
        track(c,function(t)
            local u=age(t,0,.29);local z=4.2+3.2*sin(pi*u)
            place(c,mantle,C(0,0,-z*.53),V(1.74,1.74,z),fade(u,.19)*.94+.06)
            place(c,core,C(.15,.18,-z*.48),V(1.23,1.23,z),fade(u,.18))
        end)
        for i=1,7 do
            local a=i*2.39996;local length=4.5+(i%3)*1.15
            local hot=ribbon(c,"Flare root",{white,gold})
            local lick=ribbon(c,"Flare tip",{orange,H("C64C30")})
            track(c,function(t)
                local u=age(t,0,.31);local d=.62+u*1.15;local edge=V(cos(a),sin(a),0)
                local p=V(0,0,-.27)+edge*.21
                local bend=V(0,0,-length*.54*d)+edge*(.9+.57*u)
                local tip=V(0,0,-length*d)+edge*(1.05+u)
                local alpha=fade(u,.40)
                hot(p,bend,.59,.71,alpha)
                lick(bend,tip,.81,.025,alpha)
            end)
        end
        for i=1,13 do
            local a=i*2.39996;local ray=ribbon(c,"Ejected ember",{lemon,orange})
            track(c,function(t)
                local u=age(t,.043,.48);local d=V(cos(a)*.28,sin(a)*.28,-1)
                local p=d*(2+u*(9+i%4*1.4))+V(0,-1.7*u*u,0)
                ray(p,p+d*(.3+.72*(1-u)),.14,.02,t<.043 and 1 or fade(u,.55))
            end)
        end
        for i=1,19 do
            local a=c.rng:NextNumber()*2*pi
            mote(c,.016,V(8*cos(a),8*sin(a),-c.rng:NextNumber(9,31)),V(0,0,-1),8,V(.18,.18,.75),lemon,.42)
        end
        for i=1,10 do
            local a=i*pi/5
            mote(c,.16,V(3*cos(a),3*sin(a)+3,-5),V(cos(a),sin(a),-2-i*.17),0,V(1.2,1.15,1.4),i%2==0 and H("B3A5A1") or H("CFC0AE"),.78,"oval")
        end
    end)
end
function FX.impactDust(at,opts)
    return cue("Impact dust",at,1.15,opts,function(c)
        groundFracture(c,H("D0A271"),5.8,0,.64,7)
        for i=1,12 do
            local a=i*2.4;local r=2.8+i%3
            local p=make(c,"Rolling dust shelf",i%2==0 and H("9B795F") or H("D4B58D"),M.SmoothPlastic,"oval")
            track(c,function(t) local u=age(t,.06,1.08);local width=.24+2.9*sin(pi*u*.69)
                place(c,p,C(polar(r*(.14+1.25*u),a,.23+u*.44))*A(0,-a,0),V(width,.36+.63*sin(pi*u),width*.69),t<.06 and 1 or .19+.81*fade(u,.31))
            end)
        end
        for i=1,23 do
            local a=i*2.39996;local r=c.rng:NextNumber(3,8);local s=c.rng:NextNumber(1.4,2.9)
            mote(c,(i%4)*.025,polar(r,a,c.rng:NextNumber(3,7)),polar(.8,a,.45),6,V(s,s*.79,s*1.1),({H("B48C6A"),H("D5AB80"),H("E9CDA5")})[1+i%3],1.03,"oval")
        end
        for i=1,12 do mote(c,0,polar(7,i*2.4,10+i%4),V(0,.3,0),26,V(.33,.43,.32),H("9E7862"),.81,"oval") end
    end)
end
function FX.shockwaveRing(at,opts)
    return cue("Shockwave",at,.93,opts,function(c)
        for i=1,8 do local a=i*pi/4
            arcStroke(c,"Breaking pressure crest",5,{ice,blue},function(t,u)
                local k=age(t,.045,.72);local r=1.2+10.6*(1-(1-k)^2)
                return polar(r-.44*sin(pi*u),a+u*.47,.22+sin(pi*u)*sin(pi*k)*1.1)
            end,function(t) local k=age(t,.045,.72);return .31,t<.045 and 1 or fade(k,.42) end)
        end
        ring(c,ice,11,0,.77,.2,.58);ring(c,blue,10,.08,.82,.3,.28)
        for i=1,14 do
            local a=i*pi/7
            mote(c,.05,polar(15,a,2),polar(2,a,.21),5,V(.19,.38,.75),ice,.56)
        end
    end)
end
function FX.lightningStrike(at,opts)
    return cue("Forked lightning",at,.72,opts,function(c)
        local path={V(2,24,1),V(1.3,20,.7),V(3,16,-.8),V(-1,12,.5),V(1.3,8,0),V(-1.2,4,.5),V(0,0,0)}
        local function segment(a,b,w)
            local halo=make(c,"Arc sheath",violet,M.Neon);local core=make(c,"Arc core",ice,M.Neon)
            track(c,function(t)
                local u=age(t,0,.56);local blink=(t>.105 and t<.16) and .88 or 0
                beam(c,halo,a,b,w*2.15,.52+.48*math.max(blink,fade(u,.39)))
                beam(c,core,a,b,w,math.max(blink,fade(u,.42)))
            end)
        end
        for i=1,#path-1 do segment(path[i],path[i+1],.46-i*.025) end
        for _,br in {{path[3],V(6,14,1),V(5,11,2),V(7,8.5,2)},{path[4],V(-4,10,0),V(-3.6,7,-1),V(-6,5,-1.3)}} do
            for i=1,3 do segment(br[i],br[i+1],.16) end
        end
        for i=1,6 do
            local from=path[2+(i%4)];local s=i%2==0 and 1 or -1
            local tip=from+V(s*(2.1+i*.58),-4.1-i%3,1.1*sin(i))
            local first=ribbon(c,"Ion streamer",{ice,violet});local last=ribbon(c,"Fork filament",{violet,blue})
            track(c,function(t)
                local k=age(t,.025,.42);local elbow=from:Lerp(tip,.57)+V(s*.8,1.2,.4)
                local a=t<.025 and 1 or math.max(fade(k,.38),t>.11 and t<.157 and .90 or 0)
                first(from,elbow,.20,.11,a);last(elbow,tip,.12,.018,a)
            end)
        end
        groundFracture(c,ice,6.8,.04,.58,9)
        ring(c,blue,5,0,.56,.14,.28);flash(c,V(0,.3,0),3.5,ice,.32)
    end)
end
function FX.magicGlow(at,opts)
    return cue("Magic glow",at,2.4,opts,function(c)
        for i=1,3 do
            local tilt=A(.40+i*.52,i*.84,.32*i)
            arcStroke(c,"Astrolabe sweep",23,{i==2 and violet or blue,ice},function(t,u)
                local a=u*pi*1.73+t*(i%2==0 and -2.1 or 1.8)+i
                local r=2.15+.28*i+.14*sin(4*t);return tilt:VectorToWorldSpace(polar(r,a,0))
            end,function(t) local k=math.max(0,sin(pi*t/2.4));return .13+.085*k,1-.91*k end)
        end
        local orb=make(c,"Heart",ice,M.Neon,"oval")
        local shell=make(c,"Aura",blue,M.Neon,"oval")
        local light=Instance.new("PointLight",orb);light.Color=blue;light.Range=13*c.scale
        track(c,function(t)
            local u=t/2.4;local k=math.max(.02,sin(pi*u)^.65);local s=k*(2+.19*sin(11*t))
            place(c,orb,C(),V(1,1,1)*s,1-k);place(c,shell,C(),V(1,1,1)*s*1.6,1-.22*k);light.Brightness=k*3
        end)
        for i=1,13 do local draw=spark(c,"Orbiting glint",i%3==0 and violet or ice)
            track(c,function(t) local u=t/2.4;local a=i*2.4+t*2.8
                draw(polar(2.1+i%3*.48,a,sin(a*.8+i)*2),.28+.24*sin(pi*u),a*.4,1-sin(pi*u)^.52)
            end)
        end
    end)
end
function FX.coinBurst(at,opts)
    return cue("Royal mint burst",at,1.35,opts,function(c)
        for i=1,16 do
            local a=i*2.4;local velocity=polar(c.rng:NextNumber(4.4,8.4),a,c.rng:NextNumber(8,15))
            local rim=make(c,"Reeded rim",amber,M.Metal,Enum.PartType.Cylinder)
            local faces,stamps,crowns={},{},{}
            for _,s in {-1,1} do crowns[s]={};for k=-1,1 do crowns[s][k]=make(c,"Royal crown point",lemon,M.Metal) end end
            for _,s in {-1,1} do faces[s]=make(c,"Minted face",gold,M.Metal,Enum.PartType.Cylinder);stamps[s]=make(c,"Raised diamond",lemon,M.SmoothPlastic) end
            track(c,function(t)
                local dt=math.max(0,t-(i%4)*.03);local u=age(dt,0,1.2)
                local f=C(velocity*dt+V(0,.4-11*dt^2,0))*A(.4+t*1.9,a+t*2.3,.38*sin(a+t*3))
                local alpha=t<(i%4)*.03 and 1 or fade(u,.69)
                place(c,rim,f,V(.25,1.17,1.17),alpha)
                for _,s in {-1,1} do
                    place(c,faces[s],f*C(s*.13,0,0),V(.05,.98,.98),alpha)
                    place(c,stamps[s],f*C(s*.166,-.10,0),V(.044,.12,.52),alpha)
                    for k=-1,1 do place(c,crowns[s][k],f*C(s*.17,.032,k*.18)*A(k*.20,0,0),V(.05,.30-.06*math.abs(k),.11),alpha) end
                end
            end)
        end
    end)
end
function FX.starStream(from,to,opts)
    local fromCF=cf(from);local endpoint=cf(to).Position
    return cue("Wishing star stream",fromCF,1.48,opts,function(c)
        local goal=fromCF:PointToObjectSpace(endpoint)/c.scale
        local side=goal.Magnitude>.001 and goal.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
        if side.Magnitude<.01 then side=Vector3.xAxis else side=side.Unit end
        for i=1,3 do
            arcStroke(c,"Comet ribbon",12,{({ice,pink,lemon})[i],({blue,violet,gold})[i]},function(t,v)
                local u=math.clamp((t-.028*i)/.96-v*.35,0,1);local bend=sin(pi*u)
                return goal*u+V(0,2.7*bend,0)+side*sin(u*4*pi+i*.55)*bend*.94
            end,function(t) return .23-.04*i,math.max(1-age(t,0,.12),fade(age(t,0,1.33),.67)) end)
        end
        for i=1,17 do
            local draw=spark(c,"Shooting star",({lemon,ice,pink})[i%3+1])
            local start=(i-1)*.027
            track(c,function(t)
                local u=age(t,start,.96);local mid=sin(pi*u)
                local pos=goal*u+V(0,2.7*mid,0)+side*sin(u*4*pi+i*.45)*mid*.94
                draw(pos,(i%4==1 and 1.05 or .55)*(.4+.6*mid),u*3+i*.6,t<start and 1 or fade(u,.85))
            end)
        end
    end)
end
local hidden=setmetatable({},{__mode="k"})
local function hideSource(p)
    local info=hidden[p]
    if not info then info={p.Transparency,0};hidden[p]=info end
    info[2]+=1;p.Transparency=1
    return info[1]
end
local function revealSource(p)
    local info=hidden[p]
    if not info then return end
    info[2]-=1
    if info[2]==0 then if p.Parent then p.Transparency=info[1] end;hidden[p]=nil end
end
function FX.boneCollapse(model,opts)
    assert(typeof(model)=="Instance" and model:IsA("Model"),"boneCollapse expects a Model")
    local box,size=model:GetBoundingBox()
    local floor=box.Position.Y-(math.abs(box.RightVector.Y)*size.X+math.abs(box.UpVector.Y)*size.Y+math.abs(box.LookVector.Y)*size.Z)/2
    return cue("Bone collapse",model:GetPivot(),2.35,opts,function(c)
        local originals,clusters={},{}
        local s=math.clamp(size.Magnitude*.032,.45,3.4)
        local fp=c.origin:PointToObjectSpace(V(box.X,floor+.2,box.Z))/c.scale
        for i=1,19 do local a=i*2.39996;local q=s*(.25+i%4*.09)
            mote(c,.37+i%5*.053,polar(s*2.9,a,s*(2+i%3)),fp+polar(s*(1+i%4),a,.08),8*s,V(q*2,q,q*1.7),i%3==0 and H("CFB88F") or H("AB9885"),.97,"oval")
        end
        for _,p in model:GetDescendants() do
            if p:IsA("BasePart") and (p.Transparency<1 or hidden[p]) and p.Archivable then
                local copy=p:Clone()
                for _,v in copy:GetChildren() do
                    if not (v:IsA("DataModelMesh") or v:IsA("SurfaceAppearance") or v:IsA("Decal")) then v:Destroy() end
                end
                copy.Anchored,copy.CanCollide,copy.CanTouch,copy.CanQuery=true,false,false,false
                copy.Parent=c.model
                local alpha=hideSource(p);table.insert(originals,p)
                local owner=p:FindFirstAncestorOfClass("Model")
                local key=owner~=model and owner or p
                local cluster=clusters[key]
                if not cluster then
                    local pivot,extent
                    if key:IsA("Model") then pivot,extent=key:GetBoundingBox() else pivot,extent=p.CFrame,p.Size end
                    cluster={frame=pivot,size=extent,bits={},delay=c.rng:NextNumber(0,.18),
                        slide=V(c.rng:NextNumber(-5,5),0,c.rng:NextNumber(-5,5))*c.scale,
                        spin=V(c.rng:NextNumber(-1.2,1.2),c.rng:NextNumber(-1.2,1.2),c.rng:NextNumber(-1,1))}
                    clusters[key]=cluster
                end
                table.insert(cluster.bits,{copy,cluster.frame:ToObjectSpace(p.CFrame),alpha})
            end
        end
        track(c,function(t)
            for _,cl in clusters do
                local dt=math.max(0,t-cl.delay);local fall=math.min(dt,1.4);local s=cl.spin*fall
                local turn=cl.frame.Rotation*A(s.X,s.Y,s.Z)
                local extent=cl.size
                local half=(math.abs(turn.XVector.Y)*extent.X+math.abs(turn.YVector.Y)*extent.Y+math.abs(turn.ZVector.Y)*extent.Z)/2
                local y=math.min(cl.frame.Y,math.max(floor+half,cl.frame.Y-28*dt*dt))
                local frame=C(cl.frame.Position+cl.slide*fall+V(0,y-cl.frame.Y,0))*turn
                for _,bit in cl.bits do
                    bit[1].CFrame=frame*bit[2];bit[1].Transparency=bit[3]+(1-bit[3])*fade(t/2.35,.8)
                end
            end
        end)
        table.insert(c.endings,function() for _,p in originals do revealSource(p) end end)
    end)
end
function FX.eggCrack(part,opts)
    assert(typeof(part)=="Instance" and part:IsA("BasePart"),"eggCrack expects an egg BasePart")
    return cue("Egg fissure",part.CFrame,1.48,opts,function(c)
        local r=part.Size/(2*c.scale)
        local function shell(a,y)
            local w=math.sqrt(1-y*y)*1.04
            return V(r.X*w*cos(a),r.Y*y,r.Z*w*sin(a))
        end
        for i=1,7 do
            local a=i*pi*2/7
            local v={shell(a,.30)*1.024,shell(a+.16,.52)*1.027,shell(a+.08,.63)*1.028,shell(a+.19,.84)*1.03}
            for j=1,3 do local run=ribbon(c,"Branching shell light",{white,gold})
                track(c,function(t) local start=.18+i*.022+j*.042;local k=age(t,start,.12)
                    run(v[j],v[j]:Lerp(v[j+1],k),.12/j,.058/j,t<start and 1 or fade(t/1.48,.72))
                end)
            end
        end
        for i=0,23 do
            local a,b=i*pi/12,(i+1)*pi/12
            local p=make(c,"Fissure shadow",H("4E3B50"));local glow=make(c,"Fissure light",lemon,M.Neon)
            local x,y=shell(a,.12+(i%2)*.25),shell(b,.12+((i+1)%2)*.25)
            track(c,function(t)
                local u=age(t,i*.017,.12);local width=math.max(.04,math.min(r.X,r.Y,r.Z)*.09)
                beam(c,p,x,x:Lerp(y,u),width*1.7,u==0 and 1 or fade(t/1.48,.83))
                beam(c,glow,x*1.064,x:Lerp(y,u)*1.064,width,u==0 and 1 or fade(t/1.48,.71))
            end)
            if i%2==0 then mote(c,.46,polar(3.2,a,5.7),x,12,V(.2,.31,.15),part.Color,.73,"oval") end
        end
    end)
end
function FX.sparkleLand(at,opts)
    return cue("Sparkle landing",at,1.16,opts,function(c)
        for i=1,8 do local a=i*pi/4
            arcStroke(c,"Landing coronet",5,{lemon,pink},function(t,v)
                local k=age(t,.05,.68);local r=.7+2.95*k
                return polar(r,a+v*pi/4,.13+sin(pi*v)^3*sin(pi*k)*1.53)
            end,function(t) return .15,t<.05 and 1 or fade(age(t,.05,.68),.48) end)
        end
        ring(c,gold,4.1,0,.71,.15,.31)
        for i=1,18 do local a=i*2.39996;local draw=spark(c,"Landing star",i%3==0 and pink or lemon)
            track(c,function(t) local start=(i%4)*.034;local u=age(t,start,.96)
                draw(polar(1+u*(2+i%3),a,.25+sin(pi*u*.85)*(1.6+i%4*.69)),(.53+i%3*.18)*(1-.46*u),a+u*1.3,t<start and 1 or fade(u,.51))
            end)
        end
    end)
end
return FX


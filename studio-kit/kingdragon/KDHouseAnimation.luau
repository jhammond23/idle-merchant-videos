-- THE LAST CASTLE • R15 house acting. Self-contained, no uploaded animation IDs.
-- local actor=require(HouseAnimation).new(hero)
-- actor:face("scared"); actor:play("cower"); actor:seek(.48); actor:resume()
-- actor:play("shake-fist"); actor:stop(); actor:face(nil); actor:destroy()
-- HouseAnimation.sequence("run") returns an unparented editable KeyframeSequence.
-- Run playback on each viewing client for replicated actors. Run, fall and jump are
-- in-place performances: the shot controller owns horizontal travel and flight paths.
local RS=game:GetService("RunService")
local Pack={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local rad=math.rad
local function rot(x,y,z) return A(rad(x or 0),rad(y or 0),rad(z or 0)) end
local anatomy={
    {"Root","HumanoidRootPart","LowerTorso"},{"Waist","LowerTorso","UpperTorso"},{"Neck","UpperTorso","Head"},
    {"LeftShoulder","UpperTorso","LeftUpperArm"},{"LeftElbow","LeftUpperArm","LeftLowerArm"},{"LeftWrist","LeftLowerArm","LeftHand"},
    {"RightShoulder","UpperTorso","RightUpperArm"},{"RightElbow","RightUpperArm","RightLowerArm"},{"RightWrist","RightLowerArm","RightHand"},
    {"LeftHip","LowerTorso","LeftUpperLeg"},{"LeftKnee","LeftUpperLeg","LeftLowerLeg"},{"LeftAnkle","LeftLowerLeg","LeftFoot"},
    {"RightHip","LowerTorso","RightUpperLeg"},{"RightKnee","RightUpperLeg","RightLowerLeg"},{"RightAnkle","RightLowerLeg","RightFoot"}
}
-- Compact authored poses, in degrees. Missing channels relax to the actor's bind pose.
local function pose(spec)
    local p={}
    for n,v in spec do
        if n=="shift" then p.Root=C(table.unpack(v))
        elseif typeof(v)=="number" then p[n]=rot(v)
        else p[n]=rot(table.unpack(v)) end
    end
    return p
end
local home=pose({})
local function merge(base,patch)
    local out=table.clone(base)
    for k,v in pose(patch) do out[k]=v end
    return out
end
local dip=pose({Waist=-13,Neck=11,LeftHip=29,RightHip=32,LeftKnee=-51,RightKnee=-54,LeftAnkle=22,RightAnkle=23,
    LeftShoulder={-15,0,-9},RightShoulder={-18,0,10},LeftElbow=24,RightElbow=22})
local hurrah=pose({Waist=6,Neck=9,LeftShoulder={22,5,-147},RightShoulder={18,-10,150},LeftElbow=18,RightElbow=24,
    LeftWrist={0,0,14},RightWrist={0,0,-18},LeftHip={0,0,-5},RightHip={0,0,6}})
local point=pose({Waist={2,-16,-4},Neck={3,18,3},RightShoulder={86,-14,7},RightElbow=5,RightWrist={-6,0,0},
    LeftShoulder={-9,0,-13},LeftElbow=31,LeftHip=8,RightHip=-6})
local shield=pose({Waist={-24,10,8},Neck={-17,18,-11},LeftHip=47,RightHip=55,LeftKnee=-79,RightKnee=-89,LeftAnkle=36,RightAnkle=40,
    LeftShoulder={48,8,-25},RightShoulder={64,-10,30},LeftElbow=98,RightElbow=89,LeftWrist={-17,6,0},RightWrist={-19,-8,0}})
local kneel=pose({Waist={-7,-8,0},Neck={-11,8,0},LeftHip=79,LeftKnee=-86,LeftAnkle=7,RightHip=-12,RightKnee=-94,RightAnkle=66,
    LeftShoulder={38,7,-12},LeftElbow=39,RightShoulder={21,24,9},RightElbow=86})
local leap=pose({Waist=10,Neck=9,LeftShoulder={82,0,-37},RightShoulder={125,0,28},LeftElbow=37,RightElbow=15,
    LeftHip=40,LeftKnee=-64,RightHip=-20,RightKnee=-47,LeftAnkle=-11,RightAnkle=-16})
local falling=pose({Waist={12,0,7},Neck={-15,-7,-5},LeftShoulder={18,0,-103},RightShoulder={35,0,116},
    LeftElbow=37,RightElbow=19,LeftHip={43,0,-12},RightHip={-18,0,9},LeftKnee=-37,RightKnee=-58})
local up=pose({Waist={9,-8,0},Neck={37,15,-4},LeftShoulder={-6,0,-10},RightShoulder={21,0,13},RightElbow=35,LeftElbow=11})
local fist=pose({Waist={-7,-14,-6},Neck={9,17,3},RightShoulder={61,-12,47},RightElbow=103,RightWrist={-9,0,-12},
    LeftShoulder={-6,0,-20},LeftElbow=41,LeftHip=12,LeftKnee=-19,RightHip=-6})
local function stride(s,passing)
    local p={Waist={-12,6*s,3*s},Neck={11,-4*s,-2*s}}
    for _,side in {"Left","Right"} do
        local fore=(side=="Left")==(s==1)
        p[side.."Hip"]=fore and (passing and 22 or 43) or (passing and -5 or -31)
        p[side.."Knee"]=fore and (passing and -25 or -16) or (passing and -96 or -63)
        p[side.."Ankle"]=fore and -5 or 15
        p[side.."Shoulder"]={fore and -39 or 50,0,side=="Left" and -10 or 10}
        p[side.."Elbow"]=fore and 70 or 90
    end
    return pose(p)
end
local leftBeat=merge(hurrah,{Waist={-4,12,-12},Neck={9,-10,8},RightShoulder={79,0,63},LeftHip=26,LeftKnee=-51})
local rightBeat=merge(hurrah,{Waist={-4,-12,12},Neck={9,10,-8},LeftShoulder={74,0,-56},RightHip=24,RightKnee=-56})
-- Each key is an acting beat. Pelvis translations are in rig-local studs.
local cheerLoad=merge(dip,{shift={-.09,0,.05},Waist={-14,7,-6},LeftShoulder={-27,0,-13},RightShoulder={-33,-8,12},LeftWrist={11,0,-18}})
local cheerLead=merge(hurrah,{Neck={13,-8,6},RightShoulder={49,-5,130},LeftShoulder={29,4,-94},LeftElbow=62})
local pointSight=pose({Neck={7,-23,-5},Waist={0,-5,0},RightWrist={9,13,0}})
local pointWind=merge(point,{shift={-.12,0,.04},RightShoulder={25,-16,22},RightElbow=80,RightWrist={-15,21,8},LeftHip=15,RightKnee=-12})
local pointHit=merge(point,{shift={-.15,0,-.06},Waist={-5,-20,-6},RightShoulder={94,-15,9},RightWrist={-11,13,-8},LeftShoulder={-21,0,-20}})
local peek=merge(shield,{Neck={9,-22,-12},Waist={-18,8,11},LeftShoulder={37,2,-38},LeftElbow=76,RightWrist={-27,14,11}})
local kneelStep=merge(dip,{shift={-.18,0,-.13},LeftHip=42,LeftKnee=-39,RightHip=-17,RightKnee=-47,RightAnkle=33,LeftShoulder={30,9,-13},Neck={-7,7,-2}})
local kneelPlant=merge(kneel,{shift={-.12,0,-.07},Waist={-17,-11,-5},Neck={-4,8,2},LeftWrist={-18,0,16},RightShoulder={40,13,9},RightElbow=59})
local gather=merge(dip,{Waist={-20,0,-3},LeftShoulder={-42,0,-13},RightShoulder={-46,0,14},RightWrist={10,0,-18},LeftKnee=-72,RightKnee=-68})
local launch=merge(leap,{RightShoulder={146,0,19},LeftShoulder={94,0,-29},LeftHip=-5,RightHip=-14,LeftKnee=-8,RightKnee=-11,LeftAnkle=-19,RightAnkle=-17})
local lightStep=merge(leap,{Waist={5,-14,4},Neck={7,15,-6},LeftHip=59,LeftKnee=-89,RightHip=-22,RightKnee=-63,LeftWrist={-9,8,18}})
local catch=merge(dip,{shift={.05,0,-.13},Waist={-23,0,6},LeftHip=46,RightHip=55,LeftKnee=-79,RightKnee=-88,RightShoulder={56,-5,38},LeftShoulder={43,6,-47}})
local fistLoad=merge(fist,{Waist={-3,17,7},Neck={-7,-21,-7},RightShoulder={24,2,31},RightElbow=74,LeftWrist={-9,-15,8}})
local fistSnap=merge(fist,{Waist={-16,-20,-9},Neck={14,23,7},RightShoulder={99,-11,31},RightElbow=54,RightWrist={-22,9,-20},LeftKnee=-29})
local function footfall(s,phase)
    local p=stride(s,phase=="pass")
    local lead=s==1 and "Left" or "Right"
    local trail=s==1 and "Right" or "Left"
    local spec={shift={.06*s,0,0},Waist={-12,7*s,3*s},Neck={10,-6*s,-3*s}}
    if phase=="down" then
        spec[lead.."Hip"]=37;spec[lead.."Knee"]=-46;spec[lead.."Ankle"]=12
        spec[trail.."Hip"]=-36;spec[trail.."Knee"]=-77;spec[trail.."Ankle"]=-17
        spec.Waist={-17,8*s,5*s}
    elseif phase=="toe" then
        spec[lead.."Hip"]=-18;spec[lead.."Knee"]=-18;spec[lead.."Ankle"]=-24
        spec[trail.."Hip"]=39;spec[trail.."Knee"]=-83;spec[trail.."Ankle"]=11
        spec[lead.."Shoulder"]={35,0,-s*8};spec[trail.."Shoulder"]={-30,0,s*10}
    end
    spec[lead.."Wrist"]={-9,-s*11,s*8};spec[trail.."Wrist"]={7,s*9,-s*10}
    return merge(p,spec)
end
local clips={
    cheer={{0,home},{.10,pose({Neck={12,-7,3},RightElbow=24})},{.21,cheerLoad},{.32,cheerLead},{.47,hurrah},
        {.59,merge(hurrah,{LeftWrist={0,0,27},RightWrist={0,0,-23},Neck=13})},{.76,merge(hurrah,{Waist=9,RightElbow=43,LeftElbow=31})},
        {.91,hurrah},{1.08,merge(dip,{Waist=3,LeftShoulder={37,0,-65},RightShoulder={44,0,79}})},{1.24,home}},
    point={{0,home},{.075,pointSight},{.18,pointWind},{.29,pointHit},{.41,point},{.66,merge(point,{Neck={7,24,2},RightWrist={-8,12,-9}})},
        {.89,pointHit},{1.02,merge(point,{RightShoulder={69,-8,11},RightElbow=19})},{1.16,merge(home,{RightElbow=27,Neck={3,10,0}})},{1.27,home}},
    cower={{0,home},{.075,pose({Neck={11,-20,9},Waist={5,0,5},LeftShoulder={18,0,-22},RightShoulder={11,0,18}})},
        {.17,merge(shield,{shift={.14,0,.13},LeftHip=25,RightHip=31,RightShoulder={79,-14,35},RightElbow=92})},{.34,shield},
        {.48,merge(shield,{Neck={-24,22,-16},RightWrist={-23,18,10}})},{.67,peek},{.84,merge(peek,{RightElbow=104,Neck={12,-28,-9}})},
        {1.01,shield},{1.18,merge(peek,{LeftHip=29,RightHip=25,LeftShoulder={13,0,-23}})},{1.4,home}},
    kneel={{0,home},{.13,pose({Waist={-4,-6,0},Neck={-8,5,0},LeftElbow=19})},{.32,kneelStep},{.54,kneelPlant},
        {.71,kneel},{.93,merge(kneel,{RightElbow=101,RightWrist={-10,-19,4},Waist=-12})},{1.17,merge(kneel,{Neck=-25,RightElbow=98})},
        {1.43,merge(kneel,{Neck=-19})},{1.64,kneelPlant},{1.84,kneelStep},{2.01,merge(dip,{Neck=-3,LeftKnee=-29,RightKnee=-30})},{2.13,home}},
    run={{0,footfall(1,"strike")},{.075,footfall(1,"down")},{.163,footfall(1,"pass")},{.247,footfall(1,"toe")},
        {.32,footfall(-1,"strike")},{.395,footfall(-1,"down")},{.483,footfall(-1,"pass")},{.567,footfall(-1,"toe")},{.64,footfall(1,"strike")}},
    jump={{0,home},{.09,dip},{.19,gather},{.29,launch},{.42,lightStep},{.56,leap},{.68,merge(falling,{Neck={-16,2,-4},RightKnee=-33})},
        {.82,merge(falling,{LeftHip=18,LeftKnee=-19,RightHip=13,RightKnee=-24})},{.94,catch},{1.04,dip},{1.13,merge(home,{Waist=4,Neck=-3})},{1.2,home}},
    fall={{0,leap},{.095,merge(leap,{Waist={7,-11,12},Neck={-12,9,8},RightElbow=58})},{.22,falling},
        {.37,merge(falling,{Waist={17,-14,9},LeftWrist={-17,0,28},RightShoulder={55,0,136}})},{.55,merge(falling,{Waist={15,4,-6},LeftShoulder={39,0,-119},RightElbow=40})},
        {.72,merge(falling,{Neck={-23,4,-9},LeftKnee=-69,RightKnee=-26})},{.86,merge(falling,{RightShoulder={51,0,83},LeftElbow=57})},{.96,falling}},
    celebrate={{0,home},{.09,pose({Neck={11,13,-4},RightShoulder={14,0,25}})},{.19,cheerLoad},{.35,leftBeat},
        {.46,merge(leftBeat,{LeftWrist={8,0,26},Neck={12,-19,7},shift={.13,0,0}})},{.59,rightBeat},{.68,merge(rightBeat,{RightWrist={-4,0,-24},Neck={13,18,-10}})},
        {.81,leftBeat},{.96,rightBeat},{1.10,cheerLead},{1.28,hurrah},{1.42,merge(hurrah,{Neck={7,-10,7},LeftElbow=46})},{1.53,dip},{1.64,home}},
    lookUp={{0,home},{.09,pose({Neck={12,13,-2}})},{.19,pose({Neck={21,17,-5},RightWrist={-7,8,0}})},
        {.34,merge(up,{Waist={5,-5,0},Neck={29,18,-6},RightShoulder={12,0,9}})},{.50,up},{.73,merge(up,{Neck={34,23,-7},RightElbow=48})},
        {.96,merge(up,{Neck={39,27,-4},LeftWrist={4,-8,5}})},{1.17,merge(up,{Neck={33,15,-2}})},{1.36,merge(home,{Neck={17,10,-3},RightElbow=21})},{1.56,home}},
    ["shake-fist"]={{0,home},{.09,pose({Neck={-7,16,-5},LeftElbow=22})},{.19,fistLoad},{.28,fist},{.39,fistSnap},
        {.49,merge(fist,{RightElbow=110,Waist={-1,5,4}})},{.62,merge(fistSnap,{RightShoulder={104,-11,28}})},
        {.75,fist},{.86,merge(fist,{RightElbow=87,Neck={-6,21,-2}})},{.99,merge(fistLoad,{RightShoulder={9,2,19},RightElbow=36})},{1.08,home}}
}
local loops={run=true}
local function resolve(name)
    local clip=clips[name]
    assert(clip,"Unknown house animation: "..tostring(name))
    return clip
end
function Pack.sequence(name)
    local clip=resolve(name)
    local seq=Instance.new("KeyframeSequence");seq.Name=name;seq.Loop=loops[name]==true;seq.Priority=Enum.AnimationPriority.Action
    for _,key in clip do
        local k=Instance.new("Keyframe");k.Time=key[1];k.Parent=seq
        local root=Instance.new("Pose");root.Name="HumanoidRootPart";root.Parent=k
        local tree={HumanoidRootPart=root}
        for _,j in anatomy do
            local p=Instance.new("Pose");p.Name=j[3];p.CFrame=key[2][j[1]] or C()
            p.EasingStyle=Enum.PoseEasingStyle.Cubic;p.EasingDirection=Enum.PoseEasingDirection.InOut
            p.Parent=tree[j[2]];tree[j[3]]=p
        end
    end
    return seq
end
local faces={
    happy={LeftLipCornerPuller=.91,RightLipCornerPuller=.91,LeftCheekRaiser=.56,RightCheekRaiser=.56,JawDrop=.17},
    scared={LeftInnerBrowRaiser=.95,RightInnerBrowRaiser=.95,LeftLipStretcher=.8,RightLipStretcher=.8,JawDrop=.48,EyesLookUp=.12},
    shocked={LeftInnerBrowRaiser=1,RightInnerBrowRaiser=1,LeftOuterBrowRaiser=.9,RightOuterBrowRaiser=.9,JawDrop=.93,Pucker=.48},
    determined={LeftBrowLowerer=.9,RightBrowLowerer=.9,LeftLipPresser=.79,RightLipPresser=.79,LeftCheekRaiser=.19}
}
local function classicFace(head,name)
    local gui=Instance.new("SurfaceGui")
    gui.Name="House expression";gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(300,300)
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.LightInfluence=.8;gui.ZOffset=.012
    local eyeParts={}
    local colors={shadow="4B3444",glint="F7C889",blush="CC7F79",ink="302639",iris="784B36",white="FFF6DC",pink="DF9892",mouth="692F45"}
    local function shape(x,y,w,h,col,angle,round)
        local f=Instance.new("Frame");f.BorderSizePixel=0;f.AnchorPoint=Vector2.new(.5,.5)
        f.Position=UDim2.fromScale(x,y);f.Size=UDim2.fromScale(w,h);f.BackgroundColor3=Color3.fromHex(colors[col]);f.Rotation=angle or 0;f.Parent=gui
        local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(round or .5,0);corner.Parent=f
        return f
    end
    for _,s in {-1,1} do
        local x=.5+s*.164
        local ht=name=="shocked" and .202 or (name=="determined" and .123 or .166)
        local eyeStart=#gui:GetChildren()
        shape(x,.455,.151,ht*1.06,"shadow",s*3);shape(x,.454,.130,ht*.86,"white")
        shape(x+.002,.463,.079,ht*.77,"iris");shape(x+.004,.462,.047,ht*.63,"ink")
        shape(x+.019,.489,.020,.019,"glint")
        shape(x-.007,.435,.023,.026,"white")
        local eyeEnd=#gui:GetChildren()
        local upper=.455-ht*.47
        shape(x+s*.013,upper,.117,.018,"ink",s*(name=="determined" and -12 or 8))
        for index=eyeStart+1,eyeEnd+1 do
            local piece=gui:GetChildren()[index]
            table.insert(eyeParts,{piece,piece.Size,piece.Position})
        end
        local tilt=name=="determined" and -s*20 or (name=="scared" and s*21 or s*6)
        shape(x,.455-ht*.68-(name=="shocked" and .025 or 0),.151,.030,"ink",tilt)
        shape(x+s*.074,.455-ht*.65-(name=="shocked" and .025 or 0),.052,.016,"iris",tilt+s*7)
        if name=="happy" or name=="scared" then
            shape(x+s*.036,.570,.087,.023,"pink",s*-11)
            for j=0,2 do shape(x+s*(.016+j*.025),.583-j%2*.012,.013,.012,"blush") end
        end
    end
    if name=="happy" then
        shape(.5,.621,.205,.105,"mouth",0,.45);shape(.5,.594,.162,.030,"white")
        shape(.515,.652,.095,.030,"pink");shape(.399,.602,.043,.018,"ink",-23);shape(.601,.602,.043,.018,"ink",23)
    elseif name=="shocked" then shape(.5,.642,.099,.138,"mouth");shape(.5,.675,.052,.023,"pink")
    elseif name=="scared" then shape(.5,.648,.16,.073,"mouth",-5);shape(.49,.63,.105,.022,"white",-5)
    else shape(.5,.622,.147,.031,"ink",-8);shape(.575,.607,.039,.016,"ink",-24) end
    shape(.505,.548,.042,.013,"iris",-7)
    gui.Parent=head
    return gui,function(blink,gaze)
        for _,item in eyeParts do local p,size,pos=item[1],item[2],item[3]
            p.Size=UDim2.fromScale(size.X.Scale,size.Y.Scale*(1-.89*blink))
            p.Position=UDim2.fromScale(pos.X.Scale+gaze,(pos.Y.Scale-.455)*(1-blink)+.455)
        end
    end
end
local function minimumY(cf,size)
    return cf.Y-(math.abs(cf.XVector.Y)*size.X+math.abs(cf.YVector.Y)*size.Y+math.abs(cf.ZVector.Y)*size.Z)/2
end
function Pack.new(rig)
    local root=assert(rig:FindFirstChild("HumanoidRootPart"),"R15 HumanoidRootPart required")
    local hum=assert(rig:FindFirstChildOfClass("Humanoid"),"R15 Humanoid required")
    assert(hum.RigType==Enum.HumanoidRigType.R15,"Expected R15 rig")
    local joints,attached={},{}
    local byChild,extras,rest={}, {}, {}
    for _,p in rig:GetDescendants() do
        if p:IsA("Motor6D") and p.Part0 and p.Part1 then
            byChild[p.Part1.Name]={j=p,a=p.Part0,b=p.Part1,a0=p.C0,b1=p.C1,bind=p.Transform}
        elseif p:IsA("AnimationConstraint") and p.Attachment0 and p.Attachment1 then
            local a,b=p.Attachment0,p.Attachment1
            byChild[b.Parent.Name]={j=p,a=a.Parent,b=b.Parent,a0=a.CFrame,b1=b.CFrame,bind=p.Transform}
        elseif p:IsA("BasePart") then rest[p]=root.CFrame:ToObjectSpace(p.CFrame) end
    end
    attached[root]=true
    for _,spec in anatomy do
        local e=assert(byChild[spec[3]],"Missing R15 joint to "..spec[3])
        e.name=spec[1];table.insert(joints,e);attached[e.b]=true
    end
    local edit=not RS:IsRunning()
    -- Some house heads are welded expression shells; accessories use rigid constraints or welds.
    if edit then
        local links={}
        for _,v in rig:GetDescendants() do
            local a,b
            if v:IsA("Weld") or v:IsA("WeldConstraint") or v:IsA("Motor6D") then a,b=v.Part0,v.Part1
            elseif v:IsA("RigidConstraint") and v.Attachment0 and v.Attachment1 then a,b=v.Attachment0.Parent,v.Attachment1.Parent end
            if a and b and a:IsA("BasePart") and b:IsA("BasePart") then table.insert(links,{a,b}) end
        end
        for pass=1,#links+1 do
            local changed=false
            for _,pair in links do
                local a,b=pair[1],pair[2]
                if attached[b] and not attached[a] then a,b=b,a end
                if attached[a] and not attached[b] then
                    table.insert(extras,{a,b,a.CFrame:ToObjectSpace(b.CFrame)});attached[b]=true;changed=true
                end
            end
            if not changed then break end
        end
    end
    local lockedParts,enabledLinks={},{}
    local function holdEditRig()
        if not edit or next(lockedParts) then return end
        for _,e in joints do
            for _,part in {e.a,e.b} do
                if lockedParts[part]==nil then lockedParts[part]=part.Anchored;part.Anchored=true end
            end
            enabledLinks[e.j]=e.j.Enabled;e.j.Enabled=false
        end
        for _,v in rig:GetDescendants() do
            if v:IsA("BallSocketConstraint") then enabledLinks[v]=v.Enabled;v.Enabled=false end
        end
    end
    local function releaseEditRig()
        for v,enabled in enabledLinks do if v.Parent then v.Enabled=enabled end end
        for part,anchored in lockedParts do if part.Parent then part.Anchored=anchored end end
        table.clear(enabledLinks);table.clear(lockedParts)
    end
    local actor={Model=rig}
    local floor=math.huge
    for _,n in {"LeftFoot","RightFoot"} do local p=rig[n];floor=math.min(floor,minimumY(root.CFrame:ToObjectSpace(p.CFrame),p.Size)) end
    local clip,label,clock,speed,paused,loop=nil,nil,0,1,false,false
    local ticker,dying,eyeMotion
    local planted={cower="RightFoot",kneel="LeftFoot",point="LeftFoot",lookUp="LeftFoot",["shake-fist"]="LeftFoot"}
    local function draw(time)
        local index=2
        while index<#clip and time>clip[index][1] do index+=1 end
        local l,r=clip[index-1],clip[index]
        local u=math.clamp((time-l[1])/(r[1]-l[1]),0,1);u=u*u*(3-2*u)
        local frames={[root]=C()};local transforms={};local contact=math.huge
        for _,e in joints do
            local tr=e.bind*(l[2][e.name] or C()):Lerp(r[2][e.name] or C(),u)
            transforms[e]=tr
            local frame=frames[e.a]*e.a0*tr*e.b1:Inverse();frames[e.b]=frame
            if e.name:find("Ankle") or e.name:find("Knee") then contact=math.min(contact,minimumY(frame,e.b.Size)) end
        end
        local height=floor-contact
        if label=="jump" and time>.22 and time<.95 then height+=math.sin(math.pi*(time-.22)/.73)*1.3*rig:GetScale() end
        if label=="fall" then height=0 end
        local dx,dz=0,0
        local anchor=planted[label] and rig:FindFirstChild(planted[label])
        if anchor then
            local drift=rest[anchor].Position-frames[anchor].Position
            dx,dz=drift.X,drift.Z
        end
        local lift=C(dx,height,dz)
        if eyeMotion then
            local center=({lookUp=.175,cower=.23,kneel=.84,point=.12,cheer=.19,celebrate=.18,["shake-fist"]=.17,jump=.94,fall=.14,run=.18})[label]
            local blink=math.max(0,1-math.abs(time-center)/.061)
            local glance=(label=="point" or label=="cower") and math.sin(math.min(time*9,math.pi))*.009 or 0
            eyeMotion(blink,glance)
        end
        for _,e in joints do
            e.j.Transform=e.name=="Root" and e.a0:Inverse()*lift*e.a0*transforms[e] or transforms[e]
        end
        if edit then
            for _,x in extras do frames[x[2]]=frames[x[1]]*x[3] end
            local parts,world={},{}
            for part,f in frames do if part~=root then table.insert(parts,part);table.insert(world,root.CFrame*lift*f) end end
            workspace:BulkMoveTo(parts,world,Enum.BulkMoveMode.FireCFrameChanged)
        end
    end
    local faceState={}
    local function clearFace()
        for _,restore in faceState do restore() end
        table.clear(faceState);eyeMotion=nil
    end
    function actor:face(name)
        if name then assert(faces[name],"Unknown house expression") end
        clearFace()
        if not name then return end
        local visible=rig:FindFirstChild("FaceHead") or rig.Head
        local controls=visible:FindFirstChildWhichIsA("FaceControls",true)
        if controls and not rig:FindFirstChild("FaceHead") then
            local blinkProps={}
            for _,prop in {"LeftEyeClosed","RightEyeClosed"} do
                local ok,base=pcall(function() return controls[prop] end)
                if ok then blinkProps[prop]=base;table.insert(faceState,function() if controls.Parent then controls[prop]=base end end) end
            end
            eyeMotion=function(blink) for prop,base in blinkProps do controls[prop]=base+(1-base)*blink end end
            for prop,value in faces[name] do
                local ok,old=pcall(function() return controls[prop] end)
                if ok then controls[prop]=value;table.insert(faceState,function() if controls.Parent then controls[prop]=old end end) end
            end
        else
            for _,decal in visible:GetChildren() do if decal:IsA("Decal") and decal.Face==Enum.NormalId.Front then
                local old=decal.Transparency;decal.Transparency=1
                table.insert(faceState,function() if decal.Parent then decal.Transparency=old end end)
            end end
            local gui,update=classicFace(visible,name);eyeMotion=update;table.insert(faceState,function() gui:Destroy() end)
        end
    end
    function actor:stop()
        if not clip then return end
        clip=nil
        for _,e in joints do if e.j.Parent then e.j.Transform=e.bind end end
        if edit and root.Parent then
            local parts,frames={},{}
            for part in attached do if part~=root and part.Parent and rest[part] then table.insert(parts,part);table.insert(frames,root.CFrame*rest[part]) end end
            workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
        end
        releaseEditRig()
        if eyeMotion then eyeMotion(0,0) end
    end
    function actor:play(name,options)
        options=options or {};clip=resolve(name);label=name;clock=0;paused=false
        speed=math.max(.01,options.speed or 1)
        loop=options.loop;if loop==nil then loop=loops[name]==true end
        holdEditRig();draw(0);return self
    end
    function actor:seek(t)
        assert(clip,"Call play first");clock=math.clamp(t,0,clip[#clip][1]);paused=true;draw(clock);return self
    end
    function actor:resume() paused=false;return self end
    function actor:destroy()
        if ticker then ticker:Disconnect() end
        if dying then dying:Disconnect() end
        self:stop();clearFace()
    end
    ticker=(edit and RS.Heartbeat or RS.PreSimulation):Connect(function(dt)
        if not clip then return end
        if not paused then
            clock+=dt*speed;local duration=clip[#clip][1]
            if clock>=duration then
                if loop then clock=clock%duration else actor:stop();return end
            end
        end
        if not paused or not edit then draw(clock) end
    end)
    dying=rig.Destroying:Once(function() actor:destroy() end)
    return actor
end
return Pack


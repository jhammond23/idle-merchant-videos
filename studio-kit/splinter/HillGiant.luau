-- Hill Giant | local -Z faces the town, +X is his right.
local G = {}
G.wrists = setmetatable({}, {__mode = "k"})  -- GS film-builder addition, see bodyPose
local V,C,A = Vector3.new,CFrame.new,CFrame.Angles
local X,Y,Z = Vector3.xAxis,Vector3.yAxis,Vector3.zAxis
local rad,clamp,sin,cos,pi = math.rad, math.clamp, math.sin, math.cos, math.pi
local content="rbxasset://hillgiant/"
local forms={
    ["kindred"]={V(-0.1917216,-0.2134665,-8.354406),"high-meadow-eea96d8","kindred-408ed6f"},
    ["smile"]={V(0,0.75,-0.375),"high-meadow-eea96d8","smile-d3e5ffe"},
    ["chin"]={V(-0.1588188,-24.44342,-37.01631),"high-meadow-eea96d8","chin-fd3fa5c"},
    ["pearl"]={V(0,0,0),"high-meadow-eea96d8","pearl-0204f55"},
    ["amber"]={V(0,0,-9.840121),"honey-6ed03dd","amber-66b5fc4"},
    ["lid-low"]={V(0,-5.811641,-0.5382592),"high-meadow-eea96d8","lid-low-38417d0"},
    ["lid-up"]={V(0,5.811641,-0.5382592),"high-meadow-eea96d8","lid-up-fcb98a0"},
    ["bracken-l"]={V(-2.743811,1.660449,-0.5513165),"high-meadow-eea96d8","bracken-l-eda84de"},
    ["bracken-r"]={V(2.629304,1.971368,-0.4439098),"high-meadow-eea96d8","bracken-r-aa30c94"},
    ["whiskers"]={V(1.213817,-10.79349,-36.84406),"high-meadow-eea96d8","whiskers-fad880a"},
    ["beard-0"]={V(-0.06703,-57.80019,-38.19285),"high-meadow-eea96d8","beard-0-a9cbe34"},
    ["beard-1"]={V(2.293285,-53.43086,-46.45377),"high-meadow-eea96d8","beard-1-e38af46"},
    ["crown"]={V(-0.1248405,27.92246,3.637421),"lichen-dbf1d2d","crown-270ea7f"},
    ["daisies-0"]={V(3.271506,40.01384,6.990981),"high-meadow-eea96d8","daisies-0-986c842"},
    ["daisies-1"]={V(4.983828,40.47575,2.575052),"high-meadow-eea96d8","daisies-1-59c9861"},
    ["palm"]={V(-0.2609129,-0.8785329,-16.54143),"high-meadow-eea96d8","palm-924d684"},
    ["base"]={V(0.1253907,0.005926861,-5.6),"high-meadow-eea96d8","base-0685021"},
    ["middle"]={V(-0.1213186,0.2305526,-4.4),"high-meadow-eea96d8","middle-9737142"},
    ["tip"]={V(0.02894108,-0.1830107,-4.331),"high-meadow-eea96d8","tip-4b09205"},
    ["thumb"]={V(-0.4756425,0.1975514,-6.8),"high-meadow-eea96d8","thumb-631f01b"},
    ["thumb-tip"]={V(-0.1847227,0.3168662,-5.325),"granite-d3520cf","thumb-tip-16b82df"},
    ["thumb-inlay"]={V(-0.2276373,-0.6224079,-6.427096),"high-meadow-eea96d8","thumb-inlay-8b93425"},
    ["thumb-left"]={V(0.2643967,-0.3029092,-5.325),"high-meadow-eea96d8","thumb-left-0842018"},
    ["splinter"]={V(0,1.73,0),"six-courts-1098304","splinter-94aed3c"},
    ["banner-1"]={V(1.262406,1.797406,0.1710024),"six-courts-1098304","banner-1-eae917f"},
    ["banner-2"]={V(1.262406,1.835,0.1710024),"six-courts-1098304","banner-2-fd0fbcf"},
    ["banner-3"]={V(1.262406,1.797406,0.1710024),"six-courts-1098304","banner-3-4ea7ef9"},
    ["banner-4"]={V(1.262406,1.835,0.1710024),"six-courts-1098304","banner-4-63b6244"},
    ["banner-5"]={V(1.262406,1.797406,0.1710024),"six-courts-1098304","banner-5-fa5f7ab"},
    ["banner-6"]={V(1.262406,1.835,0.1710024),"six-courts-1098304","banner-6-2e91526"},
    ["oak-0"]={V(0.553363,14.85646,-0.9637663),"high-meadow-eea96d8","oak-0-12126f4"},
    ["oak-1"]={V(1.378737,15.26816,-1.71844),"high-meadow-eea96d8","oak-1-9d1ab5b"},
    ["garden-0"]={V(2.558997,-0.3763803,0.4491049),"high-meadow-eea96d8","garden-0-c6206ea"},
    ["garden-1"]={V(5.630281,-0.5268255,-4.564064),"high-meadow-eea96d8","garden-1-b92bd8c"},
    ["fringe"]={V(0.9616435,-9.381294,-0.2376532),"high-meadow-eea96d8","fringe-3d0dd94"},
    ["barrow"]={V(-0.5118465,56.93845,-0.180039),"fells-9df6ea7","barrow-efbe6bd"},
    ["shoulder"]={V(-0.3250446,-0.09046035,-0.215651),"fells-9df6ea7","shoulder-dcccfa1"},
    ["knee"]={V(-0.1927376,-0.09907156,-0.1146517),"fells-9df6ea7","knee-5a508cc"},
    ["sward"]={V(-0.1805075,-0.1105758,-0.3204022),"lichen-dbf1d2d","sward-eab97ee"},
    ["mantle"]={V(-0.2484263,-0.1258192,-0.2173526),"lichen-dbf1d2d","mantle-e7b687c"},
    ["tor"]={V(0.03998558,-0.3357418,-0.2695697),"fells-9df6ea7","tor-d462849"},
    ["upper"]={V(0.615328,38.13,-0.8289645),"high-meadow-eea96d8","upper-216f45f"},
    ["fore"]={V(-0.1399996,39.99,-0.2896291),"high-meadow-eea96d8","fore-c6e1892"},
    ["thigh"]={V(-0.01192106,48.825,-1.07224),"high-meadow-eea96d8","thigh-555346f"},
    ["shin"]={V(0.3521327,46.5,-0.6654694),"high-meadow-eea96d8","shin-981bdd8"},
    ["foot"]={V(0.1007651,-0.08475657,-13.18552),"high-meadow-eea96d8","foot-2c0b357"},
    ["rootlets"]={V(3.516828,73.67513,-31.90386),"high-meadow-eea96d8","rootlets-dd87745"},
    ["downland"]={V(-0.01543178,0.3333477,-0.0129234),"high-meadow-eea96d8","downland-bfd60a7"},
}
local assets=game:GetService("AssetService")
local template={}
local function form(f)
    if not template[f] then
        local p=assets:CreateMeshPartAsync(Content.fromUri(content..forms[f][3]..".mesh"),
            {CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
        p.TextureID=content..forms[f][2]..".png"
        p.Color=Color3.new(1,1,1)
        if f=="palm" or f=="tip" or f=="middle" or f=="base" or f=="thumb" or f=="thumb-left" then p.Color=Color3.fromRGB(207,216,196) end
        if f=="kindred" or f=="lid-up" or f=="lid-low" or f=="chin" then p.Color=Color3.fromRGB(233,238,215) end
        p.Material=Enum.Material.Marble
        if f=="amber" or f=="pearl" then p.Material=Enum.Material.Glass p.Reflectance=.032 p.CastShadow=false end
        p.Anchored=true
        p.CanTouch,p.CanQuery,p.CanCollide=false,false,false
        p:SetAttribute("Form",f)
        template[f]=p
    end
    return template[f]
end
local function add(parent,name,f)
    local p=form(f):Clone()
    p.Name,p.Parent=name,parent
    return p
end
local function marker(p,name)
    local a=Instance.new("Attachment")
    a.Name,a.Parent=name,p
    return a
end
local defaults={sit=1,kneel=0,headYaw=0,headPitch=0,blink=0,brow=0,jaw=0,sigh=0,
    gazeX=0,gazeY=0,rightArm="rise",rise=1,leftHand="rest",slide=0,reach=1,pinch=1,spread=1,pluck=0,lower=1}
local sides={L=-1,R=1}
local face={Head="kindred",Meadow="crown",Heather="daisies-0",Buttercups="daisies-1",
    Chin="chin",Smile="smile",Moustache="whiskers",Roots="beard-0",Beard="beard-1"}
local function headParts(m)
    for name,f in face do add(m,name,f) end
    marker(m.Chin,"Mouth")
    for tag in sides do
        add(m,"Brow"..tag,"bracken-"..tag:lower())
        add(m,"Sclera"..tag,"pearl")
        add(m,"Upper"..tag,"lid-up")
        add(m,"Lower"..tag,"lid-low")
        marker(add(m,"Iris"..tag,"amber"),"Eye"..tag)
    end
end
local function headPose(m,p,put,at,h)
    for _,k in {"Head","Meadow","Heather","Buttercups","Moustache"} do put(m[k],h) end
    local jaw=h*C(0,-10,0)*A(rad(-p.jaw*8),0,0)*C(0,10,0)
    for _,k in {"Chin","Roots","Beard"} do put(m[k],jaw) end
    put(m.Smile,h*C(0,-16.45,-46.7),V(1,1+p.jaw*2.9,1))
    at(m.Chin.Mouth,h:Lerp(jaw,.5)*C(0,-17,-49))
    for tag,d in sides do
        local e=h*C(d*17,5,-39.8)*A(0,-d*.1,0)
        local iris=e*A(rad(p.gazeY-3),rad(p.gazeX+d*8),0)
        put(m["Sclera"..tag],e)
        put(m["Iris"..tag],iris)
        at(m["Iris"..tag]["Eye"..tag],iris*C(0,0,-11.62))
        put(m["Upper"..tag],e*A(rad((1-p.blink)*(34+p.brow*6)-8),0,0))
        put(m["Lower"..tag],e*A(rad((1-p.blink)*(-28)-7),0,0))
        put(m["Brow"..tag],h*C(d*19,15.8+p.brow*2.8,-42)*A(0,-d*.18,-d*rad(9+p.brow*6)))
    end
end
local digits={"Index","Middle","Ring","Little"}
local links={"Base","Middle","Tip"}
local hilts={"Gold","Iron","Bone","Bronze","Black","Silver"}
local function group(m,name)
    local v=Instance.new("Folder")
    v.Name,v.Parent=name,m
    return v
end
local function prop(parent,name,f)
    local p=add(parent,name,f)
    local a=marker(p,"Mount")
    marker(p,"Grip")
    local joint=Instance.new("Weld")
    joint.Name,joint.Part1,joint.Parent="Fastener",p,p
    return p
end
local function buildBody(m)
    marker(m.Root,"KneelSpot")
    for n,f in {Belly="barrow",Neck="shoulder",Hip="barrow",Ivy="rootlets",Mantle="mantle",Hummock="mantle",Cowl="sward"} do add(m,n,f) end
    local trees=group(m,"ShoulderTrees")
    for i=1,5 do
        prop(trees,"Oak"..i,"oak-"..i%2)
        prop(trees,"Turf"..i,"garden-"..i%2)
    end
    for tag in sides do
        for name,f in {Shoulder="shoulder",Arm="upper",Forearm="fore",Hand="palm",Thumb="thumb",Thigh="thigh",Knee="knee",Shin="shin",Foot="foot",
            Grove="garden-1",Thyme="garden-0",Fern="garden-1",Moss="fringe",Drape="fringe",Ruff="fringe",Yarrow="garden-0",Brook="garden-1",Hedge="garden-0",Hill="sward",Elbow="knee"} do
            add(m,name..tag,f)
        end
        for _,d in digits do
            for _,k in links do add(m,tag..d..k,k:lower()) end
        end
        add(m,tag.."ThumbTip",tag=="R" and "thumb-tip" or "thumb-left")
    end
    add(m,"Inlay","thumb-inlay")
    marker(m.RThumbTip,"ThumbTip")
    marker(m.RThumbTip,"Socket")
    marker(m.HandR,"Palm")
    marker(m.HandL,"PinchPoint")
    marker(m.HandL,"Reveal")
    prop(m,"Splinter","splinter")
    local swords=group(m,"SixSwords")
    for i,k in hilts do
        local p=prop(swords,k,"banner-"..i)
        p:SetAttribute("Flag",({"red","blue","green","purple","orange","white"})[i])
    end
end
local function smooth(t)
    t=clamp(t,0,1)
    return t*t*(3-2*t)
end
local function aim(a,b,pole)
    local z=(a-b).Unit
    local x=pole:Cross(z)
    if x.Magnitude<.001 then x=X:Cross(z) end
    return CFrame.fromMatrix(a,x.Unit,z:Cross(x.Unit),z)
end
local function frame(a,b,pole)
    local y=(b-a).Unit
    local x=y:Cross(pole)
    if x.Magnitude<.001 then x=y:Cross(X) end
    return CFrame.fromMatrix(a,x.Unit,y)
end
local function bend(a,b,L,R,pole)
    local axis=(b-a).Unit
    local n=clamp((b-a).Magnitude,math.abs(L-R)+.1,L+R-.1)
    local f=(L*L+n*n-R*R)/(2*n)
    local side=pole-axis*axis:Dot(pole)
    return a+axis*f+side.Unit*math.sqrt(math.max(0,L*L-f*f))
end
-- Prop welds update synchronously even on a scrubbed, paused take.
local function fasten(part,carrier,cf,scale,put,at)
    if not part or not part:FindFirstChild("Fastener") or part:GetAttribute("Free") then return end
    local j=part.Fastener
    j.Enabled=false
    part.Anchored=true
    put(part,cf,V(scale,scale,scale))
    at(part.Mount,cf)
    at(part.Grip,cf*C(0,4.02*scale,0))
    j.Part0=carrier
    j.C0=carrier.CFrame:ToObjectSpace(part.CFrame)
    j.Enabled=true
    part.Anchored=false
end
function G.detach(m,part,parent)
    if type(part)=="string" then part=m:FindFirstChild(part,true) end
    assert(part and part:IsDescendantOf(m) and part:FindFirstChild("Fastener"),"Choose a mounted prop")
    local cf=part.CFrame
    part.Anchored=true
    part.Fastener:Destroy()
    part:SetAttribute("Free",true)
    part.Parent=parent or workspace
    part.CFrame=cf
    part.Transparency=0
    return part
end
-- A pinch is authored in hilt space, then mapped back onto the left palm.
local pinchBasis=CFrame.fromMatrix(Vector3.zero,Z,V(.8,-.6,0),V(.6,.8,0))
local socketInHand=C(-17,23,-26)
local function grasp(x,y,z)
    return socketInHand.Position+pinchBasis:VectorToObjectSpace(V(x,y,z))
end
local function hands(m,p,put,at,arm,d,wrist,thumbBase,thumbTip,pinch,fan)
    local tag=d==1 and "R" or "L"
    local palm=m["Hand"..tag]
    put(palm,wrist)
    local ends={}
    local grip=socketInHand*pinchBasis:Inverse()
    if d==1 then
        at(palm.Palm,wrist*C(0,10,-20))
    else
        at(palm.PinchPoint,wrist*grip)
        at(palm.Reveal,wrist*C(0,11,-45))
    end
    for i,k in digits do
        local q=({.98,1.08,1,.84})[i]
        local side=2.5-i
        local curl=(d==-1 and (1-fan)*(.39+.11*i) or arm)
        local pos=C(d*side*12,0,-31+math.abs(side)*1.2)*A(0,-d*side*rad(4+fan*12),0)
        local chain={pos.Position}
        for j,L in {14,11,12.2} do
            pos=pos*A(rad(({20,40,25})[j]*curl+2),0,0)*C(0,0,-L*q)
            table.insert(chain,pos.Position)
        end
        if pinch>0 and i==1 then
            for j,a in {V(-17,1,-30),grasp(-3,20,1),grasp(9.5,11,2),grasp(.52,.7,2.4)} do
                chain[j]=chain[j]:Lerp(a,pinch)
            end
        end
        for j,L in {14,11,12.2} do
            local a,b=chain[j],chain[j+1]
            local f=wrist*aim(a,b,X:Cross((b-a).Unit))
            put(m[tag..k..links[j]],f,V(.87+.13*q,.87+.13*q,(b-a).Magnitude/L))
            if j==3 then ends[i]=wrist*C(b) end
        end
    end
    put(m["Thumb"..tag],wrist*thumbBase)
    local stone=wrist*thumbTip*A(0,0,d==1 and rad(55)*(p.rightArm=="buried" and 1 or (p.rightArm=="rise" and 1-p.rise or 0)) or 0)
    put(m[tag.."ThumbTip"],stone)
    if d==1 then
        put(m.Inlay,stone)
        local top=wrist*thumbTip*C(0,0,-15)*A(-pi/2,0,0)
        local socket=top*A(0,rad(90),rad(-9))
        at(m.RThumbTip.ThumbTip,top)
        at(m.RThumbTip.Socket,socket)
        fasten(m:FindFirstChild("Splinter"),m.RThumbTip,socket,1,put,at)
        return socket*C(0,4.02,0)
    end
    local places={wrist*thumbTip*C(0,0,-11),ends[1],ends[2],ends[2],ends[3],ends[4]}
    if not m:FindFirstChild("SixSwords") then return end
    for i,name in hilts do
        local part=m.SixSwords:FindFirstChild(name)
        if not part then continue end
        local carrier=i==1 and m.LThumbTip or m["L"..digits[({1,1,2,2,3,4})[i]].."Tip"]
        local pos=places[i].Position
        local off=({0,0,-2.8,2.8,0,0})[i]
        local tilt=({48,27,20,-29,-17,-44})[i]
        local loc=wrist:PointToObjectSpace(pos)+V(off,3.1,i==1 and 0 or (i==4 and 8.7 or 2.8))
        local cf=wrist*C(loc)*A(rad(i==4 and -42 or -36),0,rad(tilt))*A(0,rad(i<=3 and 179 or 4),0)
        fasten(part,carrier,cf,2.55,put,at)
        part.Transparency=1-smooth((fan-.2)/.35)
    end
end
local function bodyPose(m,p,put,at)
    local t,k=p.sit,p.kneel
    local sway=sin(pi*t)
    local hip=V(0,47+26*k,-42*k)
    local trunk=C(hip)*A((1-t)*pi/2-rad(57)*k,0,0)*C(0,p.sigh*4,0)
    put(m.Hip,C(hip)*C(0,-32,0),V(.9,.59,.83))
    put(m.Belly,trunk)
    put(m.Ivy,trunk*C(0,0,9),V(.98,1,.95))
    put(m.Neck,trunk*C(0,132,-6),V(1.32,1.19,1.27))
    local head=trunk*C(0,163+9*sway,-26-40*sway)*A(rad(p.headPitch-39*sway+18*k),rad(p.headYaw),0)
    headPose(m,p,put,at,head)
    -- Three rolling sheets travel from the sleeping hillside onto the nape and back.
    local roll=smooth(t*2.85)
    local mantle=trunk*C(0,72,-11+62*roll)*A(-pi/2,0,0)
    put(m.Mantle,mantle,V(1.17+.45*(1-roll),1.72+2.55*(1-roll),1.35+.46*(1-roll)))
    put(m.Hummock,trunk*C(0,11,-21+58*roll)*A(-pi/2,0,0),V(1.12+.48*(1-roll),1.58+2.2*(1-roll),1.15+.6*(1-roll)))
    put(m.Cowl,head*C(0,-8,-50+83*roll)*A(-pi/2,0,0),V(.89+.87*(1-roll),1.16+2.4*(1-roll),.76+.83*(1-roll)))
    local shoulders={}
    for tag,d in sides do
        local knee=V(d*(55+17*t),34+34*t,-91+18*t):Lerp(d>0 and V(72,106,-126) or V(-53,31,-121),k)
        local ankle=V(d*(55+20*t),20,-184+23*t):Lerp(d>0 and V(82,20,-177) or V(-49,20,-25),k)
        local joint=hip+V(d*36,0,0)
        local foot=C(ankle)*A(0,d*(-.19+(d<0 and 2.93*k or 0)),0)
        local thigh=frame(joint,knee,Z)
        put(m["Thigh"..tag],thigh,V(1,(joint-knee).Magnitude/105,1))
        put(m["Knee"..tag],C(knee))
        put(m["Shin"..tag],frame(knee,ankle,Y),V(1,(knee-ankle).Magnitude/100,1))
        put(m["Foot"..tag],foot)
        put(m["Thyme"..tag],C(knee)*C(0,31,0),V(1.68,1.74,1.62))
        put(m["Hill"..tag],C(knee:Lerp(ankle,.38*(1-roll))+V(-d*15*(1-roll),14*roll,0)),V(1.25-.76*roll,3.8-2.85*roll,1.9-1.47*roll))
        local f=trunk*C(d*74,108+8*p.sigh,0)
        shoulders[tag]=f
        put(m["Shoulder"..tag],f)
        local cliff=C(f.Position)*A((1-t)*.28-k*.21,0,0)
        put(m["Ruff"..tag],cliff*C(d*3,26,-4),V(1.45,1.52,1.57))
        put(m["Yarrow"..tag],cliff*C(d*2,23,-24)*A(-.65,d*.24,0),V(1.46,1.53,1.18))
        put(m["Brook"..tag],C(knee)*C(0,22,-22)*A(-.52,0,-.12*d),V(1.21,1.48,1.05))
        put(m["Grove"..tag],cliff*C(0,34,-4),V(1.62,1.68,1.51))
        put(m["Moss"..tag],cliff*C(0,21,0),V(1.52,1.42,1.61))
        put(m["Hedge"..tag],cliff*C(d*23,23,-10),V(1.07,1.34,1.1))
    end
    for i,data in {{1,0,-8},{-1,10,-1},{1,22,16},{-1,-15,18},{1,-29,37}} do
        if not m:FindFirstChild("ShoulderTrees") then break end
        local d,x,z=table.unpack(data)
        local tag=d>0 and "R" or "L"
        local base=shoulders[tag].Position+V(x,i==5 and 18 or 33-(x*x+z*z)*.013,z)+V(0,(1-roll)*48,0)
        local s=({1.84,1.91,1.2,1.4,1.5})[i]
        local a=clamp(p.slide*1.32-(({.17,.39,.58,.26,.74})[i]),0,1)
        local cf=C(base+V(d*(d>0 and 30 or 147)*a,-103*a*a,-84*a*(d>0 and 1.6 or 1)))*A(.09+i*.026-.8*a,i*2.44,d*(.1-2*a)) -- GS fork 12-11: right-side trees slide forward, not into the town
        fasten(m.ShoulderTrees:FindFirstChild("Oak"..i),m["Shoulder"..tag],cf,s,put,at)
        fasten(m.ShoulderTrees:FindFirstChild("Turf"..i),m["Shoulder"..tag],cf*C(0,-.98,0),s*.75,put,at)
    end
    -- Thumb-led emergence. Its tip is the same piece of granite in every pose.
    local a=p.rightArm
    local r=a=="buried" and 0 or (a=="rise" and p.rise or 1)
    local u=smooth((r-.17)/.83)
    local b=C(20,1,-13)*A(0,-pi/2,0)
    local thumb=b*C(0,0,-17)
    local function raised()
        local rot=A(0,-rad(76*u*(1-t)),0)*A(0,0,pi/2)*A(0,rad(-12*u),rad(-7*u))
        local endPos=V(180-139*u*t,8+r*62+u*(76-20*t),12-105*t+u*(21-59*t))
        return C(endPos)*rot*C(-(thumb*C(0,0,-15)).Position)
    end
    local wr=raised()
    local curl=.49-.33*u
    if a=="palmOut" or a=="layInHands" then
        local w=C(43,30,-162)*A(rad(-7),rad(18),rad(-3))
        if a=="layInHands" then
            w=w:Lerp(C(33,14.8,-193)*A(rad(-9),rad(20),rad(-2)),p.lower)
        end
        wr=wr:Lerp(w,p.reach)
        b=b:Lerp(C(20,1,-13)*A(.18,rad(-57),0),p.reach)
        thumb=b*C(0,0,-17)*A(.18,rad(13)*p.reach,0)
        curl=math.max(0,curl-.18*p.reach)
    end
    -- GS film-builder addition (12-12): optional wrist overrides in root-local unscaled space, so palmOut / layInHands can meet the
    -- film town's real balcony. Set G.wrists[model] = {R = CFrame or nil, L = CFrame or nil}; nil = Astra's preset. Nothing else changed.
    local ov = G.wrists and G.wrists[m]
    if ov and ov.R then wr = ov.R end
    at(m.Root.KneelSpot,C(18,0,-265.5)*A(0,pi,0))
    local cut=hands(m,p,put,at,curl,1,wr,b,thumb,0,.14)
    local pinch=p.leftHand=="pinch" and p.pinch or 0
    local fan=p.leftHand=="openReveal" and p.spread or 0
    local wl=(C(-88,14,7)*A(0,0,pi)):Lerp(C(-116,23,-102)*A(.03,-.16,-2.79),t)
    wl=wl:Lerp(C(-61,82,-164)*A(rad(15),rad(-11),rad(7)),fan)
    local pickup=C(cut.Position+cut.UpVector*(p.pluck*16)-X*(p.pluck*p.pluck*22))
    wl=wl:Lerp(pickup*pinchBasis*socketInHand:Inverse(),pinch)
    if ov and ov.L then wl = ov.L end
    local lbase=C(-20,1,-13)*A(.3,rad(48+fan*7),0)
    local ltip=lbase*C(0,0,-17)*A(.31,rad(-10),0)
    lbase=lbase:Lerp(aim(V(-21,1,-13),grasp(-12.4,9.7,3),X),pinch)
    ltip=ltip:Lerp(aim(grasp(-12.4,9.7,3),grasp(-.55,.74,2.55),X),pinch)
    hands(m,p,put,at,0,-1,wl,lbase,ltip,pinch,fan)
    for tag,d in sides do
        local shoulder=shoulders[tag].Position
        local wrist=(d==1 and wr or wl).Position
        local pole=V(d*.96,-1,.34)
        local elbow=bend(shoulder,wrist,82,86,pole)
        if d==1 then elbow=elbow:Lerp(V(155,-34+17*r,87-22*r),1-smooth(t*1.9)) end
        local fore=frame(elbow,wrist,Y)
        put(m["Arm"..tag],frame(shoulder,elbow,Z),V(1,(elbow-shoulder).Magnitude/82,1))
        put(m["Elbow"..tag],C(elbow),V(.76,.77,.81))
        put(m["Forearm"..tag],fore,V(1,(elbow-wrist).Magnitude/86,1))
        local out=(wrist-elbow).Unit
        local up=Y-out*out.Y
        if up.Magnitude<.01 then up=X end
        local patch=C(elbow:Lerp(wrist,.39)+up.Unit*25)*A(0,math.atan2(out.X,out.Z),0)
        put(m["Fern"..tag],patch,V(.96,1.12,1.48))
        put(m["Drape"..tag],patch*C(0,-14,0),V(1.09,1.01,1.54))
    end
end

function G.build(scale)
    scale=scale or 1
    assert(scale>0,"Expected positive scale")
    local m=Instance.new("Model")
    m.Name="HillGiant"
    local root=Instance.new("Part")
    root.Name="Root"
    root.Size=V(1,1,1)*scale
    root.Transparency=1
    root.Anchored=true
    root.CanCollide,root.CanQuery,root.CanTouch=false,false,false
    root.Parent=m
    m.PrimaryPart=root
    m:SetAttribute("Scale",scale)
    for k,v in defaults do m:SetAttribute(k,v) end
    headParts(m)
    buildBody(m)
    G.pose(m,{})
    return m
end
function G.pose(m,params)
    local p=m:GetAttributes()
    for k,v in params or {} do
        if defaults[k]~=nil and v~=p[k] then p[k]=v m:SetAttribute(k,v) end
    end
    for _,k in {"sit","kneel","jaw","sigh","rise","blink","reach","slide","pinch","spread","pluck","lower"} do p[k]=clamp(p[k],0,1) end
    p.brow=clamp(p.brow,-1,1)
    local s=p.Scale
    local origin=m.Root.CFrame
    local function world(cf)
        return origin*(cf.Rotation+cf.Position*s)
    end
    local function put(part,cf,stretch)
        local mult=stretch or Vector3.one
        local f=part:GetAttribute("Form")
        local sz=form(f).MeshSize*mult*s
        if (part.Size-sz).Magnitude>.0001 then part.Size=sz end
        part.CFrame=world(cf*C(forms[f][1]*mult))
    end
    local function at(a,cf)
        a.CFrame=a.Parent.CFrame:ToObjectSpace(world(cf))
    end
    bodyPose(m,p,put,at)
    return m
end
return G
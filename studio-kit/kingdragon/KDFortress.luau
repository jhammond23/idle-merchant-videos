local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,rad,sin,cos=math.pi,math.rad,math.sin,math.cos
local S=Enum.Material.Slate
local Fortress={}
local function polar(r,a,y) return F(r*sin(a),y,r*cos(a))*A(0,a,0) end
local function breakable(b,kind) b.m:SetAttribute("FractureClass",kind) end
local function window(b,x,y,z,s)
    b:box("Recessed lancet",x,y,z,1.22*s,3.18*s,.24,"ink")
    b:box("Amber slit",x,y+.08*s,z+.15,.48*s,2.38*s,.12,"glow",Enum.Material.Neon)
    b:box("Stone sill",x,y-1.6*s,z+.12,1.65*s,.34*s,.6,"chalk")
    b:p("Ogive crown",V(.92*s,.92*s,.27),F(x,y+1.48*s,z)*A(0,0,pi/4),"chalk")
end
local function banner(b,x,y,z,w,h,col)
    b:box("Banner rail",x,y,z,w*1.24,.24,.36,"gold")
    b:box("Falling silk",x,y-h*.43,z+.05,w,h*.86,.15,col)
    b:tri("Pointed hem",V(x-w/2,y-h*.85,z+.05),V(x+w/2,y-h*.85,z+.05),V(x,y-h*1.12,z+.1),col,.12)
    b:rosette(x,y-h*.42,z+.21,w*.38)
end
function Fortress.tower(b,name,x,z,y,r,h,roof,angle)
    local t=b:group(name,F(x,y,z)*A(0,angle or 0,0))
    breakable(t,"Tower")
    t:disc("Battered plinth",0,1.25,0,r*1.15,2.5,"shadow",S)
    t:disc("Cut stone drum",0,h/2,0,r,h,"lilac",S)
    for _,v in {{.12,1.07,.7,"chalk"},{.48,1.02,.38,"ash"},{.75,1.05,.5,"chalk"},{.88,1.12,.92,"shadow"},{.94,1.17,.65,"chalk"}} do
        t:disc("Dressed stone stringcourse",0,h*v[1],0,r*v[2],v[3],v[4],S)
    end
    for i=0,7 do
        local q=t:space(A(0,pi*i/4,0))
        q:box("Machicolation",0,h*.86,r*.97,r*.4,1.8,r*.29,"chalk")
        if i%2==0 then window(q,0,h*.63,r,.65+r*.05) end
    end
    if roof then
        t:disc("Copper eaves",0,h+.08,0,r*1.27,.65,"brass")
        t:spire("Swept copper roof",0,h+.31,0,r*1.29,r*1.52,"teal","patina",8)
        t:spire("Needle crown",0,h+r*.94,0,r*.52,r*1.42,"deep","teal",8)
        t:oval("Gilded roof knob",0,h+r*2.38,0,.68,.84,.68,"gold")
        t:flag(0,h+r*2.39,0,math.clamp(r*.23,.65,1.5),"cherry")
    else
        t:disc("Parapet deck",0,h,0,r*1.17,.65,"chalk")
        for i=0,9 do local a=i*2*pi/10
            t:p("Crenel",V(r*.56,1.75,1.02),polar(r*1.04,a,h+.98),"lilac",S)
        end
    end
    return t
end
function Fortress.keep(b)
    local k=b:group("Sunspire Keep",F(4,2,-19))
    k:box("Rock foundation",0,1,0,24,2,18,"shadow",S)
    k:box("Great hall",0,10,0,21,19,15,"lilac",S)
    k:box("Limestone belt",0,5,0,21.6,.75,15.6,"chalk",S)
    k:box("Raised cornice",0,19,0,22.5,1.2,16.5,"chalk")
    k:spire("Great hall hipped roof",0,19.8,0,12.9,9,"deep","teal",4)
    k:box("South gallery",0,11,7.8,16,2,2.2,"chalk")
    k:box("Great oak doors",0,4.7,7.6,4.7,9.4,.35,"oak")
    k:arch(0,0,7.95,6.6,9,.8,"chalk")
    for _,x in {-7,7} do window(k,x,14,7.63,1.18) banner(k,x,9.8,8.92,2.25,5,"cherry") end
    for _,x in {-10,10} do
        for _,z in {-6.8,6.8} do Fortress.tower(k,"Corner turret",x,z,0,2.55,z<0 and 25 or 20,true) end
    end
    Fortress.tower(k,"Crown lantern",1,-2,18,4.2,18,true)
    for i=1,4 do k:box("Doorstep",0,.22*i,11.9-i*.85,7.4,.44*i,1.15,"chalk") end
end
function Fortress.gate(b)
    local g=b:group("Dawngate and drawbridge",F(0,2,41.4))
    for _,k in {-1,1} do
        Fortress.tower(g,"Gate drum",k*9,0,0,4.6,19.5,true)
        g:box("Portal support",k*6.2,6.7,0,3.2,13.4,7.4,"ash",S)
    end
    g:box("High gate gallery",0,14.9,0,17,4.4,6.6,"lilac",S)
    g:box("Gate cornice",0,17.1,0,17.4,.75,7.3,"chalk")
    g:arch(0,0,3.4,13,13.5,1.2,"chalk")
    for j=-3,3 do g:box("Raised portcullis tooth",j*1.31,12.2,-.2,.26,2.5,.36,"dark") end
    for _,x in {-5,5} do banner(g,x,16.6,4.05,1.65,3.85,"teal") end
    for _,k in {-1,1} do
        local x=k*6.4
        g:beam("Torch bracket",V(x,5.4,3.42),V(x,6.6,4.91),.32,.34,"dark")
        g:disc("Brazier",x,6.71,4.92,.72,.41,"brass")
        local flame=g:oval("Gate beacon",x,7.42,4.92,.9,1.45,.9,"orange",Enum.Material.Neon)
        g:oval("Beacon core",x,7.32,5.1,.52,1.06,.54,"glow",Enum.Material.Neon)
        local lamp=Instance.new("PointLight")
        lamp.Color=Color3.fromRGB(255,164,85) lamp.Brightness=2.15 lamp.Range=16 lamp.Parent=flame
    end
    g:rosette(0,15.5,3.85,2.4)
    local bridge=g:group("Drawbridge leaf",F(0,.46,3.2))
    bridge.m:SetAttribute("Hinge",bridge.cf)
    for i=1,17 do bridge:box("Oak slat",0,.04,i*.57-.28,8.9,.56,.55,i%4==0 and "honey" or "pine") end
    for _,k in {-1,1} do
        bridge:box("Bridge strap",k*3.78,.38,4.8,.22,.14,9.6,"shadow")
        for i=1,10 do local t=i/10
            local a=V(k*4.24,9.7*(1-(t-.1))+.48,(t-.1)*9+.4)
            local e=V(k*4.24,9.7*(1-t)+.48,t*9+.4)
            local link=bridge:beam("Suspension chain",a,e,.17,.17,"shadow")
            link:SetAttribute("Link",i) link:SetAttribute("Side",k)
        end
    end
end
local function inner(b,n)
    local wall=b:group("Founder Ring")
    local h=13/11
    local step=rad(325/76)
    local rng=Random.new(836)
    for course=0,10 do
        local row=wall:group(string.format("Course %02d",course+1))
        for k=0,75 do
            local id=course*76+k+1
            if id>n then return end
            local a=rad(17.5)+(k+.5+course%2*.5)*step
            local grey=rng:NextInteger(122,156)
            local p=row:p("Stone "..id,V(step*42.3*.985,h-.04,3),polar(42.3,a,2+(course+.5)*h),Color3.fromRGB(grey,grey+2,grey+8),S)
            p:SetAttribute("StoneId",id)
            p:SetAttribute("FractureClass","Wall")
        end
    end
end
local function band(b,name,start,n,total,r,top,slots,rows,opening)
    local m=b:group(name)
    local da=rad(360-opening*2)/slots
    local h=(top-2)/rows
    for j=0,rows-1 do for i=0,slots-1 do
        local k=j*slots+i
        local before=math.floor(k*total/(slots*rows))
        local after=math.floor((k+1)*total/(slots*rows))
        if n<=before then return end
        local count=math.min(n,after)-before
        local f=count/(after-before)
        local a=rad(opening)+(i+.5*f)*da
        local p=m:p("Ashlar "..(start+before).."-"..(start+before+count-1),V(2*r*math.tan(da/2)*f*.986,h-.035,2.4),polar(r,a,2+(j+.5)*h),({"ash","lilac","ash","chalk","lilac","ash"})[(i*7+j*13)%6+1],S)
        p:SetAttribute("FirstStone",start+before) p:SetAttribute("Stones",count) p:SetAttribute("FractureClass","Wall")
    end end
end
function Fortress.walls(b,shares)
    inner(b,math.min(836,shares))
    if shares>=836 then
        local w=b:group("Archers' wall walk")
        local da=rad(325/70)
        for i=0,69 do local a=rad(17.5)+(i+.5)*da
            local q=w:space(polar(39.86,a,0))
            q:box("Wall walk deck",0,14.69,0,3.29,.62,2.52,"honey",Enum.Material.WoodPlanks)
            if i%2==0 then q:box("Outer merlon",0,15.89,3.03,1.55,1.78,1.08,"chalk",S) end
            if i%3==0 then q:beam("Walk bracket",V(0,11.9,1.9),V(0,14.4,-.68),.46,.52,"oak") end
        end
        local s=w:group("East stair")
        for i=1,22 do local t=i/22
            s:p("Stair tread",V(2.7,.59,.99),F(31+8.53*t,2+13*t-.295,17.4*(1-t))*A(0,-.456,0),"pine")
        end
        s:beam("Stair rail",V(29.84,4.25,16.8),V(38.34,17.25,-.6),.2,.25,"honey")
        for i=0,4 do local t=i/4
            s:box("Stair newel",29.84+8.5*t,3.1+13*t,16.8-17.4*t,.3,2.4,.32,"oak")
        end
        for _,a in {-60,-30,55,95} do
            local q=w:space(polar(40.65,rad(a),15))
            q:box("Archer's kit rack",0,.48,0,2.24,.96,.69,"oak")
            for i=-1,1 do
                q:beam("Training bow stave",V(i*.58-.17,.78,0),V(i*.58+.26,1.73,0),.14,.14,"honey")
                q:beam("Training bow stave",V(i*.58+.26,1.73,0),V(i*.58-.16,2.62,0),.14,.14,"honey")
                q:beam("Bowstring",V(i*.58-.17,.78,0),V(i*.58-.16,2.62,0),.055,.055,"cream")
            end
        end
        for _,a in {-65,65,140,-140} do Fortress.tower(w,"Founder watchtower",42.3*sin(rad(a)),42.3*cos(rad(a)),2,3.4,16,true,rad(a)) end
    end
    if shares>836 then band(b,"Founders' outer revetment",837,math.min(1163,shares-836),1163,44.1,7,62,4,17.5) end
    for _,spec in {
        {2000,3000,68,10.5,82,6,10.5,4,"Bakers' Ring"},
        {5000,5000,92,9,100,6,8,6,"Market Ring"},
        {10000,10000,119,8.5,116,6,6,8,"Crown Ring"},
    } do
        local start,total,r,top,slots,rows,gap,n,name=table.unpack(spec)
        if shares>=start then
            band(b,name,start,math.min(total,shares-start+1),total,r,top,slots,rows,gap)
            for i=1,n do
                local a=2*pi*(i-.5)/n
                Fortress.tower(b,name.." beacon",r*sin(a),r*cos(a),2,i%2==0 and 3.4 or 2.9,top+1.2,i%2==0,a)
            end
        end
    end
    -- Later shares pave an expanding pilgrimage road. Each batch retains its exact stone count.
    if shares>=20000 then
        local road=b:group("Pilgrims' causeway")
        local n=shares-19999
        local batch=math.max(24,math.ceil(n/512))
        for first=1,n,batch do
            local count=math.min(batch,n-first+1)
            local span=math.min(batch,240)*.19
            local length=span*count/batch
            local p=road:box("Paving batch",0,2.12,139+math.floor((first-1)/batch)*span+length/2,8,.38,length,"chalk",S)
            p:SetAttribute("FirstStone",first+19999) p:SetAttribute("Stones",count) p:SetAttribute("FractureClass","Wall")
        end
    end
end
Fortress.window=window
Fortress.banner=banner
return Fortress

-- Ember / The King Sold My Dragon. Local +Y is up, -Z is forward.
-- AU fork (Claude, 12-12, "My Aura Broke the Stone") of the CT fork of Astra's EmberDragon: the king's dragon.
-- Changes: Ember.SCALE (the whole rig scaled about its root: sizes by ScaleTo, every rig-local frame and bone translation by S),
-- Ember.TINTS (re-skin: wine-red hide, gold belly plates and horns, gold iris; "_g" grey and "_s" silver variants), Ember.paint
-- (swap a part's finish by kind suffix, for the drain and the colour wave), the jaw welded shut (no gape), api:freezeAt as in CT.
-- Create with EmberDragon.new(parent, floorCFrame). See README for cue and targeting details.
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local Ember={}
Ember.SCALE=0.42
Ember.TINTS={hide={132,30,48},scute={214,166,74},horn={196,150,64},wing={146,40,58},iris={236,176,56},iron={200,160,70},
    hide_g={120,120,124},scute_g={168,168,170},horn_g={150,150,152},wing_g={128,128,132},iris_g={236,176,56},iron_g={160,160,162},iris_s={168,190,255}}
local function SC(f) local S=Ember.SCALE;return f-f.Position+f.Position*S end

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
local function lamp(p,color,range,brightness)
    local l=Instance.new("PointLight");l.Range=range;l.Brightness=brightness
    l.Color=Color3.fromHex(color);l.Shadows=false;l.Parent=p;return l
end
local function ease(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function cubic(a,b,c,d,u)
    local v=1-u;return a*v^3+3*b*v*v*u+3*c*v*u*u+d*u^3
end

local function at(t)
    if typeof(t)=="Vector3" then return t end
    if typeof(t)=="CFrame" then return t.Position end
    if typeof(t)=="Instance" then
        if t:IsA("Attachment") then return t.WorldPosition end
        if t:IsA("BasePart") then return t.Position end
        if t:IsA("Model") then return (t:FindFirstChild("Head") and t.Head.Position) or t:GetPivot().Position end
    end
    error("Expected a position, CFrame, Attachment, BasePart or Model",3)
end
local function flatFacing(d)
    d=V(d.X,0,d.Z);return d.Magnitude>.05 and d.Unit or V(0,0,-1)
end
-- Original tileable hide, keratin, patagium and iris maps. One set is shared by every animal.
local AssetService=game:GetService("AssetService")
local materials,templates=(_G.AUEmberMat or {}),{}; _G.AUEmberMat=materials -- Gate B: one texture set per Play session (no leak per re-require)
local function scoped(obj)
    local content=Content.fromObject(obj)
    if RunService:IsRunning() then
        local status,replicated=AssetService:CreateDataModelContentAsync(content)
        assert(status==Enum.CreateContentResult.Success,"Ember mesh budget: "..status.Name)
        return replicated
    end
    return content
end
local function hash(i,j,k)
    local a=sin(i*127.1+j*311.7+k*69.31)*43758.5453
    return a-math.floor(a)
end
local function field(kind,u,v)
    local tw=2*pi
    local broad=sin(tw*(2*u+v)+.7*sin(tw*v))*.45+cos(tw*(3*v-u))*.25
    if kind=="scute" then
        local w=v+.055*sin(tw*u)+.013*sin(tw*u*5)
        local ridge=(.5+.5*cos(tw*(w*17+.27*sin(tw*u*3))))^3
        local grain=sin(tw*(u*71+v*19)+1.9*sin(tw*v))
        local fissure=math.exp(-16*math.abs(sin(tw*(u*4+.17*sin(tw*v*2)))))
        return .91+.08*broad+.068*ridge-.066*fissure+.018*grain,.11*ridge+.022*grain-.09*fissure,.50+.18*fissure+.08*ridge,fissure,.5+.3*broad
    elseif kind=="iron" then
        local low=math.noise(2+3*cos(tw*u),3*sin(tw*u),3*sin(tw*v))
        local pock=(.5+.5*sin(tw*(u*41+v*73)+3*sin(tw*u*8)))^15
        return .83+.27*low+.14*broad-.10*pock,.18*low-.12*pock,.39+.21*pock+.10*broad,pock,.4+low
    elseif kind=="hide" then
        local cols,rows=17,22
        local x=u*cols+.30*sin(tw*v*3)+.13*cos(tw*(2*u-v));local y=v*rows+.34*sin(tw*u*2)+.17*cos(tw*(u+2*v))
        local near,other,id,dy0=99,99,0,0
        for j=math.floor(y)-1,math.floor(y)+1 do for i=math.floor(x)-1,math.floor(x)+1 do
            local ii,jj=i%cols,j%rows
            local dx=x-(i+.25+.45*(j%2)+.28*(hash(ii,jj,1)-.5))
            local dy=y-(j+.48+.31*(hash(ii,jj,2)-.5))
            local d=dx*dx+.90*dy*dy
            if d<near then other,near,id,dy0=near,d,hash(ii,jj,3),dy elseif d<other then other=d end
        end end
        local gap=math.sqrt(other)-math.sqrt(near);local rim=math.clamp(gap*7,0,1)
        local plate=math.sqrt(rim)*(.64+.19*dy0)+.10*(1-math.min(1,near*2))
        local ridges=sin(tw*(u*87+v*23)+2*sin(tw*v*8))*.026*rim
        local pore=hash(math.floor(u*256),math.floor(v*256),7)
        local value=.72+.25*plate+.14*id+.09*broad+(pore-.5)*.05
        local crease=1-rim
        return value,plate+.09*broad+ridges+.031*pore,.56+.25*crease-.1*id,crease,id
    elseif kind=="wing" then
        local y=v+.032*sin(tw*(u+v))+.017*sin(tw*(u*3-v))
        local rib=math.abs(sin(tw*(y*8+.28*sin(tw*u*2))))
        local fine=math.abs(sin(tw*(y*31+.7*sin(tw*(u*4+v)))))
        local veins=math.exp(-17*rib)+.45*math.exp(-18*fine)
        return .79+.15*broad-.21*veins+.08*fine,.35*broad+.22*veins+.04*fine,.68+.12*veins,veins,.5+.4*broad
    elseif kind=="horn" then
        local band=(.5+.5*cos(tw*(v*19+.20*sin(tw*u*3)+.12*sin(tw*u*7))))^4
        local grain=sin(tw*u*43+.8*sin(tw*v*2))
        return .86+.24*band+.075*grain+.08*broad,.31*band+.074*grain+.14*broad,.42+.27*(1-band),band,.5+.4*broad
    end
    local x,y=(u-.5)*2,(v-.5)*2;local radius=math.sqrt(x*x+y*y);local a=math.atan2(y,x)
    local rays=.5+.5*sin(a*117+2.6*sin(a*29)+radius*14+1.3*sin(a*64-radius*6))
    local broken=.5+.5*sin(a*57-radius*22+1.9*cos(a*19));local limbus=ease((radius-.79)/.19)
    return (1-.66*limbus)*(.81+.28*rays+.19*broken),rays*.08,.30+.16*limbus,limbus,.5+.5*cos(a*13+radius*9)
end
local function material(kind)
    if materials[kind] then return materials[kind] end
    local bk=kind:gsub("_%a+$","")
    local dim=bk=="hide" and 512 or bk=="iron" and 128 or 256
    local tint=Ember.TINTS[kind] or Ember.TINTS[bk]
    local pixels=dim*dim;local heights=table.create(pixels);local color=buffer.create(pixels*4)
    local normal=buffer.create(pixels*4);local rough=buffer.create(pixels*4)
    local function rgba(b,i,r,g,blue)
        buffer.writeu8(b,i,math.clamp(math.round(r),0,255));buffer.writeu8(b,i+1,math.clamp(math.round(g),0,255))
        buffer.writeu8(b,i+2,math.clamp(math.round(blue),0,255));buffer.writeu8(b,i+3,255)
    end
    for y=0,dim-1 do for x=0,dim-1 do
        local i=y*dim+x;local val,h,r,c,variation=field(bk,(x+.5)/dim,(y+.5)/dim)
        heights[i+1]=h;local base=bk=="iris" and 11 or 7
        if kind:sub(-2)=="_s" then r=math.max(r,.78) end -- AU: the silver iris is matte (no chrome reflections); the glow comes from billboards
        rgba(color,i*4,tint[1]*val-base*c,tint[2]*val+(variation-.5)*13-9*c,tint[3]*val+(variation-.5)*8-4*c)
        rgba(rough,i*4,255*r,255*r,255*r)
    end end
    local power=bk=="hide" and 1.95 or bk=="scute" and 1.45 or bk=="wing" and 2.7 or 2
    for y=0,dim-1 do for x=0,dim-1 do
        local dx=(heights[y*dim+(x+1)%dim+1]-heights[y*dim+(x-1)%dim+1])*power
        local dy=(heights[((y+1)%dim)*dim+x+1]-heights[((y-1)%dim)*dim+x+1])*power
        local k=127/math.sqrt(dx*dx+dy*dy+1);rgba(normal,(y*dim+x)*4,128-dx*k,128+dy*k,128+k)
    end end
    local images={}
    local function image(data)
        local im=assert(AssetService:CreateEditableImage({Size=Vector2.new(dim,dim)}),"Ember texture memory")
        im:WritePixelsBuffer(Vector2.zero,Vector2.new(dim,dim),data);table.insert(images,im);return RunService:IsRunning() and RunService:IsServer() and scoped(im) or Content.fromObject(im)
    end
    local maps={ColorMap=image(color),NormalMap=image(normal),RoughnessMap=image(rough)}
    if bk=="iron" then
        local metal=buffer.create(dim*dim*4);for i=0,dim*dim-1 do rgba(metal,i*4,211,211,211) end;maps.MetalnessMap=image(metal)
    end
    local server=RunService:IsRunning() and RunService:IsServer()
    local app
    if server then
        local ok,result=pcall(function() return AssetService:CreateSurfaceAppearanceAsync(maps) end)
        if ok then app=result end
        for _,im in images do im:Destroy() end
    else app=AssetService:CreateSurfaceAppearanceAsync(maps) end
    if app then app.Name=kind.." • colour, normal, roughness" end
    materials[kind]={app=app,albedo=maps.ColorMap}
    return materials[kind]
end

local function geom() return {v={},f={},bones={}} end
local function vert(g,p,uv,tint,out,weight)
    local id=#g.v+1;g.v[id]={p=p,uv=uv or Vector2.zero,tint=tint or Color3.new(1,1,1),out=out,normal=Vector3.zero,weight=weight};return id
end
local function face(g,a,b,c,out)
    local va,vb,vc=g.v[a],g.v[b],g.v[c];local cross=(vb.p-va.p):Cross(vc.p-va.p)
    if cross.Magnitude<.00001 then return end
    if cross:Dot(out or va.out or cross)<0 then b,c=c,b;cross=-cross end
    g.v[a].normal+=cross;g.v[b].normal+=cross;g.v[c].normal+=cross
    table.insert(g.f,{a,b,c})
end
local function grid(g,nx,ny,sample)
    local prev={}
    for j=0,ny do local row={}
        for i=0,nx do row[i+1]=vert(g,sample(i/nx,j/ny)) end
        if j>0 then for i=1,nx do local a,b,c,d=prev[i],prev[i+1],row[i+1],row[i]
            face(g,a,b,c);face(g,a,c,d)
        end end
        prev=row
    end
end
local function sampleCurve(t,p0,p1,p2,p3)
    return .5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t*t*t)
end
local function sampleList(rows,u,column)
    local f=math.clamp(u,0,1)*(#rows-1);local i=math.min(#rows-1,math.floor(f)+1);local k=f-(i-1)
    local function a(j) local v=rows[math.clamp(j,1,#rows)];return column and v[column] or v end
    return sampleCurve(k,a(i-1),a(i),a(i+1),a(i+2))
end
local function co(x,y,z) return Color3.new(math.clamp(x,0,1),math.clamp(y,0,1),math.clamp(z,0,1)) end
local function signPow(x,p) return math.sign(x)*math.abs(x)^p end
-- Each station gives longitudinal position, half width, roof and underside.
local function loftPoint(st,u,v,power)
    local z=sampleList(st,v,1);local w=math.max(.03,sampleList(st,v,2))
    local top,bottom=sampleList(st,v,3),sampleList(st,v,4)
    local a=u*pi*2;local x=signPow(cos(a),power or .86);local y=signPow(sin(a),power or .86)
    return V(w*x,(top+bottom)*.5+(top-bottom)*.5*y,z),V(x,y,0)
end
local function loft(g,st,sides,steps,options)
    options=options or {}
    grid(g,sides,steps,function(u,v)
        local p,normal=loftPoint(st,u,v,options.power)
        local color=options.color and options.color(u,v,p,normal) or co(.95,.93,.89)
        return p,Vector2.new(u*(options.wrap or 2),v*(options.length or 1)),color,normal,options.weight and options.weight(v)
    end)
    for _,v in {0,1} do
        local a=st[v==0 and 1 or #st];local p=V(0,(a[3]+a[4])*.5,a[1]);local n=V(0,0,v==1 and 1 or -1)
        local center=vert(g,p,Vector2.new(.5,.5),co(.92,.81,.73),n);local ring={}
        for i=0,sides-1 do local angle=i/sides;local q=loftPoint(st,angle,v,options.power)
            ring[i+1]=vert(g,q,Vector2.new(.5+.24*cos(angle*2*pi),.5+.24*sin(angle*2*pi)),co(.92,.81,.73),n)
        end
        for i=1,sides do face(g,center,ring[i],ring[i%sides+1],n) end
    end
end
local function sweep(g,points,widths,flat,tones,options)
    options=options or {};local dir=(points[#points]-points[1]).Unit
    local guide=options.guide or (math.abs(dir.X)<.78 and Vector3.xAxis or Vector3.zAxis)
    local sides=options.sides or 10;local length=options.length or 1
    grid(g,sides,options.steps or ((#points-1)*3),function(u,v)
        local p=sampleList(points,v);local d=(sampleList(points,math.min(1,v+.002))-sampleList(points,math.max(0,v-.002))).Unit
        local side=guide-d*guide:Dot(d);if side.Magnitude<.01 then side=d:Cross(Vector3.yAxis) end
        side=side.Unit;local up=d:Cross(side).Unit;local a=u*2*pi
        local w=math.max(.014,sampleList(widths,v));local rr=options.ridge and (1+options.ridge*sin(v*pi*28)) or 1
        local n=side*cos(a)+up*sin(a)*(flat or 1)
        return p+n*w*rr,Vector2.new(u,v*length),tones[1]:Lerp(tones[2] or tones[1],v),n
    end)
end
local function ellipsoid(g,cf,r,tint,uScale)
    grid(g,18,10,function(u,v)
        local a,b=u*2*pi,(v-.5)*pi*.9999
        local n=V(cos(a)*cos(b),sin(b),sin(a)*cos(b))
        return cf*(n*r),Vector2.new(u*(uScale or 1),v),tint,cf:VectorToWorldSpace(n)
    end)
end
local function plate(g,p,n,along,length,width,height,tint,seed)
    n=n.Unit;along=(along-n*along:Dot(n)).Unit;local across=n:Cross(along).Unit
    local outline={{-.53,-.27},{-.39,-.52},{.09,-.51},{.42,-.27},{.62,0},{.40,.31},{.03,.51},{-.39,.47},{-.54,.24}}
    local previous,top={},{};local U,VV=seed*.167,seed*.253
    for i,k in outline do
        local v=along*(k[1]*length)+across*(k[2]*width)
        previous[i]=vert(g,p+v-n*.07,Vector2.new(U+k[2]*.22,VV+k[1]*.23),tint:Lerp(Color3.new(.3,.27,.25),.24),n)
        top[i]=vert(g,p+v*.84+along*(length*.027)+n*(height*(.49+.29*(k[1]+.5))),Vector2.new(U+k[2]*.18,VV+k[1]*.19),tint,n)
    end
    local peak=vert(g,p+along*length*.16+n*height,Vector2.new(U,VV+.04),tint:Lerp(Color3.new(1,.96,.87),.17),n)
    for i=1,#top do local j=i%#top+1
        face(g,previous[i],previous[j],top[j],n);face(g,previous[i],top[j],top[i],n);face(g,top[i],top[j],peak,n)
    end
end
local function template(key,kind,recipe)
    local cached=templates[key];if cached then return cached end
    local g=geom();recipe(g)
    local lo,hi=V(math.huge,math.huge,math.huge),V(-math.huge,-math.huge,-math.huge)
    for _,v in g.v do lo=lo:Min(v.p);hi=hi:Max(v.p) end
    local center=(lo+hi)*.5;local mesh=assert(AssetService:CreateEditableMesh(),"Ember mesh memory")
    local bones={};for i,b in g.bones do bones[i]=mesh:AddBone({Name=b.name,CFrame=C(-center)*b.cf,Virtual=false}) end
    local ids,norm,uv,col={},{},{},{};local colors={}
    for i,v in g.v do
        ids[i]=mesh:AddVertex(v.p-center)
        norm[i]=mesh:AddNormal(v.normal.Magnitude>.00001 and v.normal.Unit or (v.out or Vector3.yAxis))
        uv[i]=mesh:AddUV(v.uv)
        local keyColor=v.tint:ToHex();if not colors[keyColor] then colors[keyColor]=mesh:AddColor(v.tint,1) end;col[i]=colors[keyColor]
        if v.weight then local idsForVertex,weights={},{};for _,w in v.weight do table.insert(idsForVertex,bones[w[1]]);table.insert(weights,w[2]) end
            mesh:SetVertexBones(ids[i],idsForVertex);mesh:SetVertexBoneWeights(ids[i],weights)
        end
    end
    for _,t in g.f do local a,b,c=t[1],t[2],t[3];local f=mesh:AddTriangle(ids[a],ids[b],ids[c])
        mesh:SetFaceNormals(f,{norm[a],norm[b],norm[c]});mesh:SetFaceUVs(f,{uv[a],uv[b],uv[c]});mesh:SetFaceColors(f,{col[a],col[b],col[c]})
        if kind=="wing" then local back=mesh:AddTriangle(ids[c],ids[b],ids[a]);mesh:SetFaceUVs(back,{uv[c],uv[b],uv[a]});mesh:SetFaceColors(back,{col[c],col[b],col[a]}) end
    end
    local p=AssetService:CreateMeshPartAsync(scoped(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
    p.Name=key;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=true
    p.Color=Color3.new(1,1,1);p.Material=Enum.Material.SmoothPlastic
    if kind then
        local finish=material(kind);p:SetAttribute("EmberMaterial",kind)
        if finish.app then finish.app:Clone().Parent=p else p.TextureContent=finish.albedo end
    end
    p.CFrame=C(center)
    for _,b in g.bones do local bone=Instance.new("Bone");bone.Name=b.name;bone.CFrame=C(-center)*b.cf;bone.Parent=p end
    if RunService:IsRunning() then mesh:Destroy() end
    cached={part=p,center=center};templates[key]=cached;return cached
end
local function sculpt(parent,key,kind,recipe)
    local proto=template(key,kind,recipe);local p=proto.part:Clone();p.Parent=parent;return p,proto.center
end

-- Apply the same local PBR finish to a server-owned animal on Studio builds
-- that replicate baked colour but cannot replicate generated surface maps.
function Ember.bindMaterials(model)
    for _,part in model:GetDescendants() do
        local kind=part:GetAttribute("EmberMaterial")
        if kind and part:IsA("MeshPart") and not part:FindFirstChildOfClass("SurfaceAppearance") then
            local finish=material(kind)
            if finish.app then finish.app:Clone().Parent=part end
        end
    end
    return model
end

local function construct(parent,cframe)
    local root=cframe or C();local start=root
    local rig=model(nil,"Ember • the furnace dragon")
    local nodes,lights={},{}
    local function node(n)
        local g={model=model(rig,n),parts={},cf=C()};table.insert(nodes,g);return g
    end
    local body=node("Thorax, shoulder girdle and pelvis");local bm=body.model
    local trunk={{-21,1.15,5,-2.7},{-18.6,7.0,10,-6.9},{-13,11.9,13,-10.8},{-5.2,13.3,13.8,-12.9},{3.5,12.7,11.9,-12.1},{10.6,10.7,10.4,-8.7},{16.3,11.4,10.6,-8.8},{22.2,8.0,6.7,-6.2},{27,2.5,2.25,-2.4}}
    local warm,dark,buff=co(.96,.85,.77),co(.66,.58,.58),co(.94,.93,.83)
    local function skinTint(u,v,p,n)
        local dorsal=math.clamp((n.Y+.3)*.82,0,1);local band=.055*cos(v*39+u*4)
        return co(.96-.14*dorsal+band,.91-.15*dorsal+band,.88-.15*dorsal+band)
    end
    sculpt(bm,"Continuous rib cage","hide",function(g)
        loft(g,trunk,38,38,{color=skinTint,wrap=3,length=2.1})
        for s=-1,1,2 do
            sweep(g,{V(s*6.6,9.6,-12),V(s*9.8,9,-7),V(s*12.3,5.7,-3),V(s*12,2.8,0)},{.22,1.55,1.23,.10},.76,{warm,dark})
        end
    end)
    sculpt(bm,"Interlocking flank shields","hide",function(g)
        for s=0,1 do for j=1,12 do for k=0,3 do
            local v=.13+j*.054+k%2*.020;local u=.048+k*.055+.009*sin(j*1.43)
            u=s==0 and u or .5-u;local p,n=loftPoint(trunk,u,v)
            plate(g,p+n*.02,n,V(0,-.16,1),3.3+.55*sin(j*.7),2.04+.42*cos(j*.65),.35+.21*(k/3),co(.83+.13*((j+k)%3)/2,.78,.73),k*7+j)
        end end end
    end)
    sculpt(bm,"Ventral furnace lamellae","scute",function(g)
        for j=0,9 do local v=.065+j*.080
            grid(g,22,5,function(u,w)
                local a=.50+u*.50;local along=v+.100*w-.035*sin(pi*u)*(1-w*.3)
                local p,n=loftPoint(trunk,a,math.clamp(along,0,1))
                p+=n*(.24+.55*sin(pi*w)^.66+.08*cos(u*pi*8))
                return p,Vector2.new(u*1.3,w*.20+j*.16),co(.85+.12*w,.77+.13*w,.67+.12*w),n
            end)
        end
    end)
    
    -- The light follows the undercut of each shingled belly plate. Taper each
    -- fissure into narrow, irregular tips at the boundary with the flank.
    local coals=sculpt(bm,"Furnace seam",nil,function(g)
        for j=0,8 do grid(g,48,5,function(u,w)
            local arc=.508+.484*u
            local curve=.065+(j+1)*.080-.029*sin(pi*u)
            local weather=.58+.42*math.noise(u*17,j*.9,1.6)
            local width=(.0025+.013*sin(pi*u)^.7)*(.76+.29*cos(27*u+j))*weather
            local along=curve+(w-.5)*width+.0035*sin(u*21+j*.87)
            local p,n=loftPoint(trunk,arc,along)
            local ridge=.75+.13*sin(pi*w)+.08*cos(33*u+j)
            local hot=math.max(0,sin(pi*w))^.65*(.40+.60*sin(pi*u))*(.80+.2*cos(u*32+j))
            return p+n*ridge,Vector2.new(u,w),co(.91+.09*hot,.16+.49*hot,.043+.20*hot),n
        end) end
    end)
    coals.Material=M.Neon;coals.CastShadow=false
    local function emitter(parent,n,p,color,range,bright,shadow)
        local bit=piece(parent,n,V(.09,.09,.09),C(p),color);bit.Transparency=1
        local l=lamp(bit,color,range,bright);l.Shadows=shadow;table.insert(lights,l);l:SetAttribute("EmberPeak",bright)
    end
    emitter(bm,"Furnace bounce",V(0,-7.6,-21.5),"FFAE6B",43,1.60,true)
    for s=-1,1,2 do emitter(bm,"Flank heat",V(14.1*s,-5.7,-6.7),"F69859",34,1.25,true) end
    emitter(bm,"Stone bounce",V(-18,-1.5,-20),"FFB37F",42,.72,false)
    sculpt(bm,"Dorsal osteoderms","horn",function(g)
        for j=0,9 do local v=.13+j*.081;local p=loftPoint(trunk,.25,v);local h=4.9-2.4*v+.45*sin(j)
            sweep(g,{p-V(0,.8,0),p+V(0,h*.37,.48),p+V(.13*sin(j),h*.80,1.67),p+V(.29*sin(j),h,3.35)},{1.9,1.58,.81,.04},.55,{co(.67,.61,.59),co(.97,.91,.84)},{ridge=.055})
        end
    end)
    local function flexible(name,isNeck)
        local count=isNeck and 16 or 22;local len=isNeck and 42 or 59
        local function radius(v)
            return isNeck and (4.25+4.25*(1-v)^1.50+.62*math.exp(-((v-.91)/.09)^2)) or (.14+7.54*(1-v)^1.04)
        end
        local function setBones(g)
            for k=0,count do g.bones[k+1]={name="Section"..k,cf=C(0,0,-len*k/count)} end
        end
        local function weights(v)
            local f=math.clamp(v,0,1)*count;local i=math.min(count-1,math.floor(f));local a=f-i
            return {{i+1,1-a},{i+2,a}}
        end
        local function surface(u,v)
            local a=u*pi*2;local r=radius(v);local n=V(cos(a),sin(a),0)
            return V(r*n.X,r*n.Y*(isNeck and .92 or .83),-len*v),n
        end
        local shells={}
        local function build(n,kind,fn)
            local p,center=sculpt(rig,name.." "..n,kind,function(g) setBones(g);fn(g) end)
            local joints={};for i=0,count do joints[i+1]=p["Section"..i] end
            table.insert(shells,{part=p,center=center,bones=joints})
        end
        build("living hide","hide",function(g)
            grid(g,28,count*2,function(u,v)local p,n=surface(u,v)
                return p,Vector2.new(u*(isNeck and 1.8 or 2.05),v*(isNeck and 2.5 or 3.25)),skinTint(u,v,p,n),n,weights(v)
            end)
        end)
        build("keels","horn",function(g)
            for i=1,(isNeck and 10 or 15) do local v=(i-.48)/(isNeck and 10 or 15);local p=surface(.25,v)
                local h=(isNeck and (1.57+1.9*v) or (2.7*(1-v)+.37));local first=#g.v+1
                sweep(g,{p-V(0,.44,0),p+V(0,h*.46,.65),p+V(.16*sin(i),h,1.66+1.10*(1-v))},{h*.48+.25,h*.34,.04},.54,{dark,buff},{sides=7,steps=5})
                for k=first,#g.v do g.v[k].weight=weights(math.clamp(-g.v[k].p.Z/len,0,1)) end
            end
        end)
        build("throat scales","scute",function(g)
            local plates=isNeck and 11 or 15
            for j=0,plates-1 do
                grid(g,13,3,function(u,w)
                    local v=math.clamp((j+.97*w-.28*sin(pi*u))/plates,0,1);local a=.54+.42*u
                    local p,n=surface(a,v);p+=n*(.14+.23*sin(pi*w))
                    return p,Vector2.new(u*.8,(j+w)*.13),co(.89,.81,.72),n,weights(v)
                end)
            end
        end)
        return {shells=shells,count=count}
    end
    local neckSkin=flexible("Neck",true);local tailSkin=flexible("Tail",false)
    local head=node("Ember's face");local m=head.model
    local skull={{-14.2,.41,.17,-.82},{-13.35,3.30,1.44,-1.28},{-11.5,4.24,2.11,-1.47},{-8.6,4.65,2.61,-1.42},{-6.0,5.45,3.24,-1.55},{-3.5,6.7,4.90,-1.88},{.1,7.39,5.68,-2.29},{3.6,6.97,5.04,-2.68},{6.48,5.03,3.67,-2.53},{8.22,1.83,1.95,-1.40}}
    sculpt(m,"Sculpted cranium and rostrum","hide",function(g)
        loft(g,skull,44,44,{power=.69,wrap=2.0,length=1.65,color=skinTint})
        for s=-1,1,2 do
            sweep(g,{V(s*2.51,1.34,-12.88),V(s*3.44,2.42,-9.70),V(s*3.84,3.45,-6.44),V(s*4.88,4.51,-3.75),V(s*5.24,4.64,.72)},{.24,.74,1.02,1.13,.15},.69,{warm,dark})
            sweep(g,{V(s*4.17,-.53,-9.32),V(s*5.20,-.52,-6.33),V(s*6.45,-.94,-2.34),V(s*7.15,.27,1.43),V(s*6.28,2.16,4.55)},{.23,.62,1.46,1.59,.30},.74,{warm,dark})
        end
    end)
    sculpt(m,"Frontal and temporal shields","hide",function(g)
        local nPlate=0
        for i=1,9 do for k=-2,2 do
            local v=.12+i*.079-.018*math.abs(k)+.004*sin(i*1.97+k);local u=.25+k*(.044+.001*i)+.005*cos(i+k)
            local p,n=loftPoint(skull,u,v,.69);n=(n+V(0,.23,0)).Unit;nPlate+=1
            plate(g,p+n*.03,n,V(0,-.08,1),2.07+.28*sin(i),1.56+.19*cos(k+i),.105+.095*(1-math.abs(k)/3),co(.94-.035*math.abs(k),.88+.022*(nPlate%3),.78),nPlate)
        end end
        for s=-1,1,2 do for j=0,6 do for k=0,2 do
            local u=.965+.030*k;if s==-1 then u=1.5-u end
            local v=.45+j*.065+.014*(k%2);local p,n=loftPoint(skull,u,v,.69)
            plate(g,p+n*.19,n,V(0,.16,1),1.98,1.01,.19,co(.88,.73,.62),j*7+k)
        end end end
    end)
    local jaw=node("Talking lower jaw");local jm=jaw.model
    local chin={{-15.18,.45,.05,-.27},{-14.24,3.26,.25,-.66},{-12.1,3.91,.35,-1.28},{-9,4.12,.34,-1.61},{-5.90,4.73,.25,-1.97},{-2.35,5.82,.25,-2.25},{.9,5.25,.31,-1.79},{3.12,2.56,.13,-.94}}
    sculpt(jm,"Lower mandible","scute",function(g)
        loft(g,chin,34,34,{power=.73,wrap=1.55,length=1.35,color=function(u,v) return co(.91,.85-.08*v,.75) end})
        for s=-1,1,2 do for j=1,8 do local v=.11+j*.080;local u=s==1 and .97 or .53;local p,n=loftPoint(chin,u,v,.73)
            plate(g,p,n,V(0,0,1),1.75,1.1,.16,co(.95,.85,.70),j)
        end end
    end)
    sculpt(jm,"Gums and tongue",nil,function(g)
        ellipsoid(g,C(0,.25,-6.0),V(4.34,.45,7.8),co(.26,.105,.112))
        ellipsoid(g,C(0,.56,-6.28),V(2.76,.39,6.12),co(.56,.24,.23))
    end)
    sculpt(m,"Palate and lip commissures",nil,function(g)
        ellipsoid(g,C(0,-1.54,-5.0),V(4.61,.43,7.74),co(.23,.101,.105))
        for s=-1,1,2 do sweep(g,{V(s*2.38,-.82,-13.32),V(s*3.60,-.89,-10.66),V(s*4.01,-.98,-7.7),V(s*5.08,-1.08,-4.0),V(s*5.92,-.86,-1.49)},{.062,.095,.12,.14,.055},.72,{co(.24,.12,.11),co(.30,.14,.12)}) end
    end)
    sculpt(m,"Interlocking ivory teeth",nil,function(g)
        for s=-1,1,2 do for j=0,9 do
            local z=-12.66+j*.99;local x=2.90+j*.235;local y=-1.13-.031*j
            local p=V(s*x,y,z);local h=.39+.31*math.max(0,cos(j*2.1))+(j==3 and .36 or 0)
            sweep(g,{p,p+V(-s*.045,-h*.50,.035),p+V(-s*.12,-h,.28)},{.25+.08*(j%2),.20,.025},.84,{co(.77,.61,.44),co(.94,.85,.66)},{steps=5,sides=7})
        end end
    end)
    sculpt(m,"Ribbed crown and cheek horns","horn",function(g)
        for s=-1,1,2 do
            local h=V(s*4.60,4.14,2.69)
            sweep(g,{h,h+V(s*.88,2.39,1.24),h+V(s*2.08,4.76,3.75),h+V(s*3.35,6.56,6.55),h+V(s*4.16,8.32,8.69),h+V(s*3.96,9.48,9.84)},{1.94,1.62,1.15,.69,.28,.035},.85,{co(.57,.56,.56),co(.98,.89,.75)},{sides=18,steps=36,ridge=.036})
            for j=0,2 do local q=V(s*(6.23+.28*j),2.72-1.51*j,2.95+.21*j)
                sweep(g,{q,q+V(s*1.03,.55,1.55),q+V(s*2.17,1.17-j*.24,3.41),q+V(s*2.75,1.66-j*.4,4.75)},{1.07,.83,.42,.035},.70,{co(.72,.63,.60),buff},{sides=10,steps=12,ridge=.042})
            end
        end
    end)
    sculpt(m,"Crown growth collars","hide",function(g)
        for s=-1,1,2 do
            local h=V(s*4.60,4.14,2.69)
            for i=0,7 do local a=2*pi*i/8;local n=V(.66*cos(a),.62,.66*sin(a)).Unit
                plate(g,h+V(1.65*cos(a),.38,1.70*sin(a)),n,V(s*.13,.14,1),1.41,1.04,.27,warm,i)
            end
        end
    end)
    sculpt(m,"Auditory folds and labial pits","hide",function(g)
        for s=-1,1,2 do
            local p=V(s*7.17,1.77,.89);local f=CFrame.lookAt(p,p+V(s*.98,.06,-.18))
            local curve={};local widths={};for j=0,9 do local a=.13*pi+j*1.76*pi/9
                curve[j+1]=f*V(.69*cos(a),1.01*sin(a),-.20);widths[j+1]=.065+.22*sin(j*pi/9)
            end
            sweep(g,curve,widths,.76,{warm,dark},{sides=7})
        end
    end)
    sculpt(m,"Ear canals and sensory pits",nil,function(g)
        for s=-1,1,2 do
            local p=V(s*7.20,1.77,.89);local f=CFrame.lookAt(p,p+V(s*.98,.06,-.18))
            ellipsoid(g,f,V(.46,.77,.15),co(.19,.093,.080))
            for j=1,11 do
                local v=.16+(j-1)*.034;local u=s==1 and (.020+.018*(j%2)) or (.48-.018*(j%2))
                local q,n=loftPoint(skull,u,v,.69);local cf=CFrame.lookAt(q+n*.050,q+n)
                ellipsoid(g,cf,V(.068+.032*(j%3),.082,.069),co(.30,.142,.095))
            end
        end
    end)
    local nostrils={}
    for s=-1,1,2 do local pos=V(s*3.04,1.72,-12.26)
        local cf=CFrame.lookAt(pos,pos+V(s*.55,.65,-.52));nostrils[s]=cf
        sculpt(m,"Nasal fold "..s,"scute",function(g)
            grid(g,26,5,function(u,v)
                local a=u*2*pi;local rr=1-.32*v;local p=V(1.24*cos(a)*rr,.76*sin(a)*rr,-.03-.29*sin(v*pi))
                return cf*p,Vector2.new(u,v*.2),co(.84,.66,.55),cf.LookVector
            end)
        end)
        sculpt(m,"Nostril cavity "..s,nil,function(g) ellipsoid(g,cf*C(0,0,-.083),V(.94,.55,.20),co(.115,.061,.06)) end)
        emitter(m,"Nostril ember",pos+cf.LookVector*.64,"FFC590",11,.28,false)
    end
    emitter(m,"Muzzle bounce",V(-3,.4,-14),"FFAD73",25,.64,false)
    local eyes={}
    for s=-1,1,2 do
        local center=V(s*5.94,2.98,-5.72);local normal=V(s*.55,.075,-.83).Unit
        local mount=CFrame.lookAt(center,center+normal)
        local globe=node("Eye globe "..s);local upper=node("Upper eyelid "..s);local lowerLid=node("Lower eyelid "..s)
        local iris=node("Amber iris "..s);local pupil=node("Pupil "..s);local glint=node("Corneal reflection "..s)
        local r=2.18
        sculpt(globe.model,"Pigmented ocular globe",nil,function(g)
            grid(g,64,26,function(u,v)
                local a=u*2*pi;local b=.001+v*(pi-.002)
                local n=V(sin(b)*cos(a),sin(b)*sin(a),-cos(b))
                local fleck=.5+.5*math.noise(n.X*13,n.Y*13,n.Z*13)
                local fibre=(.5+.5*cos(63*a+2.3*sin(a*9)+14*b))^3
                local shade=.40+.12*fleck+.065*fibre+.14*math.max(0,-n.Z)
                return n*r,Vector2.new(u,v),co(shade,shade*.64,shade*.34),n
            end)
        end)
        local function eyePatch(g,angle,radius,color,uvDisc)
            grid(g,54,10,function(u,v)
                local a=u*pi*2;local b=angle*(.001+.999*v)
                local n=V(sin(b)*cos(a),sin(b)*sin(a),-cos(b))
                local uv=uvDisc and Vector2.new(.5+.495*v*cos(a),.5-.495*v*sin(a)) or Vector2.new(u,v)
                return n*radius,uv,color,n
            end)
        end
        sculpt(iris.model,"Honey iris fibres","iris",function(g) eyePatch(g,rad(70),r+.017,co(1,.99,.90),true) end)
        -- Every pupil outline lies on the cornea. A narrow slit remains visible at grazing angles.
        local pupils={}
        for step=0,7 do
            local width=.14+.86*step/7
            local cap=sculpt(pupil.model,"Pupil aperture "..step,nil,function(g)
                grid(g,42,7,function(u,v)
                    local a=u*2*pi;local k=.001+.999*v
                    local x=.517*cos(a)*width*k;local y=.60*sin(a)*k
                    local normal=V(x,y,-math.sqrt(math.max(.01,1-x*x-y*y)))
                    return normal*(r+.077),Vector2.new(u,v),co(.044,.032,.026),normal
                end)
            end)
            cap.Transparency=1;pupils[step+1]=cap
        end
        local reference=piece(iris.model,"Optical axis",V(.06,.06,.06),C(),"FFFFFF");reference.Transparency=1
        local aim=Instance.new("Attachment",reference);aim.Name=s==-1 and "LeftGaze" or "RightGaze"
        local patchGlint=sculpt(glint.model,"Corneal catchlights",nil,function(g)
            ellipsoid(g,C(-.40,.57,-2.068)*A(.23,-.18,-.28),V(.215,.112,.056),co(.99,.946,.81))
            ellipsoid(g,C(-.12,.74,-2.047)*A(.24,0,-.28),V(.073,.054,.040),co(.92,.85,.66))
        end)
        local function lid(node,side)
            sculpt(node.model,(side==1 and "Upper" or "Lower").." mobile lid","hide",function(g)
                grid(g,36,10,function(u,v)
                    local a=(u-.5)*pi*1.17;local edge=side*(-.038-.080*cos(a*1.7))
                    local b=edge+side*v*(pi*.54-math.abs(edge))
                    local n=V(sin(a)*cos(b),sin(b),-cos(a)*cos(b))
                    return n*(r+.10+.115*sin(v*pi)),Vector2.new(u*.46,v*.32),co(.90,.77,.68),n
                end)
            end)
            sculpt(node.model,(side==1 and "Upper" or "Lower").." wet lash margin",nil,function(g)
                local path={};local widths={}
                for k=0,10 do local a=(k/10-.5)*pi*1.10;local b=side*(-.038-.080*cos(a*1.7))
                    path[k+1]=V(sin(a)*cos(b),sin(b),-cos(a)*cos(b))*(r+.14)
                    widths[k+1]=.032+.070*sin(k*pi/10)^.7
                end
                sweep(g,path,widths,.67,{co(.30,.15,.11),co(.32,.16,.11)},{sides=6,steps=16})
            end)
        end
        lid(upper,1);lid(lowerLid,-1)
        sculpt(m,"Supraorbital arch "..s,"hide",function(g)
            local path={}
            for i=0,8 do local a=.02*pi+i*pi*.96/8
                path[i+1]=mount*V(2.27*cos(a),1.69*sin(a)+.22,-.63-.10*sin(a))
            end
            sweep(g,path,{.19,.47,.62,.73,.81,.75,.61,.39,.15},.87,{warm,dark},{steps=22,sides=11})
        end)
        eyes[s]={mount=mount,globe=globe,upper=upper,lower=lowerLid,iris=iris,pupil=pupil,glint=glint,pupils=pupils,
            lastAperture=0,axis=aim,r=r,reflection=patchGlint}
    end

    local smoke,plumes={},{}
    for _,s in {-1,1} do local row={};smoke[s]=row
        local rootPart=piece(m,"Breath wisp guide",V(.05,.05,.05),C(),"FFFFFF");rootPart.Transparency=1
        local points={};for k=1,3 do points[k]=Instance.new("Attachment",rootPart) end
        for k=1,2 do local w=Instance.new("Beam",rootPart);w.Name="Curl of chimney smoke";w.Attachment0=points[k];w.Attachment1=points[k+1]
            w.Texture="rbxasset://textures/particles/smoke_main.dds";w.TextureMode=Enum.TextureMode.Stretch;w.TextureSpeed=0
            w.Segments=10;w.FaceCamera=true;w.Width0=k==1 and .44 or 1.30;w.Width1=k==1 and 1.30 or 2.8
            w.Color=ColorSequence.new(Color3.fromHex("9B8A86"),Color3.fromHex("B4A9A5"))
            w.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,k==1 and .85 or .57),NumberSequenceKeypoint.new(.5,k==1 and .58 or .76),NumberSequenceKeypoint.new(1,k==1 and .57 or 1)})
            w.CurveSize0=1.33;w.CurveSize1=.91
        end
        plumes[s]=points
        for i=1,5 do
            local p=piece(rig,"Breath mote",V(.1,.1,.1),C(),"FFFFFF");p.Transparency=1;p.CastShadow=false
            local smokeCard=Instance.new("BillboardGui",p);smokeCard.Name="Diffuse smoke";smokeCard.Adornee=p;smokeCard.LightInfluence=.65
            local cloud=Instance.new("ImageLabel",smokeCard);cloud.Size=UDim2.fromScale(1,1);cloud.BackgroundTransparency=1
            cloud.Image="rbxasset://textures/particles/smoke_main.dds";cloud.ImageColor3=Color3.fromRGB(179,163,154)
            row[i]={part=p,card=smokeCard,image=cloud}
        end
    end

    local legs={}
    for _,s in {-1,1} do for _,fore in {true,false} do
        local l={s=s,fore=fore};table.insert(legs,l);local kind=fore and "fore" or "hind"
        l.thigh=node(kind.." upper "..s);l.shin=node(kind.." lower "..s);l.foot=node(kind.." paw "..s)
        local w=fore and 4.48 or 5.95
        local upper={{-8,.65,1.0,-1.0},{-6,w*.60,w*.69,-w*.51},{-2.8,w*.76,w*.89,-w*.67},{1.8,w,w*1.07,-w*.80},{5.6,w*.95,w*.9,-w*.82},{8,w*.49,w*.55,-w*.52}}
        local lower={{-7,.8,1,-1},{-5.8,w*.46,w*.45,-w*.44},{-2,w*.49,w*.53,-w*.47},{2.2,w*.61,w*.68,-w*.56},{5.1,w*.7,w*.72,-w*.58},{7.1,w*.38,w*.46,-w*.34}}
        l.upper,l.uc=sculpt(l.thigh.model,kind.." shoulder muscle "..s,"hide",function(g)
            loft(g,upper,22,24,{power=.93,color=skinTint,wrap=1.5})
            for j=1,4 do local u=s==1 and .06 or .44;local p,n=loftPoint(upper,u,.18+j*.13)
                plate(g,p,n,V(0,.20,-1),2.10,1.83,.26,warm,j)
            end
        end)
        l.lower,l.lc=sculpt(l.shin.model,kind.." tendon "..s,"hide",function(g)
            loft(g,lower,20,20,{power=.94,color=skinTint});local sign=s
            sweep(g,{V(s*w*.35,.45,5.8),V(s*w*.44,.9,2),V(s*w*.37,.66,-2.8),V(s*w*.26,.18,-5.6)},{.21,.57,.40,.12},.69,{warm,dark})
        end)
        l.us=l.upper.Size;l.ls=l.lower.Size
        local fw=fore and 3.30 or 3.67
        sculpt(l.foot.model,kind.." tendons and digits "..s,"hide",function(g)
            loft(g,{{-3.66,.71,1.55,.59},{-2.80,fw*.87,2.2,.44},{-.62,fw,3.13,.3},{1.30,fw*.79,4.43,.42},{3.55,fw*.40,3.31,.55},{4.13,.52,1.50,.84}},22,19,{color=skinTint})
            for j=-1,1 do local x=j*fw*.66
                local path={V(x*.74,1.65,-.75),V(x,1.09,-2.72),V(x*1.42,.89,-4.41+.32*math.abs(j)),V(x*1.56,.78,-5.12+.46*math.abs(j))}
                sweep(g,path,{1.02,1.04,.78,.55},.77,{warm,dark},{sides=10})
                for k=1,3 do plate(g,path[2]:Lerp(path[4],(k-1)/3)+V(0,.73,0),Vector3.yAxis,V(0,0,-1),.72,1.23,.12,buff,j+k+5) end
            end
        end)
        sculpt(l.foot.model,kind.." worn talons "..s,"horn",function(g)
            for j=-1,1 do local p=V(j*fw*.98,.85,-4.96+.46*math.abs(j))
                sweep(g,{p,p+V(j*.22,.01,-.96),p+V(j*.33,-.20,-1.77),p+V(j*.31,-.53,-2.33)},{.57,.49,.24,.035},.77,{co(.72,.68,.58),co(1,.93,.79)},{sides=9,steps=9})
            end
        end)
    end end

    local collar=node("Riveted furnace collar");local collarR=8.03
    local function ringPos(a,r,z) return V(r*cos(a),r*sin(a),z) end
    for j=0,15 do local a,b=j*pi/8,(j+1)*pi/8
        local x,y=ringPos(a,collarR,0),ringPos(b,collarR,0)
        local function band(name,r,z,depth,color)
            local p,q=ringPos(a,r,z-depth/2),ringPos(b,r,z-depth/2)
            quad(collar.model,name,p,q,q+V(0,0,depth),p+V(0,0,depth),color,M.Metal)
        end
        band("Forged iron band",collarR,0,3.65,j%2==0 and "424452" or "52505B")
        for _,k in {-1,1} do beam(collar.model,"Rolled band edge",x+V(0,0,k*1.79),y+V(0,0,k*1.79),.46,"817464",M.Metal) end
        local p=ringPos((a+b)/2,collarR+.04,0)
        egg(collar.model,"Copper rivet",p,V(.69,.68,.70),"B9915C",nil,M.Metal)
    end
    for _,s in {-1,1} do for j=0,7 do local a,b=j*pi/4,(j+1)*pi/4
        local function loopPt(q) return V(s*(collarR+.67+.91*cos(q)),1.35*sin(q),0) end
        beam(collar.model,"Welded collar eye",loopPt(a),loopPt(b),.46,"94806B",M.Metal)
    end end
    local saddle=node("Neck saddle");local sm=saddle.model
    egg(sm,"Oxblood saddle blanket",V(0,0,0),V(4.1,1.24,4.22),"673A3B")
    egg(sm,"Tooled leather seat",V(0,.58,0),V(2.76,1.08,3.38),"A5633B")
    for _,s in {-1,1} do
        beam(sm,"Rider handgrip",V(s*.82,.82,-1.39),V(s*1.45,1.67,-1.60),.31,"C9985C",M.Metal)
        beam(sm,"Stirrup leather",V(s*1.55,.17,0),V(s*1.87,-1.19,.03),.24,"754B35")
        beam(sm,"Stirrup",V(s*1.83,-1.17,-.45),V(s*1.83,-1.17,.52),.32,"B28D58",M.Metal)
    end
    egg(sm,"Cantle",V(0,.98,1.11),V(2.63,.83,.74),"7B4633",A(-.12,0,0))
    egg(sm,"Saddle pommel",V(0,1.02,-1.05),V(2.25,.76,.70),"89563B",A(.20,0,0))
    for _,s in {-1,1} do for j=0,5 do local z=-1.22+j*.47
        egg(sm,"Saddle stitching",V(s*(1.13+.13*cos(z)),.82,z),V(.10,.12,.19),"D5AE77")
    end end
    local seat=piece(sm,"SaddleSeat",V(2.03,.32,2.19),C(0,1.05,0),"84573C",M.Fabric, "Seat")
    seat.Transparency=1;seat.CanCollide=true;seat.CanTouch=true
    local ride=Instance.new("Attachment",seat);ride.Name="RiderMount";ride.CFrame=C(0,.20,0)
    local function marker(n,owner,cf)
        local p=piece(owner,n.." marker",V(.16,.16,.16),cf,"FFFFFF");p.Transparency=1
        local a=Instance.new("Attachment",p);a.Name=n;return a
    end
    local muzzle=marker("Muzzle",m,C(0,-1.15,-14.0))
    local sight=marker("EyeLine",m,C(0,2.3,-5))
    local wings={}
    local function wingPoints(s,spread,beat,folded)
        local up=beat*20;local pts={}
        local function one(f,o)
            local p=f:Lerp(o,spread);return V(p.X*s,p.Y-folded*1.7,p.Z)
        end
        pts[1]=one(V(9.0,7,-12),V(9,7,-12));pts[2]=one(V(13.7,8.8,3.8),V(25.5,11.5+up*.32,2))
        pts[3]=one(V(14.9,14.8,-5.4),V(40.6,18.8+up*.66,-21.5))
        local open={V(80,7.3+up,-11),V(73,2+.99*up,6.5),V(59,-1.7+up*1.02,22.8),V(38,-2.7+up*.82,31),V(18.2,-1.2+up*.37,25.6),V(8.3,2.2,15)}
        local foldedTips={V(18.6,1.6,26.3),V(18.8,-1,27.7),V(17.3,-2.3,29.0),V(15.5,-2.6,26.7),V(12.5,-2.1,23),V(9,.5,13.8)}
        for j=1,6 do local tip=one(foldedTips[j],open[j]);local w=pts[3]
            pts[3*j+1]=w:Lerp(tip,.39)+V(s*(.72+.58*spread),1.56+beat*spread*.91,-.32)
            pts[3*j+2]=w:Lerp(tip,.73)+V(s*(.39+.69*spread),1.07+beat*spread*.64,.36)
            pts[3*j+3]=tip
        end
        return pts
    end
    local function createWing(s)
        local rest=wingPoints(s,1,0,0);local outputs={}
        local function sampleRay(j,v)
            local keys={3,3*j+1,3*j+2,3*j+3};local times={0,.39,.73,1}
            local k=v<.39 and 1 or v<.73 and 2 or 3;local alpha=math.clamp((v-times[k])/(times[k+1]-times[k]),0,1)
            return rest[keys[k]]:Lerp(rest[keys[k+1]],alpha),{{keys[k],1-alpha},{keys[k+1],alpha}}
        end
        local function appendWeights(l,r,a)
            local v={};for _,w in l do v[w[1]]=(v[w[1]] or 0)+w[2]*(1-a) end
            for _,w in r do v[w[1]]=(v[w[1]] or 0)+w[2]*a end
            local out={};for k,x in v do if x>.00001 then table.insert(out,{k,x}) end end;return out
        end
        local function build(label,mat,fn)
            local p,center=sculpt(rig,label.." "..s,mat,function(g)
                for i=1,#rest do g.bones[i]={name="Ray"..i,cf=C(rest[i])} end
                fn(g)
            end)
            local bones={};for k=1,#rest do bones[k]=p["Ray"..k] end;table.insert(outputs,{part=p,center=center,bones=bones})
        end
        build("Pleated patagium","wing",function(g)
            for j=1,5 do grid(g,12,11,function(u,v)
                local d=.012+.988*v*(1-(.13+.024*(j%2))*sin(pi*u)^.76)
                local a,l=sampleRay(j,d);local b,r=sampleRay(j+1,d)
                local bulge=sin(pi*u)*sin(pi*d)*2.05+.20*sin(pi*u*5)*sin(pi*d)
                local p=a:Lerp(b,u)+V(0,bulge,0)
                local light=.72+.20*v+.085*sin(pi*u)
                return p,Vector2.new((j-1+u)*.65,d*1.6),co(light,light-.018,light-.025),Vector3.yAxis,appendWeights(l,r,u)
            end) end
            local function web(a,b,c)
                grid(g,8,7,function(u,v)
                    local ab=rest[a]:Lerp(rest[b],u);local p=ab:Lerp(rest[c],v)+V(0,.66*sin(pi*u)*sin(pi*v),0)
                    return p,Vector2.new(u,v),co(.85,.81,.79),Vector3.yAxis,appendWeights({{a,1-u},{b,u}},{{c,1}},v)
                end)
            end
            web(1,2,3);web(1,3,21)
        end)
        build("Wing phalanges and branching vessels","hide",function(g)
            local function rib(a,b,ra,rb,col,thin)
                local p,q=rest[a],rest[b];local idx=#g.v+1
                local axis=q-p;sweep(g,{p,p:Lerp(q,.52),q},{ra,(ra+rb)*.49,rb},thin or .9,{col,col},{steps=5,sides=9})
                for i=idx,#g.v do local u=math.clamp((g.v[i].p-p):Dot(axis)/axis:Dot(axis),0,1)
                    g.v[i].weight={{a,1-u},{b,u}}
                end
            end
            rib(1,2,2.7,1.53,warm);rib(2,3,1.94,1.16,warm)
            for j=1,6 do local k=j*3+1;rib(3,k,j==1 and 1.53 or .72,j==1 and 1.1 or .51,dark)
                rib(k,k+1,j==1 and 1.1 or .51,j==1 and .72 or .32,dark);rib(k+1,k+2,j==1 and .72 or .32,.065,dark)
            end
            -- Fine raised tendons bifurcate inside each membrane bay.
            for j=1,5 do for branch=1,2 do
                local row={};for k=0,5 do local u=.12+k*.12;local d=.20+.29*branch+.115*sin(pi*u)
                    local p,l=sampleRay(j,d);local q,r=sampleRay(j+1,d)
                    row[k+1]={p:Lerp(q,u)+V(0,.20+sin(pi*u)*sin(pi*d)*2.05,0),appendWeights(l,r,u)}
                end
                for i=1,5 do local p,q=row[i],row[i+1];local start=#g.v+1
                    sweep(g,{p[1],q[1]},{.14*(1-i*.085),.13*(1-i*.085)},.67,{co(.57,.51,.54),co(.72,.58,.60)},{sides=5,steps=1})
                    for n=start,#g.v do local u=math.clamp((g.v[n].p-p[1]):Dot(q[1]-p[1])/(q[1]-p[1]).Magnitude^2,0,1)
                        -- Nearest endpoint retains at most four weights per vertex.
                        g.v[n].weight=u<.5 and p[2] or q[2]
                    end
                end
            end end
        end)
        return {s=s,shells=outputs}
    end
    wings[1]=createWing(1);wings[-1]=createWing(-1)

    local anchors=model(rig,"Iron tethers");local chains={};
    local function makeLink(parent)
        local p=sculpt(parent,"Hammered oval link","iron",function(g)
            grid(g,28,9,function(u,v)
                local a=u*pi*2;local b=v*pi*2
                local rim=V(1.35*cos(a),2.22*sin(a),0);local n=V(cos(a)/1.35,sin(a)/2.22,0).Unit
                local cross=n*cos(b)+Vector3.zAxis*sin(b)
                local radius=.385*(1+.036*sin(a*7+b*3))
                return rim+cross*radius,Vector2.new(u*2.5,v),co(.90,.91,.94),cross
            end)
        end)
        return {{p,p.CFrame}}
    end
    local fireModel=model(rig,"Painted fireball");local fireParts={}
    for i=1,12 do
        local p=egg(fireModel,"Sneeze flame",V(0,0,0),V(1,1,1),({"FFAE37","FF7132","FFCF57","E9532E"})[1+(i-1)%4],nil,M.Neon)
        p.CastShadow=false;p.Transparency=1;fireParts[i]=p
    end
    local event=Instance.new("BindableEvent");event.Name="Impact";event.Parent=rig
    local api={Model=rig,Seat=seat,RiderMount=ride,LeftGaze=eyes[-1].axis,RightGaze=eyes[1].axis,Muzzle=muzzle,EyeLine=sight,Impact=event.Event}
    local heating={}
    for _,p in rig:GetDescendants() do if p:IsA("BasePart") and (p.Name=="Furnace seam" or p.Name=="Luminous neck seam" or p.Name=="Cinder pore") then
        table.insert(heating,{p,Color3.fromHex("69352D"),p.Color})
    end end
    local parts,frames={},{} 
    for _,n in nodes do for _,p in n.model:GetChildren() do if p:IsA("BasePart") then table.insert(n.parts,{p,p.CFrame,p.Size}) end end end
    rig.WorldPivot=start;rig.Parent=parent
    if Ember.SCALE~=1 then rig:ScaleTo(Ember.SCALE) end
    local function size(p,v) v=v*Ember.SCALE;if (p.Size-v).Magnitude>.015 then p.Size=v end end
    local function move(p,f) table.insert(parts,p);table.insert(frames,root*SC(f)) end
    local function LOC(w) return root:PointToObjectSpace(w)/Ember.SCALE end
    local function frame(a,b)
        local v=b-a;return CFrame.lookAt((a+b)*.5,b,math.abs(v.Unit.Y)>.975 and Vector3.zAxis or Vector3.yAxis)
    end
    local wingBeat=nil
    local now,zero,paused=0,0,false
    local mix={};local action={name="idle",time=0};local gaze=nil;local lower=nil;local flight=nil;local headYawAdd,headRollAdd=0,0;local landLoad=0
    local lastHead=C();local disposed=false;local chainGlance=nil
    local lastRender=nil
    local attention,lastObjective,neckYaw,neckPitch=nil,nil,0,0
    local function refocus() attention={time=now,from=lastObjective,yaw=neckYaw,pitch=neckPitch} end
    local function value(k,default)
        local v=mix[k];if not v then return default end
        local u=TweenService:GetValue(math.clamp((now-v.time)/v.d,0,1),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut);return v.from+(v.to-v.from)*u
    end
    local function blend(k,to,sec,default)
        mix[k]={from=value(k,default),to=to,time=now,d=sec}
    end
    local function begin() zero=now;paused=false end
    local function pose(n) begin();action={name=n,time=now} end
    local function rebuildChains(n,anchorList)
        local count=#chains
        for i=1,n do
            local k=count+i;local side=k%2==1 and -1 or 1
            local kind=(math.floor((k-1)/2)%3);local ang=(k-1)*2.39996
            local anchor=start*V(side*(49+4*cos(k*1.1)),.67,({-22,-34,27})[kind+1]+4*sin(ang))
            if anchorList and anchorList[i] then anchor=at(anchorList[i]) end
            local chain={anchor=anchor,side=side,kind=kind,links={},seed=k*1.71}
            local mount=model(anchors,"Anchor and chain "..k)
            local foot=piece(mount,"Iron anchoring shoe",V(4.4,1.45,3.8),C(anchor),"42424C",M.Metal)
            for _,j in {-1,1} do egg(mount,"Anchor bolt",anchor+V(j*1.26,.82,0),V(.81,.47,.81),"9B856C",nil,M.Metal) end
            if kind>0 then
                local leg=legs[(side==-1 and 0 or 2)+(kind==1 and 1 or 2)]
                if not leg.cuff then
                    leg.cuff=true;local radius=leg.fore and 2.73 or 3.30
                    for j=0,9 do local a,b=j*pi/5,(j+1)*pi/5
                        local function p(q) return V(radius*cos(q),2.44,1.52+2.05*sin(q)) end
                        local band=bar(leg.foot.model,"Iron ankle cuff",p(a),p(b),.43,1.35,j%3==0 and "716767" or "56535B",M.Metal)
                        table.insert(leg.foot.parts,{band,band.CFrame,band.Size})
                    end
                end
            end
            local source=kind==0 and (root*collar.cf).Position or (root*legs[(side==-1 and 0 or 2)+(kind==1 and 1 or 2)].foot.cf).Position
            local ct=math.max(5,math.ceil((source-anchor).Magnitude/3.35));chain.count=ct
            for j=1,ct do chain.links[j]=makeLink(mount) end
            chains[k]=chain
        end
    end

    local function orient(p,tangent,tailMode)
        tangent=tangent.Unit
        local right
        if tailMode then right=tangent:Cross(Vector3.yAxis) else right=Vector3.xAxis-tangent*tangent.X end
        if right.Magnitude<.05 then right=tangent:Cross(Vector3.zAxis) end
        right=right.Unit;return CFrame.fromMatrix(p,right,(-tangent):Cross(right).Unit,-tangent)
    end
    local function flexPose(skin,pointAt,isTail)
        local framesAt={}
        for k=0,skin.count do local u=k/skin.count;local p=pointAt(u)
            local d=pointAt(math.min(1,u+.002))-pointAt(math.max(0,u-.002))
            framesAt[k+1]=orient(p,d,isTail)
        end
        local basis=framesAt[1]
        for _,shell in skin.shells do
            local object=basis*C(shell.center);move(shell.part,object)
            for i,b in shell.bones do b.CFrame=SC(object:ToObjectSpace(framesAt[i])) end
        end
        return framesAt
    end
    local function wingPose(w,spread,flap,coiled)
        local snap=wingBeat and math.max(0,now-wingBeat) or 9
        local recoil=sin(math.clamp((snap-.33)/.72,0,1)*pi*2)*math.exp(-math.max(0,snap-.33)*4)*.23
        local pts=wingPoints(w.s,spread,flap+recoil,coiled)
        local air=value("air",0);local lag=(sin(now*3.1-.47+w.s*.033)-sin(now*3.1))*air
        for j=1,6 do for k=1,3 do local i=3*j+k;local u=k/3;local f=(7-j)/6;pts[i]+=V(-w.s*math.max(0,flap)*3.8*u*f,lag*10*u*f,lag*3.2*u) end end
        for _,shell in w.shells do
            move(shell.part,body.cf*C(shell.center))
            for i,b in shell.bones do b.CFrame=SC(C(pts[i]-shell.center)) end
        end
    end

    local function humanPart(p)
        local obj=p
        while obj and obj~=workspace do
            if obj:IsA("Model") and obj:FindFirstChildWhichIsA("Humanoid") then return true end
            obj=obj.Parent
        end
        return false
    end
    local function safeObject(src,dst)
        local delta=dst-src;if delta.Magnitude<.1 then return nil end
        local param=OverlapParams.new();param.FilterType=Enum.RaycastFilterType.Exclude;param.FilterDescendantsInstances={rig}
        local path=CFrame.lookAt((src+dst)*.5,dst,math.abs(delta.Unit.Y)>.98 and Vector3.zAxis or Vector3.yAxis)
        for _,p in workspace:GetPartBoundsInBox(path,V(6,6,delta.Magnitude+4),param) do if humanPart(p) then return nil end end
        local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={rig}
        local hit=workspace:Raycast(src,delta.Unit*(delta.Magnitude+2),rp)
        if hit and not humanPart(hit.Instance) then return hit.Position,hit.Instance end
        for _,p in workspace:GetPartBoundsInRadius(dst,1.55,param) do if not humanPart(p) then return dst,p end end
        return nil
    end
    local function render()
        table.clear(parts);table.clear(frames)
        local co=value("coil",0)
        local low=value("lower",0);local spread=value("wings",0)
        local air=value("air",0);local awake=value("awake",1)
        local squint=value("squint",0);local t=math.max(0,now-action.time)
        local breath=sin(now*(1.6-.46*co));local jerk,inhale,gape=0,0,0
        if action.name=="sniff" or action.name=="sneeze" then
            local function pulse(x,w) return sin(pi*math.clamp(x/w,0,1))^2 end
            inhale=pulse(t,.42)+.94*pulse(t-.49,.48)
            if action.name=="sneeze" then jerk=pulse(t-1.01,.41);gape=.94*pulse(t-.96,.64) end
        elseif action.name=="speak" and t<action.duration then
            local envelope=ease(t/.13)*ease((action.duration-t)/.18)
            gape=envelope*(.12+.41*(.5+.5*sin(t*13.9))+.18*(.5+.5*sin(t*7.2)))
        elseif action.name=="roar" then gape=ease(t/.49)*(1-ease((t-1.16)/.81));inhale=.40*sin(pi*math.clamp(t/.47,0,1)) end
        if flight then
            local u=math.clamp((now-flight.time)/flight.duration,0,1);local k=ease(u)
            root=flight.from:Lerp(flight.to,k)*C(0,sin(pi*u)^2*flight.arc,0)
        end
        local loadLegs=(action.name=="takeoff" and sin(pi*math.clamp((now-action.time)/.48,0,1))^2 or 0)+landLoad   -- AU v4: + the landing load (freezeAt o.load)
        local wave=sin(now*3.1)*air
        body.cf=C(0,21.6-1.85*loadLegs-8.0*co+.41*breath+air*.84*sin(now*3.1),1.2+1.4*co)*A(rad(-2.2*air+.7*breath-2.9*loadLegs),rad(-10.5*co),rad(2.6*co+wave*1.0))
        local base=body.cf*V(0,4.55,-12)
        local stand=V(0,56.1+.41*breath,-36.4)
        local sleep=V(15.0,6.4+.3*breath,-27.3)
        local cruise=V(0,34.4+.49*breath,-48.8)
        local hp=stand:Lerp(sleep,co):Lerp(cruise,air)
        local sleepingYaw=rad(38)*co;local yaw=sleepingYaw;local pitch=rad(-3-1.2*co)
        local kid=(low>.001 and lower) and LOC(at(lower)) or nil
        if kid then
            local outward=flatFacing(kid-base);local goal=kid-outward*16.5
            local flat=V(goal.X-base.X,0,goal.Z-base.Z)
            if flat.Magnitude>45 then flat=flat.Unit*45 end
            goal=V(base.X+flat.X,math.clamp(kid.Y-.64,3.66,61),base.Z+flat.Z)
            hp=hp:Lerp(goal,low);pitch+=rad(1.5)*low;yaw=yaw*(1-low)+math.atan2(-outward.X,-outward.Z)*low
        end
        if action.subject and not action.origin and action.subject.Parent then action.target=at(action.subject) end
        local focus=(gaze and LOC(at(gaze))) or nil
        if action.name=="sneeze" then focus=LOC(action.target) end
        local turn,tilt=0,0
        if focus and (not kid or action.name=="sneeze") then local toward=focus-hp
            local g=math.atan2(-toward.X,-toward.Z);local dif=(g-yaw+pi)%(2*pi)-pi
            turn=math.clamp(dif,-1.02,1.02)*(1-.32*co);tilt=math.clamp(math.atan2(toward.Y,math.max(.02,V(toward.X,0,toward.Z).Magnitude)),-.40,.42)
        end
        if attention then
            local follow=ease(math.clamp((now-attention.time-.075)/.43,0,1));turn=attention.yaw+(turn-attention.yaw)*follow;tilt=attention.pitch+(tilt-attention.pitch)*follow
        end
        if not paused and lastRender and typeof(gaze)=="Instance" and (not attention or now-attention.time>.51) then
            local follow=1-math.exp(-math.max(0,now-lastRender)*8.6)
            turn=neckYaw+(turn-neckYaw)*follow;tilt=neckPitch+(tilt-neckPitch)*follow
        end
        lastRender=now;neckYaw,neckPitch=turn,tilt;yaw+=turn+headYawAdd;pitch+=tilt
        hp+=V(0,inhale*1.65-jerk*2.8,-jerk*3.9+inhale*.7)
        local headCF=C(hp)*A(0,yaw,0)*A(pitch+inhale*.18-jerk*.31+gape*.07,0,.027*sin(now*1.3)+.12*co+headRollAdd)
        head.cf=headCF;lastHead=headCF
        gape=0;jaw.cf=headCF*C(0,-1.36,1.30)
        local dir=headCF.LookVector
        local n1=base+V(-2.0*co,16.3-9*co,3.4-6.1*co)
        local n2=hp-dir*(10+2*co)-V(0,4.6*(1-co)*(1-low)*(1-air),0)
        local function neckPos(u) return cubic(base,n1,n2,hp-dir*1.4,u) end
        local cervical=flexPose(neckSkin,neckPos,false)
        collar.cf=cervical[4]
        local sp=neckPos(.61);local ahead=flatFacing(neckPos(.70)-sp)
        saddle.cf=CFrame.lookAt(sp+V(0,4.7,0),sp+V(0,4.7,0)+ahead)*A(-.06*(1-air),0,0)
        local tailStart=body.cf*V(0,-.5,18)
        local a1=tailStart+V(1,-1,22);local a2=tailStart+V(12,-12,37);local a3=tailStart+V(24,-15,42)
                local function tailPos(u)
            local curled
            if u<.55 then curled=cubic(tailStart,tailStart+V(-3,-1,31),V(-46,5,49),V(-45,4.0,12),u/.55)
            else curled=cubic(V(-45,4.0,12),V(-45,3.2,-21),V(-24,3.05,-40),V(-.8,3.08,-34),(u-.55)/.45) end
            local p=cubic(tailStart,a1,a2,a3,u):Lerp(curled,co)
            return p+V(sin(now*1.6-u*4.6)*3.15*u^1.6,(air*6.0+sin(now*1.2-u*4)*1.4)*u*u,0)
        end
        flexPose(tailSkin,tailPos,true)
        for _,l in legs do
            local s,f=l.s,l.fore;local x=f and 10.2 or 9.0;local z=f and -9.1 or 13.4
            local hip=body.cf*V(s*x,.2,z);local paw=V(s*(x+2.25+co*3),.04,z+(f and -7.6 or 7.8))
            paw=paw:Lerp(hip+V(s*2.7,-6.4,6.9),air)
            local knee=(hip+paw)*.5+V(s*(2.6+co+.9*loadLegs),1.48+co*1.1-1.2*loadLegs,(f and 4.4 or -6.5)*(1+.22*co))
            local ankle=paw+V(0,1.8,.6)
            l.thigh.cf=frame(hip,knee);l.shin.cf=frame(knee,ankle)
            l.thigh.scaleDepth=((hip-knee).Magnitude+3.1)/16;l.shin.scaleDepth=((knee-ankle).Magnitude+2.9)/14.1
            size(l.upper,V(l.us.X,l.us.Y,l.us.Z*l.thigh.scaleDepth));size(l.lower,V(l.ls.X,l.ls.Y,l.ls.Z*l.shin.scaleDepth))
            l.foot.cf=C(paw)*A(air*.51,-s*(.14+.13*co),-s*air*.09)
        end
        local timer=now%5.37;local blink=1-math.max(0,1-math.abs(timer-4.62)/.097)
        local aperture=math.clamp(awake*(1-.70*squint)*blink*(1-.72*jerk),0,1)
        local objective=focus
        local destination,contact
        if action.name=="sneeze" and action.origin and t>=1.12 and not action.blocked and (not action.fired or t<=1.82) then
            destination,contact=safeObject(action.origin,action.target);action.impactPosition=destination
        end
        if action.name=="sneeze" and action.impactPosition and action.origin and t>=1.12 then
            local dest=action.impactPosition or action.target;local u=math.clamp((t-1.12)/.70,0,1)
            objective=LOC(action.origin:Lerp(dest,u))
        elseif not objective and chainGlance and now-chainGlance.time<.78 then objective=LOC(chainGlance.point)
        elseif not objective and air>.02 then objective=LOC(flight and (flight.to.Position+flight.to.LookVector*75) or root*V(0,40,-100)) end
        if not objective then objective=hp+headCF:VectorToWorldSpace(V(7.5*sin(now*.48)+1.5*sin(now*1.57),1.5+3.0*sin(now*.31),-62)) end
        if attention and attention.from then local u=ease(math.clamp((now-attention.time)/.085,0,1));objective=LOC(attention.from):Lerp(objective,u) end
        lastObjective=root* objective
        local sun=game:GetService("Lighting"):GetSunDirection()
        local daylight=math.clamp((sun.Y+.09)*1.3,0,1)
        for _,s in {-1,1} do local e=eyes[s];local mount=headCF*e.mount;local v=mount:PointToObjectSpace(objective)
            local horizontal=math.sqrt(v.X*v.X+v.Z*v.Z)
            local yawEye=math.clamp(math.atan2(-v.X,-v.Z),-rad(70),rad(70))
            local pitchEye=math.clamp(math.atan2(v.Y,math.max(.01,horizontal)),-rad(39),rad(44))
            local eyeFrame=mount*A(0,yawEye,0)*A(pitchEye,0,0)
            e.globe.cf=mount;e.iris.cf=eyeFrame;e.pupil.cf=eyeFrame
            local dilation=math.clamp(.83-.45*daylight-.38*squint+.15*co+.08*inhale,.14,1)
            local step=math.clamp(math.round((dilation-.14)/.86*7)+1,1,8)
            if step~=e.lastAperture then
                if e.lastAperture>0 then e.pupils[e.lastAperture].Transparency=1 end
                e.pupils[step].Transparency=0;e.lastAperture=step
            end
            local reflect=(root*mount):VectorToObjectSpace(sun)
            e.glint.cf=mount*A(-.12*reflect.Y,.15*reflect.X,0)
            e.upper.cf=mount*A(rad(42)*aperture,0,0);e.lower.cf=mount*A(-rad(23)*aperture,0,0)
            e.reflection.Transparency=aperture<.08 and 1 or .17
        end
        for _,n in nodes do for _,item in n.parts do
            local localCF=item[2]
            if n.scaleDepth then localCF=C(localCF.X,localCF.Y,localCF.Z*n.scaleDepth)*localCF.Rotation end
            move(item[1],n.cf*localCF)
        end end

        for _,w in wings do wingPose(w,spread,wave,co) end
        local heat=value("glow",1)*(.96+.15*breath+inhale*.18+gape*.36)
        for _,v in heating do v[1].Color=v[2]:Lerp(v[3],math.clamp(heat*.81,0,1)) end
        for _,l in lights do l.Brightness=math.max(0,heat*(l:GetAttribute("EmberPeak") or 1)*((l.Parent.Name=="Muzzle bounce" or l.Parent.Name=="Stone bounce") and (1-.82*daylight) or 1));l.Enabled=heat>.015 end
        for s,v in plumes do
            local p=nostrils[s].Position+nostrils[s].LookVector*.42;local sway=sin(now*1.45+s*.55)
            local function tangent(q,dir)
                local x=dir.Unit;return CFrame.fromMatrix(q,x,x:Cross(Vector3.zAxis).Unit)
            end
            v[1].CFrame=tangent(p,V(.14*s,.40,-1));v[2].CFrame=tangent(p+V(s*(.48+.2*sway),1.84,-1.38),V(s*.45,.85,.39))
            v[3].CFrame=tangent(p+V(s*(1.34+.72*sway),5.02,-1.68+.45*cos(now*1.5)),V(-.15*s,1,-.55))
        end
        for s,row in smoke do for i,puff in row do local u=((now*.56+(i-1)/5+s*.07)%1)
            local pos=nostrils[s].Position+V(s*(.25+u*1.4+u*sin(5*u+now*1.1)),.22+4.5*u,-.4-2.1*u+u*u)
            local radius=.7+2.48*u;puff.card.Size=UDim2.fromScale(radius*1.3,radius);move(puff.part,headCF*C(pos))
            puff.image.Rotation=(s*(u*39+i*73))%360;puff.image.ImageTransparency=1-(.38+.13*inhale)*sin(pi*u)^.78
        end end
        for _,ch in chains do
            local anchor=root:PointToObjectSpace(ch.anchor);local linkBase
            if ch.kind==0 then linkBase=collar.cf*V(ch.side*collarR,0,.36)
            else local idx=(ch.side==-1 and 0 or 2)+(ch.kind==1 and 1 or 2);linkBase=legs[idx].foot.cf*V(ch.side*1.7,2.1,1.4) end
            local snapAt=ch.snapAt
            local snapped=snapAt and math.max(0,now-snapAt) or 0
            local function chainPoint(u)
                local a=linkBase:Lerp(anchor,u);return V(a.X,math.max(.57,a.Y-2.65*sin(pi*u)),a.Z)
            end
            for j,link in ch.links do
                local u=(j-.5)/ch.count;local p=chainPoint(u);local f
                if snapAt and ch.freeze and now>=snapAt then
                    local birth=ch.freeze[j];local tm=math.min(snapped,2.55)
                    local angle=ch.seed+j*2.4;local vel=V(cos(angle)*8+ch.side*(8+10*u),9+6*sin(j*1.7)^2,sin(angle)*11)
                    local wp=birth.Position+vel*tm+V(0,-12*tm*tm,0)
                    wp=V(wp.X,math.max(start.Y+.56,wp.Y),wp.Z)
                    f=root:ToObjectSpace(C(wp)*birth.Rotation*A(tm*(2+j%3),tm*(j%4-1.5),tm*2))
                else
                    local q=chainPoint(math.min(1,u+.025));local along=(q-p).Unit
                    local axis=math.abs(along.Y)>.96 and Vector3.zAxis or Vector3.yAxis
                    local normal=along:Cross(axis).Unit;local side=normal:Cross(along).Unit
                    f=CFrame.fromMatrix(p,normal,along,side)*A(0,(j%2)*pi/2+.15*sin(j),0)
                    if ch.capture then ch.freeze[j]=root*f end
                end
                for _,v in link do move(v[1],f*v[2]) end
            end
        end
        for _,p in fireParts do p.Transparency=1 end
        if action.name=="sneeze" and t>=1.12 and t<=1.82 then
            if not action.origin then action.origin=(root*headCF)*V(0,-1.15,-14.0) end
            local dst,obj=destination,contact
            
            if dst and not action.blocked then
                action.impactPosition=dst
                local u=math.clamp((t-1.12)/.70,0,1)
                local delta=dst-action.origin;local path=flatFacing(delta);local side=path:Cross(Vector3.yAxis)
                for j,p in fireParts do local tailOffset=j==1 and 0 or ((j-2)%5)*.047
                    local k=math.max(0,u-tailOffset);local wp=action.origin:Lerp(dst,k)
                    local wobble=j==1 and 0 or (j>8 and 1.42 or .66)*sin(j*2.4)
                    wp+=side*wobble+V(0,.45*sin(j*2.8)*math.min(1,k*5),0)
                    local r=j==1 and 3.42 or (j>8 and .59 or 1.53+.43*(j%3))*(1-tailOffset)
                    local localPos=root:PointToObjectSpace(wp);local axis=root:VectorToObjectSpace(delta.Unit)
                    size(p,V(r,r,r*(j<8 and 1.58 or 2.43)));move(p,CFrame.lookAt(localPos,localPos+axis,math.abs(axis.Y)>.98 and Vector3.zAxis or Vector3.yAxis));p.Transparency=0
                end
                if u>=1 and not action.fired then action.fired=true;event:Fire(dst,obj) end
            end
        elseif action.name=="sneeze" and t>1.82 and not action.fired then
            action.fired=true;if destination and not action.blocked then event:Fire(destination,contact) end
        end
        if action.name~="sneeze" or t<1.12 or t>1.82 then for _,p in fireParts do p.Transparency=1 end end
        for _,p in fireParts do if p.Transparency==1 then move(p,headCF*C(0,0,-11)) end end
        if rig:IsDescendantOf(workspace) then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
        else for i,p in parts do p.CFrame=frames[i] end end
        rig.WorldPivot=root
    end

    local function sample(clock)
        if action.name=="sneeze" and clock>=action.time+1.12 and not action.origin then
            now=action.time+1.11999;render();action.origin=(root*lastHead)*V(0,-1.15,-14.0)
        end
        now=clock;render()
    end
    function api:coil() pose("coil");blend("coil",1,2.2,0);blend("lower",0,.7,0);blend("awake",0,.95,1);blend("wings",0,1.2,0);blend("air",0,1,0);gaze=nil;render();return self end
    function api:eyeOpen() begin();blend("awake",1,.83,1);return self end
    function api:sniff() pose("sniff");return self end
    function api:sneeze(targetPosition)
        local p=at(targetPosition);refocus();pose("sneeze");action.target=p;action.subject=typeof(targetPosition)=="Instance" and targetPosition or nil;action.blocked=typeof(targetPosition)=="Instance" and humanPart(targetPosition);return self
    end
    function api:squint(amount) begin();blend("squint",math.clamp(amount or 0,0,1),.43,0);return self end
    function api:lookAt(target)
        if target~=nil then at(target) end
        if gaze~=target then refocus() end;gaze=target;begin();render();return self
    end
    function api:lowerHead(target,amount)
        at(target);if gaze~=target then refocus() end;lower=target;gaze=target;pose("lower");blend("lower",tonumber(workspace:GetAttribute("KLOW")) or amount or 1,1.75,0);blend("awake",1,.52,1);return self
    end
    function api:speak(duration) pose("speak");action.duration=math.max(.05,duration or 1);return self end
    function api:rise() pose("rise");blend("coil",0,2.18,0);blend("lower",0,2.18,0);blend("awake",1,.6,1);return self end
    function api:wingsOpen() begin();wingBeat=now;blend("wings",1,.71,0);return self end
    function api:roar() pose("roar");return self end
    function api:takeOff()
        pose("takeoff");blend("air",1,1.45,0);blend("coil",0,1.3,0);blend("lower",0,.73,0);blend("wings",1,.63,0)
        flight={from=root,to=root*C(0,30,-12),time=now,duration=1.75,arc=1.4};return self
    end
    function api:flyTo(targetCF,seconds)
        assert(typeof(targetCF)=="CFrame","flyTo takes a CFrame")
        pose("flight");blend("air",1,.72,0);blend("coil",0,.8,0);blend("lower",0,.5,0);blend("wings",1,.62,0)
        flight={from=root,to=targetCF,time=now,duration=math.max(.05,seconds or 2),arc=math.min(5,(targetCF.Position-root.Position).Magnitude*.038)};return self
    end
    function api:chainsAdd(n,anchorList)
        n=n or 1;assert(type(n)=="number" and n>=0 and n%1==0,"Chain count must be a nonnegative integer")
        begin();rebuildChains(n,anchorList);render();return self
    end
    function api:chainsSnap()
        begin();for _,ch in chains do if not ch.snapAt then ch.freeze={};ch.capture=true;chainGlance={time=now,point=ch.anchor} end end
        render();for _,ch in chains do if ch.capture then ch.capture=false;ch.snapAt=now end end
        return self
    end
    function api:glow(intensity) begin();blend("glow",math.clamp(intensity or 1,0,3),.45,1);return self end
    function api:idle() pose("idle");return self end
    function api:seek(seconds) paused=true;sample(zero+math.max(0,seconds));return self end
    -- CT: o = {root=CFrame, clock=number, air, wings, awake, squint, glow, coil, lower (instant values), action="roar", actionT=0.8, gaze=Vector3|nil}
    function api:freezeAt(o)
        paused=true
        if o.root then root=o.root end
        local t=o.clock or now
        for _,k in {"air","wings","awake","squint","glow","coil","lower"} do
            if o[k]~=nil then mix[k]={from=o[k],to=o[k],time=t-10,d=1e-3} end
        end
        gaze=o.gaze;lower=o.lowerAt;headYawAdd=o.headYaw or 0;headRollAdd=o.headRoll or 0;landLoad=o.load or 0;flight=nil;attention=nil;lastRender=nil;chainGlance=nil
        action={name=o.action or "idle",time=t-(o.actionT or 0)}
        wingBeat=nil
        now=t;render()
        return self
    end
    function api:resume() paused=false;return self end
    local connection;local elapsed=0
    local function disconnect() if connection then connection:Disconnect();connection=nil end end
    function api:destroy() if disposed then return end;disposed=true;disconnect();rig:Destroy() end
    rig.Destroying:Once(disconnect)
    render()
    connection=RunService.Heartbeat:Connect(function(dt)
        if paused or not rig.Parent then return end
        elapsed+=dt;if elapsed<1/30 then return end
        local step=elapsed;elapsed=0;sample(now+step)
    end)
    return api
end
-- AU: swap finishes. fn(part, baseKind) -> suffix ("" = the normal re-skin, "_g" = grey, "_s" = silver iris)
function Ember.paint(model,fn)
    for _,part in model:GetDescendants() do
        local kind=part:GetAttribute("EmberMaterial")
        if kind and part:IsA("MeshPart") then
            local suf=fn(part,kind) or ""
            if part:GetAttribute("Paint")~=suf then
                part:SetAttribute("Paint",suf)
                local old=part:FindFirstChildOfClass("SurfaceAppearance");if old then old:Destroy() end
                local finish=material(kind..suf)
                if finish.app then finish.app:Clone().Parent=part else part.TextureContent=finish.albedo end
            end
        end
    end
end
-- Recipes yield while Studio bakes a mesh. Serialize first-time geometry
-- creation so two simultaneous spawns share the same finished prototypes.
local constructing=false
local ready=Instance.new("BindableEvent")
function Ember.new(parent,cframe)
    while constructing do ready.Event:Wait() end
    constructing=true
    local ok,result=pcall(construct,parent,cframe)
    constructing=false;ready:Fire()
    if not ok then error(result,2) end
    return result
end
return Ember

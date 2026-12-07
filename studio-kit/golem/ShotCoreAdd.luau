-- === golem/hero additions (Claude, 12-07) ===
do
  local FK
  function S.hface(m, name)
    if not m or m:GetAttribute("HFace") == name then return end
    FK = FK or require(game:GetService("ReplicatedStorage"):WaitForChild("HeroFaceKit"))
    pcall(FK.set, m, name); m:SetAttribute("HFace", name)
  end
  function S.gpose(m, p) for name, v in pairs(p) do S.cj(m, name, CFrame.Angles(v[1] or 0, v[2] or 0, v[3] or 0)) end end
  local glow = {}
  -- golem awake level 0 (stone, asleep) .. 1 (gold eyes + gold fissures)
  function S.golemGlow(m, x, eyesOnly)
    local g = glow[m]
    if not g then
      g = {eyes = {}, fis = {}, lights = {}}
      for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
          if d.Name:lower():find("eye") then table.insert(g.eyes, d) else table.insert(g.fis, d) end
        elseif d:IsA("PointLight") or d:IsA("SurfaceLight") or d:IsA("SpotLight") then table.insert(g.lights, {d, d.Brightness}) end
      end
      glow[m] = g
    end
    local key = x .. "/" .. tostring(eyesOnly)
    if g.x == key then return end; g.x = key
    local gold = Color3.fromRGB(255, 196, 70)
    for _, p in ipairs(g.eyes) do p.Color = Color3.fromRGB(58, 60, 58):Lerp(gold, x); p.Material = x > 0.04 and Enum.Material.Neon or Enum.Material.Slate end
    local fx = (type(eyesOnly) == "number") and eyesOnly or (eyesOnly and 0 or x)
    for _, p in ipairs(g.fis) do p.Color = Color3.fromRGB(96, 104, 98):Lerp(Color3.fromRGB(255, 160, 40), fx); p.Material = fx > 0.04 and Enum.Material.Neon or Enum.Material.Slate end
    for _, l in ipairs(g.lights) do l[1].Color = Color3.fromRGB(255, 180, 70); l[1].Brightness = l[2] * fx end
  end
end

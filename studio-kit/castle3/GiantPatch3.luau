-- Run ONCE in Studio EDIT mode on the Day 2 BoneGiant (Claude, 12-10). CastleStage3.giantPrep3 also does this every stage, so this only makes it permanent.
local g = workspace:FindFirstChild("BoneGiant"); assert(g, "BoneGiant missing")
local bar = g:FindFirstChild("GoldChinLine"); if bar then bar:Destroy() end
local sa = g.Mesh_0:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa.Color = Color3.fromRGB(255, 236, 205) end
g.Mesh_0.Transparency = 0
return "gold chin bar removed, SurfaceAppearance.Color 255,236,205"

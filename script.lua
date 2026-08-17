local l = game:GetService("Lighting")
local p = game.Players.LocalPlayer
local c = workspace.CurrentCamera

pcall(function()
    p.CameraMaxZoomDistance = 999999
    l.FogEnd = 999999
    for _, v in ipairs(l:GetChildren()) do
        if v:IsA("Atmosphere") then
            v.Density = 0
            v.Haze = 0
        elseif v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") then
            v.Enabled = false
        end
    end
end)

game:GetService("RunService").RenderStepped:Connect(function()
    c.FieldOfView = 70
end)

if not game:IsLoaded() then game.Loaded:Wait() end
local Players=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local CoreGui=game:GetService("CoreGui")
local Lighting=game:GetService("Lighting")
local WS=game:GetService("Workspace")
local SoundService=game:GetService("SoundService")
local LP=Players.LocalPlayer

-- КЛЮЧ ВЫРЕЗАН, ВСЕГДА РАЗРЕШЕНО
local function CHECK(k) return true end
local function SaveKey(k) end
local function LoadKey() return "no_key_needed" end
local function DeleteKeyFile() end

local function SaveBind(b)
    if writefile then
        local code = tostring(b):gsub("Enum.KeyCode.", "")
        pcall(writefile, "null_bind.txt", code)
    end
end
local function LoadBind()
    if isfile and isfile("null_bind.txt") and readfile then
        local ok, data = pcall(readfile, "null_bind.txt")
        if ok and data then
            local clean = data:gsub("%s+","")
            return Enum.KeyCode[clean] or Enum.KeyCode.E
        end
    end
    return Enum.KeyCode.E
end

local function SaveHubPos(x, y)
    if writefile then pcall(writefile, "null_hub_pos.txt", tostring(x)..","..tostring(y)) end
end
local function LoadHubPos()
    if isfile and isfile("null_hub_pos.txt") and readfile then
        local ok, data = pcall(readfile, "null_hub_pos.txt")
        if ok and data then
            local x, y = data:match("([^,]+),([^,]+)")
            return tonumber(x), tonumber(y)
        end
    end
    return nil, nil
end

local function SaveIconPos(x, y)
    if writefile then pcall(writefile, "null_icon_pos.txt", tostring(x)..","..tostring(y)) end
end
local function LoadIconPos()
    if isfile and isfile("null_icon_pos.txt") and readfile then
        local ok, data = pcall(readfile, "null_icon_pos.txt")
        if ok and data then
            local x, y = data:match("([^,]+),([^,]+)")
            return tonumber(x), tonumber(y)
        end
    end
    return nil, nil
end

local CONFIG_FOLDER = "null_configs"
if makefolder and not (isfolder and isfolder(CONFIG_FOLDER)) then
    pcall(makefolder, CONFIG_FOLDER)
end

local function GetConfigList()
    local list = {}
    if listfiles and isfolder and isfolder(CONFIG_FOLDER) then
        local ok, files = pcall(listfiles, CONFIG_FOLDER)
        if ok and files then
            for _, path in ipairs(files) do
                local name = path:match("([^/\\]+)%.txt$")
                if name then table.insert(list, name) end
            end
        end
    end
    table.sort(list)
    return list
end

_G.NULL_USERS = _G.NULL_USERS or {}

local CFG={
    FlySpeed=50, WalkSpeed=16, JumpPower=50, TPHeight=3, InfiniteJump=false,
    AimbotKey=LoadBind(), AimMode=false, AimFOV=170, AimSmooth=0.25, AimVisibleOnly=true,
    AimPart="Head", AimPrediction=0.165, CameraAim=true,
    ESP = false, ESPColor = Color3.fromRGB(255, 60, 60), ESPTextColor = Color3.fromRGB(255, 255, 255),
    AntiAFK = false, Theme = "Dark", ShowFOVCircle = true,
    Fly = false, Noclip = false, AntiFling = false,
    Fullbright = false,
    SkeletonESP = false, TracerAttack = false, TracerBullet = false, TracerLife = 2,
    TPPlayer = "None", ShowNullTags = true
}

_G.LEMON_UI_DRAGGING = false

local C = {
    bg     = Color3.fromRGB(15, 15, 15),
    p1     = Color3.fromRGB(20, 20, 20),
    p2     = Color3.fromRGB(25, 25, 25),
    b      = Color3.fromRGB(35, 35, 35),
    bh     = Color3.fromRGB(50, 50, 50),
    ac     = Color3.fromRGB(200, 200, 200),
    ac2    = Color3.fromRGB(255, 255, 255),
    tx     = Color3.fromRGB(225, 225, 225),
    txDim  = Color3.fromRGB(130, 130, 130),
    side   = Color3.fromRGB(18, 18, 18),
    sideAc = Color3.fromRGB(180, 180, 180)
}

local UIElements = {}
local function reg(el, prop, colorKey)
    table.insert(UIElements, {el=el, prop=prop, key=colorKey})
end

local function ApplyTheme(newTheme)
    for k,v in pairs(newTheme) do if C[k] then C[k] = v end end
    for _, item in ipairs(UIElements) do
        if item.el and item.el.Parent then
            if item.prop == "__toggle__" then
                local st = item.state and item.state() or false
                pcall(function()
                    item.el.BackgroundColor3 = st and C.ac or C.b
                    if item.knob then item.knob.BackgroundColor3 = C.tx end
                end)
            else
                pcall(function()
                    item.el[item.prop] = C[item.key]
                end)
            end
        end
    end
end

local function Serialize(v)
    if type(v)=="table" then
        local parts={}
        for k,vv in pairs(v) do
            if type(k)=="string" then
                parts[#parts+1]="[\""..k.."\"]="..Serialize(vv)
            else
                parts[#parts+1]="["..k.."]="..Serialize(vv)
            end
        end
        return "{"..table.concat(parts,",").."}"
    elseif type(v)=="string" then
        return string.format("%q", v)
    elseif type(v)=="number" then
        return tostring(v)
    elseif type(v)=="boolean" then
        return tostring(v)
    end
    return "nil"
end

local function GatherConfigData()
    return {
        CFG = {
            FlySpeed=CFG.FlySpeed, WalkSpeed=CFG.WalkSpeed, JumpPower=CFG.JumpPower,
            AimFOV=CFG.AimFOV, AimSmooth=CFG.AimSmooth, AimPrediction=CFG.AimPrediction,
            AimVisibleOnly=CFG.AimVisibleOnly, ShowFOVCircle=CFG.ShowFOVCircle,
            AimPart=CFG.AimPart, AimbotKey=CFG.AimbotKey.Name,
            Fly=CFG.Fly, Noclip=CFG.Noclip, AntiFling=CFG.AntiFling,
            Fullbright=CFG.Fullbright, InfiniteJump=CFG.InfiniteJump,
            AimMode=CFG.AimMode, SkeletonESP=CFG.SkeletonESP,
            ESPColor={CFG.ESPColor.R, CFG.ESPColor.G, CFG.ESPColor.B},
            ESPTextColor={CFG.ESPTextColor.R, CFG.ESPTextColor.G, CFG.ESPTextColor.B},
            TracerAttack=CFG.TracerAttack, TracerBullet=CFG.TracerBullet, TracerLife=CFG.TracerLife,
            AntiAFK=CFG.AntiAFK, Theme=CFG.Theme, ShowNullTags=CFG.ShowNullTags
        },
        C = {
            bg={C.bg.R,C.bg.G,C.bg.B}, p1={C.p1.R,C.p1.G,C.p1.B}, p2={C.p2.R,C.p2.G,C.p2.B},
            b={C.b.R,C.b.G,C.b.B}, bh={C.bh.R,C.bh.G,C.bh.B},
            ac={C.ac.R,C.ac.G,C.ac.B}, ac2={C.ac2.R,C.ac2.G,C.ac2.B},
            tx={C.tx.R,C.tx.G,C.tx.B}, txDim={C.txDim.R,C.txDim.G,C.txDim.B},
            side={C.side.R,C.side.G,C.side.B}, sideAc={C.sideAc.R,C.sideAc.G,C.sideAc.B}
        }
    }
end

local function SaveConfigNamed(name)
    if not writefile then return false end
    if not name or name=="" then return false end
    name = name:gsub("[^%w_%- ]","")
    if name=="" then return false end
    if makefolder and not (isfolder and isfolder(CONFIG_FOLDER)) then
        pcall(makefolder, CONFIG_FOLDER)
    end
    local path = CONFIG_FOLDER.."/"..name..".txt"
    pcall(writefile, path, "return "..Serialize(GatherConfigData()))
    return true
end

local function LoadConfigNamed(name)
    if not (readfile and isfile) then return false end
    local path = CONFIG_FOLDER.."/"..name..".txt"
    if not isfile(path) then return false end
    local ok, txt = pcall(readfile, path)
    if not ok or not txt or txt=="" then return false end
    local f = loadstring(txt)
    if not f then return false end
    local ok2, data = pcall(f)
    if not ok2 or type(data)~="table" then return false end
    if data.CFG then
        for k,v in pairs(data.CFG) do
            if k=="ESPColor" and type(v)=="table" then
                CFG.ESPColor = Color3.new(v[1],v[2],v[3])
            elseif k=="ESPTextColor" and type(v)=="table" then
                CFG.ESPTextColor = Color3.new(v[1],v[2],v[3])
            elseif k=="AimbotKey" then
                CFG.AimbotKey = Enum.KeyCode[v] or CFG.AimbotKey
            else
                CFG[k] = v
            end
        end
    end
    if data.C then
        for k,v in pairs(data.C) do
            if type(v)=="table" and #v>=3 then
                C[k] = Color3.new(v[1],v[2],v[3])
            end
        end
    end
    return true
end

local function DeleteConfigNamed(name)
    if delfile and isfile then
        local path = CONFIG_FOLDER.."/"..name..".txt"
        if isfile(path) then pcall(delfile, path) end
    end
end

local function GC()local c=LP.Character or LP.CharacterAdded:Wait()return c,c:FindFirstChildOfClass("Humanoid"),c.PrimaryPart or c:FindFirstChild("HumanoidRootPart")end

local ncc
local function SN(s)
    CFG.Noclip=s 
    if ncc then ncc:Disconnect() ncc=nil end 
    if s then
        ncc=RS.Stepped:Connect(function()
            local c=LP.Character 
            if c then 
                for _,p in ipairs(c:GetDescendants()) do 
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end 
                end 
            end
        end)
    else
        local c = LP.Character
        if c then
            for _,p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end

local fc,fb,fg
local flyAnimConn, flyHum
local function CF()
    if fc then fc:Disconnect() fc=nil end 
    if fb then fb:Destroy() fb=nil end 
    if fg then fg:Destroy() fg=nil end 
    if flyAnimConn then flyAnimConn:Disconnect() flyAnimConn=nil end
    flyHum = nil
end

local function SF(s)
    CFG.Fly = s
    CF()
    if not s then
        local c, h, r = GC()
        if h then
            h.PlatformStand = false
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Velocity = Vector3.zero
                    p.RotVelocity = Vector3.zero
                end
            end
        end
        return
    end

    local c,h,r=GC() if not h or not r then return end
    
    flyHum = h
    h.PlatformStand = false
    flyAnimConn = RS.Stepped:Connect(function()
        if flyHum and flyHum.Parent then
            flyHum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    end)
    
    fb=Instance.new("BodyVelocity") fb.MaxForce=Vector3.new(1e5,1e5,1e5) fb.Velocity=Vector3.zero fb.Parent=r
    fg=Instance.new("BodyGyro") fg.MaxTorque=Vector3.new(1e5,1e5,1e5) fg.P=1000 fg.D=100 fg.Parent=r
    
    fc=RS.RenderStepped:Connect(function()
        local cc=LP.Character if not cc then return end
        local rr=cc:FindFirstChild("HumanoidRootPart") if not rr or not fb or not fg then return end
        local cam=WS.CurrentCamera local mv=Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W)then mv+=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S)then mv-=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A)then mv-=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D)then mv+=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space)then mv+=Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl)then mv-=Vector3.yAxis end
        fb.Velocity=(mv.Magnitude>0)and(mv.Unit*CFG.FlySpeed)or Vector3.zero
        fg.CFrame=cam.CFrame
    end)
end

local function SW(v)
    CFG.WalkSpeed=v 
    local _,h=GC()
    if h then h.WalkSpeed=v end 
end
local function SJ(v)
    CFG.JumpPower=v 
    local _,h=GC()
    if h then h.JumpPower=v end 
end

local walkFixTask = nil
local function StartWalkFix()
    if walkFixTask then task.cancel(walkFixTask) end
    walkFixTask = task.spawn(function()
        while task.wait(0.3) do
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum and math.abs(hum.WalkSpeed - CFG.WalkSpeed) > 0.5 then
                hum.WalkSpeed = CFG.WalkSpeed
            end
        end
    end)
end
StartWalkFix()

local ijConn
local function SetInfJump(s)
    CFG.InfiniteJump = s
    if ijConn then ijConn:Disconnect() ijConn = nil end
    if s then
        ijConn = UIS.JumpRequest:Connect(function()
            local _, h = GC()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end
end

local fbp = nil
local function SFL(s)
    CFG.Fullbright = s
    if s then
        if not fbp then
            fbp = {Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.FogEnd}
        end
        Lighting.Ambient = Color3.new(1,1,1)
        Lighting.OutdoorAmbient = Color3.new(1,1,1)
        Lighting.Brightness = 2
        Lighting.FogEnd = 1e6
    elseif fbp then
        Lighting.Ambient = fbp[1]
        Lighting.OutdoorAmbient = fbp[2]
        Lighting.Brightness = fbp[3]
        Lighting.FogEnd = fbp[4]
        fbp = nil
    end
end

local spc
local function SS(s)CFG.Spin=s if spc then spc:Disconnect()spc=nil end if s then spc=RS.RenderStepped:Connect(function(dt)local _,_,h=GC()if h then h.CFrame=h.CFrame*CFrame.Angles(0,math.rad(6*dt*60),0)end end)end end

-- ====== AntiFling ======
local antiFlingConn
local function SetAntiFling(s)
    CFG.AntiFling = s
    if antiFlingConn then antiFlingConn:Disconnect() antiFlingConn = nil end
    if s then
        antiFlingConn = RS.Stepped:Connect(function()
            local char = LP.Character
            if not char then return end
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.RotVelocity = Vector3.zero
                    p.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end)
    end
end

-- ====== FOV Circle ======
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "null_fov"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 995
fovGui.Parent = (gethui and gethui()) or CoreGui

local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.fromOffset(CFG.AimFOV*2, CFG.AimFOV*2)
fovCircle.Position = UDim2.new(0.5, -CFG.AimFOV, 0.5, -CFG.AimFOV)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = CFG.ShowFOVCircle
fovCircle.Parent = fovGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1,0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = C.ac
fovStroke.Thickness = 1
fovStroke.Transparency = 0.3

local function UpdateFOVCircle()
    if fovCircle then
        fovCircle.Size = UDim2.fromOffset(CFG.AimFOV*2, CFG.AimFOV*2)
        fovCircle.Position = UDim2.new(0.5, -CFG.AimFOV, 0.5, -CFG.AimFOV)
        fovCircle.Visible = CFG.ShowFOVCircle
        fovStroke.Color = C.ac
    end
end

-- ====== ESP / SKELETON ======
local ef=Instance.new("Folder")ef.Name="null_ESP"ef.Parent=(gethui and gethui())or CoreGui
local ec={}
local espHighlights = {}
local skeletonDrawings = {}

local skeletonGui = Instance.new("ScreenGui")
skeletonGui.Name = "null_skeleton"
skeletonGui.ResetOnSpawn = false
skeletonGui.IgnoreGuiInset = true
skeletonGui.DisplayOrder = 998
skeletonGui.Parent = (gethui and gethui()) or CoreGui

local skeletonFolder = Instance.new("Folder")
skeletonFolder.Name = "Skeletons"
skeletonFolder.Parent = skeletonGui

local tracerGui = Instance.new("ScreenGui")
tracerGui.Name = "null_tracers"
tracerGui.ResetOnSpawn = false
tracerGui.IgnoreGuiInset = true
tracerGui.DisplayOrder = 996
tracerGui.Parent = (gethui and gethui()) or CoreGui

local tracerLines = {}
local tracerLastPos = {}

local function CE()
    for _,c in ipairs(ec)do pcall(function()c:Disconnect()end)end 
    ec={}
    espHighlights = {}
    for _,d in ipairs(ef:GetChildren())do d:Destroy()end 
    for _,dr in pairs(skeletonDrawings) do pcall(function() dr:Remove() end) end
    skeletonDrawings = {}
    if skeletonFolder then
        for _, ch in ipairs(skeletonFolder:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end
    end
    for pl, f in pairs(tracerLines) do
        if f then f:Destroy() end
    end
    tracerLines = {}
    tracerLastPos = {}
end

local function RefreshESPColors()
    for _, hl in ipairs(espHighlights) do
        if hl and hl.Parent then
            hl.FillColor = CFG.ESPColor
            hl.OutlineColor = CFG.ESPColor
        end
    end
end

local R15_CONNECTIONS = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
}
local R6_CONNECTIONS = {
    {"Head","Torso"},
    {"Torso","Left Arm"},{"Left Arm","Left Arm"},
    {"Torso","Right Arm"},{"Right Arm","Right Arm"},
    {"Torso","Left Leg"},{"Left Leg","Left Leg"},
    {"Torso","Right Leg"},{"Right Leg","Right Leg"}
}

local function AE(pl)
    if pl==LP then return end
    local function b(c)
        local hl = Instance.new("Highlight")
        hl.FillColor = CFG.ESPColor
        hl.OutlineColor = CFG.ESPColor
        hl.FillTransparency = 0.6
        hl.Parent = ef
        hl.Adornee = c
        table.insert(espHighlights, hl)

        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 100, 0, 50)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Parent = c:WaitForChild("Head", 3)

        local hpFrame = Instance.new("Frame")
        hpFrame.Size = UDim2.new(0, 50, 0, 6)
        hpFrame.Position = UDim2.new(0.5, -25, 0, 0)
        hpFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        hpFrame.Parent = bb

        local hpFill = Instance.new("Frame")
        hpFill.Size = UDim2.new(1, 0, 1, 0)
        hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        hpFill.Parent = hpFrame
        Instance.new("UICorner", hpFill).CornerRadius = UDim.new(0, 2)
        Instance.new("UICorner", hpFrame).CornerRadius = UDim.new(0, 2)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, 0, 0, 14)
        nameLbl.Position = UDim2.new(0, 0, 1, 2)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = pl.Name
        nameLbl.TextColor3 = CFG.ESPTextColor
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = 10
        nameLbl.TextStrokeTransparency = 0.5
        nameLbl.Parent = bb

        local hum = c:FindFirstChildOfClass("Humanoid")
        task.spawn(function()
            while hl.Parent and c.Parent and CFG.ESP do
                if hum then
                    local hpRatio = hum.Health / hum.MaxHealth
                    hpFill.Size = UDim2.new(hpRatio, 0, 1, 0)
                    hpFill.BackgroundColor3 = Color3.fromRGB(255 * (1 - hpRatio), 255 * hpRatio, 0)
                end
                task.wait(0.1)
            end
            hl:Destroy()
            if bb then bb:Destroy() end
        end)
    end
    if pl.Character then b(pl.Character)end
    table.insert(ec,pl.CharacterAdded:Connect(b))
end

local function SE(s)
    CFG.ESP=s CE()
    if s then
        for _,p in ipairs(Players:GetPlayers())do AE(p)end
        table.insert(ec,Players.PlayerAdded:Connect(AE))
    end
end

-- ====== SKELETON ESP ======
local function GetConnections(char)
    if char:FindFirstChild("UpperTorso") then
        return R15_CONNECTIONS
    elseif char:FindFirstChild("Torso") then
        return R6_CONNECTIONS
    end
    return nil
end

local function ClearSkeleton(pl)
    if skeletonDrawings[pl] then
        for _,d in pairs(skeletonDrawings[pl]) do pcall(function() d:Remove() end) end
        skeletonDrawings[pl] = nil
    end
end

local function DrawSkeleton(pl)
    if not CFG.SkeletonESP then return end
    local char = pl.Character
    if not char then return end
    local cam = WS.CurrentCamera
    if not cam then return end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then 
        ClearSkeleton(pl)
        return 
    end
    
    local connections = GetConnections(char)
    if not connections then
        ClearSkeleton(pl)
        return
    end
    
    local drawings = skeletonDrawings[pl] or {}
    
    for _, bone in ipairs(connections) do
        local p1 = char:FindFirstChild(bone[1])
        local p2 = char:FindFirstChild(bone[2])
        if p1 and p2 and p1 ~= p2 then
            local v1, on1 = cam:WorldToViewportPoint(p1.Position)
            local v2, on2 = cam:WorldToViewportPoint(p2.Position)
            local key = bone[1].."_"..bone[2]
            if on1 and on2 then
                local line = drawings[key]
                if not line or not line.Parent then
                    line = Instance.new("Frame")
                    line.BackgroundColor3 = CFG.ESPColor
                    line.BorderSizePixel = 0
                    line.AnchorPoint = Vector2.new(0.5, 0.5)
                    line.Parent = skeletonFolder
                    drawings[key] = line
                end
                local diff = Vector2.new(v2.X - v1.X, v2.Y - v1.Y)
                line.Position = UDim2.fromOffset((v1.X + v2.X)/2, (v1.Y + v2.Y)/2)
                line.Size = UDim2.fromOffset(diff.Magnitude, 1)
                line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
                line.Visible = true
                line.BackgroundColor3 = CFG.ESPColor
            else
                local line = drawings[key]
                if line then line.Visible = false end
            end
        end
    end
    skeletonDrawings[pl] = drawings
end

local skeletonConn
local function SetSkeletonESP(s)
    CFG.SkeletonESP = s
    if skeletonConn then skeletonConn:Disconnect() skeletonConn = nil end
    for _,d in pairs(skeletonDrawings) do 
        for _,l in pairs(d) do 
            pcall(function() l:Remove() end) 
        end 
    end
    skeletonDrawings = {}
    for _, ch in ipairs(skeletonFolder:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    if s then
        skeletonConn = RS.RenderStepped:Connect(function()
            if not CFG.SkeletonESP then return end
            for _,pl in ipairs(Players:GetPlayers()) do
                if pl ~= LP then
                    DrawSkeleton(pl)
                end
            end
            for pl, _ in pairs(skeletonDrawings) do
                if not pl.Character or not pl.Character:FindFirstChild("Humanoid") or pl.Character.Humanoid.Health <= 0 then
                    ClearSkeleton(pl)
                end
            end
        end)
    end
end

-- ====== TRACERS ======
local function GetTracerLine(pl)
    local f = tracerLines[pl]
    if f and f.Parent then return f end
    f = Instance.new("Frame")
    f.BackgroundColor3 = CFG.ESPColor
    f.BorderSizePixel = 0
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.ZIndex = 2
    f.Visible = false
    f.Parent = tracerGui
    tracerLines[pl] = f
    return f
end

local tracerConn
local function SetTracers(s)
    CFG.TracerAttack = s
    if tracerConn then tracerConn:Disconnect() tracerConn = nil end
    for pl, f in pairs(tracerLines) do
        if f then f:Destroy() end
    end
    tracerLines = {}
    tracerLastPos = {}
    for _, ch in ipairs(tracerGui:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    if not s then return end

    tracerConn = RS.RenderStepped:Connect(function()
        if not CFG.TracerAttack then return end
        local cam = WS.CurrentCamera
        local lpChar = LP.Character
        local myRoot = lpChar and lpChar:FindFirstChild("HumanoidRootPart")
        if not cam or not myRoot then return end

        for _,pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP and pl.Character then
                local root = pl.Character:FindFirstChild("HumanoidRootPart")
                local hum = pl.Character:FindFirstChildOfClass("Humanoid")
                local line = GetTracerLine(pl)
                if root and hum and hum.Health > 0 then
                    local v1, on1 = cam:WorldToViewportPoint(myRoot.Position)
                    local v2, on2 = cam:WorldToViewportPoint(root.Position)
                    if on1 and on2 then
                        local diff = Vector2.new(v2.X - v1.X, v2.Y - v1.Y)
                        line.Position = UDim2.fromOffset((v1.X + v2.X)/2, (v1.Y + v2.Y)/2)
                        line.Size = UDim2.fromOffset(diff.Magnitude, 1)
                        line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
                        line.BackgroundColor3 = CFG.ESPColor
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
        end
    end)
end

-- ====== Null User Tags ======
local nullTags = {}
local function RefreshNullTags()
    for pl, tag in pairs(nullTags) do
        if tag then tag:Destroy() end
    end
    nullTags = {}
    if not CFG.ShowNullTags then return end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and _G.NULL_USERS[pl] then
            local char = pl.Character
            if char and char:FindFirstChild("Head") then
                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 100, 0, 20)
                bb.StudsOffset = Vector3.new(0, 4, 0)
                bb.AlwaysOnTop = true
                bb.Parent = char.Head
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.fromScale(1,1)
                lbl.BackgroundTransparency = 1
                lbl.Text = "Null User"
                lbl.TextColor3 = Color3.fromRGB(255, 60, 60)
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 12
                lbl.TextStrokeTransparency = 0.5
                lbl.Parent = bb
                nullTags[pl] = bb
            end
        end
    end
end

_G.NULL_USERS[LP] = true
task.spawn(function()
    while task.wait(1) do
        RefreshNullTags()
    end
end)

-- ====== TELEPORT ======
local function TeleportToPlayer(plName)
    local target = Players:FindFirstChild(plName)
    if not target or not target.Character then return end
    local root = target.Character:FindFirstChild("HumanoidRootPart")
    local myChar = LP.Character
    if root and myChar then
        local myRoot = myChar:FindFirstChild("HumanoidRootPart")
        if myRoot then
            myRoot.CFrame = root.CFrame + Vector3.new(0, 3, 0)
        end
    end
end

local function TeleportToCoords(x, y, z)
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(x, y, z)
    end
end

local function GetPrediction(target)
    if not CFG.AimPrediction or CFG.AimPrediction <= 0 then return Vector3.zero end
    local hum = target:FindFirstChildOfClass("Humanoid")
    if not hum then return Vector3.zero end
    local root = target:FindFirstChild("HumanoidRootPart")
    if not root then return Vector3.zero end
    local vel = root.AssemblyLinearVelocity
    return vel * CFG.AimPrediction
end

local function GetBestTarget()
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local center = cam.ViewportSize / 2
    local best, bestDist = nil, CFG.AimFOV
    for _,pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = pl.Character:FindFirstChild(CFG.AimPart) or pl.Character:FindFirstChild("Head")
                if part then
                    local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < bestDist then
                            if CFG.AimVisibleOnly then
                                local rayParams = RaycastParams.new()
                                rayParams.FilterDescendantsInstances = {LP.Character}
                                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                                local result = WS:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rayParams)
                                if result and result.Instance and result.Instance:IsDescendantOf(pl.Character) then
                                    bestDist = dist
                                    best = part
                                end
                            else
                                bestDist = dist
                                best = part
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

-- ====== AIMBOT ======
local aimTarget
local RS_RenderStepped_aim
local function StartAimbot()
    if RS_RenderStepped_aim then RS_RenderStepped_aim:Disconnect() end
    RS_RenderStepped_aim = RS.RenderStepped:Connect(function()
        if CFG.AimMode and UIS:IsKeyDown(CFG.AimbotKey) then
            local cam = WS.CurrentCamera
            local target = GetBestTarget()
            if target then
                local current = cam.CFrame
                local goal = CFrame.lookAt(current.Position, target.Position + GetPrediction(target.Parent))
                cam.CFrame = current:Lerp(goal, CFG.AimSmooth)
            end
        end
    end)
end
StartAimbot()

-- ====== ЦВЕТА ======
local function UpdateAimbotColors()
    if fovStroke then fovStroke.Color = C.ac end
    for _, hl in ipairs(espHighlights) do
        if hl and hl.Parent then
            hl.FillColor = CFG.ESPColor
            hl.OutlineColor = CFG.ESPColor
        end
    end
    for _, d in pairs(skeletonDrawings) do
        for _, line in pairs(d) do
            if line and line.Parent then line.BackgroundColor3 = CFG.ESPColor end
        end
    end
    for _, f in pairs(tracerLines) do
        if f and f.Parent then f.BackgroundColor3 = CFG.ESPColor end
    end
end

local function CopyJobId() if setclipboard then setclipboard(game.JobId) end end
local function CopyPlaceId() if setclipboard then setclipboard(tostring(game.PlaceId)) end end

-- ======= ПАЛИТРА =======
local function OpenColorPicker(parentGui, startColor, onApply, titleText)
    local existing = parentGui:FindFirstChild("ColorPicker")
    if existing then existing:Destroy() end

    local pickerBlocker = Instance.new("TextButton")
    pickerBlocker.Size = UDim2.fromScale(1,1)
    pickerBlocker.BackgroundTransparency = 1
    pickerBlocker.Text = ""
    pickerBlocker.Modal = true
    pickerBlocker.ZIndex = 900
    pickerBlocker.Parent = parentGui

    local picker = Instance.new("Frame")
    picker.Name = "ColorPicker"
    picker.Size = UDim2.fromOffset(300, 310)
    picker.Position = UDim2.new(0.5, -150, 0.5, -155)
    picker.BackgroundColor3 = C.bg
    picker.BorderSizePixel = 0
    picker.Active = true
    picker.ZIndex = 999
    picker.Parent = parentGui
    Instance.new("UICorner", picker).CornerRadius = UDim.new(0, 10)
    local ps = Instance.new("UIStroke", picker); ps.Color = C.ac; ps.Thickness = 1

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = titleText or "Color Picker"
    title.TextColor3 = C.tx
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = picker

    local pickerDragging, pickerDragStart, pickerStartPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            pickerDragging = true
            pickerDragStart = input.Position
            pickerStartPos = picker.Position
            _G.LEMON_UI_DRAGGING = true
        end
    end)
    title.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            pickerDragging = false
            _G.LEMON_UI_DRAGGING = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if pickerDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - pickerDragStart
            picker.Position = UDim2.new(
                pickerStartPos.X.Scale, pickerStartPos.X.Offset + delta.X,
                pickerStartPos.Y.Scale, pickerStartPos.Y.Offset + delta.Y
            )
        end
    end)

    local svFrame = Instance.new("Frame")
    svFrame.Size = UDim2.fromOffset(260, 140)
    svFrame.Position = UDim2.fromOffset(20, 35)
    svFrame.BackgroundColor3 = Color3.fromHSV(0, 1, 1)
    svFrame.BorderSizePixel = 0
    svFrame.ZIndex = 999
    svFrame.Parent = picker
    Instance.new("UICorner", svFrame).CornerRadius = UDim.new(0, 6)

    local svWhite = Instance.new("Frame")
    svWhite.Size = UDim2.fromScale(1,1)
    svWhite.BackgroundColor3 = Color3.new(1,1,1)
    svWhite.BorderSizePixel = 0
    svWhite.ZIndex = 1000
    svWhite.Parent = svFrame
    Instance.new("UICorner", svWhite).CornerRadius = UDim.new(0, 6)
    local gwGrad = Instance.new("UIGradient")
    gwGrad.Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1))
    gwGrad.Transparency = NumberSequence.new(0, 1)
    gwGrad.Parent = svWhite

    local svBlack = Instance.new("Frame")
    svBlack.Size = UDim2.fromScale(1,1)
    svBlack.BackgroundColor3 = Color3.new(0,0,0)
    svBlack.BorderSizePixel = 0
    svBlack.ZIndex = 1001
    svBlack.Parent = svFrame
    Instance.new("UICorner", svBlack).CornerRadius = UDim.new(0, 6)
    local gbGrad = Instance.new("UIGradient")
    gbGrad.Color = ColorSequence.new(Color3.new(0,0,0), Color3.new(0,0,0))
    gbGrad.Transparency = NumberSequence.new(1, 0)
    gbGrad.Rotation = 90
    gbGrad.Parent = svBlack

    local svCursor = Instance.new("Frame")
    svCursor.Size = UDim2.fromOffset(12, 12)
    svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    svCursor.BackgroundTransparency = 1
    svCursor.ZIndex = 1002
    svCursor.Parent = svFrame
    local stroke = Instance.new("UIStroke", svCursor)
    stroke.Color = Color3.new(1,1,1)
    stroke.Thickness = 2
    Instance.new("UICorner", svCursor).CornerRadius = UDim.new(1, 0)

    local hueBar = Instance.new("Frame")
    hueBar.Size = UDim2.fromOffset(260, 14)
    hueBar.Position = UDim2.fromOffset(20, 185)
    hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
    hueBar.BorderSizePixel = 0
    hueBar.ZIndex = 999
    hueBar.Parent = picker
    Instance.new("UICorner", hueBar).CornerRadius = UDim.new(1, 0)

    local hueGrad = Instance.new("UIGradient")
    hueGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(1, 0, 0)),
        ColorSequenceKeypoint.new(0.16, Color3.new(1, 1, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.new(0, 1, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.new(0, 1, 1)),
        ColorSequenceKeypoint.new(0.66, Color3.new(0, 0, 1)),
        ColorSequenceKeypoint.new(0.83, Color3.new(1, 0, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(1, 0, 0))
    })
    hueGrad.Parent = hueBar

    local hueCursor = Instance.new("Frame")
    hueCursor.Size = UDim2.fromOffset(8, 20)
    hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    hueCursor.Position = UDim2.new(0, 0, 0.5, 0)
    hueCursor.BackgroundTransparency = 1
    hueCursor.ZIndex = 1000
    hueCursor.Parent = hueBar
    local hueStroke = Instance.new("UIStroke", hueCursor)
    hueStroke.Color = Color3.new(1,1,1)
    hueStroke.Thickness = 2
    Instance.new("UICorner", hueCursor).CornerRadius = UDim.new(1, 0)

    local hexBox = Instance.new("TextBox")
    hexBox.Size = UDim2.fromOffset(260, 28)
    hexBox.Position = UDim2.fromOffset(20, 210)
    hexBox.BackgroundColor3 = C.p2
    hexBox.Text = string.format("#%02X%02X%02X", startColor.R*255, startColor.G*255, startColor.B*255)
    hexBox.TextColor3 = C.tx
    hexBox.Font = Enum.Font.Code
    hexBox.TextSize = 14
    hexBox.ZIndex = 999
    hexBox.Parent = picker
    Instance.new("UICorner", hexBox).CornerRadius = UDim.new(0, 4)

    local preview = Instance.new("Frame")
    preview.Size = UDim2.fromOffset(260, 30)
    preview.Position = UDim2.fromOffset(20, 248)
    preview.BackgroundColor3 = startColor
    preview.BorderSizePixel = 0
    preview.ZIndex = 999
    preview.Parent = picker
    Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 4)

    local h, s, v = Color3.toHSV(startColor)
    svCursor.Position = UDim2.fromScale(s, 1-v)
    hueCursor.Position = UDim2.new(h, 0, 0.5, 0)

    local function updateColor(fromHex)
        if fromHex then
            local r, g, b = string.match(hexBox.Text, "^#?(%x%x)(%x%x)(%x%x)$")
            if r then
                local c = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
                h, s, v = Color3.toHSV(c)
                svCursor.Position = UDim2.fromScale(s, 1-v)
                hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
            end
        end
        local c = Color3.fromHSV(h, s, v)
        svFrame.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        preview.BackgroundColor3 = c
        hexBox.Text = string.format("#%02X%02X%02X", c.R*255, c.G*255, c.B*255)
        if onApply then onApply(c, 1) end
    end

    local draggingSV, draggingHue
    local changeConn, endConn

    local function startListeners()
        if changeConn then changeConn:Disconnect() end
        if endConn then endConn:Disconnect() end
        changeConn = UIS.InputChanged:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            if draggingSV then
                local relX = math.clamp((input.Position.X - svFrame.AbsolutePosition.X) / svFrame.AbsoluteSize.X, 0, 1)
                local relY = math.clamp((input.Position.Y - svFrame.AbsolutePosition.Y) / svFrame.AbsoluteSize.Y, 0, 1)
                s = relX
                v = 1 - relY
                svCursor.Position = UDim2.fromScale(relX, relY)
                updateColor()
            end
            if draggingHue then
                local relX = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
                h = relX
                hueCursor.Position = UDim2.new(relX, 0, 0.5, 0)
                updateColor()
            end
        end)
        endConn = UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                draggingSV = false
                draggingHue = false
                _G.LEMON_UI_DRAGGING = false
                if changeConn then changeConn:Disconnect() changeConn = nil end
                if endConn then endConn:Disconnect() endConn = nil end
            end
        end)
    end

    svFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSV = true
            _G.LEMON_UI_DRAGGING = true
            local relX = math.clamp((input.Position.X - svFrame.AbsolutePosition.X) / svFrame.AbsoluteSize.X, 0, 1)
            local relY = math.clamp((input.Position.Y - svFrame.AbsolutePosition.Y) / svFrame.AbsoluteSize.Y, 0, 1)
            s = relX
            v = 1 - relY
            svCursor.Position = UDim2.fromScale(relX, relY)
            updateColor()
            startListeners()
        end
    end)

    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingHue = true
            _G.LEMON_UI_DRAGGING = true
            local relX = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
            h = relX
            hueCursor.Position = UDim2.new(relX, 0, 0.5, 0)
            updateColor()
            startListeners()
        end
    end)

    hexBox.FocusLost:Connect(function()
        updateColor(true)
    end)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -32, 0, 2)
    closeBtn.BackgroundColor3 = C.b
    closeBtn.Text = "×"
    closeBtn.TextColor3 = C.tx
    closeBtn.ZIndex = 1000
    closeBtn.Parent = picker
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
    closeBtn.MouseButton1Click:Connect(function()
        PlayClick()
        picker:Destroy()
        pickerBlocker:Destroy()
        _G.LEMON_UI_DRAGGING = false
        if changeConn then changeConn:Disconnect() changeConn = nil end
        if endConn then endConn:Disconnect() endConn = nil end
    end)

    updateColor()
end

-- ====== HUB ======
local HUB = nil
HUB = function()
    local old=CoreGui:FindFirstChild("null") if old then old:Destroy() end
    UIElements = {}
    local g=Instance.new("ScreenGui")
    g.Name="null" g.ResetOnSpawn=false
    g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    g.Parent=(gethui and gethui())or CoreGui

    local savedX, savedY = LoadHubPos()

    local m=Instance.new("Frame")
    m.Size=UDim2.fromOffset(0,0)
    if savedX and savedY then
        m.Position=UDim2.new(0.5, savedX, 0.5, savedY)
    else
        m.Position=UDim2.new(0.5,-320,0.5,-210)
    end
    m.BackgroundColor3=C.bg m.BorderSizePixel=0 m.Active=true 
    m.Draggable = false
    m.Parent=g
    reg(m, "BackgroundColor3", "bg")
    local mc=Instance.new("UICorner",m) mc.CornerRadius=UDim.new(0,10)
    local ms=Instance.new("UIStroke",m) ms.Color=C.ac ms.Thickness=1 ms.Transparency=0.4
    reg(ms, "Color", "ac")

    TS:Create(m, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size=UDim2.fromOffset(640,420)}):Play()

    local hd=Instance.new("Frame")
    hd.Size=UDim2.new(1,0,0,40) hd.BackgroundColor3=C.p2 hd.BorderSizePixel=0 hd.Parent=m
    reg(hd, "BackgroundColor3", "p2")
    local hdc=Instance.new("UICorner",hd) hdc.CornerRadius=UDim.new(0,10)
    local hdt=Instance.new("TextLabel")
    hdt.Size=UDim2.new(1,-120,1,0) hdt.Position=UDim2.fromOffset(16,0)
    hdt.BackgroundTransparency=1 hdt.Text="null  •  hub"
    hdt.TextColor3=C.ac2 hdt.TextXAlignment=Enum.TextXAlignment.Left
    reg(hdt, "TextColor3", "ac2")
    hdt.Font=Enum.Font.GothamBold hdt.TextSize=16 hdt.Parent=hd

    local dragging, dragStart, startPos
    local isDraggingUI = false

    hd.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = m.Position
        end
    end)
    hd.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            SaveHubPos(m.Position.X.Offset, m.Position.Y.Offset)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement 
           and not isDraggingUI 
           and not _G.LEMON_UI_DRAGGING 
           and not g:FindFirstChild("ColorPicker") then
            local delta = input.Position - dragStart
            m.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local function hbtn(t,xoff)
        local b=Instance.new("TextButton")
        b.Size=UDim2.fromOffset(26,26) b.Position=UDim2.new(1,xoff,0,7)
        b.BackgroundColor3=C.b b.Text=t b.TextColor3=C.tx
        b.Font=Enum.Font.GothamBold b.TextSize=16 b.AutoButtonColor=false b.Parent=hd
        reg(b, "BackgroundColor3", "b")
        reg(b, "TextColor3", "tx")
        local bc=Instance.new("UICorner",b) bc.CornerRadius=UDim.new(0,5)
        local stroke = Instance.new("UIStroke", b)
        stroke.Color = C.ac2
        stroke.Thickness = 2
        stroke.Transparency = 1

        b.MouseEnter:Connect(function()
            TS:Create(b,TweenInfo.new(0.2),{BackgroundColor3=C.bh,Size=UDim2.fromOffset(30,30),Position=UDim2.new(1,xoff-2,0,5)}):Play()
            TS:Create(stroke,TweenInfo.new(0.2),{Transparency=0}):Play()
        end)
        b.MouseLeave:Connect(function()
            TS:Create(b,TweenInfo.new(0.2),{BackgroundColor3=C.b,Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,xoff,0,7)}):Play()
            TS:Create(stroke,TweenInfo.new(0.2),{Transparency=1}):Play()
        end)
        b.MouseButton1Click:Connect(function() PlayClick() end)
        return b
    end
    local btnHide=hbtn("–",-66)
    local btnClose=hbtn("×",-34)

    local side=Instance.new("Frame")
    side.Size=UDim2.new(0,150,1,-50) side.Position=UDim2.fromOffset(8,48)
    side.BackgroundColor3=C.side side.BackgroundTransparency = 0.3
    side.BorderSizePixel=0 side.Parent=m
    side.Active = true
    reg(side, "BackgroundColor3", "side")
    local sc=Instance.new("UICorner",side) sc.CornerRadius=UDim.new(0,8)

    local sideList=Instance.new("UIListLayout")
    sideList.Padding=UDim.new(0,4) sideList.SortOrder=Enum.SortOrder.LayoutOrder sideList.Parent=side
    local spad=Instance.new("UIPadding",side)
    spad.PaddingTop=UDim.new(0,8) spad.PaddingLeft=UDim.new(0,8)
    spad.PaddingRight=UDim.new(0,8)

    local content=Instance.new("Frame")
    content.Size=UDim2.new(1,-166,1,-50) content.Position=UDim2.fromOffset(158,48)
    content.BackgroundColor3=C.p1 content.BackgroundTransparency = 0.3
    content.BorderSizePixel=0 content.Parent=m
    content.Active = true
    reg(content, "BackgroundColor3", "p1")
    local cnc=Instance.new("UICorner",content) cnc.CornerRadius=UDim.new(0,8)

    local pages,tabBtns={},{} 
    local TAB_NAMES={"Main","Visuals","Aimbot","Teleport","Settings","Appearance"}
    -- ВСЕГДА ДОБАВЛЯЕМ ВКЛАДКУ OWNER (Имитация админа)
    table.insert(TAB_NAMES, "Owner")

    local function activate(name)
        for n,p in pairs(pages) do p.Visible=(n==name) end
        for _,b in ipairs(tabBtns) do
            local on=(b:GetAttribute("tab")==name)
            if on then
                TS:Create(b,TweenInfo.new(0.2),{
                    BackgroundColor3=C.sideAc,
                    BackgroundTransparency=0.4,
                    TextColor3=C.tx
                }):Play()
                if b:FindFirstChild("Indicator") then
                    TS:Create(b.Indicator, TweenInfo.new(0.2), {Size=UDim2.new(0,3,0,20)}):Play()
                end
            else
                TS:Create(b,TweenInfo.new(0.2),{
                    BackgroundColor3=C.b,
                    BackgroundTransparency=0.7,
                    TextColor3=C.txDim
                }):Play()
                if b:FindFirstChild("Indicator") then
                    TS:Create(b.Indicator, TweenInfo.new(0.2), {Size=UDim2.new(0,0,0,20)}):Play()
                end
            end
        end
    end

    for i,name in ipairs(TAB_NAMES) do
        local f=Instance.new("ScrollingFrame")
        f.Size=UDim2.fromScale(1,1) f.BackgroundTransparency=1 f.BorderSizePixel=0
        f.ScrollBarThickness=3 f.ScrollBarImageColor3=C.ac
        f.AutomaticCanvasSize=Enum.AutomaticSize.Y f.CanvasSize=UDim2.new()
        f.Visible=false f.Parent=content
        local ly=Instance.new("UIListLayout")
        ly.Padding=UDim.new(0,5) ly.SortOrder=Enum.SortOrder.LayoutOrder ly.Parent=f
        local pd=Instance.new("UIPadding")
        pd.PaddingTop=UDim.new(0,8) pd.PaddingBottom=UDim.new(0,8)
        pd.PaddingLeft=UDim.new(0,8) pd.PaddingRight=UDim.new(0,8) pd.Parent=f
        pages[name]=f

        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,0,0,36)
        b.BackgroundColor3=C.b
        b.BackgroundTransparency=0.7
        b.Text="  "..name
        b.TextColor3=C.txDim
        b.TextXAlignment=Enum.TextXAlignment.Left
        b.Font=Enum.Font.GothamBold
        b.TextSize=14
        b.AutoButtonColor=false
        b:SetAttribute("tab",name) 
        b.Parent=side

        local bc=Instance.new("UICorner",b) 
        bc.CornerRadius=UDim.new(0,8)

        local stroke = Instance.new("UIStroke", b)
        stroke.Color = C.ac2
        stroke.Thickness = 1.5
        stroke.Transparency = 1

        local indicator = Instance.new("Frame")
        indicator.Name = "Indicator"
        indicator.Size = UDim2.new(0,0,0,20)
        indicator.Position = UDim2.new(0,-4,0.5,-10)
        indicator.BackgroundColor3 = C.ac
        indicator.BorderSizePixel = 0
        indicator.Parent = b
        Instance.new("UICorner", indicator).CornerRadius = UDim.new(1,0)

        reg(b, "BackgroundColor3", "b")
        reg(b, "TextColor3", "txDim")
        reg(indicator, "BackgroundColor3", "ac")

        b.MouseEnter:Connect(function()
            if b:GetAttribute("tab") ~= "Main" then
                TS:Create(b,TweenInfo.new(0.15),{BackgroundColor3=C.bh, BackgroundTransparency=0.5}):Play()
            end
            TS:Create(stroke,TweenInfo.new(0.15),{Transparency=0.8}):Play()
        end)
        b.MouseLeave:Connect(function()
            if b:GetAttribute("tab") ~= "Main" then
                TS:Create(b,TweenInfo.new(0.15),{BackgroundColor3=C.b, BackgroundTransparency=0.7}):Play()
            end
            TS:Create(stroke,TweenInfo.new(0.15),{Transparency=1}):Play()
        end)

        table.insert(tabBtns,b)
        b.MouseButton1Click:Connect(function() PlayClick() activate(name) end)
    end

    local function SectionHeader(parent,text)
        local h=Instance.new("Frame")
        h.Size=UDim2.new(1,0,0,24) h.BackgroundTransparency=1 h.Parent=parent
        local dot=Instance.new("Frame")
        dot.Size=UDim2.fromOffset(3,14) dot.Position=UDim2.fromOffset(0,5)
        dot.BackgroundColor3=C.ac dot.BorderSizePixel=0 dot.Parent=h
        reg(dot, "BackgroundColor3", "ac")
        local c=Instance.new("UICorner",dot) c.CornerRadius=UDim.new(1,0)
        local t=Instance.new("TextLabel")
        t.Size=UDim2.new(1,-12,1,0) t.Position=UDim2.fromOffset(10,0)
        t.BackgroundTransparency=1 t.Text=text t.TextColor3=C.tx
        reg(t, "TextColor3", "tx")
        t.TextXAlignment=Enum.TextXAlignment.Left t.Font=Enum.Font.GothamBold t.TextSize=13 t.Parent=h
        return h
    end

    local function Row(parent,label,control)
        local r=Instance.new("Frame")
        r.Size=UDim2.new(1,0,0,34) r.BackgroundColor3=C.p2 r.BorderSizePixel=0 r.Parent=parent
        reg(r, "BackgroundColor3", "p2")
        local rc=Instance.new("UICorner",r) rc.CornerRadius=UDim.new(0,6)
        local l=Instance.new("TextLabel")
        l.Size=UDim2.new(1,-120,1,0) l.Position=UDim2.fromOffset(10,0)
        l.BackgroundTransparency=1 l.Text=label l.TextColor3=C.tx
        reg(l, "TextColor3", "tx")
        l.TextXAlignment=Enum.TextXAlignment.Left l.Font=Enum.Font.GothamMedium l.TextSize=12 l.Parent=r
        if control then
            control.Position=UDim2.new(1,-100,0.5,-10)
            control.Parent=r
        end
        return r
    end

    local function Toggle(parent,label,default,cb)
        local state=default
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.fromOffset(40,20)
        btn.BackgroundColor3=state and C.ac or C.b
        btn.Text="" btn.AutoButtonColor=false
        local bc=Instance.new("UICorner",btn) bc.CornerRadius=UDim.new(1,0)
        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = C.ac2
        stroke.Thickness = 1
        stroke.Transparency = 0.5
        local knob=Instance.new("Frame")
        knob.Size=UDim2.fromOffset(16,16)
        knob.Position=UDim2.new(state and 1 or 0, state and -18 or 2, 0.5, -8)
        knob.BackgroundColor3=C.tx knob.BorderSizePixel=0 knob.Parent=btn
        local kc=Instance.new("UICorner",knob) kc.CornerRadius=UDim.new(1,0)
        Row(parent,label,btn)

        local function setState(newState)
            state = newState
            btn.BackgroundColor3 = state and C.ac or C.b
            knob.Position = UDim2.new(state and 1 or 0, state and -18 or 2, 0.5, -8)
        end

        table.insert(UIElements, {el=btn, prop="__toggle__", key="", state=function() return state end, knob=knob, label=label})

        btn.MouseButton1Click:Connect(function()
            PlayClick()
            setState(not state)
            pcall(cb,state)
        end)
        return btn, function() return state end, setState
    end

    local function Slider(parent,label,mn,mx,df,cb)
        local h=Instance.new("Frame")
        h.Size=UDim2.new(1,0,0,46) h.BackgroundColor3=C.p2 h.BorderSizePixel=0 h.Parent=parent
        reg(h, "BackgroundColor3", "p2")
        local hc=Instance.new("UICorner",h) hc.CornerRadius=UDim.new(0,6)
        local hstroke = Instance.new("UIStroke", h)
        hstroke.Color = C.ac2
        hstroke.Thickness = 1
        hstroke.Transparency = 0.7
        local lb=Instance.new("TextLabel")
        lb.Size=UDim2.new(1,-16,0,18) lb.Position=UDim2.fromOffset(10,4)
        lb.BackgroundTransparency=1 lb.Text=label..": "..df
        lb.TextColor3=C.tx lb.TextXAlignment=Enum.TextXAlignment.Left
        reg(lb, "TextColor3", "tx")
        lb.Font=Enum.Font.GothamMedium lb.TextSize=12 lb.Parent=h
        local track=Instance.new("Frame")
        track.Size=UDim2.new(1,-20,0,4) track.Position=UDim2.new(0,10,1,-16)
        track.BackgroundColor3=C.bg track.BorderSizePixel=0 track.Parent=h
        reg(track, "BackgroundColor3", "bg")
        local tc=Instance.new("UICorner",track) tc.CornerRadius=UDim.new(1,0)
        local fill=Instance.new("Frame")
        fill.Size=UDim2.new((df-mn)/(mx-mn),0,1,0)
        fill.BackgroundColor3=C.ac fill.BorderSizePixel=0 fill.Parent=track
        reg(fill, "BackgroundColor3", "ac")
        local fc=Instance.new("UICorner",fill) fc.CornerRadius=UDim.new(1,0)
        local knob=Instance.new("Frame")
        knob.Size=UDim2.fromOffset(12,12)
        knob.Position=UDim2.new((df-mn)/(mx-mn),-6,0.5,-6)
        knob.BackgroundColor3=C.ac2 knob.BorderSizePixel=0 knob.Parent=track
        reg(knob, "BackgroundColor3", "ac2")
        local kc=Instance.new("UICorner",knob) kc.CornerRadius=UDim.new(1,0)

        local function setValue(v)
            local r = math.clamp((v-mn)/(mx-mn), 0, 1)
            fill.Size = UDim2.new(r,0,1,0)
            knob.Position = UDim2.new(r,-6,0.5,-6)
            lb.Text=label..": "..v
        end

        local dragging=false
        local function update(x)
            local r=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
            local v=math.floor(mn+(mx-mn)*r+0.5)
            setValue(v)
            pcall(cb,v)
        end

        track.InputBegan:Connect(function(i) 
            if i.UserInputType==Enum.UserInputType.MouseButton1 then 
                dragging=true 
                isDraggingUI = true
                update(i.Position.X) 
            end 
        end)

        UIS.InputChanged:Connect(function(i) 
            if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then 
                update(i.Position.X) 
            end 
        end)

        UIS.InputEnded:Connect(function(i) 
            if i.UserInputType==Enum.UserInputType.MouseButton1 then 
                if dragging then PlayClick() end
                dragging=false 
                task.wait(0.05)
                isDraggingUI = false
            end 
        end)
        return h, setValue
    end

    local function Button(parent, label, cb)
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,0,0,34)
        b.BackgroundColor3=C.b
        b.BorderSizePixel=0
        b.AutoButtonColor=false
        b.Text=""
        b.BackgroundTransparency=0.3
        b.Parent=parent
        reg(b, "BackgroundColor3", "b")

        local corner = Instance.new("UICorner", b)
        corner.CornerRadius = UDim.new(1, 0)

        local stroke = Instance.new("UIStroke", b)
        stroke.Color = C.ac2
        stroke.Thickness = 1
        stroke.Transparency = 0.5

        local textLbl = Instance.new("TextLabel")
        textLbl.Size = UDim2.new(1, -20, 1, 0)
        textLbl.Position = UDim2.new(0, 10, 0, 0)
        textLbl.BackgroundTransparency = 1
        textLbl.Text = label
        textLbl.TextColor3 = C.tx
        textLbl.Font = Enum.Font.GothamBold
        textLbl.TextSize = 13
        textLbl.TextXAlignment = Enum.TextXAlignment.Left
        textLbl.Parent = b
        reg(textLbl, "TextColor3", "tx")

        b.MouseEnter:Connect(function()
            TS:Create(b, TweenInfo.new(0.15), {BackgroundTransparency = 0.1}):Play()
            TS:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.2}):Play()
        end)
        b.MouseLeave:Connect(function()
            TS:Create(b, TweenInfo.new(0.15), {BackgroundTransparency = 0.3}):Play()
            TS:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.5}):Play()
        end)
        b.MouseButton1Click:Connect(function() PlayClick() pcall(cb) end)
        return b, textLbl
    end

    local function ReapplyAllColors()
        for _, item in ipairs(UIElements) do
            if item.el and item.el.Parent then
                if item.prop == "__toggle__" then
                    local st = item.state and item.state() or false
                    pcall(function()
                        item.el.BackgroundColor3 = st and C.ac or C.b
                        if item.knob then item.knob.BackgroundColor3 = C.tx end
                    end)
                else
                    pcall(function()
                        item.el[item.prop] = C[item.key]
                    end)
                end
            end
        end
        pcall(function()
            m.BackgroundColor3 = C.bg
            hd.BackgroundColor3 = C.p2
            side.BackgroundColor3 = C.side
            content.BackgroundColor3 = C.p1
            if ms then ms.Color = C.ac end
        end)
        UpdateAimbotColors()
        UpdateFOVCircle()
    end

    local setFly, setNoclip, setInfJump2, setAntiFling2, setFB, setESP, setAim, setWall, setFOVC
    local setFlySpeed, setWalkSpeed, setJumpPower, setFOV, setSmooth, setPred
    local aimPartLbl, bindLbl, nullTagsLbl

    local function ApplyConfigToUI()
        local wantNoclip = CFG.Noclip
        local wantFly = CFG.Fly
        local wantInfJump = CFG.InfiniteJump
        local wantAntiFling = CFG.AntiFling
        local wantFullbright = CFG.Fullbright
        local wantESP = CFG.ESP
        local wantSkeleton = CFG.SkeletonESP
        local wantTracers = CFG.TracerAttack

        SN(false)
        SF(false)
        SetInfJump(false)
        SetAntiFling(false)
        SFL(false)
        SE(false)
        SetTracers(false)
        SetSkeletonESP(false)

        SN(wantNoclip)
        SF(wantFly)
        SetInfJump(wantInfJump)
        SetAntiFling(wantAntiFling)
        SFL(wantFullbright)
        SE(wantESP)
        SetSkeletonESP(wantSkeleton)
        SetTracers(wantTracers)

        setFly(wantFly)
        setNoclip(wantNoclip)
        setInfJump2(wantInfJump)
        setAntiFling2(wantAntiFling)
        setFB(wantFullbright)
        setESP(wantESP)
        setAim(CFG.AimMode)
        setWall(CFG.AimVisibleOnly)
        setFOVC(CFG.ShowFOVCircle)
        setFlySpeed(CFG.FlySpeed)
        setWalkSpeed(CFG.WalkSpeed)
        setJumpPower(CFG.JumpPower)
        setFOV(CFG.AimFOV)
        setSmooth(math.floor(CFG.AimSmooth*100))
        setPred(math.floor(CFG.AimPrediction*100))

        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = CFG.WalkSpeed
            hum.JumpPower = CFG.JumpPower
        end

        aimPartLbl.Text = "Aim Part: "..(CFG.AimPart == "Head" and "HEAD" or "TORSO")
        bindLbl.Text = "Keybind: ["..CFG.AimbotKey.Name.."]"

        ReapplyAllColors()
    end

    -- ===== MAIN =====
    local pMain=pages["Main"]
    SectionHeader(pMain,"Movement")
    local flyToggle, getFly, setFlyFn = Toggle(pMain,"Fly (F)",CFG.Fly,function(s) SF(s) end)
    local noclipToggle, getNoclip, setNoclipFn = Toggle(pMain,"Noclip (N)",CFG.Noclip,function(s) SN(s) end)
    local infJumpToggle, getInfJump, setInfJumpFn = Toggle(pMain,"Infinite Jump",CFG.InfiniteJump,SetInfJump)
    local antiFlingToggle, getAntiFling, setAntiFlingFn = Toggle(pMain,"Anti-Fling",CFG.AntiFling,SetAntiFling)
    local flySpeedSlider, setFlySpeedFn = Slider(pMain,"Fly Speed",10,300,CFG.FlySpeed,function(v)CFG.FlySpeed=v end)
    local walkSpeedSlider, setWalkSpeedFn = Slider(pMain,"Walk Speed",8,300,CFG.WalkSpeed,SW)
    local jumpPowerSlider, setJumpPowerFn = Slider(pMain,"Jump Power",20,300,CFG.JumpPower,SJ)

    setFly = setFlyFn
    setNoclip = setNoclipFn
    setInfJump2 = setInfJumpFn
    setAntiFling2 = setAntiFlingFn
    setFlySpeed = setFlySpeedFn
    setWalkSpeed = setWalkSpeedFn
    setJumpPower = setJumpPowerFn

    -- ===== VISUALS =====
    local pVis=pages["Visuals"]
    SectionHeader(pVis,"Visual")
    local fbToggle, getFB, setFBFn = Toggle(pVis,"Fullbright",CFG.Fullbright,SFL)
    local espToggle, getESP, setESPFn = Toggle(pVis,"ESP (HP)",CFG.ESP,SE)
    local skelToggle, getSkel, setSkelFn = Toggle(pVis,"Skeleton ESP",CFG.SkeletonESP,SetSkeletonESP)
    setFB = setFBFn
    setESP = setESPFn

    SectionHeader(pVis,"Tracers")
    local tracerAttackToggle, getTracerA, setTracerAFn = Toggle(pVis,"Tracers",CFG.TracerAttack,function(s)
        SetTracers(s)
    end)

    SectionHeader(pVis,"FOV")
    local fovVisualSlider, setFOVVisualFn = Slider(pVis,"FOV (Visual)",50,360,CFG.AimFOV,function(v)
        CFG.AimFOV = v
        UpdateFOVCircle()
    end)

    local showFOVToggle, getShowFOV, setShowFOVFn = Toggle(pVis,"Show FOV Circle",CFG.ShowFOVCircle,function(s)
        CFG.ShowFOVCircle = s
        UpdateFOVCircle()
    end)

    SectionHeader(pVis, "ESP Color")
    local colorFrame = Instance.new("Frame")
    colorFrame.Size = UDim2.new(1, 0, 0, 34)
    colorFrame.BackgroundColor3 = C.p2
    colorFrame.Parent = pVis
    reg(colorFrame, "BackgroundColor3", "p2")
    Instance.new("UICorner", colorFrame).CornerRadius = UDim.new(0, 6)

    local colors = {
        {Color3.fromRGB(255, 60, 60), "Red"},
        {Color3.fromRGB(60, 160, 255), "Blue"},
        {Color3.fromRGB(60, 255, 60), "Green"},
        {Color3.fromRGB(255, 255, 60), "Yellow"},
        {Color3.fromRGB(200, 60, 255), "Purple"}
    }
    for i, cData in ipairs(colors) do
        local colBtn = Instance.new("TextButton")
        colBtn.Size = UDim2.new(0.15, -4, 1, -6)
        colBtn.Position = UDim2.new((i - 1) * 0.16, 2, 0, 3)
        colBtn.BackgroundColor3 = cData[1]
        colBtn.Text = ""
        colBtn.Parent = colorFrame
        Instance.new("UICorner", colBtn).CornerRadius = UDim.new(0, 4)
        colBtn.MouseButton1Click:Connect(function()
            PlayClick()
            CFG.ESPColor = cData[1]
            RefreshESPColors()
            CE()
            if CFG.ESP then SE(true) end
            SetSkeletonESP(CFG.SkeletonESP)
            SetTracers(CFG.TracerAttack)
            ReapplyAllColors()
        end)
    end

    local pickerBtn = Instance.new("TextButton")
    pickerBtn.Size = UDim2.new(0.15, -4, 1, -6)
    pickerBtn.Position = UDim2.new(0.8, 2, 0, 3)
    pickerBtn.BackgroundColor3 = CFG.ESPColor
    pickerBtn.Text = "+"
    pickerBtn.TextColor3 = Color3.new(1,1,1)
    pickerBtn.Font = Enum.Font.GothamBold
    pickerBtn.TextSize = 16
    pickerBtn.Parent = colorFrame
    Instance.new("UICorner", pickerBtn).CornerRadius = UDim.new(0, 4)

    pickerBtn.MouseButton1Click:Connect(function()
        PlayClick()
        OpenColorPicker(g, CFG.ESPColor, function(newColor, brightness)
            CFG.ESPColor = newColor
            pickerBtn.BackgroundColor3 = CFG.ESPColor
            RefreshESPColors()
            CE()
            if CFG.ESP then SE(true) end
            SetSkeletonESP(CFG.SkeletonESP)
            SetTracers(CFG.TracerAttack)
            ReapplyAllColors()
        end, "ESP Color")
    end)

    -- ===== AIMBOT =====
    local pAim=pages["Aimbot"]
    SectionHeader(pAim,"Aimbot")
    local aimToggle, getAim, setAimFn = Toggle(pAim,"Enable Aimbot",CFG.AimMode,function(s) CFG.AimMode = s end)
    setAim = setAimFn

    local bindCapturing = false
    local bindConn = nil
    local bindBtn
    bindBtn, bindLbl = Button(pAim, "Keybind: ["..CFG.AimbotKey.Name.."]", function()
        if bindCapturing then
            bindCapturing = false
            if bindConn then bindConn:Disconnect() bindConn = nil end
            bindLbl.Text = "Keybind: ["..CFG.AimbotKey.Name.."]"
            return
        end
        bindCapturing = true
        bindLbl.Text = "Press a key... (Esc)"
        if bindConn then bindConn:Disconnect() end
        bindConn = UIS.InputBegan:Connect(function(i, gp)
            if not bindCapturing then return end
            if gp then return end
            if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if i.KeyCode == Enum.KeyCode.Unknown then return end

            if i.KeyCode == Enum.KeyCode.Escape then
                bindCapturing = false
                bindLbl.Text = "Keybind: ["..CFG.AimbotKey.Name.."]"
                bindConn:Disconnect() bindConn = nil
                return
            end

            CFG.AimbotKey = i.KeyCode
            SaveBind(i.KeyCode)
            bindLbl.Text = "Keybind: ["..i.KeyCode.Name.."]"
            bindCapturing = false
            bindConn:Disconnect() bindConn = nil
        end)
    end)

    local fovSlider, setFOVFn = Slider(pAim,"FOV (Aim)",50,360,CFG.AimFOV,function(v)
        CFG.AimFOV=v
        UpdateFOVCircle()
    end)
    local smoothSlider, setSmoothFn = Slider(pAim,"Smooth",1,100,20,function(v)CFG.AimSmooth=v/100 end)
    local predSlider, setPredFn = Slider(pAim,"Prediction",0,100,16,function(v)CFG.AimPrediction=v/100 end)
    local wallToggle, getWall, setWallFn = Toggle(pAim,"Visible Only (WallCheck)",CFG.AimVisibleOnly,function(s)CFG.AimVisibleOnly=s end)
    setFOV = setFOVFn
    setSmooth = setSmoothFn
    setPred = setPredFn
    setWall = setWallFn

    local aimPartBtn
    aimPartBtn, aimPartLbl = Button(pAim, "Aim Part: "..(CFG.AimPart == "Head" and "HEAD" or "TORSO"), function()
        if CFG.AimPart == "Head" then
            CFG.AimPart = "UpperTorso"
            aimPartLbl.Text = "Aim Part: TORSO"
        else
            CFG.AimPart = "Head"
            aimPartLbl.Text = "Aim Part: HEAD"
        end
    end)

    -- ===== TELEPORT =====
    local pTP = pages["Teleport"]
    SectionHeader(pTP, "Player Teleport")

    local tpListFrame = Instance.new("Frame")
    tpListFrame.Size = UDim2.new(1, 0, 0, 150)
    tpListFrame.BackgroundColor3 = C.p2
    tpListFrame.BorderSizePixel = 0
    tpListFrame.Parent = pTP
    reg(tpListFrame, "BackgroundColor3", "p2")
    Instance.new("UICorner", tpListFrame).CornerRadius = UDim.new(0, 6)

    local tpScroll = Instance.new("ScrollingFrame")
    tpScroll.Size = UDim2.fromScale(1, 1)
    tpScroll.BackgroundTransparency = 1
    tpScroll.BorderSizePixel = 0
    tpScroll.ScrollBarThickness = 3
    tpScroll.ScrollBarImageColor3 = C.ac
    tpScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tpScroll.CanvasSize = UDim2.new()
    tpScroll.Parent = tpListFrame
    local tpList = Instance.new("UIListLayout", tpScroll)
    tpList.Padding = UDim.new(0, 3)
    tpList.SortOrder = Enum.SortOrder.LayoutOrder

    local function RefreshTPList()
        for _, ch in ipairs(tpScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local has = false
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP then
                has = true
                local nb = Instance.new("TextButton")
                nb.Size = UDim2.new(1, -4, 0, 28)
                nb.BackgroundColor3 = C.b
                nb.BackgroundTransparency = 0.3
                nb.Text = "  "..pl.Name
                nb.TextColor3 = C.tx
                nb.Font = Enum.Font.GothamBold
                nb.TextSize = 12
                nb.TextXAlignment = Enum.TextXAlignment.Left
                nb.AutoButtonColor = false
                nb.Parent = tpScroll
                reg(nb, "BackgroundColor3", "b")
                reg(nb, "TextColor3", "tx")
                Instance.new("UICorner", nb).CornerRadius = UDim.new(0, 4)
                nb.MouseButton1Click:Connect(function()
                    PlayClick()
                    TeleportToPlayer(pl.Name)
                end)
            end
        end
        if not has then
            local em = Instance.new("TextLabel")
            em.Size = UDim2.new(1, 0, 0, 28)
            em.BackgroundTransparency = 1
            em.Text = "No players online"
            em.TextColor3 = C.txDim
            em.Font = Enum.Font.GothamMedium
            em.TextSize = 12
            em.Parent = tpScroll
        end
    end
    RefreshTPList()
    task.spawn(function()
        while tpScroll.Parent do
            task.wait(2)
            if tpScroll.Parent then RefreshTPList() end
        end
    end)

    SectionHeader(pTP, "Coordinate Teleport")

    local cx = Instance.new("TextBox")
    cx.Size = UDim2.new(1, 0, 0, 30)
    cx.BackgroundColor3 = C.p2
    cx.BorderSizePixel = 0
    cx.PlaceholderText = "X"
    cx.Text = "0"
    cx.TextColor3 = C.tx
    cx.Font = Enum.Font.GothamMedium
    cx.TextSize = 13
    cx.Parent = pTP
    reg(cx, "BackgroundColor3", "p2")
    reg(cx, "TextColor3", "tx")
    Instance.new("UICorner", cx).CornerRadius = UDim.new(0, 6)

    local cy = Instance.new("TextBox")
    cy.Size = UDim2.new(1, 0, 0, 30)
    cy.BackgroundColor3 = C.p2
    cy.BorderSizePixel = 0
    cy.PlaceholderText = "Y"
    cy.Text = "0"
    cy.TextColor3 = C.tx
    cy.Font = Enum.Font.GothamMedium
    cy.TextSize = 13
    cy.Parent = pTP
    reg(cy, "BackgroundColor3", "p2")
    reg(cy, "TextColor3", "tx")
    Instance.new("UICorner", cy).CornerRadius = UDim.new(0, 6)

    local cz = Instance.new("TextBox")
    cz.Size = UDim2.new(1, 0, 0, 30)
    cz.BackgroundColor3 = C.p2
    cz.BorderSizePixel = 0
    cz.PlaceholderText = "Z"
    cz.Text = "0"
    cz.TextColor3 = C.tx
    cz.Font = Enum.Font.GothamMedium
    cz.TextSize = 13
    cz.Parent = pTP
    reg(cz, "BackgroundColor3", "p2")
    reg(cz, "TextColor3", "tx")
    Instance.new("UICorner", cz).CornerRadius = UDim.new(0, 6)

    Button(pTP, "Teleport To Coords", function()
        local x = tonumber(cx.Text) or 0
        local y = tonumber(cy.Text) or 0
        local z = tonumber(cz.Text) or 0
        TeleportToCoords(x, y, z)
    end)

    -- ===== SETTINGS =====
    local pSet=pages["Settings"]
    SectionHeader(pSet,"HUD & Window")
    Slider(pSet,"Menu Transparency",0,100,0,function(v)
        local tr=v/100
        m.BackgroundTransparency=tr
        hd.BackgroundTransparency=tr
        side.BackgroundTransparency=tr
        content.BackgroundTransparency=tr
    end)
    SectionHeader(pSet,"Community & Close")
    Button(pSet,"Copy JobId",CopyJobId)
    Button(pSet,"Copy PlaceId",CopyPlaceId)

    local antiBtn, antiLbl
    antiBtn, antiLbl = Button(pSet,"Anti-AFK: OFF",function()
        CFG.AntiAFK = not CFG.AntiAFK
        if CFG.AntiAFK then
            antiLbl.Text = "Anti-AFK: ON"
        else
            antiLbl.Text = "Anti-AFK: OFF"
        end
    end)

    local nullTagsToggle, getNullTags, setNullTagsFn = Toggle(pSet,"Show Null Tags",CFG.ShowNullTags,function(s)
        CFG.ShowNullTags = s
        RefreshNullTags()
    end)
    nullTagsLbl = nullTagsToggle

    Button(pSet,"Unload Hub",function()
        SN(false) SF(false) SS(false) SFL(false) SE(false) SetTracers(false) SetSkeletonESP(false) SetAntiFling(false)
        if fovGui then fovGui:Destroy() end
        g:Destroy()
    end)

    SectionHeader(pSet,"Configs")

    local configInput = Instance.new("TextBox")
    configInput.Size = UDim2.new(1, 0, 0, 34)
    configInput.BackgroundColor3 = C.p2
    configInput.BorderSizePixel = 0
    configInput.PlaceholderText = "Config name..."
    configInput.Text = ""
    configInput.TextColor3 = C.tx
    configInput.PlaceholderColor3 = C.txDim
    configInput.Font = Enum.Font.GothamMedium
    configInput.TextSize = 13
    configInput.ClearTextOnFocus = false
    configInput.Parent = pSet
    reg(configInput, "BackgroundColor3", "p2")
    reg(configInput, "TextColor3", "tx")
    Instance.new("UICorner", configInput).CornerRadius = UDim.new(0, 6)

    local configListFrame = Instance.new("Frame")
    configListFrame.Size = UDim2.new(1, 0, 0, 160)
    configListFrame.BackgroundColor3 = C.p2
    configListFrame.BorderSizePixel = 0
    configListFrame.Parent = pSet
    reg(configListFrame, "BackgroundColor3", "p2")
    Instance.new("UICorner", configListFrame).CornerRadius = UDim.new(0, 6)

    local configScroll = Instance.new("ScrollingFrame")
    configScroll.Size = UDim2.fromScale(1, 1)
    configScroll.BackgroundTransparency = 1
    configScroll.BorderSizePixel = 0
    configScroll.ScrollBarThickness = 3
    configScroll.ScrollBarImageColor3 = C.ac
    configScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    configScroll.CanvasSize = UDim2.new()
    configScroll.Parent = configListFrame
    local cly = Instance.new("UIListLayout")
    cly.Padding = UDim.new(0, 3)
    cly.SortOrder = Enum.SortOrder.LayoutOrder
    cly.Parent = configScroll
    local cpd = Instance.new("UIPadding")
    cpd.PaddingTop = UDim.new(0, 4)
    cpd.PaddingBottom = UDim.new(0, 4)
    cpd.PaddingLeft = UDim.new(0, 4)
    cpd.PaddingRight = UDim.new(0, 4)
    cpd.Parent = configScroll

    local function RefreshConfigList()
        for _, ch in ipairs(configScroll:GetChildren()) do
            if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
        end
        local list = GetConfigList()
        if #list == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Text = "No configs saved"
            empty.TextColor3 = C.txDim
            empty.Font = Enum.Font.GothamMedium
            empty.TextSize = 12
            empty.Parent = configScroll
            return
        end
        for _, cfgName in ipairs(list) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 32)
            row.BackgroundColor3 = C.b
            row.BackgroundTransparency = 0.3
            row.BorderSizePixel = 0
            row.Parent = configScroll
            reg(row, "BackgroundColor3", "b")
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -120, 1, 0)
            nameLbl.Position = UDim2.fromOffset(8, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = cfgName
            nameLbl.TextColor3 = C.tx
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 12
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.Parent = row
            reg(nameLbl, "TextColor3", "tx")

            local loadBtn = Instance.new("TextButton")
            loadBtn.Size = UDim2.fromOffset(50, 24)
            loadBtn.Position = UDim2.new(1, -108, 0.5, -12)
            loadBtn.BackgroundColor3 = C.ac
            loadBtn.Text = "Load"
            loadBtn.TextColor3 = C.tx
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 11
            loadBtn.AutoButtonColor = false
            loadBtn.Parent = row
            reg(loadBtn, "BackgroundColor3", "ac")
            reg(loadBtn, "TextColor3", "tx")
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 5)

            local delBtn = Instance.new("TextButton")
            delBtn.Size = UDim2.fromOffset(24, 24)
            delBtn.Position = UDim2.new(1, -54, 0.5, -12)
            delBtn.BackgroundColor3 = C.b
            delBtn.Text = "×"
            delBtn.TextColor3 = C.tx
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 14
            delBtn.AutoButtonColor = false
            delBtn.Parent = row
            reg(delBtn, "BackgroundColor3", "b")
            reg(delBtn, "TextColor3", "tx")
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 5)

            loadBtn.MouseButton1Click:Connect(function()
                PlayClick()
                if LoadConfigNamed(cfgName) then
                    ApplyConfigToUI()
                end
            end)

            delBtn.MouseButton1Click:Connect(function()
                PlayClick()
                DeleteConfigNamed(cfgName)
                RefreshConfigList()
            end)
        end
    end

    local function GetInputName()
        return configInput.Text:gsub("^%s+",""):gsub("%s+$","")
    end

    Button(pSet,"Save Current as Config",function()
        local n = GetInputName()
        if n == "" then n = "config_"..os.time() end
        if SaveConfigNamed(n) then
            configInput.Text = ""
            RefreshConfigList()
        end
    end)

    Button(pSet,"Refresh List",function()
        RefreshConfigList()
    end)

    RefreshConfigList()

    -- ===== APPEARANCE =====
    local pApp=pages["Appearance"]
    SectionHeader(pApp,"UI Color")
    Button(pApp,"Open UI Color Picker",function()
        OpenColorPicker(g, C.ac, function(newColor, brightness)
            local hh, ss, vv = Color3.toHSV(newColor)
            C.ac  = Color3.fromHSV(hh, ss, math.clamp(vv, 0.0, 1))
            C.ac2 = Color3.fromHSV(hh, math.clamp(ss - 0.2, 0, 1), math.clamp(vv, 0.0, 1))
            C.bg  = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.05 + vv * 0.15, 0.05, 0.25))
            C.p1  = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.08 + vv * 0.18, 0.08, 0.30))
            C.p2  = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.11 + vv * 0.20, 0.11, 0.35))
            C.b   = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.16 + vv * 0.22, 0.16, 0.42))
            C.bh  = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.22 + vv * 0.25, 0.22, 0.50))
            C.side = Color3.fromHSV(hh, math.clamp(ss * 0.4, 0.08, 0.7), math.clamp(0.07 + vv * 0.15, 0.07, 0.25))
            C.sideAc = Color3.fromHSV(hh, math.clamp(ss - 0.3, 0, 1), math.clamp(vv, 0.0, 1))
            ReapplyAllColors()
        end, "UI Color")
    end)

    SectionHeader(pApp,"Themes")
    Button(pApp,"Theme: Dark (Default)",function() ApplyTheme({bg=Color3.fromRGB(15,15,15),p1=Color3.fromRGB(20,20,20),p2=Color3.fromRGB(25,25,25),b=Color3.fromRGB(35,35,35),bh=Color3.fromRGB(50,50,50),ac=Color3.fromRGB(200,200,200),ac2=Color3.fromRGB(255,255,255),tx=Color3.fromRGB(225,225,225),txDim=Color3.fromRGB(130,130,130),side=Color3.fromRGB(18,18,18),sideAc=Color3.fromRGB(180,180,180)}); ReapplyAllColors() end)
    Button(pApp,"Theme: Red",function() ApplyTheme({bg=Color3.fromRGB(22,12,12),p1=Color3.fromRGB(28,16,16),p2=Color3.fromRGB(36,20,20),b=Color3.fromRGB(48,28,28),bh=Color3.fromRGB(72,40,40),ac=Color3.fromRGB(210,40,40),ac2=Color3.fromRGB(255,90,90),tx=Color3.fromRGB(235,225,225),txDim=Color3.fromRGB(155,130,130),side=Color3.fromRGB(30,18,18),sideAc=Color3.fromRGB(200,35,35)}); ReapplyAllColors() end)
    Button(pApp,"Theme: Blue",function() ApplyTheme({bg=Color3.fromRGB(12,16,22),p1=Color3.fromRGB(16,20,28),p2=Color3.fromRGB(20,26,36),b=Color3.fromRGB(28,36,48),bh=Color3.fromRGB(40,52,72),ac=Color3.fromRGB(40,120,210),ac2=Color3.fromRGB(90,170,255),tx=Color3.fromRGB(225,235,235),txDim=Color3.fromRGB(130,150,155),side=Color3.fromRGB(18,22,30),sideAc=Color3.fromRGB(35,100,200)}); ReapplyAllColors() end)
    Button(pApp,"Theme: Green",function() ApplyTheme({bg=Color3.fromRGB(12,22,12),p1=Color3.fromRGB(16,28,16),p2=Color3.fromRGB(20,36,20),b=Color3.fromRGB(28,48,28),bh=Color3.fromRGB(40,72,40),ac=Color3.fromRGB(40,210,80),ac2=Color3.fromRGB(90,255,120),tx=Color3.fromRGB(225,235,225),txDim=Color3.fromRGB(130,155,130),side=Color3.fromRGB(18,30,18),sideAc=Color3.fromRGB(35,200,60)}); ReapplyAllColors() end)
    Button(pApp,"Theme: Purple",function() ApplyTheme({bg=Color3.fromRGB(20,12,22),p1=Color3.fromRGB(26,16,28),p2=Color3.fromRGB(34,20,36),b=Color3.fromRGB(44,28,48),bh=Color3.fromRGB(64,40,72),ac=Color3.fromRGB(180,40,210),ac2=Color3.fromRGB(220,90,255),tx=Color3.fromRGB(235,225,235),txDim=Color3.fromRGB(155,130,155),side=Color3.fromRGB(26,18,30),sideAc=Color3.fromRGB(160,35,200)}); ReapplyAllColors() end)

    -- ===== OWNER (ВСЕГДА ДОСТУПНО) =====
    local pOwn = pages["Owner"]
    SectionHeader(pOwn, "Owner Panel")

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, 0, 0, 20)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = "Key system: DISABLED (Bypassed)"
    statusLbl.TextColor3 = Color3.fromRGB(80, 255, 80)
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.Parent = pOwn

    Button(pOwn, "Reset Hub Position", function()
        if writefile then pcall(writefile, "null_hub_pos.txt", "") end
        m.Position = UDim2.new(0.5,-320,0.5,-210)
    end)

    Button(pOwn, "Reset Icon Position", function()
        if writefile then pcall(writefile, "null_icon_pos.txt", "") end
    end)

    Button(pOwn, "Show Key in Console", function()
        print("[null] Valid key: BYPASSED")
        print("[null] Owner ID: ALL")
    end)

    btnClose.MouseButton1Click:Connect(function()
        TS:Create(m, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size=UDim2.fromOffset(0,0)}):Play()
        task.wait(0.25) 
        g:Destroy()
    end)

    btnHide.MouseButton1Click:Connect(function()
        TS:Create(m, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size=UDim2.fromOffset(0,0)}):Play()
        task.wait(0.25)
        m.Visible=false

        local iconX, iconY = LoadIconPos()

        local ic=Instance.new("TextButton")
        ic.Size=UDim2.fromOffset(60,60)
        if iconX and iconY then
            ic.Position=UDim2.new(0.5, iconX, 0.5, iconY)
        else
            ic.Position=UDim2.new(0.5,-30,0.5,-30)
        end
        ic.BackgroundColor3=C.ac ic.Text="null" ic.TextColor3=C.tx
        ic.Font=Enum.Font.GothamBold ic.TextSize=14 ic.AutoButtonColor=false ic.Parent=g
        ic.Active = true
        ic.Draggable = true
        local icc=Instance.new("UICorner",ic) icc.CornerRadius=UDim.new(1,0)
        local stroke = Instance.new("UIStroke", ic)
        stroke.Color = C.ac2
        stroke.Thickness = 2
        stroke.Transparency = 0.5
        reg(ic, "BackgroundColor3", "ac")
        reg(stroke, "Color", "ac2")

        task.spawn(function()
            while ic.Parent do
                TS:Create(stroke, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.1}):Play()
                task.wait(0.6)
                TS:Create(stroke, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.6}):Play()
                task.wait(0.6)
            end
        end)

        local downPos = nil
        ic.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                downPos = input.Position
            end
        end)
        ic.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and downPos then
                local moved = (input.Position - downPos).Magnitude
                downPos = nil
                if moved < 5 then
                    PlayClick()
                    SaveIconPos(ic.Position.X.Offset, ic.Position.Y.Offset)
                    ic:Destroy()
                    m.Visible=true
                    m.Size=UDim2.fromOffset(0,0)
                    TS:Create(m, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size=UDim2.fromOffset(640,420)}):Play()
                else
                    SaveIconPos(ic.Position.X.Offset, ic.Position.Y.Offset)
                end
            end
        end)
    end)

    activate("Main")
    return g
end

-- ЗАПУСК СРАЗУ (БЕЗ КЛЮЧА)
HUB()

local function onChar(char)
    local hum = char:WaitForChild("Humanoid")
    local hrp = char:WaitForChild("HumanoidRootPart")
    
    hum.WalkSpeed = CFG.WalkSpeed
    hum.JumpPower = CFG.JumpPower
    hum.UseJumpPower = true
    
    if CFG.Noclip then SN(true) end
    if CFG.Fly then SF(true) end
    if CFG.AntiFling then SetAntiFling(true) end
    
    hum.Died:Connect(function()
        if CFG.Fly then SF(false) end
    end)
end

if LP.Character then onChar(LP.Character) end
LP.CharacterAdded:Connect(onChar)

UIS.InputBegan:Connect(function(i,gp)
    if gp then return false end
    if i.KeyCode==Enum.KeyCode.F then 
        CFG.Fly = not CFG.Fly
        SF(CFG.Fly)
        for _, item in ipairs(UIElements) do
            if item.el and item.prop == "__toggle__" and item.el.Parent and item.label == "Fly (F)" then
                local targetState = CFG.Fly
                item.el.BackgroundColor3 = targetState and C.ac or C.b
                if item.knob then
                    TS:Create(item.knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position=UDim2.new(targetState and 1 or 0, targetState and -18 or 2, 0.5, -8)}):Play()
                end
                break
            end
        end
    elseif i.KeyCode==Enum.KeyCode.N then 
        CFG.Noclip = not CFG.Noclip
        SN(CFG.Noclip)
        for _, item in ipairs(UIElements) do
            if item.el and item.prop == "__toggle__" and item.el.Parent and item.label == "Noclip (N)" then
                local targetState = CFG.Noclip
                item.el.BackgroundColor3 = targetState and C.ac or C.b
                if item.knob then
                    TS:Create(item.knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position=UDim2.new(targetState and 1 or 0, targetState and -18 or 2, 0.5, -8)}):Play()
                end
                break
            end
        end
    end
end)

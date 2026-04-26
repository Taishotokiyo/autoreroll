-- AoTR Auto Family Reroller | by Taishotokiyo
-- Keeps rolling until MYTHIC — skips everything else including Legendary & Epic

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

repeat task.wait(0.1) until lp.Character
task.wait(0.5)

pcall(function()
    game:GetService("CoreGui"):FindFirstChild("AOTR_Reroller") and
    game:GetService("CoreGui"):FindFirstChild("AOTR_Reroller"):Destroy()
end)

-- ══════════════════════════════════════
-- STATE
-- ══════════════════════════════════════
local rolling   = false
local totalRolls = 0
local rollDelay  = 0.8  -- seconds between rolls

local RARITY_COLORS = {
    ["Mythic"]    = Color3.fromRGB(255, 50,  50),
    ["Legendary"] = Color3.fromRGB(255, 165,  0),
    ["Epic"]      = Color3.fromRGB(163, 53,  238),
    ["Rare"]      = Color3.fromRGB(0,   112, 221),
    ["Uncommon"]  = Color3.fromRGB(30,  200,  30),
    ["Common"]    = Color3.fromRGB(180, 180, 180),
}

-- ══════════════════════════════════════
-- HELPERS
-- ══════════════════════════════════════
local function safe(f, ...) pcall(f, ...) end

local function getRarity(txt)
    txt = txt:lower()
    if txt:find("mythic")    then return "Mythic"
    elseif txt:find("legendary") then return "Legendary"
    elseif txt:find("epic")      then return "Epic"
    elseif txt:find("rare")      then return "Rare"
    elseif txt:find("uncommon")  then return "Uncommon"
    elseif txt:find("common")    then return "Common"
    end
    return nil
end

local function getFamily(txt)
    local families = {
        "Ackerman","Tybur","Reiss","Yeager","Braun","Hoover","Grice",
        "Blouse","Springer","Kirstein","Arlert","Shadis","Braus",
        "Warrior","Survey","Garrison","Noble","Royal","Marley","Eldian",
        "Azumabito","Hizuru","Titan","Shifter","Commander","Military",
    }
    for _, f in ipairs(families) do
        if txt:lower():find(f:lower()) then return f end
    end
    return nil
end

-- Fire the reroll remote
local function doReroll()
    -- Try remotes first
    for _, folder in ipairs({RS, workspace}) do
        pcall(function()
            for _, r in ipairs(folder:GetDescendants()) do
                if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then
                    local n = r.Name:lower()
                    if n:find("reroll") or n:find("family") or n:find("spin") or n:find("roll") or n:find("clan") then
                        pcall(function()
                            if r:IsA("RemoteEvent") then r:FireServer()
                            else r:InvokeServer() end
                        end)
                    end
                end
            end
        end)
    end
    -- Also click any reroll button visible in PlayerGui
    for _, obj in ipairs(lp.PlayerGui:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            local t = (obj.Text or ""):lower()
            local n = obj.Name:lower()
            if t:find("reroll") or t:find("roll") or t:find("spin") or t:find("randomize")
            or n:find("reroll") or n:find("roll") or n:find("spin") then
                safe(function() obj.MouseButton1Click:Fire() end)
            end
        end
    end
end

-- Read rarity + family from screen
local function readResult()
    local family, rarity = nil, nil
    for _, obj in ipairs(lp.PlayerGui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local t = obj.Text or ""
            if not rarity then rarity = getRarity(t) end
            if not family then family = getFamily(t) end
        end
    end
    return family or "???", rarity or "???"
end

-- ══════════════════════════════════════
-- BUILD GUI
-- ══════════════════════════════════════
local sg = Instance.new("ScreenGui")
sg.Name = "AOTR_Reroller"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.IgnoreGuiInset = true
sg.Parent = game:GetService("CoreGui")

local win = Instance.new("Frame", sg)
win.Size = UDim2.new(0, 270, 0, 320)
win.Position = UDim2.new(0, 12, 0, 12)
win.BackgroundColor3 = Color3.fromRGB(12, 12, 17)
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.ClipsDescendants = true
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 10)
local ws = Instance.new("UIStroke", win)
ws.Color = Color3.fromRGB(255, 50, 50)
ws.Thickness = 1.5

-- Header
local hdr = Instance.new("Frame", win)
hdr.Size = UDim2.new(1, 0, 0, 44)
hdr.BackgroundColor3 = Color3.fromRGB(140, 10, 10)
hdr.BorderSizePixel = 0

local htxt = Instance.new("TextLabel", hdr)
htxt.Size = UDim2.new(1, -70, 1, 0)
htxt.Position = UDim2.new(0, 10, 0, 0)
htxt.BackgroundTransparency = 1
htxt.Text = "🎲  AoTR Family Reroller"
htxt.TextColor3 = Color3.new(1, 1, 1)
htxt.Font = Enum.Font.GothamBold
htxt.TextSize = 13
htxt.TextXAlignment = Enum.TextXAlignment.Left

local sub = Instance.new("TextLabel", win)
sub.Size = UDim2.new(1, -10, 0, 16)
sub.Position = UDim2.new(0, 10, 0, 46)
sub.BackgroundTransparency = 1
sub.Text = "🎯 Hunting for MYTHIC — skips everything else"
sub.TextColor3 = Color3.fromRGB(255, 120, 120)
sub.Font = Enum.Font.GothamBold
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left

-- Minimize
local mb = Instance.new("TextButton", hdr)
mb.Size = UDim2.new(0, 26, 0, 26)
mb.Position = UDim2.new(1, -32, 0.5, -13)
mb.BackgroundColor3 = Color3.fromRGB(80, 6, 6)
mb.Text = "—"
mb.TextColor3 = Color3.new(1,1,1)
mb.Font = Enum.Font.GothamBold
mb.TextSize = 11
mb.BorderSizePixel = 0
Instance.new("UICorner", mb).CornerRadius = UDim.new(0, 5)
local mini = false
mb.MouseButton1Click:Connect(function()
    mini = not mini
    win.Size = mini and UDim2.new(0,270,0,44) or UDim2.new(0,270,0,320)
    mb.Text = mini and "+" or "—"
end)

-- Result display box
local resBox = Instance.new("Frame", win)
resBox.Size = UDim2.new(1, -20, 0, 88)
resBox.Position = UDim2.new(0, 10, 0, 70)
resBox.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
resBox.BorderSizePixel = 0
Instance.new("UICorner", resBox).CornerRadius = UDim.new(0, 8)
local rbs = Instance.new("UIStroke", resBox)
rbs.Color = Color3.fromRGB(50, 20, 20)
rbs.Thickness = 1

local rarLbl = Instance.new("TextLabel", resBox)
rarLbl.Size = UDim2.new(1, -12, 0, 28)
rarLbl.Position = UDim2.new(0, 12, 0, 8)
rarLbl.BackgroundTransparency = 1
rarLbl.Text = "Rarity: ???"
rarLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
rarLbl.Font = Enum.Font.GothamBold
rarLbl.TextSize = 16
rarLbl.TextXAlignment = Enum.TextXAlignment.Left

local famLbl = Instance.new("TextLabel", resBox)
famLbl.Size = UDim2.new(1, -12, 0, 18)
famLbl.Position = UDim2.new(0, 12, 0, 38)
famLbl.BackgroundTransparency = 1
famLbl.Text = "Family: ???"
famLbl.TextColor3 = Color3.fromRGB(180, 180, 200)
famLbl.Font = Enum.Font.Gotham
famLbl.TextSize = 12
famLbl.TextXAlignment = Enum.TextXAlignment.Left

local statusLbl = Instance.new("TextLabel", resBox)
statusLbl.Size = UDim2.new(1, -12, 0, 16)
statusLbl.Position = UDim2.new(0, 12, 0, 60)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "● Waiting..."
statusLbl.TextColor3 = Color3.fromRGB(140, 140, 170)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Roll counter
local countBox = Instance.new("Frame", win)
countBox.Size = UDim2.new(1, -20, 0, 36)
countBox.Position = UDim2.new(0, 10, 0, 168)
countBox.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
countBox.BorderSizePixel = 0
Instance.new("UICorner", countBox).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", countBox).Color = Color3.fromRGB(50,20,20)

local countLbl = Instance.new("TextLabel", countBox)
countLbl.Size = UDim2.new(1, 0, 1, 0)
countLbl.BackgroundTransparency = 1
countLbl.Text = "🎲  Total Rolls: 0"
countLbl.TextColor3 = Color3.fromRGB(255, 120, 120)
countLbl.Font = Enum.Font.GothamBold
countLbl.TextSize = 13
countLbl.TextXAlignment = Enum.TextXAlignment.Center

-- Speed slider
local sldLbl = Instance.new("TextLabel", win)
sldLbl.Size = UDim2.new(1, -20, 0, 16)
sldLbl.Position = UDim2.new(0, 10, 0, 214)
sldLbl.BackgroundTransparency = 1
sldLbl.Text = "Speed: Fast ←————→ Slow   (0.8s)"
sldLbl.TextColor3 = Color3.fromRGB(150, 120, 180)
sldLbl.Font = Enum.Font.Gotham
sldLbl.TextSize = 10
sldLbl.TextXAlignment = Enum.TextXAlignment.Left

local track = Instance.new("Frame", win)
track.Size = UDim2.new(1, -20, 0, 8)
track.Position = UDim2.new(0, 10, 0, 234)
track.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
track.BorderSizePixel = 0
Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)

local fill = Instance.new("Frame", track)
fill.Size = UDim2.new(0.15, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
fill.BorderSizePixel = 0
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

local knob = Instance.new("TextButton", track)
knob.Size = UDim2.new(0, 16, 0, 16)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.15, 0, 0.5, 0)
knob.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
knob.Text = ""
knob.BorderSizePixel = 0
knob.ZIndex = 5
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local dragging = false
knob.MouseButton1Down:Connect(function() dragging = true end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
UIS.InputChanged:Connect(function(i)
    if not dragging or i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local tx = track.AbsolutePosition.X
    local tw = track.AbsoluteSize.X
    local pct = math.clamp((i.Position.X - tx) / tw, 0, 1)
    rollDelay = 0.5 + pct * 4.5
    fill.Size = UDim2.new(pct, 0, 1, 0)
    knob.Position = UDim2.new(pct, 0, 0.5, 0)
    sldLbl.Text = string.format("Speed: Fast ←————→ Slow   (%.1fs)", rollDelay)
end)

-- START / STOP button
local startBtn = Instance.new("TextButton", win)
startBtn.Size = UDim2.new(1, -20, 0, 44)
startBtn.Position = UDim2.new(0, 10, 0, 254)
startBtn.BackgroundColor3 = Color3.fromRGB(160, 15, 15)
startBtn.Text = "▶  START  —  Hunting Mythic"
startBtn.TextColor3 = Color3.new(1, 1, 1)
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 14
startBtn.BorderSizePixel = 0
Instance.new("UICorner", startBtn).CornerRadius = UDim.new(0, 8)
local sbs = Instance.new("UIStroke", startBtn)
sbs.Color = Color3.fromRGB(255, 80, 80)
sbs.Thickness = 1

-- ══════════════════════════════════════
-- UPDATE DISPLAY
-- ══════════════════════════════════════
local function updateDisplay(fam, rar, status)
    local col = RARITY_COLORS[rar] or Color3.fromRGB(180, 180, 180)
    rarLbl.Text = "Rarity: " .. (rar or "???")
    rarLbl.TextColor3 = col
    famLbl.Text = "Family: " .. (fam or "???")
    statusLbl.Text = "● " .. (status or "")
    statusLbl.TextColor3 = col
    countLbl.Text = "🎲  Total Rolls: " .. totalRolls
    rbs.Color = col
end

-- ══════════════════════════════════════
-- ROLL LOOP
-- ══════════════════════════════════════
startBtn.MouseButton1Click:Connect(function()
    if rolling then
        rolling = false
        startBtn.Text = "▶  START  —  Hunting Mythic"
        startBtn.BackgroundColor3 = Color3.fromRGB(160, 15, 15)
        updateDisplay("???", "???", "Stopped by user")
        return
    end

    rolling = true
    startBtn.Text = "⏹  STOP"
    startBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)

    task.spawn(function()
        while rolling do
            -- fire the reroll
            doReroll()

            -- wait for animation
            task.wait(math.min(rollDelay, 0.7))

            -- read what we got
            local fam, rar = readResult()
            totalRolls = totalRolls + 1

            if rar == "Mythic" then
                -- STOP! we got Mythic!
                rolling = false
                startBtn.Text = "▶  START  —  Hunting Mythic"
                startBtn.BackgroundColor3 = Color3.fromRGB(160, 15, 15)
                updateDisplay(fam, rar, "🔥 MYTHIC FOUND after " .. totalRolls .. " rolls!")
                -- flash the border
                for i = 1, 8 do
                    ws.Color = Color3.fromRGB(255, 50, 50)
                    task.wait(0.15)
                    ws.Color = Color3.fromRGB(255, 200, 0)
                    task.wait(0.15)
                end
                ws.Color = Color3.fromRGB(255, 50, 50)
                break
            else
                -- skip it — show what we skipped
                local skipMsg = "Skipping " .. (rar or "???") .. "..."
                updateDisplay(fam, rar, skipMsg)
            end

            -- remaining delay
            local wait = rollDelay - 0.7
            if wait > 0 then task.wait(wait) end
        end
    end)
end)

warn("✅ AoTR Family Reroller loaded — hunting Mythic!")

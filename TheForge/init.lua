--[[ THE FORGE — Mobile Hub | Delta | single-file build ]]
local ok, err = pcall(function()

local Players   = game:GetService("Players")
local Run       = game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local TPS       = game:GetService("TeleportService")
local WS        = game:GetService("Workspace")
local SG        = game:GetService("StarterGui")
local VU        = game:GetService("VirtualUser")

local LP   = Players.LocalPlayer
local G    = (getgenv and getgenv()) or _G
local char = function() return LP.Character end
local hrp  = function() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local hum  = function() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function h(n)
  return type(rawget(G, n)) == "function" or type(rawget(_G, n)) == "function"
end
local function call(n, ...)
  local f = rawget(G, n) or rawget(_G, n)
  if type(f) == "function" then return pcall(f, ...) end
  return false
end

local CFG = {
  range       = 300,
  flySpeed    = 70,
  standOff    = 7,
  hoverHeight = 5,
  revealAt    = 0.50,
  breakTo     = 0.00,
  rockTimeout = 30,
  humanize    = 0.12,
  invis       = true,
  noclip      = true,
  antiAfk     = true,
  learnOres   = true,
  rockAllow   = {},
  rockDeny    = {},
  oreWant     = {},
  oreDeny     = {},
  knownOres   = {},
  staffNames  = {},
  autoHop     = false,
  hopCooldown = 45,
  forgeAuto   = false,
  forgeWindow = 0.18,
  rareItems   = {},
  luckRemote  = "",
  luckArg     = 2,
  luckValue   = 999,
  luckOn      = false,
}
local S = { running=false, claimed={}, target=nil, hopAt=0, remotes=false }

-- ── log ─────────────────────────────────────────────────────────
local logFn
local function log(...)
  local parts = {}
  for i=1,select("#",...) do parts[i] = tostring((select(i,...))) end
  local s = table.concat(parts, " ")
  print("[Forge]", s)
  if logFn then logFn(s) end
end
local function toast(t)
  pcall(function() SG:SetCore("SendNotification", {Title="Forge", Text=t, Duration=3}) end)
end

-- ── theme / ui helpers ──────────────────────────────────────────
local T = { bg=Color3.fromRGB(16,16,20), panel=Color3.fromRGB(24,24,30), card=Color3.fromRGB(33,33,41),
            accent=Color3.fromRGB(255,140,50), text=Color3.fromRGB(234,234,240),
            dim=Color3.fromRGB(148,148,160), good=Color3.fromRGB(92,200,124), bad=Color3.fromRGB(222,92,92),
            line=Color3.fromRGB(58,58,70) }

local function mk(cls, props, parent)
  local o = Instance.new(cls)
  for k,v in pairs(props) do o[k] = v end
  if parent then o.Parent = parent end
  return o
end
local function corner(p, r) mk("UICorner", {CornerRadius=UDim.new(0,r or 8)}, p) end
local function stroke(p, c, t)
  mk("UIStroke", {Color=c or T.line, Thickness=t or 1, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, p)
end
local function pad(p, n) mk("UIPadding", {PaddingLeft=UDim.new(0,n), PaddingRight=UDim.new(0,n),
                                          PaddingTop=UDim.new(0,n), PaddingBottom=UDim.new(0,n)}, p) end

-- clean previous instance
pcall(function()
  local hosts = {LP:FindFirstChild("PlayerGui")}
  if gethui then table.insert(hosts, gethui()) end
  for _, host in ipairs(hosts) do
    if host then
      for _, c in ipairs(host:GetChildren()) do
        if c:IsA("ScreenGui") and c.Name == "ForgeHub" then c:Destroy() end
      end
    end
  end
end)

local gui = mk("ScreenGui", {Name="ForgeHub", ResetOnSpawn=false, IgnoreGuiInset=true,
                             ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=999})
if gethui then pcall(function() gui.Parent = gethui() end) end
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local launcher = mk("TextButton", {Size=UDim2.fromOffset(50,50), Position=UDim2.new(0,14,0.35,0),
  BackgroundColor3=T.accent, Text="⛏", TextSize=26, TextColor3=Color3.new(1,1,1),
  Font=Enum.Font.GothamBold, AutoButtonColor=false, ZIndex=50}, gui)
corner(launcher, 25); stroke(launcher, T.bg, 2)

local vp = Vector2.new(360, 640)
pcall(function() vp = WS.CurrentCamera.ViewportSize end)

local panel = mk("Frame", {Size=UDim2.fromOffset(math.min(292, vp.X - 92), math.min(404, vp.Y - 60)),
  Position=UDim2.new(0,72,0.2,0), BackgroundColor3=T.bg, Visible=false, ZIndex=40}, gui)
corner(panel, 12); stroke(panel, T.line, 1)

local header = mk("Frame", {Size=UDim2.new(1,0,0,42), BackgroundColor3=T.panel, ZIndex=41}, panel)
corner(header, 12)
mk("TextLabel", {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Text="THE FORGE",
  Font=Enum.Font.GothamBold, TextSize=15, TextColor3=T.accent, ZIndex=42}, header)
mk("TextLabel", {Size=UDim2.new(1,0,0,14), Position=UDim2.new(0,0,0,25), BackgroundTransparency=1,
  Text="mobile build", Font=Enum.Font.Gotham, TextSize=10, TextColor3=T.dim, ZIndex=42}, header)

local tabs = mk("Frame", {Size=UDim2.new(1,0,0,30), Position=UDim2.new(0,0,0,42),
  BackgroundColor3=T.panel, ZIndex=41}, panel)
mk("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal,
  Padding=UDim.new(0,4), HorizontalAlignment=Enum.HorizontalAlignment.Center}, tabs)

local content = mk("ScrollingFrame", {Size=UDim2.new(1,-12,1,-84), Position=UDim2.new(0,6,0,78),
  BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3,
  CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ZIndex=41}, panel)
mk("UIListLayout", {Padding=UDim.new(0,6)}, content)
mk("UIPadding", {PaddingBottom=UDim.new(0,10)}, content)

local status = mk("TextLabel", {Size=UDim2.new(1,-12,0,22), Position=UDim2.new(0,6,1,-28),
  BackgroundTransparency=1, Text="idle", Font=Enum.Font.Gotham, TextSize=10,
  TextColor3=T.dim, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=42}, panel)
local function setStatus(s) status.Text = s end

do
  local dragging, off
  header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
      dragging = true; off = i.Position - panel.AbsolutePosition
    end
  end)
  UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
      panel.Position = UDim2.fromOffset((i.Position - off).X, (i.Position - off).Y)
    end
  end)
  UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
      dragging = false
    end
  end)
end

launcher.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)

local function section(title)
  local f = mk("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundColor3=T.card, ZIndex=41}, content)
  corner(f, 8); pad(f, 8)
  mk("UIListLayout", {Padding=UDim.new(0,6)}, f)
  mk("TextLabel", {Size=UDim2.new(1,0,0,16), BackgroundTransparency=1, Text=title,
    Font=Enum.Font.GothamBold, TextSize=11, TextColor3=T.accent, TextXAlignment=Enum.TextXAlignment.Left}, f)
  return f
end
local function toggle(parent, label, key, cb)
  local row = mk("Frame", {Size=UDim2.new(1,0,0,26), BackgroundTransparency=1}, parent)
  mk("TextLabel", {Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=label,
    Font=Enum.Font.Gotham, TextSize=11, TextColor3=T.text, TextXAlignment=Enum.TextXAlignment.Left}, row)
  local on = CFG[key] and true or false
  local sw = mk("TextButton", {Size=UDim2.fromOffset(40,20), Position=UDim2.new(1,-40,0.5,-10),
    BackgroundColor3=on and T.good or T.line, Text="", AutoButtonColor=false}, row)
  corner(sw, 10)
  local knob = mk("Frame", {Size=UDim2.fromOffset(16,16),
    Position=on and UDim2.new(1,-18,0,2) or UDim2.new(0,2,0,2),
    BackgroundColor3=T.text, ZIndex=2}, sw)
  corner(knob, 8)
  sw.MouseButton1Click:Connect(function()
    on = not on; CFG[key] = on
    sw.BackgroundColor3 = on and T.good or T.line
    knob.Position = on and UDim2.new(1,-18,0,2) or UDim2.new(0,2,0,2)
    if cb then cb(on) end
  end)
  return row
end
local function box(parent, label, key, numeric)
  local row = mk("Frame", {Size=UDim2.new(1,0,0,44), BackgroundTransparency=1}, parent)
  mk("TextLabel", {Size=UDim2.new(1,0,0,15), BackgroundTransparency=1, Text=label,
    Font=Enum.Font.Gotham, TextSize=10, TextColor3=T.dim, TextXAlignment=Enum.TextXAlignment.Left}, row)
  local b = mk("TextBox", {Size=UDim2.new(1,0,0,24), Position=UDim2.new(0,0,0,17),
    BackgroundColor3=T.panel, Text=tostring(CFG[key] or ""), TextSize=11, TextColor3=T.text,
    Font=Enum.Font.Gotham, ClearTextOnFocus=false, PlaceholderText="comma separated"}, row)
  corner(b, 6); stroke(b, T.line)
  b.FocusLost:Connect(function()
    if numeric then CFG[key] = tonumber(b.Text) or CFG[key]
    else
      local t = {}
      for w in b.Text:gmatch("[^,]+") do local w2 = w:match("^%s*(.-)%s*$"); if w2 ~= "" then t[#t+1] = w2 end end
      CFG[key] = t
    end
  end)
  return row
end
local function button(parent, label, cb, col)
  local b = mk("TextButton", {Size=UDim2.new(1,0,0,30), BackgroundColor3=col or T.accent,
    Text=label, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.new(1,1,1), AutoButtonColor=false}, parent)
  corner(b, 7)
  b.MouseButton1Click:Connect(function() local o,e = pcall(cb); if not o then log("ERR: "..tostring(e)) end end)
  return b
end
local function listEditor(parent, key, readonly)
  local wrap = mk("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundTransparency=1}, parent)
  mk("UIListLayout", {Padding=UDim.new(0,3)}, wrap)
  local redraw
  redraw = function()
    for _, c in ipairs(wrap:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for i = #CFG[key], 1, -1 do
      local row = mk("Frame", {Size=UDim2.new(1,0,0,22), BackgroundColor3=T.panel, LayoutOrder=-i}, wrap)
      corner(row, 5)
      mk("TextLabel", {Size=UDim2.new(1,-26,1,0), Position=UDim2.new(0,6,0,0), BackgroundTransparency=1,
        Text=CFG[key][i], Font=Enum.Font.Gotham, TextSize=10, TextColor3=T.text,
        TextXAlignment=Enum.TextXAlignment.Left}, row)
      if not readonly then
        local x = mk("TextButton", {Size=UDim2.fromOffset(20,20), Position=UDim2.new(1,-23,0,1),
          BackgroundColor3=T.bad, Text="×", TextSize=12, Font=Enum.Font.GothamBold, TextColor3=T.text}, row)
        corner(x, 4)
        x.MouseButton1Click:Connect(function() table.remove(CFG[key], i); redraw() end)
      end
    end
  end
  redraw()
  if not readonly then
    local add = mk("TextBox", {Size=UDim2.new(1,0,0,24), BackgroundColor3=T.panel, PlaceholderText="add + enter",
      Text="", TextSize=11, TextColor3=T.text, Font=Enum.Font.Gotham, ClearTextOnFocus=true}, wrap)
    corner(add, 6); stroke(add, T.line)
    add.FocusLost:Connect(function(enter)
      if enter and add.Text ~= "" then table.insert(CFG[key], add.Text); add.Text = ""; redraw() end
    end)
  end
  return redraw
end

local pages = {}
local function page(name)
  local f = mk("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundTransparency=1, Visible=false}, content)
  mk("UIListLayout", {Padding=UDim.new(0,6)}, f)
  pages[name] = f
  local b = mk("TextButton", {Size=UDim2.new(0,52,1,0), BackgroundColor3=T.card, Text=name,
    Font=Enum.Font.GothamBold, TextSize=10, TextColor3=T.dim, AutoButtonColor=false}, tabs)
  corner(b, 6)
  b.MouseButton1Click:Connect(function()
    for n, p in pairs(pages) do
      local active = (n == name)
      p.Visible = active
      p.AutomaticSize = active and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
      p.Size = UDim2.new(1,0,0,0)
    end
    for _, o in ipairs(tabs:GetChildren()) do
      if o:IsA("TextButton") then o.TextColor3 = (o.Text == name) and T.accent or T.dim end
    end
    content.CanvasPosition = Vector2.zero
  end)
  return f
end

-- ═══════════════════════ character ════════════════════════════
local noclipConn
local function applyNoclip(on)
  local c = char(); if not c then return end
  if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
  if on then
    for _, d in ipairs(c:GetDescendants()) do
      if d:IsA("BasePart") then d:SetAttribute("fh_nc", d.CanCollide); d.CanCollide = false end
    end
    noclipConn = c.DescendantAdded:Connect(function(d)
      if d:IsA("BasePart") then task.wait(); pcall(function() d.CanCollide = false end) end
    end)
  else
    for _, d in ipairs(c:GetDescendants()) do
      if d:IsA("BasePart") and d:GetAttribute("fh_nc") ~= nil then d.CanCollide = d:GetAttribute("fh_nc") end
    end
  end
end

local invisParts = {}
local function setInvis(on)
  local c = char(); if not c then return end
  if on then
    for _, d in ipairs(c:GetDescendants()) do
      if d:IsA("BasePart") or d:IsA("Decal") then invisParts[d] = d.Transparency; d.Transparency = 1 end
    end
  else
    for d, t in pairs(invisParts) do
      if d.Parent then d.Transparency = t end
    end
    invisParts = {}
  end
  local hh = hum()
  if hh then
    hh.DisplayDistanceType = on and Enum.HumanoidDisplayDistanceType.None
      or Enum.HumanoidDisplayDistanceType.Viewer
  end
end

LP.CharacterAdded:Connect(function()
  invisParts = {}
  task.wait(1.5)
  if CFG.noclip and S.running then applyNoclip(true) end
  if CFG.invis and S.running then setInvis(true) end
end)

local function cam() return WS.CurrentCamera end
local function aimAt(pos)
  local c = cam(); if not c then return end
  local r = hrp(); if not r then return end
  c.CFrame = CFrame.lookAt(r.Position + Vector3.new(0, 6, 0), pos)
  local v, on = c:WorldToViewportPoint(pos)
  if on then call("mousemove", v.X, v.Y) end
end

local function flyTo(target)
  local hh, r = hum(), hrp()
  if not hh or not r then return false end
  local flying = true
  hh.PlatformStand = true
  local conn = Run.Heartbeat:Connect(function(dt)
    if not flying then return end
    local rr = hrp(); if not rr then flying = false; return end
    local d = target - rr.Position
    if d.Magnitude < 2.5 then flying = false; return end
    rr.AssemblyLinearVelocity = Vector3.zero
    rr.CFrame = CFrame.lookAt(rr.Position + d.Unit * math.min(CFG.flySpeed * dt, d.Magnitude), target)
    aimAt(target)
  end)
  local t = 0
  while flying and t < CFG.rockTimeout do
    if not S.running then break end
    task.wait(0.05); t = t + 0.05
  end
  conn:Disconnect()
  hh.PlatformStand = false
  return (hrp() and (hrp().Position - target).Magnitude < 12) or false
end

-- ═══════════════════════ pickaxe ══════════════════════════════
local function readDamage(t)
  for _, k in ipairs({"Damage","BaseDamage","Power","Dmg"}) do
    local v = t:GetAttribute(k); if type(v) == "number" then return v end
  end
  for _, o in ipairs(t:GetDescendants()) do
    if o:IsA("NumberValue") and o.Name:lower():match("damage") then return o.Value end
  end
  local m = tostring(t:GetAttribute("Description") or "")..(t.ToolTip or "")
  local n = m:match("(%d+)%s*damage")
  return n and tonumber(n) or 0
end

local function bestPick()
  local best, bestD, fallback = nil, -1, nil
  for _, bag in ipairs({LP:FindFirstChild("Backpack"), char()}) do
    if bag then
      for _, t in ipairs(bag:GetChildren()) do
        if t:IsA("Tool") then
          fallback = fallback or t
          if t.Name:lower():match("pick") or t:GetAttribute("Damage") then
            local d = readDamage(t)
            if d > bestD then bestD, best = d, t end
          end
        end
      end
    end
  end
  return best or fallback
end

local function equipBest()
  local t = bestPick()
  local hh = hum()
  if t and hh then
    if t.Parent ~= char() then pcall(function() hh:EquipTool(t) end) end
    return t
  end
  return nil
end

-- ═══════════════════════ rocks ════════════════════════════════
local FILLER = {Part=true, MeshPart=true, UnionOperation=true, Rock=true, Base=true, Main=true,
  Core=true, Body=true, Shell=true, Hitbox=true, Trigger=true, Zone=true, Handle=true, Model=true,
  Bar=true, Fill=true, Frame=true, Indicator=true}

local rockCache = {}
local function refreshRocks()
  rockCache = {}
  local c = char()
  for _, d in ipairs(WS:GetDescendants()) do
    if d:IsA("BasePart") or d:IsA("Model") then
      local n = d.Name:lower()
      local looks = n:match("rock") or n:match("boulder") or n:match("node") or n:match("ore")
      local attr  = d:GetAttribute("Health") or d:GetAttribute("MaxHealth") or d:GetAttribute("Ores")
      if (looks or attr) and not d:FindFirstAncestorOfClass("Tool")
        and not (c and d:IsDescendantOf(c)) then
        table.insert(rockCache, d)
      end
    end
  end
end

local function rockAllowed(r)
  local n = r.Name:lower()
  for _, d in ipairs(CFG.rockDeny) do if n:find(d:lower(), 1, true) then return false end end
  if #CFG.rockAllow > 0 then
    for _, a in ipairs(CFG.rockAllow) do if n:find(a:lower(), 1, true) then return true end end
    return false
  end
  return true
end

local healthLabelCache = setmetatable({}, {__mode = "k"})
local function healthLabel(r)
  local cached = healthLabelCache[r]
  if cached and cached.Parent then return cached end
  for _, d in ipairs(r:GetDescendants()) do
    if d:IsA("TextLabel") and d.Text:match("%d+%s*/%s*%d+") then
      healthLabelCache[r] = d; return d
    end
  end
  return nil
end

local function getHealth(r)
  local v = r:GetAttribute("Health"); if type(v) == "number" then return v end
  local o = r:FindFirstChild("Health")
  if o and o:IsA("ValueBase") then return tonumber(o.Value) end
  local hh = r:FindFirstChildOfClass("Humanoid")
  if hh then return hh.Health end
  local l = healthLabel(r)
  if l then local a = l.Text:match("(%d+)%s*/"); return a and tonumber(a) end
  return nil
end
local function getMaxHealth(r)
  local v = r:GetAttribute("MaxHealth"); if type(v) == "number" then return v end
  local l = healthLabel(r)
  if l then local b = l.Text:match("/%s*(%d+)"); return b and tonumber(b) end
  return nil
end

local function getOres(r)
  local found = {}
  for _, k in ipairs({"Ores","Ore","Contents","Drops"}) do
    local v = r:GetAttribute(k)
    if type(v) == "string" then
      for w in v:gmatch("[%w%s%-_]+") do
        local w2 = w:match("^%s*(.-)%s*$")
        if w2 ~= "" then found[w2] = true end
      end
    end
  end
  for _, d in ipairs(r:GetDescendants()) do
    if (d:IsA("BasePart") or d:IsA("Model")) and not FILLER[d.Name] and d.Name ~= r.Name then
      local visible = (not d:IsA("BasePart")) or d.Transparency < 1
      local small = (not d:IsA("BasePart")) or d.Size.Magnitude < 40
      if visible and small and not d.Name:match("^%d+$") then found[d.Name] = true end
    end
  end
  return found
end

local function oreVerdict(r)
  local names = {}
  for k in pairs(getOres(r)) do names[#names+1] = k end
  for _, o in ipairs(names) do
    for _, d in ipairs(CFG.oreDeny) do
      if o:lower():find(d:lower(), 1, true) then return false, names end
    end
  end
  if #CFG.oreWant > 0 then
    for _, o in ipairs(names) do
      for _, w in ipairs(CFG.oreWant) do
        if o:lower():find(w:lower(), 1, true) then return true, names end
      end
    end
    return false, names
  end
  return true, names
end

local function findRock()
  local r0 = hrp(); if not r0 then return nil end
  local best, bd = nil, CFG.range
  for _, r in ipairs(rockCache) do
    if r.Parent and not S.claimed[r] and rockAllowed(r) then
      local part = r:IsA("BasePart") and r or r:FindFirstChildWhichIsA("BasePart")
      if part then
        local hp = getHealth(r)
        if hp == nil or hp > 0 then
          local d = (part.Position - r0.Position).Magnitude
          if d < bd then bd, best = d, r end
        end
      end
    end
  end
  return best, bd
end

-- ═══════════════════════ mining ═══════════════════════════════
local holding = false
local function startMine(r, first)
  local part = r:IsA("BasePart") and r or r:FindFirstChildWhichIsA("BasePart")
  if part then aimAt(part.Position) end
  if first then
    for _, d in ipairs(r:GetDescendants()) do
      if d:IsA("ProximityPrompt") then call("fireproximityprompt", d) end
      if d:IsA("ClickDetector") then call("fireclickdetector", d, 1) end
    end
    if h("mouse1press") then call("mouse1press"); holding = true end
  end
  local t = char() and char():FindFirstChildOfClass("Tool")
  if t then pcall(function() t:Activate() end) end
end
local function stopMine()
  local t = char() and char():FindFirstChildOfClass("Tool")
  if t then pcall(function() t:Deactivate() end) end
  if holding then call("mouse1release"); holding = false end
end

local function sleep(n) task.wait(n + math.random() * CFG.humanize) end

local function farmLoop()
  local lastScan = 0
  while S.running do
    if not S.target or not S.target.Parent then
      S.target = nil
      if tick() - lastScan > 1.5 then lastScan = tick(); refreshRocks() end
      local n, dist = findRock()
      if not n then setStatus("no rocks in range"); sleep(1.0); continue end
      S.target = n; S.claimed[n] = true
      setStatus(("target %s (%dm)"):format(n.Name, math.floor(dist)))
      local part = n:IsA("BasePart") and n or n:FindFirstChildWhichIsA("BasePart")
      if part then
        local off = (hrp().Position - part.Position).Unit * CFG.standOff
        flyTo(part.Position + Vector3.new(0, CFG.hoverHeight, 0) + off)
      end
    end

    local r2 = S.target
    if not r2 or not r2.Parent then continue end
    if not equipBest() then setStatus("no pickaxe"); sleep(0.6); continue end

    local part = r2:IsA("BasePart") and r2 or r2:FindFirstChildWhichIsA("BasePart")
    if not part then S.target = nil; continue end
    if (part.Position - hrp().Position).Magnitude > CFG.standOff + 8 then
      local off = (hrp().Position - part.Position).Unit * CFG.standOff
      flyTo(part.Position + Vector3.new(0, CFG.hoverHeight, 0) + off)
    end

    aimAt(part.Position)
    startMine(r2, true)

    local max = getMaxHealth(r2) or getHealth(r2)
    local revealed = false
    local t0 = tick()
    while S.running and r2.Parent and tick() - t0 < CFG.rockTimeout do
      aimAt(part.Position)
      startMine(r2, false)
      task.wait(0.1)
      local hp = getHealth(r2)
      if hp == nil then break end
      if max and max > 0 then
        local ratio = hp / max
        if not revealed and ratio <= CFG.revealAt then
          revealed = true
          stopMine(); task.wait(0.25)
          local keep, names = oreVerdict(r2)
          setStatus("ores: " .. (#names > 0 and table.concat(names, ", ") or "none"))
          if not keep then
            log(("skip %s — %s"):format(r2.Name, table.concat(names, ", ")))
            break
          end
          if CFG.learnOres then
            for _, n2 in ipairs(names) do
              local known = false
              for _, w in ipairs(CFG.knownOres) do if n2:lower() == w:lower() then known = true end end
              if not known then table.insert(CFG.knownOres, n2); log("learned ore: " .. n2) end
            end
          end
          startMine(r2, true)
        end
        if ratio <= CFG.breakTo then break end
      end
    end
    stopMine()
    S.claimed[r2] = true
    S.target = nil
    sleep(0.3)
  end
  stopMine()
  setStatus("stopped")
end

-- ═══════════════════════ staff ════════════════════════════════
local STAFF_ROLES = {"staff","admin","owner","manager"}
local function isStaff(p)
  if p == LP then return false end
  for _, n in ipairs(CFG.staffNames) do if p.Name:lower() == n:lower() then return true end end
  local nm, dn = p.Name:lower(), p.DisplayName:lower()
  for _, r in ipairs(STAFF_ROLES) do
    if nm:find(r,1,true) or dn:find(r,1,true) then return true end
  end
  local tm = (p.Team and p.Team.Name:lower()) or ""
  for _, r in ipairs(STAFF_ROLES) do if tm:find(r,1,true) then return true end end
  return false
end
local function staffScan()
  local list = {}
  for _, p in ipairs(Players:GetPlayers()) do if isStaff(p) then list[#list+1] = p.Name end end
  return list
end
local function hop()
  if tick() < S.hopAt then return end
  S.hopAt = tick() + CFG.hopCooldown
  log("staff present — hopping")
  pcall(function() TPS:Teleport(game.PlaceId, LP) end)
end

-- ═══════════════════════ chat ═════════════════════════════════
local RARE_DEFAULT = {"mythic","legendary","divine","celestial","void","meteor","ancient","prismatic"}
local function onMessage(txt, who)
  if not txt then return end
  local low = txt:lower()
  for _, r in ipairs(CFG.rareItems) do
    if low:find(r:lower(), 1, true) then toast(("%s: %s"):format(who, txt)); return end
  end
  for _, r in ipairs(RARE_DEFAULT) do
    if low:find(r, 1, true) then toast(("%s: %s"):format(who, txt)); return end
  end
end
task.spawn(function()
  local tcs = game:GetService("TextChatService")
  local function hookChannel(ch)
    pcall(function()
      ch.MessageReceived:Connect(function(m)
        if m.TextSource and m.TextSource.UserId ~= LP.UserId then
          onMessage(m.Text, m.TextSource.Name or "chat")
        end
      end)
    end)
  end
  local chans = tcs:FindFirstChild("TextChannels")
  if chans then
    for _, ch in ipairs(chans:GetChildren()) do hookChannel(ch) end
    chans.ChildAdded:Connect(hookChannel)
  end
end)

-- ═══════════════════════ remotes ══════════════════════════════
do
  pcall(function()
    local mt = getrawmetatable(game)
    if G.__forgeOldNamecall then
      setreadonly(mt, false); mt.__namecall = G.__forgeOldNamecall; setreadonly(mt, true)
    end
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
      local m = getnamecallmethod()
      if m == "FireServer" and typeof(self) == "Instance" then
        if S.remotes then
          local n = select("#", ...)
          local a = {}
          for i = 1, n do a[i] = tostring((select(i, ...))) end
          log(("R> %s | %s"):format(self.Name, table.concat(a, " , ")))
        end
        if CFG.luckOn and CFG.luckRemote ~= "" and self.Name:find(CFG.luckRemote, 1, true) then
          local n = math.max(select("#", ...), CFG.luckArg)
          local args = {}
          for i = 1, n do args[i] = select(i, ...) end
          args[CFG.luckArg] = CFG.luckValue
          return old(self, table.unpack(args, 1, n))
        end
      end
      return old(self, ...)
    end))
    G.__forgeOldNamecall = old
  end)
end

-- ═══════════════════════ forge ════════════════════════════════
local function guiFrames()
  local out = {}
  local pg = LP:FindFirstChild("PlayerGui"); if not pg then return out end
  for _, d in ipairs(pg:GetDescendants()) do
    if d:IsA("GuiObject") and d.Visible and d.AbsoluteSize.X > 0 then
      local sg = d:FindFirstAncestorOfClass("ScreenGui")
      if sg and sg.Enabled then out[#out+1] = d end
    end
  end
  return out
end
local function greenish(c)
  return c.G > 0.42 and c.G > c.R * 1.25 and c.G > c.B * 1.25
end

local forgeRunning = false
local function forgeLoop()
  if forgeRunning then return end
  forgeRunning = true
  local marker, zone, nextScan = nil, nil, 0
  while CFG.forgeAuto do
    if not marker or not marker.Parent or not zone or not zone.Parent or tick() > nextScan then
      marker, zone = nil, nil
      nextScan = tick() + 1.2
      local frames = guiFrames()
      local snap = {}
      for _, f in ipairs(frames) do snap[f] = f.AbsolutePosition.X end
      task.wait(0.12)
      local delta = 0
      for _, f in ipairs(frames) do
        if f.Parent and snap[f] then
          local d = math.abs(f.AbsolutePosition.X - snap[f])
          if d > delta and f.AbsoluteSize.X < 60 then delta, marker = d, f end
        end
      end
      if not marker or delta < 2 then marker = nil; task.wait(0.15); continue end
      local track = marker.Parent
      for _, s in ipairs(track:GetChildren()) do
        if s:IsA("GuiObject") and s ~= marker and s.AbsoluteSize.X < track.AbsoluteSize.X * 0.4
          and greenish(s.BackgroundColor3) then zone = s; break end
      end
      if not zone then
        for _, s in ipairs(track:GetChildren()) do
          if s:IsA("GuiObject") and s ~= marker and s.AbsoluteSize.X < track.AbsoluteSize.X * 0.4 then
            zone = s; break
          end
        end
      end
      if not zone then task.wait(0.15); continue end
      task.wait(0.12)
    end

    local lo = zone.AbsolutePosition.X + 2
    local hi = zone.AbsolutePosition.X + zone.AbsoluteSize.X - 2
    local mx = marker.AbsolutePosition.X + marker.AbsoluteSize.X / 2
    local vel = (mx - (marker.AbsolutePosition.X - marker.AbsoluteSize.X / 2)) * 0
    local predicted = mx + vel + CFG.forgeWindow * 200 * (marker.AbsolutePosition.X > zone.AbsolutePosition.X and -1 or 1)
    if (mx >= lo and mx <= hi) or (predicted >= lo and predicted <= hi) then
      call("mousemove", mx, marker.AbsolutePosition.Y + marker.AbsoluteSize.Y / 2)
      call("mouse1click")
      task.wait(0.35)
    end
    task.wait(0.02)
  end
  forgeRunning = false
end

-- ═══════════════════════ pages ════════════════════════════════
local p1 = page("Farm")
do
  local s = section(p1, "Run")
  button(s, "START FARMING", function()
    if S.running then return end
    S.running = true; S.claimed = {}; S.target = nil
    if CFG.noclip then applyNoclip(true) end
    if CFG.invis then setInvis(true) end
    task.spawn(farmLoop)
  end, T.good)
  button(s, "STOP", function()
    S.running = false; S.target = nil
    if CFG.noclip then applyNoclip(false) end
    if CFG.invis then setInvis(false) end
  end, T.bad)
  toggle(s, "Invisible", "invis")
  toggle(s, "Noclip", "noclip")
  local s2 = section(p1, "Movement")
  box(s2, "Fly speed", "flySpeed", true)
  box(s2, "Standoff (studs)", "standOff", true)
  box(s2, "Hover height (studs)", "hoverHeight", true)
  box(s2, "Search range (studs)", "range", true)
  local s3 = section(p1, "Ore filter")
  mk("TextLabel", {Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, TextWrapped=true,
    Text="Want list: only break rocks containing these. Leave empty = break everything.",
    Font=Enum.Font.Gotham, TextSize=9, TextColor3=T.dim}, s3)
  listEditor(s3, "oreWant")
  local s4 = section(p1, "Ore blacklist")
  listEditor(s4, "oreDeny")
  local s5 = section(p1, "Rock name filter")
  listEditor(s5, "rockAllow")
  listEditor(s5, "rockDeny")
  local s6 = section(p1, "Learned ores")
  listEditor(s6, "knownOres", true)
end

local p2 = page("Luck")
do
  local s = section(p2, "Remote")
  toggle(s, "Patch luck argument", "luckOn")
  box(s, "Remote name contains", "luckRemote")
  box(s, "Argument index", "luckArg", true)
  box(s, "Forced value", "luckValue", true)
  local s2 = section(p2, "Recorder")
  button(s2, "START recording remotes (30s)", function()
    S.remotes = true; log("recording remotes…")
    task.delay(30, function() S.remotes = false; log("recording stopped") end)
  end, T.panel)
  mk("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, TextWrapped=true,
    Text="Mine one rock with recording on, open Log, copy the remote name and the position of the luck number, then fill the boxes above.",
    Font=Enum.Font.Gotham, TextSize=9, TextColor3=T.dim}, s2)
end

local p3 = page("Stealth")
do
  local s = section(p3, "Incognito")
  button(s, "Hide character + name", function()
    setInvis(true); CFG.invis = true
    local hh = hum(); if hh then hh.DisplayName = " " end
    toast("incognito on")
  end, T.accent)
  button(s, "Restore", function()
    setInvis(false); CFG.invis = false
    local hh = hum(); if hh then hh.DisplayName = LP.DisplayName end
  end, T.panel)
  local s2 = section(p3, "Staff")
  toggle(s2, "Auto-hop on staff", "autoHop")
  button(s2, "Scan now", function()
    local l = staffScan()
    log(#l > 0 and ("STAFF: "..table.concat(l, ", ")) or "no staff detected")
  end, T.panel)
  box(s2, "Extra staff names", "staffNames")
  local s3 = section(p3, "Chat")
  box(s3, "Rare keywords", "rareItems")
end

local p4 = page("Forge")
do
  local s = section(p4, "Minigame")
  toggle(s, "Auto 100% (plays the bar)", "forgeAuto", function(on)
    if on then task.spawn(forgeLoop) end
  end)
  box(s, "Lead time (s)", "forgeWindow", true)
  local s2 = section(p4, "Notes")
  mk("TextLabel", {Size=UDim2.new(1,0,0,60), BackgroundTransparency=1, TextWrapped=true,
    Text="Open the forge, enable this, and it clicks the green zone each pass. Keep the bar visible. Raise lead time if it clicks late.",
    Font=Enum.Font.Gotham, TextSize=9, TextColor3=T.dim}, s2)
end

local p5 = page("Log")
do
  local s = section(p5, "Console")
  local holder = mk("Frame", {Size=UDim2.new(1,0,0,150), BackgroundColor3=T.panel}, s)
  corner(holder, 6)
  local sc = mk("ScrollingFrame", {Size=UDim2.new(1,-8,1,-8), Position=UDim2.new(0,4,0,4),
    BackgroundTransparency=1, BorderSizePixel=0, CanvasSize=UDim2.new(0,0,0,0),
    AutomaticCanvasSize=Enum.AutomaticSize.Y}, holder)
  mk("UIListLayout", {Padding=UDim.new(0,2)}, sc)
  logFn = function(t)
    local l = mk("TextLabel", {Size=UDim2.new(1,0,0,12), BackgroundTransparency=1, Text=t,
      Font=Enum.Font.Code, TextSize=9, TextColor3=T.text, TextXAlignment=Enum.TextXAlignment.Left,
      TextWrapped=true, AutomaticSize=Enum.AutomaticSize.Y}, sc)
    l.LayoutOrder = #sc:GetChildren()
    task.defer(function() sc.CanvasPosition = Vector2.new(0, sc.AbsoluteCanvasSize.Y) end)
  end
  button(s, "Clear", function()
    for _, c in ipairs(sc:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
  end, T.panel)
end

for n, p in pairs(pages) do
  local active = (n == "Farm")
  p.Visible = active
  p.AutomaticSize = active and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
end
for _, o in ipairs(tabs:GetChildren()) do
  if o:IsA("TextButton") then o.TextColor3 = (o.Text == "Farm") and T.accent or T.dim end
end

-- ── background ─────────────────────────────────────────────────
task.spawn(function()
  while gui.Parent do
    task.wait(2)
    if CFG.autoHop then
      local l = staffScan()
      if #l > 0 then setStatus("STAFF: "..table.concat(l, ", ")); hop() end
    end
  end
end)

if CFG.antiAfk then
  LP.Idled:Connect(function()
    pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.zero) end)
  end)
end

log("Forge hub loaded")
toast("Forge hub ready")

end)

if not ok then
  warn("[Forge] load error: " .. tostring(err))
  pcall(function() game:GetService("StarterGui"):SetCore("SendNotification",
    {Title="Forge hub", Text=tostring(err), Duration=6}) end)
end

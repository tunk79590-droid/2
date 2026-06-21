--[[
    สคริปต์: Aimbot + ESP แบบพื้นฐาน (ไม่มี GUI)
    เหมาะสำหรับ: เครื่องช้า, ต้องการความเร็ว
    วิธีใช้: ตั้งค่าผ่านตัวแปร Settings ด้านล่าง
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer or Players:WaitForChild("LocalPlayer", 5)
local Camera = workspace.CurrentCamera or workspace:WaitForChild("CurrentCamera", 5)
local Mouse = LocalPlayer:GetMouse()

-- ===== ตั้งค่า (ปรับได้) =====
local Settings = {
    Aimbot = {
        เปิดใช้งาน = true,
        เช็คทีม = true,
        เช็คการบัง = true,
        ระยะเล็ง = 150,
        ความนุ่มนวล = 0.3,
        ส่วนที่เล็ง = "Head"
    },
    ESP = {
        เปิดใช้งาน = true,
        แสดงกรอบ = true,
        แสดงเส้นนำ = true,
        แสดงชื่อ = true,
        เช็คทีม = true,
        สีรุ้ง = true,
        ความเร็วรุ้ง = 0.5
    }
}

-- ===== ฟังก์ชัน =====
local function รับสีรุ้ง(ค่าเพิ่ม)
    local hue = (tick() * Settings.ESP.ความเร็วรุ้ง + (ค่าเพิ่ม or 0)) % 1
    return Color3.fromHSV(hue, 0.8, 1)
end

-- ===== สร้างวงเล็ง =====
local วงเล็ง
pcall(function()
    if Drawing and Drawing.new then
         วงเล็ง = Drawing.new("Circle")
        if วงเล็ง then
             วงเล็ง.Visible = false
             วงเล็ง.Thickness = 1
             วงเล็ง.NumSides = 64
             วงเล็ง.Radius = Settings.Aimbot.ระยะเล็ง
             วงเล็ง.Transparency = 0.5
             วงเล็ง.Filled = false
        end
    end
end)

-- ===== ESP =====
local espObjects = {}

local function สร้างESP(ผู้เล่น)
    if espObjects[ผู้เล่น] then
        for _, obj in pairs(espObjects[ผู้เล่น]) do
            pcall(function() obj:Remove() end)
        end
        espObjects[ผู้เล่น] = nil
    end
    
    local ชุด = {}
    local สี = รับสีรุ้ง()
    
    pcall(function()
        if Settings.ESP.แสดงกรอบ and Drawing and Drawing.new then
            local กรอบ = Drawing.new("Square")
            if กรอบ then
                 กรอบ.Thickness = 1.5
                 กรอบ.Filled = false
                 กรอบ.Visible = true
                 กรอบ.Color = สี
                table.insert(ชุด, กรอบ)
            end
        end
        
        if Settings.ESP.แสดงเส้นนำ and Drawing and Drawing.new then
            local เส้น = Drawing.new("Line")
            if เส้น then
                 เส้น.Thickness = 1.5
                 เส้น.Visible = true
                 เส้น.Color = สี
                table.insert(ชุด, เส้น)
            end
        end
        
        if Settings.ESP.แสดงชื่อ and Drawing and Drawing.new then
            local ชื่อ = Drawing.new("Text")
            if ชื่อ then
                 ชื่อ.Size = 14
                 ชื่อ.Center = true
                 ชื่อ.Outlined = true
                 ชื่อ.Visible = true
                 ชื่อ.Color = สี
                table.insert(ชุด, ชื่อ)
            end
        end
    end)
    
    if #ชุด > 0 then
        espObjects[ผู้เล่น] = ชุด
    end
end

local function อัปเดตESP()
    for ผู้เล่น, ชุด in pairs(espObjects) do
        pcall(function()
            if not ผู้เล่น or not ผู้เล่น.Character or not ผู้เล่น.Character:FindFirstChild("HumanoidRootPart") then
                for _, obj in pairs(ชุด) do pcall(function() obj:Remove() end) end
                espObjects[ผู้เล่น] = nil
                return
            end
            
            local ราก = ผู้เล่น.Character:FindFirstChild("HumanoidRootPart")
            if not ราก then return end
            
            local อยู่จอ, จอX, จอY = Camera:WorldToScreenPoint(ราก.Position)
            
            if not อยู่จอ or จอX <= 0 or จอX > Camera.ViewportSize.X or จอY <= 0 or จอY > Camera.ViewportSize.Y then
                for _, obj in pairs(ชุด) do obj.Visible = false end
                return
            end
            
            if Settings.ESP.สีรุ้ง then
                local สี = รับสีรุ้ง()
                for _, obj in pairs(ชุด) do obj.Color = สี end
            end
            
            local ขนาด = 4
            local สูง = 5
            
            for _, obj in pairs(ชุด) do
                obj.Visible = true
                
                if obj.Type == "Square" then
                    obj.Size = Vector2.new(ขนาด * 2, สูง * 2)
                    obj.Position = Vector2.new(จอX - ขนาด, จอY - สูง)
                elseif obj.Type == "Line" then
                    obj.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    obj.To = Vector2.new(จอX, จอY)
                elseif obj.Type == "Text" then
                    obj.Position = Vector2.new(จอX, จอY - สูง - 20)
                    obj.Text = ผู้เล่น.Name
                end
            end
        end)
    end
end

-- ===== Aimbot =====
local function รับศัตรูใกล้สุด()
    local ใกล้สุด = nil
    local ระยะใกล้สุด = Settings.Aimbot.ระยะเล็ง
    local ตำแหน่งกลาง = Vector2.new(Mouse.X, Mouse.Y + 36)
    
    for _, ผู้เล่น in pairs(Players:GetPlayers()) do
        if ผู้เล่น == LocalPlayer then continue end
        if Settings.Aimbot.เช็คทีม and ผู้เล่น.Team == LocalPlayer.Team then continue end
        
        local อวตาร = ผู้เล่น.Character
        if not อวตาร then continue end
        
        local ส่วนเป้า = อวตาร:FindFirstChild(Settings.Aimbot.ส่วนที่เล็ง) or อวตาร:FindFirstChild("HumanoidRootPart")
        if not ส่วนเป้า then continue end
        
        if Settings.Aimbot.เช็คการบัง then
            local ทิศทาง = (ส่วนเป้า.Position - Camera.CFrame.Position).Unit * 1000
            local เรย์ = Ray.new(Camera.CFrame.Position, ทิศทาง)
            local ชน = workspace:FindPartOnRay(เรย์, LocalPlayer.Character)
            if ชน and ชน.Parent ~= อวตาร then continue end
        end
        
        local จอX, จอY = Camera:WorldToScreenPoint(ส่วนเป้า.Position)
        local ระยะ = (Vector2.new(จอX, จอY) - ตำแหน่งกลาง).Magnitude
        
        if ระยะ < ระยะใกล้สุด then
            ระยะใกล้สุด = ระยะ
            ใกล้สุด = ส่วนเป้า
        end
    end
    
    return ใกล้สุด
}

-- ===== ลูปหลัก =====
RunService.RenderStepped:Connect(function()
    -- วงเล็ง
    if Settings.Aimbot.เปิดใช้งาน and วงเล็ง then
         วงเล็ง.Visible = true
         วงเล็ง.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
         วงเล็ง.Radius = Settings.Aimbot.ระยะเล็ง
        if Settings.ESP.สีรุ้ง then
             วงเล็ง.Color = รับสีรุ้ง()
        end
    elseif วงเล็ง then
         วงเล็ง.Visible = false
    end
    
    -- Aimbot
    if Settings.Aimbot.เปิดใช้งาน and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local เป้า = รับศัตรูใกล้สุด()
        if เป้า then
            local จอX, จอY = Camera:WorldToScreenPoint(เป้า.Position)
            local ปัจจุบัน = Vector2.new(Mouse.X, Mouse.Y)
            local เป้าหมาย = Vector2.new(จอX, จอY)
            local ระยะห่าง = (เป้าหมาย - ปัจจุบัน) * Settings.Aimbot.ความนุ่มนวล
            pcall(function() mousemoverel(ระยะห่าง.X, ระยะห่าง.Y) end)
        end
    end
    
    -- ESP
    if Settings.ESP.เปิดใช้งาน then
        for _, ผู้เล่น in pairs(Players:GetPlayers()) do
            if ผู้เล่น == LocalPlayer then continue end
            if Settings.ESP.เช็คทีม and ผู้เล่น.Team == LocalPlayer.Team then continue end
            
            local อวตาร = ผู้เล่น.Character
            if not อวตาร or not อวตาร:FindFirstChild("HumanoidRootPart") then continue end
            
            if not espObjects[ผู้เล่น] then
                สร้างESP(ผู้เล่น)
            end
        end
        
        for ผู้เล่น in pairs(espObjects) do
            if not ผู้เล่น or not ผู้เล่น.Parent or not ผู้เล่น.Character or not ผู้เล่น.Character:FindFirstChild("HumanoidRootPart") then
                for _, obj in pairs(espObjects[ผู้เล่น]) do pcall(function() obj:Remove() end) end
                espObjects[ผู้เล่น] = nil
            end
        end
        
        อัปเดตESP()
    else
        for ผู้เล่น, ชุด in pairs(espObjects) do
            for _, obj in pairs(ชุด) do pcall(function() obj:Remove() end) end
        end
        espObjects = {}
    end
end)

print("✅ Aimbot + ESP (ไม่มี GUI) โหลดสำเร็จ!")
print("📌 แก้ไขค่าในตัวแปร Settings")
print("🎯 กดปุ่มซ้ายเมาส์ค้างเพื่อเล็ง")
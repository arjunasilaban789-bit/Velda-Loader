--[[
    Velda Loader
    Satu loadstring untuk banyak script Roblox.

    Owner    : Velda Nava
    GitHub   : https://github.com/arjunasilaban789-bit
    Versi    : 1.0.0
    Gratis, tidak diperjualbelikan.

    Loadstring:
      loadstring(game:HttpGet("https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main/Loader.lua"))()

    Struktur repo:
      Loader.lua        -> file ini
      manifest.lua      -> daftar script (bisa ditambah tanpa ubah Loader.lua)
      games/<file>.lua  -> script per game
      lib/*.lua         -> library UI
]]

-- ============================================================
--  CONFIG
-- ============================================================
local CONFIG = {
    Owner = "Velda Nava",
    Brand = "Velda Loader",
    Version = "1.0.0",
    BaseUrl = "https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main",
    Theme = "Dark",
    Acrylic = true,
    MinimizeKey = Enum.KeyCode.LeftControl,
}

-- ============================================================
--  DAFTAR SCRIPT BAWAAN (dipakai kalau manifest.lua gagal diambil)
-- ============================================================
local DEFAULT_MANIFEST = {
    {
        name = "The Strongest Battlegrounds",
        file = "tsb.lua",
        desc = "Velda TSB - combat, teleport, animasi, speed",
        placeIds = { 10449761463 },
    },
}

-- ============================================================
--  UTIL
-- ============================================================
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer
local Fluent -- diisi nanti, dideklarasikan dulu agar notify() bisa memakainya

local function notify(title, content)
    if Fluent and Fluent.Notify then
        pcall(function()
            Fluent:Notify({ Title = title, Content = content, Duration = 5 })
        end)
    else
        pcall(function()
            game.StarterGui:SetCore("SendNotification", { Title = title, Text = content, Duration = 5 })
        end)
    end
end

local function fetch(path)
    local ok, res = pcall(function()
        return game:HttpGet(CONFIG.BaseUrl .. path, true)
    end)
    if ok and type(res) == "string" and #res > 0 then
        return res
    end
    return nil
end

local function waitLoaded()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
end

-- ============================================================
--  MANIFEST
-- ============================================================
local Manifest = {}

local function normalize(list)
    local out = {}
    if type(list) ~= "table" then return out end
    for _, item in ipairs(list) do
        if type(item) == "table" and item.name and item.file and not item.disabled then
            out[#out + 1] = {
                name = tostring(item.name),
                file = tostring(item.file),
                desc = item.desc and tostring(item.desc) or "",
                placeIds = (type(item.placeIds) == "table" and item.placeIds) or {},
            }
        end
    end
    return out
end

local function loadManifest()
    Manifest = normalize(DEFAULT_MANIFEST)
    local src = fetch("/manifest.lua")
    if not src then return end
    local fn = loadstring(src)
    if not fn then return end
    local ok, list = pcall(fn)
    if ok then
        local remote = normalize(list)
        if #remote > 0 then Manifest = remote end
    end
end

local function findForPlace(placeId)
    for _, item in ipairs(Manifest) do
        for _, id in ipairs(item.placeIds) do
            if tonumber(id) == tonumber(placeId) then
                return item
            end
        end
    end
end

local function findByLabel(label)
    for _, item in ipairs(Manifest) do
        if item.name == label then return item end
    end
end

-- ============================================================
--  UI
-- ============================================================
waitLoaded()

Fluent = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/Fluent.lua"))()
local SaveManager = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/InterfaceManager.lua"))()

local UserInputService = game:GetService("UserInputService")
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Window = Fluent:CreateWindow({
    Title = CONFIG.Brand .. " " .. Fluent.Version,
    SubTitle = "Script hub by " .. CONFIG.Owner .. (isMobile and " (📱)" or " (💻)"),
    TabWidth = 170,
    Size = UDim2.fromOffset(560, 420),
    Acrylic = CONFIG.Acrylic,
    Theme = CONFIG.Theme,
    MinimizeKey = CONFIG.MinimizeKey,
})

local Tabs = {
    Main = Window:AddTab({ Title = "Script", Icon = "play" }),
    Info = Window:AddTab({ Title = "Info", Icon = "info" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

Tabs.Info:AddParagraph({
    Title = CONFIG.Brand .. " v" .. CONFIG.Version,
    Content = "Owner: " .. CONFIG.Owner .. "\nGratis, tidak diperjualbelikan.",
})

loadManifest()

local placeId = game.PlaceId
local detected = findForPlace(placeId)
local running = false

local Status = Tabs.Main:AddParagraph({
    Title = "Status",
    Content = detected
        and ("Game terdeteksi: " .. detected.name)
        or ("Game tidak dikenal (PlaceId " .. tostring(placeId) .. ")"),
})

local labels = {}
for _, item in ipairs(Manifest) do
    labels[#labels + 1] = item.name
end

local selected = detected and detected.name or labels[1]

local Picker = Tabs.Main:AddDropdown({
    Title = "Pilih script",
    Description = "Daftar script yang tersedia",
    Values = labels,
    Default = selected or "",
    Multi = false,
    Callback = function(value)
        selected = value
    end,
})

Tabs.Main:AddButton({
    Title = "▶  Jalankan script",
    Description = "Jalankan script yang sudah dipilih",
    Callback = function()
        local entry = findByLabel(selected)
        if not entry then
            notify("Gagal", "Script tidak ditemukan di daftar")
            return
        end
        if running then
            notify("Tunggu", "Script lain sedang berjalan")
            return
        end
        if #entry.placeIds > 0 then
            local match = false
            for _, id in ipairs(entry.placeIds) do
                if tonumber(id) == tonumber(placeId) then match = true end
            end
            if not match then
                notify("Bukan game yang cocok", entry.name .. " butuh PlaceId " .. table.concat(entry.placeIds, ", "))
                return
            end
        end

        running = true
        local ok, err = pcall(function()
            local src = fetch("/games/" .. entry.file)
            if not src then error("gagal mengambil " .. entry.file) end
            local fn = loadstring(src)
            if not fn then error("gagal compile " .. entry.file) end
            fn()
        end)
        running = false

        if ok then
            notify("Berhasil", entry.name .. " dijalankan")
        else
            notify("Error", tostring(err))
        end
    end,
})

Tabs.Main:AddButton({
    Title = "🌐  Join server game ini",
    Description = "Teleport ke game dari script yang dipilih",
    Callback = function()
        local entry = findByLabel(selected)
        local target = entry and entry.placeIds[1]
        if not target then
            notify("Tidak ada", "Script ini tidak punya PlaceId")
            return
        end
        notify("Teleport", "Menuju PlaceId " .. tostring(target))
        pcall(function()
            TeleportService:Teleport(target, player)
        end)
    end,
})

Tabs.Main:AddButton({
    Title = "🔄  Refresh daftar",
    Description = "Ambil ulang manifest dari server",
    Callback = function()
        loadManifest()
        local newLabels = {}
        for _, item in ipairs(Manifest) do
            newLabels[#newLabels + 1] = item.name
        end
        local ok = pcall(function()
            Picker:SetValues(newLabels)
        end)
        Status:SetDesc("Daftar diperbarui: " .. #newLabels .. " script")
        if not ok then
            notify("Refresh", "Daftar baru aktif setelah UI dibuka ulang")
        end
    end,
})

Tabs.Main:AddSection({ Title = "Tentang" })
Tabs.Main:AddParagraph({
    Title = "Velda Loader",
    Content = "Satu loadstring, banyak script.\nPilih game, klik jalankan.",
})

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("VeldaLoader")
SaveManager:SetFolder("VeldaLoader/specific-game")
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)
Window:SelectTab(1)
SaveManager:LoadAutoloadConfig()

-- Entry point: wires Core + modules, builds the UI, restores the last saved config.
local genv = (getgenv and getgenv()) or _G

if genv.BF then genv.BF.unload() end

local Core = genv.__BF_CORE or require(script.Parent.core)
genv.BF = Core

Core.configure({ verbose = true })
Core.info("core loaded")

local UI = genv.__BF_UI or require(script.Parent.ui)
Core.register("ui", UI)
UI.build(Core)
local TABS = {
    { "Info",     "ข้อมูลผู้เล่นและสคริปต์" },
    { "Farm",     "ฟาร์มเลเวลและทำเควสต์", "Sea1" },
    { "Farm 2",   "ฟาร์มเลเวลและทำเควสต์", "Sea2" },
    { "Farm 3",   "ฟาร์มเลเวลและทำเควสต์", "Sea3" },
    { "PVP",      "ต่อสู้ ออร่า เล็งเป้า และผู้เล่น", "" },
    { "Teleport", "เดินทาง เกาะ และจุดบันทึก" },
    { "Sea",      "เดินทางข้ามทะเล", "Sea1,Sea2" },
    { "Fruit",    "ค้นหา เก็บ และซื้อผลไม้" },
    { "Shop",     "ซื้อของใน Sea 1", "Sea1" },
    { "Shop 2",   "ซื้อของใน Sea 2", "Sea2" },
    { "Shop 3",   "ซื้อของใน Sea 3", "Sea3" },
    { "Raids/Events", "เรด อีเวนต์ทะเล และ Leviathan", "Sea2,Sea3" },
    { "Extras",   "Race V4 การปลุกพลัง และบอสพิเศษ", "Sea3" },
    { "Player",   "ESP ผู้เล่นและการเคลื่อนที่" },
    { "Config",   "บันทึกและโหลดการตั้งค่า" },
    { "Logs",     "ประวัติการทำงาน" },
}
for _, t in ipairs(TABS) do UI.addTab(t[1], t[2], t[3]) end

local Teleport = genv.__BF_TELEPORT or require(script.Parent.teleport)
Teleport.init(Core, UI)
local Combat = genv.__BF_COMBAT or require(script.Parent.combat)
Combat.init(Core, UI)
local Farm = genv.__BF_FARM or require(script.Parent.farm)
Farm.init(Core, UI)
local Player = genv.__BF_PLAYER or require(script.Parent.player)
Player.init(Core, UI)
local Fruits = genv.__BF_FRUITS or require(script.Parent.fruits)
Fruits.init(Core, UI)
local Shop = genv.__BF_SHOP or require(script.Parent.shop)
Shop.init(Core, UI)
local Events = genv.__BF_EVENTS or require(script.Parent.events)
Events.init(Core, UI)
local Extras = genv.__BF_EXTRAS or require(script.Parent.extras)
Extras.init(Core, UI)
local Info = genv.__BF_INFO or require(script.Parent.info)
Info.init(Core, UI)

do
    local page = UI.page("Config")
    local nameBox = UI.textbox(page, "ชื่อการตั้งค่า...")
    UI.button(page, "บันทึกการตั้งค่า", "บันทึกค่าปัจจุบันด้วยชื่อนี้", function()
        local n = (nameBox.Text ~= "" and nameBox.Text) or "default"
        UI.notify(Core.saveNamedConfig(n) and ("บันทึกแล้ว: " .. n) or "บันทึกไม่สำเร็จ (executor ไม่รองรับ)")
    end)
    UI.section(page, "โหลด (พิมพ์ชื่อด้านบนหรือเลือกด้านล่าง)")
    local saved = Core.listConfigs()
    if #saved == 0 then saved = { "(พิมพ์ชื่อด้านบน)" } end
    local dd = UI.dropdown(page, "รายการที่บันทึก", "การตั้งค่าที่พบตอนเริ่มสคริปต์", saved, function(_) end)
    UI.button(page, "โหลดการตั้งค่า", "ใช้ชื่อในช่องข้อความ หรือเลือกจากรายการ", function()
        local n = (nameBox.Text ~= "" and nameBox.Text) or dd.Get()
        UI.notify(Core.loadNamedConfig(n) and ("โหลดแล้ว: " .. n) or "ไม่พบการตั้งค่า: " .. tostring(n))
    end)
    UI.section(page, "โหลดการตั้งค่าล่าสุดอัตโนมัติเมื่อเริ่ม")
end

do
    local page = UI.page("Logs")
    local out
    UI.button(page, "รีเฟรช", "โหลดประวัติการทำงานใหม่", function() out.Text = Core.dumpLogs() end)
    UI.button(page, "ล้างประวัติ", "ลบประวัติการทำงานทั้งหมด", function() Core.logs = {}; out.Text = "" end)
    out = UI.output(page)
    out.Text = Core.dumpLogs()
end

if Core.loadLastConfig() then Core.info("last config restored") end

Core.info("all modules loaded")
return Core

-- Extras: Sea 3 misc (Race V4, Cake Prince, Rip Indra).
local RS = game:GetService("ReplicatedStorage")

local M = {}
local function commF() local r = RS:FindFirstChild("Remotes"); return r and r:FindFirstChild("CommF_") end
local function call(action, ...)
    local c = commF(); if not c then return end
    local args = table.pack(...)
    local ok, res = pcall(function() return c:InvokeServer(action, table.unpack(args, 1, args.n)) end)
    if M._core then M._core.info("Extras", action, "ok=" .. tostring(ok), tostring(res)) end
    return ok, res
end

local function farmBoss(name)
    local farm = M._core and M._core.modules.farm
    if not farm then return false end
    for _, list in ipairs({ farm.bosses3 or {}, farm.bosses2 or {}, farm.bosses or {} }) do
        for _, b in ipairs(list) do
            if b.name == name then farm.selectedBoss = b; farm.setBossFarm(true); return true end
        end
    end
    return false
end

function M.init(Core, UI)
    M._core, M._ui = Core, UI
    local page = UI.page("Extras")
    if not page then return M end

    UI.section(page, "เผ่า V4")
    UI.button(page, "ตรวจความคืบหน้า V4", "แสดงความคืบหน้าเผ่า V4", function()
        local ok, v = call("RaceV4Progress", "Check")
        UI.notify(ok and ("ความคืบหน้า V4: " .. tostring(v)) or "ระบบเผ่าผิดพลาด")
    end)
    UI.button(page, "วาร์ปไปบททดสอบ V4", "วาร์ปไปบททดสอบเผ่า V4", function() call("RaceV4Progress", "Teleport") end)
    UI.button(page, "อัปเกรด / ปลุกพลังเผ่า", "ซื้อการอัปเกรดเผาถัดไป (V2/V3)", function()
        call("UpgradeRace", "Buy", 2); UI.notify("ส่งคำขออัปเกรดเผ่าแล้ว")
    end)
    UI.button(page, "สุ่มเผ่าใหม่", "สุ่มเผ่าใหม่ (ต้องมีไอเท็มสุ่ม)", function()
        call("RerollRace"); UI.notify("ส่งคำขอสุ่มเผ่าแล้ว")
    end)

    UI.section(page, "บอสพิเศษ")
    UI.button(page, "เรียก Cake Prince", "เรียกบอส Cake Prince", function()
        local ok = call("CakePrinceSpawner", true)
        UI.notify(ok and "เรียก Cake Prince แล้ว" or "เรียก Cake Prince ไม่สำเร็จ")
    end)
    UI.toggle(page, "Cake Prince อัตโนมัติ", "เรียก Cake Prince แล้วฟาร์มต่อ", false, function(s)
        if s then call("CakePrinceSpawner", true); task.wait(0.5); if not farmBoss("Cake Prince") then UI.notify("ไม่พบ Cake Prince ในรายชื่อบอส") end
        else local farm = Core.modules.farm; if farm then farm.setBossFarm(false) end end
    end)
    UI.button(page, "คุยกับ Indra", "เรียก rip_indra (บอสเรด)", function()
        call("IndraTalk"); UI.notify("เรียก Indra แล้ว")
    end)
    UI.toggle(page, "Rip Indra อัตโนมัติ", "คุยกับ Indra แล้วฟาร์ม rip_indra", false, function(s)
        if s then call("IndraTalk"); task.wait(0.5); if not farmBoss("rip_indra") then UI.notify("ไม่พบ rip_indra ในรายชื่อบอส") end
        else local farm = Core.modules.farm; if farm then farm.setBossFarm(false) end end
    end)

    Core.register("extras", M)
    return M
end

return M

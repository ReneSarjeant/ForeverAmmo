local frame = CreateFrame("Frame")
local tip = CreateFrame("GameTooltip", "ForeverAmmoScanTip", UIParent, "GameTooltipTemplate")
local info = C_Item and C_Item.GetItemInfo or GetItemInfo
local instant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
local bag = C_Container
local ammo = 0
local ranged = 18
local kind = {[2]=2, [18]=2, [3]=3}
local names = {[2]="arrows", [3]="bullets"}
local pending, last, waiting, attempts, checking
local function say(msg)
    if msg ~= last then print("|cff72d6ffForeverAmmo|r "..msg) end
    last = msg
end
local function subclass(id, class)
    if not id then return end
    local _,_,_,_,_,c,s = instant(id)
    if c == class then return s end
end
local function dps(id)
    tip:SetOwner(UIParent, "ANCHOR_NONE")
    tip:ClearLines()
    tip:SetHyperlink("item:"..id)
    local value
    for i=2,tip:NumLines() do
        local line = _G["ForeverAmmoScanTipTextLeft"..i]
        local t = line and line:GetText()
        if t and t:lower():find("damage per second",1,true) then
            value = tonumber((t:gsub("|c%x%x%x%x%x%x%x%x",""):match("%d+%.?%d*") or ""))
            if value then break end
        end
    end
    tip:Hide()
    return value
end
local function bestAmmo(want)
    local best, loading
    for b=0,NUM_BAG_SLOTS do
        for s=1,bag.GetContainerNumSlots(b) do
            local item = bag.GetContainerItemInfo(b,s)
            if item and subclass(item.itemID,6)==want then
                local name,link,_,ilvl,level = info(item.itemID)
                if not name then loading=true
                elseif (level or 0)<=UnitLevel("player") then
                    local score = dps(item.itemID)
                    local rank = ilvl or 0
                    if not best or (score or -1) > (best.score or -1)
                        or (score==best.score and rank>best.rank) then
                        best={b=b,s=s,id=item.itemID,name=link or name,score=score,
                              rank=rank,locked=item.isLocked}
                    end
                end
            end
        end
    end
    return best,loading
end
local scan
local function schedule()
    if pending then return end
    pending=true
    C_Timer.After(0.25,function() pending=false; scan(false) end)
end
local function retry()
    attempts=(attempts or 0)+1
    if attempts<=6 then schedule() end
end
scan=function(status)
    local want=kind[subclass(GetInventoryItemID("player",ranged),2)]
    if not want then
        if status then say("Equip a bow, crossbow or gun.") end
        return
    end
    local current=GetInventoryItemID("player",ammo)
    local count=GetInventoryItemCount("player",ammo) or 0
    local loaded=count>0 and subclass(current,6)==want
    if loaded and not status then
        if checking==current then say("Loaded "..(info(current) or names[want])..".") end
        checking=nil; waiting=nil; last=nil; attempts=0
        return
    end
    local best,loading=bestAmmo(want)
    if status then
        say("Loaded: "..(loaded and (count.." x "..(info(current) or names[want])) or "none")
            ..". Best in bags: "..(best and (best.name..(best.score and (" ("..best.score.." DPS)") or " (item level estimate)")) or (loading and "checking" or "none")))
        return
    end
    if loading and (attempts or 0)<6 then retry(); return end
    if not best then say("Out of usable "..names[want].."."); return end
    if UnitIsDeadOrGhost("player") then return end
    if best.locked or GetCursorInfo() or UnitCastingInfo("player") or UnitChannelInfo("player") then
        retry(); return
    end
    if waiting==best.id then return end
    waiting=best.id; checking=best.id
    local function equip()
        bag.PickupContainerItem(best.b,best.s)
        local typ,id=GetCursorInfo()
        if typ=="item" and id==best.id then
            if AutoEquipCursorItem then AutoEquipCursorItem() else EquipCursorItem(ammo) end
        end
    end
    local ok,err=pcall(equip)
    local typ,id=GetCursorInfo()
    if typ=="item" and id==best.id then ClearCursor() end
    if not ok then say("Reload error: "..tostring(err)) end
    C_Timer.After(1,function()
        if checking~=best.id then return end
        if GetInventoryItemID("player",ammo)==best.id and GetInventoryItemCount("player",ammo)>0 then
            schedule()
        else
            checking=nil
            if InCombatLockdown() and UIErrorsFrame then
                UIErrorsFrame:AddMessage("ForeverAmmo: Equip "..best.name.." manually now.",1,0.25,0.1)
            end
            say("Could not load "..best.name..". Type /fammo retry or equip it manually.")
        end
    end)
end
for _,event in ipairs({"PLAYER_ENTERING_WORLD","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED",
    "UNIT_INVENTORY_CHANGED","PLAYER_REGEN_ENABLED","PLAYER_ALIVE","PLAYER_UNGHOST",
    "PLAYER_LEVEL_UP","CURSOR_CHANGED","UNIT_SPELLCAST_STOP","UNIT_SPELLCAST_CHANNEL_STOP"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent",function(_,event,unit)
    if event:match("^UNIT_") and unit~="player" then return end
    if event=="PLAYER_REGEN_ENABLED" or event=="PLAYER_ENTERING_WORLD" then waiting=nil; attempts=0 end
    schedule()
end)
SLASH_FOREVERAMMO1="/fammo"
SlashCmdList.FOREVERAMMO=function(msg)
    last=nil
    if msg:lower()=="retry" then waiting=nil; attempts=0; schedule() else scan(true) end
end



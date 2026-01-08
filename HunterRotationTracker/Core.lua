-- Hunter Rotation Tracker Addon
-- Core functionality for Beast Mastery and Survival hunters

local ADDON_NAME = "HunterRotationTracker"
local frame = CreateFrame("Frame", ADDON_NAME .. "Frame", UIParent)
local textFrame = CreateFrame("Frame", ADDON_NAME .. "TextFrame", UIParent)

-- Default settings
local defaults = {
    enabled = true,
    locked = false,
    x = 0,
    y = -200,
    scale = 1.0,
    showDetails = true,
    showWeaving = false,
    hasSerpentsSwiftness = true,  -- Auto-detected for BM, false for SV
    debugMode = false,
}

-- Initialize saved variables
HunterRotationTrackerDB = HunterRotationTrackerDB or {}

-- Helper function to merge defaults
local function InitDB()
    for k, v in pairs(defaults) do
        if HunterRotationTrackerDB[k] == nil then
            HunterRotationTrackerDB[k] = v
        end
    end
end

-- Check if player has a buff
local function HasBuff(buffName)
    for i = 1, 40 do
        local name = UnitBuff("player", i)
        if not name then break end
        if name == buffName then return true end
    end
    return false
end

-- Check if player has Serpent's Swiftness talented
-- This is a Beast Mastery talent - Survival hunters won't have it
local function HasSerpentsSwiftness()
    -- In Classic Era (vanilla), Serpent's Swiftness doesn't exist yet
    -- It's added in TBC, so for now return the manual setting
    -- This will auto-work when TBC prepatch hits
    
    -- Try to detect if we're in TBC by checking API availability
    if GetTalentInfo then
        -- TBC/WotLK API available
        for tab = 1, 3 do
            local numTalents = GetNumTalents(tab)
            if numTalents and numTalents > 0 then
                for talent = 1, numTalents do
                    local name, iconTexture, tier, column, rank, maxRank = GetTalentInfo(tab, talent)
                    if name and name:find("Serpent") then
                        return rank > 0
                    end
                end
            end
        end
    end
    
    -- Fallback to manual setting (for vanilla, or if detection fails)
    return HunterRotationTrackerDB.hasSerpentsSwiftness
end

-- Calculate current haste and rotation
local function CalculateRotation()
    -- Get ranged weapon speed
    local speed = UnitRangedDamage("player")
    
    if not speed or speed == 0 then
        return {
            rotation = "NO WEAPON",
            eWS = 0,
            haste = 0,
            color = {1, 0.5, 0.5}
        }
    end
    
    -- Calculate haste multiplier
    local haste = 1.0
    local hasteSources = {}
    
    -- Quiver (15%)
    -- Available to all hunter specs
    if GetInventoryItemLink("player", 0) then
        haste = haste * 1.15
        table.insert(hasteSources, "Quiver")
    end
    
    -- Serpent's Swiftness (20%)
    -- Beast Mastery talent only - Survival hunters won't have this
    -- Auto-detected based on talent points
    local hasSS = HasSerpentsSwiftness()
    if hasSS then
        haste = haste * 1.20
        table.insert(hasteSources, "SS")
    end
    
    -- Improved Aspect of the Hawk (15%)
    -- Available to both BM and SV specs
    if HasBuff("Improved Aspect of the Hawk") then
        haste = haste * 1.15
        table.insert(hasteSources, "IAotH")
    end
    
    -- Rapid Fire (40%)
    -- Available to all hunter specs
    if HasBuff("Rapid Fire") then
        haste = haste * 1.40
        table.insert(hasteSources, "RF")
    end
    
    -- Bloodlust/Heroism (30%)
    if HasBuff("Bloodlust") or HasBuff("Heroism") then
        haste = haste * 1.30
        table.insert(hasteSources, "BL")
    end
    
    -- Drums of Battle (5%)
    if HasBuff("Drums of Battle") then
        haste = haste * 1.05
        table.insert(hasteSources, "Drums")
    end
    
    -- Haste potion/DST
    if HasBuff("Haste") then
        haste = haste * 1.25
        table.insert(hasteSources, "Pot/DST")
    end
    
    -- Calculate effective weapon speed
    local eWS = speed / haste
    
    -- Determine rotation and color based on accurate thresholds from guides
    local rotation, color, details
    
    if eWS >= 2.8 then
        -- Base BM haste (Quiver + SS) = 2.17s eWS for 3.0 bow
        rotation = "French (5:5:1:1)"
        color = {0.3, 1, 0.3}
        details = "auto-steady-multi / auto-steady / auto-steady-arcane / auto-steady / auto-steady"
        
    elseif eWS >= 1.7 then
        -- With IAotH proc or similar single buff = ~1.89s eWS
        rotation = "Long French (5:6:1:1)"
        color = {0.5, 1, 0.5}
        details = "auto-steady-arcane / auto-multi / auto-steady (x4)"
        
    elseif eWS >= 1.5 then
        -- Moderate haste, clean 1:1 territory
        rotation = "1:1"
        color = {1, 1, 0.3}
        details = "auto - steady (repeat, use Multi on CD)"
        
    elseif eWS >= 1.3 then
        -- Still 1:1 but may start seeing slight drift
        rotation = "1:1"
        color = {1, 0.9, 0.3}
        details = "auto - steady (watch for auto drift)"
        
    elseif eWS >= 1.15 then
        -- RF + IAotH or similar = ~1.2-1.35s, skipping rotation territory
        rotation = "x-1:x (2:3)"
        color = {1, 0.75, 0.3}
        details = "Periodically let 2 autos through before Steady (use Multi before catchup)"
        
    elseif eWS >= 1.0 then
        -- High haste, tighter x-1:x patterns
        rotation = "x-1:x (tighter)"
        color = {1, 0.6, 0.2}
        details = "More frequent catchup autos, denser packing"
        
    elseif eWS >= 0.75 then
        -- RF + BL or similar extreme haste
        rotation = "1:2"
        color = {1, 0.4, 0.4}
        details = "auto - auto - steady"
        
    elseif eWS >= 0.62 then
        -- Maximum P1 haste (RF + BL + IAotH + Drums + Pot)
        rotation = "1:3 / 2:5"
        color = {1, 0.2, 0.2}
        details = "auto - auto - auto - steady (or alternate 1:2/1:3)"
        
    else
        -- Theoretical maximum (not achievable in P1)
        rotation = "1:4 (Theoretical)"
        color = {1, 0, 1}
        details = "Requires gear haste unavailable in P1"
    end
    
    return {
        rotation = rotation,
        eWS = eWS,
        haste = haste,
        speed = speed,
        color = color,
        details = details,
        hasteSources = table.concat(hasteSources, " + ")
    }
end

-- Create the display
local function CreateDisplay()
    -- Main text
    local text = textFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    text:SetPoint("CENTER", textFrame, "CENTER", 0, 20)
    text:SetFont("Fonts\\FRIZQT__.TTF", 24, "OUTLINE")
    textFrame.rotation = text
    
    -- eWS and haste text
    local subtext = textFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    subtext:SetPoint("TOP", text, "BOTTOM", 0, -5)
    subtext:SetFont("Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
    textFrame.stats = subtext
    
    -- Details text (optional)
    local details = textFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    details:SetPoint("TOP", subtext, "BOTTOM", 0, -3)
    details:SetFont("Fonts\\FRIZQT__.TTF", 12)
    details:SetTextColor(0.8, 0.8, 0.8)
    textFrame.details = details
    
    -- Make frame draggable when unlocked
    textFrame:SetMovable(true)
    textFrame:EnableMouse(false)
    textFrame:SetClampedToScreen(true)
    textFrame:SetWidth(400)
    textFrame:SetHeight(100)
    
    textFrame:SetScript("OnMouseDown", function(self)
        if not HunterRotationTrackerDB.locked then
            self:StartMoving()
        end
    end)
    
    textFrame:SetScript("OnMouseUp", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        HunterRotationTrackerDB.x = x
        HunterRotationTrackerDB.y = y
    end)
    
    -- Position frame
    textFrame:SetPoint("CENTER", UIParent, "CENTER", HunterRotationTrackerDB.x, HunterRotationTrackerDB.y)
    textFrame:SetScale(HunterRotationTrackerDB.scale)
end

-- Update the display
local function UpdateDisplay()
    if not HunterRotationTrackerDB.enabled then
        textFrame:Hide()
        return
    end
    
    local data = CalculateRotation()
    
    -- Update rotation text
    textFrame.rotation:SetText(data.rotation)
    textFrame.rotation:SetTextColor(data.color[1], data.color[2], data.color[3])
    
    -- Update stats text
    local statsText = string.format("eWS: %.2f | Haste: %.0f%%", 
        data.eWS, 
        (data.haste - 1) * 100)
    
    if HunterRotationTrackerDB.showDetails and data.hasteSources ~= "" then
        statsText = statsText .. "\n" .. data.hasteSources
    end
    
    -- Debug mode shows raw weapon speed
    if HunterRotationTrackerDB.debugMode then
        statsText = statsText .. string.format("\n[DEBUG] Base Speed: %.2f", data.speed)
    end
    
    textFrame.stats:SetText(statsText)
    
    -- Update details text
    if HunterRotationTrackerDB.showDetails and data.details then
        textFrame.details:SetText(data.details)
        textFrame.details:Show()
    else
        textFrame.details:Hide()
    end
    
    textFrame:Show()
end

-- Make UpdateDisplay accessible to other files
frame.UpdateDisplay = UpdateDisplay

-- Event handler
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("UNIT_INVENTORY_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")

frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        InitDB()
        CreateDisplay()
        UpdateDisplay()
    elseif event == "PLAYER_ENTERING_WORLD" then
        UpdateDisplay()
    elseif event == "UNIT_AURA" and arg1 == "player" then
        UpdateDisplay()
    elseif event == "UNIT_INVENTORY_CHANGED" and arg1 == "player" then
        UpdateDisplay()
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" then
        UpdateDisplay()
    end
end)

-- Slash commands
SLASH_HUNTERROTATION1 = "/hunterrot"
SLASH_HUNTERROTATION2 = "/hrot"

SlashCmdList["HUNTERROTATION"] = function(msg)
    msg = msg:lower():trim()
    
    if msg == "toggle" then
        HunterRotationTrackerDB.enabled = not HunterRotationTrackerDB.enabled
        print("|cff00ff00HunterRotationTracker:|r " .. (HunterRotationTrackerDB.enabled and "Enabled" or "Disabled"))
        UpdateDisplay()
        
    elseif msg == "lock" then
        HunterRotationTrackerDB.locked = true
        textFrame:EnableMouse(false)
        print("|cff00ff00HunterRotationTracker:|r Locked")
        
    elseif msg == "unlock" then
        HunterRotationTrackerDB.locked = false
        textFrame:EnableMouse(true)
        print("|cff00ff00HunterRotationTracker:|r Unlocked - drag to move")
        
    elseif msg == "reset" then
        HunterRotationTrackerDB.x = 0
        HunterRotationTrackerDB.y = -200
        textFrame:ClearAllPoints()
        textFrame:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
        print("|cff00ff00HunterRotationTracker:|r Position reset")
        
    elseif msg == "details" then
        HunterRotationTrackerDB.showDetails = not HunterRotationTrackerDB.showDetails
        print("|cff00ff00HunterRotationTracker:|r Details " .. (HunterRotationTrackerDB.showDetails and "shown" or "hidden"))
        UpdateDisplay()
        
    elseif msg:match("^scale%s+(.+)") then
        local scale = tonumber(msg:match("^scale%s+(.+)"))
        if scale and scale >= 0.5 and scale <= 2.0 then
            HunterRotationTrackerDB.scale = scale
            textFrame:SetScale(scale)
            print("|cff00ff00HunterRotationTracker:|r Scale set to " .. scale)
        else
            print("|cff00ff00HunterRotationTracker:|r Invalid scale (use 0.5 to 2.0)")
        end
        
    elseif msg == "ss" or msg == "serpent" then
        HunterRotationTrackerDB.hasSerpentsSwiftness = not HunterRotationTrackerDB.hasSerpentsSwiftness
        print("|cff00ff00HunterRotationTracker:|r Serpent's Swiftness " .. (HunterRotationTrackerDB.hasSerpentsSwiftness and "ENABLED" or "DISABLED"))
        UpdateDisplay()
        
    elseif msg == "ss" or msg == "serpent" then
        HunterRotationTrackerDB.hasSerpentsSwiftness = not HunterRotationTrackerDB.hasSerpentsSwiftness
        print("|cff00ff00HunterRotationTracker:|r Serpent's Swiftness " .. (HunterRotationTrackerDB.hasSerpentsSwiftness and "ENABLED" or "DISABLED"))
        print("(Note: SS talent doesn't exist in vanilla, this is for TBC prepatch)")
        UpdateDisplay()
        
    elseif msg == "debug" then
        HunterRotationTrackerDB.debugMode = not HunterRotationTrackerDB.debugMode
        print("|cff00ff00HunterRotationTracker:|r Debug mode " .. (HunterRotationTrackerDB.debugMode and "ON" or "OFF"))
        UpdateDisplay()
        
    else
        print("|cff00ff00HunterRotationTracker Commands:|r")
        print("  /hrot toggle - Enable/disable display")
        print("  /hrot lock - Lock position")
        print("  /hrot unlock - Unlock position (drag to move)")
        print("  /hrot reset - Reset position to center")
        print("  /hrot details - Toggle detailed info")
        print("  /hrot scale <0.5-2.0> - Set display scale")
        print("  /hrot ss - Toggle Serpent's Swiftness (for TBC)")
        print("  /hrot debug - Toggle debug mode")
    end
end

print("|cff00ff00HunterRotationTracker|r loaded! Type /hrot for commands")

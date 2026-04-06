-- CombatStats addon for WoW 1.12
-- Displays combat statistics in a movable window

CombatStats = {
    stats = {
        misses = 0,
        hits = 0,
        crits = 0,
        extraAttacks = 0,
        dodges = 0,
        parries = 0,
        blocks = 0,
        totalAttacks = 0
    },
    inCombat = false,
    combatStartTime = nil
}

-- Initialize addon
function CombatStats_OnLoad()
    this:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS")
    this:RegisterEvent("CHAT_MSG_COMBAT_SELF_DAMAGE")
    this:RegisterEvent("CHAT_MSG_COMBAT_SELF_MISSES")
    this:RegisterEvent("CHAT_MSG_COMBAT_SELF_BUFF")
    this:RegisterEvent("CHAT_MSG_COMBAT_MISC_INFO")
    this:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE")
    this:RegisterEvent("CHAT_MSG_SPELL_SELF_BUFF")
    this:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS")
    this:RegisterEvent("PLAYER_REGEN_ENABLED")
    this:RegisterEvent("PLAYER_REGEN_DISABLED")
    this:RegisterEvent("PLAYER_ENTERING_WORLD")
    
    -- Initialize saved variables
    if not CombatStatsDB then
        CombatStatsDB = {}
    end
    
    -- Restore window position if saved
    if CombatStatsDB.position then
        CombatStatsFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 
                                  CombatStatsDB.position.x, CombatStatsDB.position.y)
    end

    SLASH_COMBATSTATS1 = "/combatstats"
    SlashCmdList["COMBATSTATS"] = function(msg)
        if not CombatStatsFrame then
            return
        end

        local cmd = string.lower(msg or "")
        cmd = string.gsub(cmd, "^%s+", "")
        cmd = string.gsub(cmd, "%s+$", "")

        if cmd == "show" then
            CombatStatsFrame:Show()
        elseif cmd == "hide" then
            CombatStatsFrame:Hide()
        else
            if CombatStatsFrame:IsShown() then
                CombatStatsFrame:Hide()
            else
                CombatStatsFrame:Show()
            end
        end
    end
end

-- Event handler
function CombatStats_OnEvent(event)
    if event == "CHAT_MSG_COMBAT_SELF_HITS" or event == "CHAT_MSG_COMBAT_SELF_DAMAGE" or event == "CHAT_MSG_COMBAT_SELF_MISSES" or event == "CHAT_MSG_COMBAT_SELF_BUFF" or event == "CHAT_MSG_COMBAT_MISC_INFO" or event == "CHAT_MSG_SPELL_SELF_DAMAGE" or event == "CHAT_MSG_SPELL_SELF_BUFF" or event == "CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS" then
        CombatStats_ProcessCombatMessage(event, arg1)
    elseif event == "PLAYER_REGEN_DISABLED" then
        CombatStats_EnterCombat()
    elseif event == "PLAYER_REGEN_ENABLED" then
        CombatStats_ExitCombat()
    elseif event == "PLAYER_ENTERING_WORLD" then
        CombatStats_ResetStats()
    end
end

-- Enter combat
function CombatStats_EnterCombat()
    CombatStats.inCombat = true
    CombatStats.combatStartTime = time()
    CombatStats_ResetStats()
    CombatStats_UpdateDisplay()
end

-- Exit combat
function CombatStats_ExitCombat()
    CombatStats.inCombat = false
end

-- Reset statistics
function CombatStats_ResetStats()
    CombatStats.stats.misses = 0
    CombatStats.stats.hits = 0
    CombatStats.stats.crits = 0
    CombatStats.stats.extraAttacks = 0
    CombatStats.stats.dodges = 0
    CombatStats.stats.parries = 0
    CombatStats.stats.blocks = 0
    CombatStats.stats.totalAttacks = 0
end

-- Process combat log events
function CombatStats_ProcessCombatMessage(event, msg)
    if not msg or msg == "" then
        return
    end

    local lowerMsg = string.lower(msg)
    if string.find(lowerMsg, "extra attack", 1, true) then
        local gained
        local _, _, gainedStr = string.find(msg, "You gain (%d+) extra attack")
        if gainedStr then
            gained = tonumber(gainedStr)
        end

        if gained then
            CombatStats.stats.extraAttacks = CombatStats.stats.extraAttacks + gained
        else
            CombatStats.stats.extraAttacks = CombatStats.stats.extraAttacks + 1
        end
    end

    -- Note: WoW 1.12 doesn't expose a structured combat log event.
    -- We parse the combat chat text (English client). If you're on a non-English client,
    -- we'll want to switch to global pattern strings for localization.

    if event == "CHAT_MSG_COMBAT_SELF_MISSES" then
        -- Examples (English):
        -- "You miss <target>."
        -- "You attack. <target> dodges."
        -- "You attack. <target> parries."
        -- "You attack. <target> blocks."
        CombatStats.stats.totalAttacks = CombatStats.stats.totalAttacks + 1

        if string.find(msg, "You miss") then
            CombatStats.stats.misses = CombatStats.stats.misses + 1
        elseif string.find(msg, " dodges%.") then
            CombatStats.stats.dodges = CombatStats.stats.dodges + 1
        elseif string.find(msg, " parries%.") then
            CombatStats.stats.parries = CombatStats.stats.parries + 1
        elseif string.find(msg, " blocks%.") then
            CombatStats.stats.blocks = CombatStats.stats.blocks + 1
        end
    elseif event == "CHAT_MSG_COMBAT_SELF_HITS" or event == "CHAT_MSG_COMBAT_SELF_DAMAGE" then
        -- Examples (English):
        -- "You hit <target> for 12."
        -- "You crit <target> for 24."
        CombatStats.stats.totalAttacks = CombatStats.stats.totalAttacks + 1

        if string.find(msg, "You crit ") then
            CombatStats.stats.crits = CombatStats.stats.crits + 1
        elseif string.find(msg, "You hit ") then
            CombatStats.stats.hits = CombatStats.stats.hits + 1
        end
    elseif event == "CHAT_MSG_SPELL_SELF_DAMAGE" then
        -- Examples (English):
        -- "Your Fireball hits <target> for 123 Fire damage."
        -- "Your Fireball crits <target> for 246 Fire damage."
        if string.find(msg, " hits ") or string.find(msg, " crits ") then
            CombatStats.stats.totalAttacks = CombatStats.stats.totalAttacks + 1

            if string.find(msg, " crits ") then
                CombatStats.stats.crits = CombatStats.stats.crits + 1
            else
                CombatStats.stats.hits = CombatStats.stats.hits + 1
            end
        end
    end

    CombatStats_UpdateDisplay()
end

-- Update the display
function CombatStats_UpdateDisplay()
    if CombatStatsFrame then
        local missText = "Misses: " .. CombatStats.stats.misses
        local hitText = "Hits: " .. CombatStats.stats.hits
        local critText = "Crits: " .. CombatStats.stats.crits
        local extraText = "Extra Attacks: " .. CombatStats.stats.extraAttacks
        local dodgeText = "Dodges: " .. CombatStats.stats.dodges
        local parryText = "Parries: " .. CombatStats.stats.parries
        local blockText = "Blocks: " .. CombatStats.stats.blocks
        local totalText = "Total Attacks: " .. CombatStats.stats.totalAttacks
        
        -- Calculate miss percentage
        local missPercent = 0
        if CombatStats.stats.totalAttacks > 0 then
            missPercent = string.format("%.1f", (CombatStats.stats.misses / CombatStats.stats.totalAttacks) * 100)
        end
        local missPercentText = "Miss %: " .. missPercent
        
        -- Update text labels
        if CombatStatsFrame_Misses then
            CombatStatsFrame_Misses:SetText(missText)
        end
        if CombatStatsFrame_Hits then
            CombatStatsFrame_Hits:SetText(hitText)
        end
        if CombatStatsFrame_Crits then
            CombatStatsFrame_Crits:SetText(critText)
        end
        if CombatStatsFrame_ExtraAttacks then
            CombatStatsFrame_ExtraAttacks:SetText(extraText)
        end
        if CombatStatsFrame_Dodges then
            CombatStatsFrame_Dodges:SetText(dodgeText)
        end
        if CombatStatsFrame_Parries then
            CombatStatsFrame_Parries:SetText(parryText)
        end
        if CombatStatsFrame_Blocks then
            CombatStatsFrame_Blocks:SetText(blockText)
        end
        if CombatStatsFrame_Total then
            CombatStatsFrame_Total:SetText(totalText)
        end
        if CombatStatsFrame_MissPercent then
            CombatStatsFrame_MissPercent:SetText(missPercentText)
        end
    end
end

-- Save window position
function CombatStats_SavePosition()
    local x, y = CombatStatsFrame:GetLeft(), CombatStatsFrame:GetTop()
    if not CombatStatsDB.position then
        CombatStatsDB.position = {}
    end
    CombatStatsDB.position.x = x
    CombatStatsDB.position.y = y
end

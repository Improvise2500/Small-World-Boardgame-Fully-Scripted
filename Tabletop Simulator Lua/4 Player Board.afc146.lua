expansions = {["spidersWeb"]={"1378b3", false, 3, 3},
              ["cursed"]={"e6f7ce", false, 2, 5},
              ["grandDames"]={"24f380", false, 3 ,2},
              ["royalBonus"]={"79496d", false, 3, 3},
              ["beNotAffraid"]={"cafafa", false, 5, 5},
              ["allExpansions"]={nil, false},}

positions = {{power={32.18, 0.94, -5.93}, race={34.36, 0.94, -5.96}},
            {power={32.18, 0.94, -3.46}, race={34.36, 0.94, -3.49}},
            {power={32.18, 0.94, -1.02}, race={34.36, 0.94, -1.05}},
            {power={32.17, 0.94, 1.41}, race={34.36, 0.94, 1.38}},
            {power={32.17, 0.94, 3.87}, race={34.36, 0.94, 3.84}},
            {power={32.14, 0.94, 6.30}, race={34.32, 0.94, 6.27}},
}

-- ============================================================
-- RIVER AUTOMATION
-- ============================================================

river = {}
river_initialized = false
river_busy = false

PLAYER_ZONE_GUIDS = {
    White  = "0b0bd7",
    Red    = "0f5ef0",
    Orange = "21ce9e",
    Yellow = "9a499a",
    Green  = "165510",
    Blue   = "23c9f0",
    Purple = "ee27d8",
}

DECK_GUIDS = {["83d4fa"] = true, ["f953d5"] = true}

-- Infinite Bag containing the '1' coin
COIN_BAG_GUID = "d6011d"

-- Trash Container GUID
TRASH_GUID = "70b9f6"

-- Leaders Expansion Bag
LEADERS_BAG_GUID = "8f322a"

-- NEW: Round Tracking
CROWN_GUID = "f7a5ff"
UPCOMING_DECK_GUID = "1ba826"

-- River Buy Buttons
BUTTON_GUIDS = {
    "dfbce0", "4ec413", "3b6114", "0cfbe5", "6634cf", "8a37d5"
}

-- Decline Buttons (Physical Objects)
DECLINE_BUTTON_GUIDS = {
    Red    = "2fcc6e",
    Purple = "8a69d0",
    Blue   = "3c2593",
    Green  = "556734",
    Yellow = "631c65",
    Orange = "13629c"
}

-- Spirit Buttons
SPIRIT_BUTTON_GUIDS = {
    Red    = "c0f7ac",
    Purple = "4ab6f9",
    Blue   = "b6fa1e",
    Green  = "0bc547",
    Yellow = "ec46e4",
    Orange = "948827"
}

-- Player hidden box GUIDs
PLAYER_BOX_GUIDS = {
    Red    = "19b9dd",
    Purple = "fa4ac3",
    Blue   = "9cb32d",
    Green  = "64f266",
    Yellow = "37c3b9",
    Orange = "7dcf15",
}

-- Victory Point Counters
PLAYER_COUNTER_GUIDS = {
    Red    = "c661b3",
    Purple = "61dfed",
    Blue   = "010934",
    Green  = "c837c8",
    Yellow = "01543d",
    Orange = "80626d"
}

-- Keep tokens/extras left of box center
BOX_LEFT_OFFSET = 5

-- Tile rotation per player color
PLAYER_TILE_ROTATION = {
    Red    = {0, 180, 0},
    Purple = {0, 180, 0},
    Blue   = {0, 180, 0},
    Green  = {0, 0, 0},
    Yellow = {0, 0, 0},
    Orange = {0, 0, 0},
    White  = {0, 180, 0},
}

function onLoad(save_state)
    self.interactable = false
    for exp, vals in pairs(expansions) do
        if exp=="allExpansions" then break end
        local obj = getObjectFromGUID(vals[1])
        if obj then obj.interactable = false end
    end
    Wait.time(tryInitRiver, 2)
    Wait.time(createDeclineButtons, 3) 
    Wait.time(createSpiritButtons, 3)
    
    -- Start monitoring the Crown
    startLuaCoroutine(self, "crownWatcher")
end

function selectExpansion(player, value, id)
    if id=="allExpansions" then
        if value=="False" then
            for cId, vals in pairs(expansions) do
                self.UI.setAttribute(cId, "isOn", "False")
                self.UI.setAttribute(cId, "color", "White")
                vals[2] = false
            end
        else
            for cId, vals in pairs(expansions) do
                self.UI.setAttribute(cId, "isOn", "True")
                self.UI.setAttribute(cId, "color", "Green")
                vals[2] = true
            end
        end
    end
    if value=="True" then
        self.UI.setAttribute(id, "color", "Green")
        expansions[id][2] = true
    else
        self.UI.setAttribute(id, "color", "White")
        expansions[id][2] = false
    end
end


function startSetup(player, value, id)
    num_players = tonumber(string.sub(id, 1, 1))
    function setupCo()
        race_banner_box = getObjectFromGUID("83d4fa")
        power_box = getObjectFromGUID("f953d5")
        take_vals_race = {position={35.02, 0.74, 12.99},
                     rotation={0.00, 180.00, 0.00},
                     callback_function=function(o) race_banner_box.putObject(o) end}
        take_vals_power = {position={31.58, 0.74, 12.11},
                          rotation={0.00, 180.00, 0.00},
                          callback_function=function(o) power_box.putObject(o) end}

        for exp, vals in pairs(expansions) do
            if exp=="allExpansions" then break end
            if vals[2] == true then
                box = getObjectFromGUID(vals[1])
                for i=1, vals[3] do
                    box.takeObject(take_vals_race)
                    wait(10)
                end
                for i=1, vals[4] do
                    box.takeObject(take_vals_power)
                    wait(10)
                end

            end
        end
        wait(200)
        race_banner_box.shuffle()
        power_box.shuffle()
        params={rotation={0.00, 180, 0.00}}
        for _, pos in ipairs(positions) do
            params.position=pos.power
            power_box.takeObject(params)
            params.position=pos.race
            race_banner_box.takeObject(params)
            wait(20)
        end
        Wait.time(tryInitRiver, 2)
        return 1
    end
    startLuaCoroutine(self, 'setupCo')
    self.UI.setAttribute("settingsPanel", "active", "False")
    if num_players~=4 then
        board = self.setState(num_players-1)
        board.interactable = false
    end
    Global.call('setup', {num_players})
end

-- ============================================================
-- CROWN WATCHER (ROUND TRACK AUTOMATION)
-- ============================================================

round_busy = false

function crownWatcher()
    local crown = getObjectFromGUID(CROWN_GUID)
    local wasHeld = false
    
    while true do
        if not crown then
            crown = getObjectFromGUID(CROWN_GUID)
            wait(60) -- Wait if crown is missing/loading
        else
            if crown.held_by_color then
                wasHeld = true
            elseif wasHeld then
                -- Crown was just dropped
                wasHeld = false
                wait(60) -- Wait ~1 second for physics to settle
                if not round_busy then
                    checkCrownSnap(crown)
                end
            end
            wait(30) -- Check roughly every 0.5s
        end
    end
    return 1
end

function checkCrownSnap(crown)
    local pos = crown.getPosition()
    local snaps = self.getSnapPoints()
    if not snaps then return end
    
    for _, s in ipairs(snaps) do
        if s.tags then
            for _, t in ipairs(s.tags) do
                if t == "Round track" then
                    local snapPos = self.positionToWorld(s.position)
                    -- Calculate distance manually to see if we landed on this snap
                    local dx = pos.x - snapPos.x
                    local dz = pos.z - snapPos.z
                    local dist = math.sqrt(dx*dx + dz*dz)
                    
                    if dist < 0.5 then 
                        dealEventCard()
                        return
                    end
                end
            end
        end
    end
end

function dealEventCard()
    local deck = getObjectFromGUID(UPCOMING_DECK_GUID)
    if not deck then 
        print("Error: Event Deck not found (" .. UPCOMING_DECK_GUID .. ")")
        return 
    end
    
    -- Look for snap point tagged "CurrentCard"
    local targetPos = getSnapPointWorldPosition("CurrentCard")
    
    if targetPos then
        round_busy = true
        -- Move top card
        deck.takeObject({
            position = {targetPos.x, targetPos.y + 0.5, targetPos.z},
            rotation = {0, 180, 0}, -- Ensure face up
            smooth = true,
            callback_function = function(obj)
                -- MAGIC FIX: Tag the new card so it snaps to the "CurrentCard" snap point
                if obj then 
                    obj.addTag("CurrentCard") 
                end
                round_busy = false
            end
        })
        broadcastToAll("New Round: Event Card Revealed!", {0.2, 0.8, 0.8})
    else
        print("Error: Snap point 'CurrentCard' not found on board. Please tag the snap point!")
    end
end

-- ============================================================
-- DECLINE & SPIRIT AUTOMATION
-- ============================================================

function createDeclineButtons()
    for color, guid in pairs(DECLINE_BUTTON_GUIDS) do
        local btnObj = getObjectFromGUID(guid)
        if btnObj then
            btnObj.createButton({
                click_function = "clickDecline" .. color,
                function_owner = self,
                label          = "DECLINE",
                position       = {0, 0.3, 0},
                rotation       = {0, 180, 0}, 
                width          = 650,         
                height         = 250,         
                font_size      = 150,         
                color          = {0.1, 0.1, 0.1, 0}, 
                font_color     = {1, 1, 1, 1},
                tooltip        = "Flip Active Race & Tokens to Decline"
            })
            
            self.setVar("clickDecline" .. color, function(obj, ply) 
                goInDecline(color) 
            end)
        end
    end
end

function createSpiritButtons()
    for color, guid in pairs(SPIRIT_BUTTON_GUIDS) do
        local btnObj = getObjectFromGUID(guid)
        if btnObj then
            btnObj.createButton({
                click_function = "clickSpirit" .. color,
                function_owner = self,
                label          = "SPIRIT",
                position       = {0, 0.3, 0},
                rotation       = {0, 180, 0}, 
                width          = 650,         
                height         = 250,         
                font_size      = 150,         
                color          = {0.1, 0.1, 0.1, 0}, 
                font_color     = {1, 1, 1, 1},
                tooltip        = "Move Declined Race to Spirit Slot"
            })
            
            self.setVar("clickSpirit" .. color, function(obj, ply) 
                moveToSpirit(color) 
            end)
        end
    end
end

function goInDecline(playerColor)
    local zoneGUID = PLAYER_ZONE_GUIDS[playerColor]
    if not zoneGUID then return end
    
    local zone = getObjectFromGUID(zoneGUID)
    if not zone then return end

    local objects = zone.getObjects()
    local oldDeclinedObjects = {}
    local potentialActive = {}

    -- PRE-CALCULATE Spirit Positions to protect them
    local sRace, sPower = findSpiritDestinations(zone, playerColor)

    -- 1. Identify Objects
    for _, obj in ipairs(objects) do
        if not obj.getLock() and obj ~= zone and obj ~= self then
            local rot = obj.getRotation()
            -- Check if Flipped (upside down)
            local isFlipped = (math.abs(rot.z) > 170) or (math.abs(rot.x) > 170)
            
            if isFlipped then
                -- CRITICAL: Do NOT trash if it is sitting on a Spirit Snap Point
                local pos = obj.getPosition()
                local isSafeSpirit = false
                
                if sRace then
                    local dx = pos.x - sRace.x
                    local dz = pos.z - sRace.z
                    if (dx*dx + dz*dz) < 1.0 then isSafeSpirit = true end
                end
                
                if sPower then
                    local dx = pos.x - sPower.x
                    local dz = pos.z - sPower.z
                    if (dx*dx + dz*dz) < 1.0 then isSafeSpirit = true end
                end

                if not isSafeSpirit then
                    table.insert(oldDeclinedObjects, obj)
                end
            else
                table.insert(potentialActive, obj)
            end
        end
    end

    -- 2. Smart Detection (Active Race vs Power)
    local activeRace, activePower = nil, nil
    if #potentialActive > 0 then
        table.sort(potentialActive, function(a, b)
            local ba = a.getBounds().size
            local bb = b.getBounds().size
            local volA = ba.x * ba.y * ba.z
            local volB = bb.x * bb.y * bb.z
            return volA > volB
        end)
        activeRace = potentialActive[1]
        if #potentialActive >= 2 then
            activePower = potentialActive[2]
        end
    end

    if not activeRace and not activePower then
        broadcastToColor("No Active Race/Power found to decline!", playerColor, {1,0,0})
        return
    end

    -- 3. Trash Old Declined (Standard Only)
    local trash = getObjectFromGUID(TRASH_GUID)
    for _, oldObj in ipairs(oldDeclinedObjects) do
        local oldName = oldObj.getName()
        if oldName and oldName ~= "" then
            trashTokensFor(oldName, trash)
        end
        if trash then trash.putObject(oldObj)
        else oldObj.destruct() end
    end

    -- 4. Flip Active Tokens
    if activeRace then
        local raceName = activeRace.getName()
        if raceName and raceName ~= "" then
            flipTokensOnBoard(raceName)
        end
    end

    -- 5. Move Active to Decline Slots
    local declinePosRace, declinePosPower, rot = findDeclineDestinations(zone, playerColor)
    if not declinePosRace or not declinePosPower then
        broadcastToColor("Error: Missing Decline Snap Points! Tags 'Decline_Race' / 'Decline_Power' not found.", playerColor, {1,0,0})
        return
    end

    local flipRot = {rot[1], rot[2], 180}

    if activeRace then
        activeRace.setPositionSmooth({x=declinePosRace.x, y=declinePosRace.y + 2, z=declinePosRace.z}, false, false)
        activeRace.setRotationSmooth(flipRot, false, false)
    end
    if activePower then
        activePower.setPositionSmooth({x=declinePosPower.x, y=declinePosPower.y + 2, z=declinePosPower.z}, false, false)
        activePower.setRotationSmooth(flipRot, false, false)
    end

    broadcastToColor("Race went into Decline!", playerColor, {0.5, 0.5, 0.5})
end

function moveToSpirit(playerColor)
    local zoneGUID = PLAYER_ZONE_GUIDS[playerColor]
    if not zoneGUID then return end
    local zone = getObjectFromGUID(zoneGUID)
    if not zone then return end

    local objects = zone.getObjects()
    local declinedObjects = {}

    -- 1. Find currently declined (flipped) objects
    for _, obj in ipairs(objects) do
        if not obj.getLock() and obj ~= zone and obj ~= self then
            local rot = obj.getRotation()
            local isFlipped = (math.abs(rot.z) > 170) or (math.abs(rot.x) > 170)
            if isFlipped then
                table.insert(declinedObjects, obj)
            end
        end
    end

    if #declinedObjects == 0 then
        broadcastToColor("No Declined Race found to turn into Spirit!", playerColor, {1,0,0})
        return
    end

    -- 2. Sort to find Race vs Power (Volume Check)
    local spiritRace, spiritPower = nil, nil
    table.sort(declinedObjects, function(a, b)
        local ba = a.getBounds().size
        local bb = b.getBounds().size
        local volA = ba.x * ba.y * ba.z
        local volB = bb.x * bb.y * bb.z
        return volA > volB
    end)
    spiritRace = declinedObjects[1]
    if #declinedObjects >= 2 then
        spiritPower = declinedObjects[2]
    end

    -- 3. Find Spirit Snap Points
    local sRacePos, sPowerPos = findSpiritDestinations(zone, playerColor)
    if not sRacePos or not sPowerPos then
        broadcastToColor("Error: Missing Spirit Snap Points! Tags 'Spirit_Race' / 'Spirit_Power' not found.", playerColor, {1,0,0})
        return
    end

    -- 4. Move them
    if spiritRace then
        spiritRace.setPositionSmooth({x=sRacePos.x, y=sRacePos.y + 1, z=sRacePos.z}, false, false)
        -- Maintain orientation (keep it flipped)
    end
    if spiritPower then
        spiritPower.setPositionSmooth({x=sPowerPos.x, y=sPowerPos.y + 1, z=sPowerPos.z}, false, false)
    end

    broadcastToColor("Declined Race became Spirit!", playerColor, {0.5, 0.8, 1})
end

function trashTokensFor(raceName, trashObj)
    local allObjs = getAllObjects()
    for _, obj in ipairs(allObjs) do
        if obj.getDescription() == raceName then
            if trashObj then trashObj.putObject(obj)
            else obj.destruct() end
        end
    end
end

function flipTokensOnBoard(raceName)
    local allObjs = getAllObjects()
    local count = 0
    for _, obj in ipairs(allObjs) do
        if obj.getDescription() == raceName then
            local rot = obj.getRotation()
            if math.abs(rot.z) < 20 then
                local pos = obj.getPosition()
                obj.setPositionSmooth({pos.x, pos.y + 2.0, pos.z}, false, false)
                obj.setRotationSmooth({rot.x, rot.y, 180}, false, false)
                count = count + 1
            end
        end
    end
    if count > 0 then
        print("Flipped " .. count .. " tokens for " .. raceName)
    end
end

function findDeclineDestinations(playerZone, playerColor)
    return findTaggedSnaps(playerZone, "Decline_Race", "Decline_Power", playerColor)
end

function findSpiritDestinations(playerZone, playerColor)
    return findTaggedSnaps(playerZone, "Spirit_Race", "Spirit_Power", playerColor)
end

function findTaggedSnaps(playerZone, tagRace, tagPower, playerColor)
    local tileRot = PLAYER_TILE_ROTATION[playerColor] or {0, 180, 0}
    
    local function scanObjectForTags(obj)
        local dR, dP = nil, nil
        local snaps = obj.getSnapPoints()
        if snaps then
            for _, s in ipairs(snaps) do
                if s.tags then
                    for _, t in ipairs(s.tags) do
                        if t == tagRace then
                            dR = obj.positionToWorld(s.position)
                        elseif t == tagPower then
                            dP = obj.positionToWorld(s.position)
                        end
                    end
                end
            end
        end
        return dR, dP
    end

    local r, p = scanObjectForTags(playerZone)
    if r and p then return r, p, tileRot end

    local pos = playerZone.getPosition()
    local hitList = Physics.cast({
        origin       = pos,
        direction    = {0, -1, 0},
        type         = 3, 
        size         = {10, 5, 10}, 
        max_distance = 0,
    })

    if hitList then
        for _, entry in ipairs(hitList) do
            local obj = entry.hit_object
            if obj ~= playerZone then
                local r2, p2 = scanObjectForTags(obj)
                if r2 and p2 then
                    return r2, p2, tileRot
                end
            end
        end
    end

    return nil, nil, tileRot
end


-- ============================================================
-- RIVER FUNCTIONS
-- ============================================================

-- Click handlers for buy buttons (one per slot)
function buySlot0(obj, color, alt) buyFromRiver(1, color) end
function buySlot1(obj, color, alt) buyFromRiver(2, color) end
function buySlot2(obj, color, alt) buyFromRiver(3, color) end
function buySlot3(obj, color, alt) buyFromRiver(4, color) end
function buySlot4(obj, color, alt) buyFromRiver(5, color) end
function buySlot5(obj, color, alt) buyFromRiver(6, color) end

function tryInitRiver()
    if river_initialized then return end
    scanRiver()
    local hasRiver = false
    for i = 1, 6 do
        if river[i] and (river[i].race or river[i].power) then
            hasRiver = true
            break
        end
    end
    if hasRiver then
        createBuyButtons()
        river_initialized = true
        broadcastToAll("River automation ready!", {0.2, 0.8, 0.2})
    end
end

function scanRiver()
    river = {}
    for i = 1, 6 do
        river[i] = {race = nil, power = nil}
    end
    for _, obj in ipairs(getAllObjects()) do
        local guid = obj.getGUID()
        if obj ~= self and not DECK_GUIDS[guid] then
            local pos = obj.getPosition()
            for i = 1, 6 do
                local rp = positions[i].race
                if math.abs(pos.x - rp[1]) < 1.0 and math.abs(pos.z - rp[3]) < 1.0 then
                    river[i].race = obj
                end
                local pp = positions[i].power
                if math.abs(pos.x - pp[1]) < 1.0 and math.abs(pos.z - pp[3]) < 1.0 then
                    river[i].power = obj
                end
            end
        end
    end
end

function createBuyButtons()
    local labels = {"FREE", "PAY 1", "PAY 2", "PAY 3", "PAY 4", "PAY 5"}
    for i = 1, 6 do
        local btnObj = getObjectFromGUID(BUTTON_GUIDS[i])
        if btnObj then
            btnObj.createButton({
                click_function = "buySlot" .. (i - 1),
                function_owner = self,
                label = labels[i],
                position = {0, 0.3, 0},
                rotation = {0, 180, 0},
                width = 650,
                height = 250,
                font_size = 150,
                color = {0.8, 0.1, 0.1, 1},
                font_color = {1, 1, 1, 1},
            })
        else
            print("[River] Warning: button object " .. BUTTON_GUIDS[i] .. " not found for slot " .. i)
        end
    end
end

function buyFromRiver(slot, playerColor)
    if river_busy then
        broadcastToColor("Please wait, the river is updating...", playerColor, {1, 0.5, 0})
        return
    end
    if not river[slot] or (not river[slot].race and not river[slot].power) then
        broadcastToColor("No tiles at this slot!", playerColor, {1, 0, 0})
        return
    end

    river_busy = true
    
    -- 1. Deduct Victory Points (Cost is slot - 1)
    local cost = slot - 1
    if cost > 0 then
        updateVP(playerColor, -cost)
    end

    -- 2. Collect existing coins on this slot (Rebate)
    collectCoinsFromSlot(slot, playerColor)

    -- 3. Move the Race/Power
    local raceObj = river[slot].race
    local powerObj = river[slot].power

    local zoneGUID = PLAYER_ZONE_GUIDS[playerColor]
    if not zoneGUID then
        broadcastToColor("No player zone for " .. playerColor .. "!", playerColor, {1, 0, 0})
        river_busy = false
        return
    end
    local playerZone = getObjectFromGUID(zoneGUID)
    if not playerZone then
        broadcastToColor("Player zone not found!", playerColor, {1, 0, 0})
        river_busy = false
        return
    end

    local destRace, destPower, tileRot = findPlayerDestinations(playerZone, playerColor)

    if raceObj then
        raceObj.setPositionSmooth(destRace, false, false)
        raceObj.setRotationSmooth(tileRot, false, false)
    end
    if powerObj then
        powerObj.setPositionSmooth(destPower, false, false)
        powerObj.setRotationSmooth(tileRot, false, false)
    end

    river[slot].race = nil
    river[slot].power = nil

    -- 4. Dispense Leader (FUZZY SEARCH ADDED)
    if raceObj then
        dispenseLeader(raceObj, playerColor)
    end

    -- 5. Place NEW coins for payment (on slots below)
    placeCoinsForPurchase(slot)

    Wait.time(function()
        if raceObj then
            extractRaceTokens(raceObj, playerColor)
        end
        shiftRiverDown(slot)
    end, 1.5)
end

function dispenseLeader(raceObj, playerColor)
    local leadersBag = getObjectFromGUID(LEADERS_BAG_GUID)
    if not leadersBag then return end

    local raceName = raceObj.getName()
    if not raceName or raceName == "" then return end

    -- 1. Handle Plurals (Irregular & Standard)
    local singularName = raceName
    local irregulars = {
        ["Dwarves"]      = "Dwarf",
        ["Elves"]        = "Elf",
        ["Ratmen"]       = "Ratman",
        ["Pygmies"]      = "Pygmy",
        ["Gypsies"]      = "Gypsy",
        ["White Ladies"] = "White Lady",
        ["Priestesses"]  = "Priestess"
    }

    if irregulars[raceName] then
        singularName = irregulars[raceName]
    elseif string.sub(raceName, -1) == "s" then
        singularName = string.sub(raceName, 1, -2)
    end

    -- 2. Fuzzy Search in Bag (Contains "Troll", etc.)
    local bagObjects = leadersBag.getObjects()
    for _, item in ipairs(bagObjects) do
        if string.find(item.name, singularName, 1, true) then
            
            -- Found match! Send to player box
            local boxGUID = PLAYER_BOX_GUIDS[playerColor]
            local box = getObjectFromGUID(boxGUID)
            if box then
                local p = box.getPosition()
                leadersBag.takeObject({
                    guid = item.guid,
                    position = {p.x, p.y + 2, p.z},
                    smooth = true
                })
                broadcastToColor("Leader Recruited: " .. item.name, playerColor, {1, 0.8, 0})
            end
            return
        end
    end
end

function updateVP(playerColor, amount)
    local counterGUID = PLAYER_COUNTER_GUIDS[playerColor]
    if not counterGUID then return end

    local counterObj = getObjectFromGUID(counterGUID)
    if counterObj then
        local currentVal = counterObj.getValue()
        counterObj.setValue(currentVal + amount)
        
        if amount < 0 then
            broadcastToColor("Paid " .. math.abs(amount) .. " VP.", playerColor, {1, 0.8, 0.8})
        else
            broadcastToColor("Gained " .. amount .. " VP!", playerColor, {0.5, 1, 0.5})
        end
    end
end

-- ============================================================
-- COIN LOGIC (COLLECT & PLACE - ROTATION FIXED)
-- ============================================================

function getSnapPointWorldPosition(tag)
    local selfSnaps = self.getSnapPoints()
    if selfSnaps then
        for _, snap in ipairs(selfSnaps) do
            if snap.tags then
                for _, t in ipairs(snap.tags) do
                    if t == tag then
                        return self.positionToWorld(snap.position)
                    end
                end
            end
        end
    end

    for _, obj in ipairs(getAllObjects()) do
        if obj ~= self then
            local snaps = obj.getSnapPoints()
            if snaps then
                for _, snap in ipairs(snaps) do
                    if snap.tags then
                        for _, t in ipairs(snap.tags) do
                            if t == tag then
                                return obj.positionToWorld(snap.position)
                            end
                        end
                    end
                end
            end
        end
    end
    return nil
end

function collectCoinsFromSlot(slot, playerColor)
    local tag = "Cost_" .. (slot - 1) .. "_coin"
    local pos = getSnapPointWorldPosition(tag)
    
    if not pos then return end
    
    local hitList = Physics.cast({
        origin       = {pos.x, pos.y + 1, pos.z},
        direction    = {0, -1, 0},
        type         = 3, -- Sphere
        size         = {1.5, 1.5, 1.5}, 
        max_distance = 2,
    })

    local totalValue = 0

    if hitList then
        for _, entry in ipairs(hitList) do
            local obj = entry.hit_object
            if obj ~= self and 
               (river[slot].race == nil or obj ~= river[slot].race) and 
               (river[slot].power == nil or obj ~= river[slot].power) then
                
                if obj.getName() == "1 Point" then
                    local qty = obj.getQuantity()
                    if qty > 1 then
                        totalValue = totalValue + qty
                    else
                        totalValue = totalValue + 1
                    end
                    obj.destruct() 
                end
            end
        end
    end

    if totalValue > 0 then
        updateVP(playerColor, totalValue)
    end
end

function placeCoinsForPurchase(slot)
    local numCoins = slot - 1
    if numCoins <= 0 then return end

    local bag = getObjectFromGUID(COIN_BAG_GUID)
    if not bag then 
        broadcastToAll("Error: Coin Bag not found! Check GUID " .. COIN_BAG_GUID, {1, 0, 0})
        return 
    end

    local coinIdx = 0
    local function placeNext()
        coinIdx = coinIdx + 1
        if coinIdx > numCoins then return end
        
        local tag = "Cost_" .. (coinIdx - 1) .. "_coin"
        local targetPos = getSnapPointWorldPosition(tag)
        
        if targetPos then
            local spawnPos = {x = targetPos.x, y = targetPos.y + 2.0, z = targetPos.z}
            bag.takeObject({
                position = spawnPos,
                rotation = {0, 180, 0}, -- FIXED: Y-axis spin to be right side up
                smooth = true
            })
        else
            print("Error: Snap Point not found for tag: " .. tag)
        end

        if coinIdx < numCoins then
            Wait.time(placeNext, 0.25)
        end
    end
    placeNext()
end

-- ============================================================
-- END COIN LOGIC
-- ============================================================

function findPlayerDestinations(playerZone, playerColor)
    local zonePos = playerZone.getPosition()
    local tileRot = PLAYER_TILE_ROTATION[playerColor] or {0, 180, 0}

    local objectsInZone = playerZone.getObjects()
    for _, obj in ipairs(objectsInZone) do
        local snaps = obj.getSnapPoints()
        if snaps and #snaps >= 2 then
            local raceWorld = obj.positionToWorld(snaps[1].position)
            local closestDist = 999
            local powerWorld = nil
            for j = 2, #snaps do
                local snapWorld = obj.positionToWorld(snaps[j].position)
                local dx = snapWorld.x - raceWorld.x
                local dz = snapWorld.z - raceWorld.z
                local dist = math.sqrt(dx * dx + dz * dz)
                if dist < closestDist then
                    closestDist = dist
                    powerWorld = snapWorld
                end
            end

            return raceWorld, powerWorld or obj.positionToWorld(snaps[2].position), tileRot
        end
    end
    return
        {zonePos.x - 2, zonePos.y + 1, zonePos.z},
        {zonePos.x + 2, zonePos.y + 1, zonePos.z},
        tileRot
end

function extractRaceTokens(raceObj, playerColor)
    if not raceObj then return end
    local contained = raceObj.getObjects()
    if not contained or #contained == 0 then return end

    local boxGUID = PLAYER_BOX_GUIDS[playerColor]
    if not boxGUID then return end
    local box = getObjectFromGUID(boxGUID)
    if not box then return end

    local boxPos = box.getPosition()
    local count = #contained
    local extracted = {}
    local extractIdx = 0
    
    local bannerName = raceObj.getName()

    local function extractNext()
        extractIdx = extractIdx + 1
        if extractIdx > count then
            Wait.time(function()
                splitExtractedStacks(extracted, boxPos)
            end, 1.5)
            return
        end
        local xOffset = (extractIdx - 1) * 2.0 - (count - 1) * 1.0 - BOX_LEFT_OFFSET
        
        raceObj.takeObject({
            position = {boxPos.x + xOffset, boxPos.y + 2, boxPos.z},
            callback_function = function(obj)
                if obj then 
                    obj.setDescription(bannerName)
                    table.insert(extracted, obj) 
                end
            end
        })
        Wait.time(extractNext, 0.25)
    end
    extractNext()
end

function splitExtractedStacks(objects, boxPos)
    for _, obj in ipairs(objects) do
        local qty = obj.getQuantity()
        if qty and qty > 3 then
            splitStack(obj, boxPos)
            return
        end
    end
end

function splitStack(stackObj, boxPos)
    local totalTokens = stackObj.getQuantity()
    if totalTokens <= 3 then return end

    local pileSize = 3
    local numPiles = math.ceil(totalTokens / pileSize)
    local spacing = 1.3
    local stackPos = stackObj.getPosition()
    local tokensToTake = totalTokens - pileSize
    local taken = 0

    local anchorX = stackPos.x
    local pilePos = {}
    for p = 1, numPiles do
        pilePos[p] = {anchorX + (p - 1) * spacing, stackPos.y + 0.2, stackPos.z}
    end

    local function takeNext()
        taken = taken + 1
        if taken > tokensToTake then
            stackObj.setPositionSmooth(pilePos[1], false, false)
            return
        end
        local pileIndex = math.ceil(taken / pileSize) + 1
        stackObj.takeObject({
            position = pilePos[pileIndex],
        })
        Wait.time(takeNext, 0.08)
    end
    takeNext()
end

function shiftRiverDown(fromSlot)
    for i = fromSlot, 5 do
        if river[i + 1] then
            if river[i + 1].race then
                river[i + 1].race.setPositionSmooth(
                    {positions[i].race[1], positions[i].race[2], positions[i].race[3]},
                    false, false
                )
            end
            if river[i + 1].power then
                river[i + 1].power.setPositionSmooth(
                    {positions[i].power[1], positions[i].power[2], positions[i].power[3]},
                    false, false
                )
            end
            river[i] = {race = river[i + 1].race, power = river[i + 1].power}
        else
            river[i] = {race = nil, power = nil}
        end
    end
    river[6] = {race = nil, power = nil}
    Wait.time(function()
        dealToSlot(6)
        Wait.time(function() river_busy = false end, 1)
    end, 0.8)
end

function dealToSlot(slot)
    local rd = getObjectFromGUID("83d4fa")
    local pd = getObjectFromGUID("f953d5")
    if rd and rd.getQuantity() > 0 then
        rd.takeObject({
            position = {positions[slot].race[1], positions[slot].race[2], positions[slot].race[3]},
            rotation = {0, 180, 0},
            callback_function = function(obj) river[slot].race = obj end
        })
    end
    if pd and pd.getQuantity() > 0 then
        pd.takeObject({
            position = {positions[slot].power[1], positions[slot].power[2], positions[slot].power[3]},
            rotation = {0, 180, 0},
            callback_function = function(obj) river[slot].power = obj end
        })
    end
end

function wait(x)
    for i=1, x do
        coroutine.yield()
    end
end
----------------------------
----------------------------
--Spice Development--

-- DISCORD : https://discord.gg/2q5KKU4YMG


----------------------------
----------------------------

local QBCore = exports['qb-core']:GetCoreObject()
local myCustomBlips = {}
local currentCreatingBlip = nil


local function GetWaypointCoords()
    if IsWaypointActive() then
        local waypoint = GetFirstBlipInfoId(8)
        return GetBlipInfoIdCoord(waypoint)
    end
    return nil
end


RegisterNetEvent('qb-customblips:client:OpenMainMenu', function()
    local options = {
        {
            title = "Create Location",
            description = "Place a waypoint on the map first",
            icon = 'plus',
            iconColor = '#f24f04ff',
            event = "qb-customblips:client:StartCreation",
        }
    }

    if #myCustomBlips > 0 then
        table.insert(options, { title = "My Saved Locations", icon = 'location-dot', iconColor = '#f24f04ff', disabled = true })
        for i = 1, #myCustomBlips do
            local blipData = myCustomBlips[i]
            table.insert(options, {
                title = blipData.name,
                description = "Click to manage this location",
                icon = 'thumbtack',
                event = "qb-customblips:client:OpenMarkerOptions",
                args = { index = i }
            })
        end
    end

    lib.registerContext({
        id = 'custom_blips_main',
        title = 'Location Manager',
        options = options
    })
    lib.showContext('custom_blips_main')
end)

RegisterNetEvent('qb-customblips:client:StartCreation', function()
    local waypointCoords = GetWaypointCoords()
    if waypointCoords then
        currentCreatingBlip = { 
            coords = waypointCoords,
            sprite = Config.BlipSprite
        }
        
        local input = lib.inputDialog('Location Name', {
            {type = 'input', label = 'Enter Name', placeholder = 'e.g., My Spot', required = true}
        })

        if input then
            currentCreatingBlip.name = input[1]
            TriggerEvent('qb-customblips:client:OpenColorMenu')
        end
    else
        QBCore.Functions.Notify("Error: You must set a Waypoint on the map first!", "error")
    end
end)


RegisterNetEvent('qb-customblips:client:OpenColorMenu', function()
    local colorOptions = {}
    
    for _, colorData in ipairs(Config.BlipColors) do
        table.insert(colorOptions, {
            title = colorData.title,
            icon = colorData.icon,
            iconColor = colorData.iconColor,
            event = "qb-customblips:client:SetColor",
            args = { color = colorData.colorId }
        })
    end

    lib.registerContext({
        id = 'custom_blips_color',
        title = 'Select Location Color',
        options = colorOptions
    })
    lib.showContext('custom_blips_color')
end)

RegisterNetEvent('qb-customblips:client:SetColor', function(data)
    currentCreatingBlip.color = data.color
    TriggerEvent('qb-customblips:client:FinalizeCreation')
end)


RegisterNetEvent('qb-customblips:client:FinalizeCreation', function()
    local data = currentCreatingBlip
    if not data then return end

    local blip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
    SetBlipSprite(blip, Config.BlipSprite)
    SetBlipColour(blip, data.color)
    SetBlipScale(blip, Config.BlipScale)
    SetBlipAsShortRange(blip, Config.BlipAsShortRange)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.name)
    EndTextCommandSetBlipName(blip)

    table.insert(myCustomBlips, {
        blip = blip,
        name = data.name,
        coords = data.coords,
        sprite = Config.BlipSprite,
        color = data.color
    })

    TriggerServerEvent('qb-customblips:server:SaveBlip', data)
    QBCore.Functions.Notify("Location saved!", "success")
    currentCreatingBlip = nil 
end)


RegisterNetEvent('qb-customblips:client:OpenMarkerOptions', function(data)
    local blipData = myCustomBlips[data.index]
    lib.registerContext({
        id = 'custom_blips_options',
        title = "Manage: " .. blipData.name,
        menu = 'custom_blips_main',
        options = {
            {
                title = "Delete Location",
                description = "Permanently remove this blip",
                icon = 'trash-can',
                iconColor = '#ff4d4d',
                event = "qb-customblips:client:DeleteBlip",
                args = { index = data.index }
            }
        }
    })
    lib.showContext('custom_blips_options')
end)

RegisterNetEvent('qb-customblips:client:DeleteBlip', function(data)
    local blipData = myCustomBlips[data.index]
    if not blipData then return end
    
    if DoesBlipExist(blipData.blip) then RemoveBlip(blipData.blip) end
    TriggerServerEvent('qb-customblips:server:DeleteBlip', blipData.name, blipData.coords.x)
    table.remove(myCustomBlips, data.index)
    QBCore.Functions.Notify("Location removed.", "success")
end)


local function LoadBlips()
    for i = 1, #myCustomBlips do
        if DoesBlipExist(myCustomBlips[i].blip) then RemoveBlip(myCustomBlips[i].blip) end
    end
    myCustomBlips = {}

    QBCore.Functions.TriggerCallback('qb-customblips:server:GetMyBlips', function(blips)
        if blips then
            for _, b in pairs(blips) do
                local blip = AddBlipForCoord(b.x, b.y, b.z)
                SetBlipSprite(blip, Config.BlipSprite)
                SetBlipColour(blip, b.color)
                SetBlipScale(blip, Config.BlipScale)
                SetBlipAsShortRange(blip, Config.BlipAsShortRange)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(b.name)
                EndTextCommandSetBlipName(blip)

                table.insert(myCustomBlips, {
                    blip = blip,
                    name = b.name,
                    coords = {x = b.x, y = b.y, z = b.z},
                    sprite = Config.BlipSprite,
                    color = b.color
                })
            end
        end
    end)
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    LoadBlips()
end)

CreateThread(function()
    if LocalPlayer.state.isLoggedIn then
        LoadBlips()
    end
end)


for _, commandName in ipairs(Config.Commands) do
    RegisterCommand(commandName, function()
        TriggerEvent('qb-customblips:client:OpenMainMenu')
    end)
end

----------------------------
----------------------------
--Spice Development--

-- DISCORD : https://discord.gg/2q5KKU4YMG


----------------------------
----------------------------
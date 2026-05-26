----------------------------
----------------------------
--Spice Development--

-- DISCORD : https://discord.gg/2q5KKU4YMG


----------------------------
----------------------------

local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Functions.CreateCallback('qb-customblips:server:GetMyBlips', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return cb({}) end
    
    local citizenid = Player.PlayerData.citizenid
    exports.oxmysql:query('SELECT * FROM player_blips WHERE citizenid = ?', {citizenid}, function(result)
        if result then
            cb(result)
        else
            cb({})
        end
    end)
end)

RegisterNetEvent('qb-customblips:server:SaveBlip', function(data)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    exports.oxmysql:insert('INSERT INTO player_blips (citizenid, name, x, y, z, sprite, color) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        Player.PlayerData.citizenid, data.name, data.coords.x, data.coords.y, data.coords.z, data.sprite, data.color
    })
end)

RegisterNetEvent('qb-customblips:server:DeleteBlip', function(name, x)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    exports.oxmysql:execute('DELETE FROM player_blips WHERE citizenid = ? AND name = ? AND x = ?', {
        Player.PlayerData.citizenid, name, x
    })
end)

----------------------------
----------------------------
--Spice Development--

-- DISCORD : https://discord.gg/2q5KKU4YMG


----------------------------
----------------------------
ESX = exports["es_extended"]:getSharedObject()

-- Objekt-Whitelist für Mapping aus Ressourcen
local allowedMappingHashes = {
    -- Beispielobjekte – ersetze mit deinen Mapped-Objekten!
    [`apa_mp_h_stn_sofacorn_06`] = true,
    [`prop_beach_fire`] = true,
    [`prop_hayb_stack_01`] = true,
    [`xm_prop_base_hanger`] = true,
    -- Füge hier alle erlaubten Mapping-Objekte ein
}

RegisterCommand("worldclear", function(source, args, rawCommand)
    if source > 0 and not IsPlayerAceAllowed(source, "command.worldclear") then
        TriggerClientEvent("chat:addMessage", source, { args = { "System", "Keine Berechtigung für diesen Befehl." } })
        return
    end

    print("[WORLD CLEAR] Starte Weltbereinigung...")

    -- Fahrzeuge bereinigen
    exports.oxmysql:execute('SELECT plate FROM owned_vehicles', {}, function(result)
        local ownedPlates = {}
        for i = 1, #result do
            local cleanPlate = result[i].plate:gsub("^%s*(.-)%s*$", "%1")
            ownedPlates[cleanPlate] = true
        end

        local vehicles = GetAllVehicles()
        local removedVehicles = 0
        for _, veh in pairs(vehicles) do
            if DoesEntityExist(veh) then
                local plate = GetVehicleNumberPlateText(veh):gsub("^%s*(.-)%s*$", "%1")
                if not ownedPlates[plate] then
                    DeleteEntity(veh)
                    removedVehicles = removedVehicles + 1
                end
            end
        end

        print(("[WORLD CLEAR] Nicht gespeicherte Fahrzeuge entfernt: %d"):format(removedVehicles))
    end)

    -- Mapping-Objekte bereinigen
    local removedObjects = 0
    local objects = GetGamePool("CObject")
    for _, obj in ipairs(objects) do
        if DoesEntityExist(obj) then
            local model = GetEntityModel(obj)
            if not allowedMappingHashes[model] then
                DeleteEntity(obj)
                removedObjects = removedObjects + 1
            end
        end
    end

    print(("[WORLD CLEAR] Entfernte Mapping-Objekte: %d"):format(removedObjects))
    print("[WORLD CLEAR] Weltbereinigung abgeschlossen.")
end, true)

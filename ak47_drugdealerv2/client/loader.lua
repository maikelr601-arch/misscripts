local buyerNpc              = nil
local selling               = false
local buyerReady            = false
local buyerArray            = {}
local sellStarted           = false
local prop                  = nil

RegisterNetEvent('ak47_drugdealerv2:getcustomer')
AddEventHandler('ak47_drugdealerv2:getcustomer', function()
    if not sellStarted then
        sellStarted = true
        Citizen.CreateThread(function()
            local lastPos = GetEntityCoords(GetPlayerPed(-1))
            while sellStarted do
                Citizen.Wait(100)
                local currentPos = GetEntityCoords(GetPlayerPed(-1))
                if #(lastPos - currentPos) > 10.0 then
                    sellStarted = false
                    ExecuteCommand(Config.StopSell)
                    TriggerEvent("ak47_drugdealerv2:notify", _U('too_far'))
                end
            end
        end)
        TaskStartScenarioInPlace(GetPlayerPed(-1), "WORLD_HUMAN_STAND_MOBILE", 0, true)
        Citizen.Wait(4000)
        ClearPedTasks(GetPlayerPed(-1))
        while sellStarted do
            Citizen.Wait(1000)
            if #buyerArray <= Config.MaxCustomer then
                local pedChoice = math.random(1, #Config.CustomerPeds)
                local pedModel  = Config.CustomerPeds[pedChoice]
                RequestModel(pedModel)
                while not HasModelLoaded(pedModel) do
                    Wait(10)
                end
                local playerCoords      = GetEntityCoords(GetPlayerPed(-1))
                local randomOffset      = math.random(1, #Config.Offsets)
                local offsetX, offsetY  = Config.Offsets[randomOffset].x, Config.Offsets[randomOffset].y
                local _, offsetZ        = GetGroundZFor_3dCoord(playerCoords.x + offsetX, playerCoords.y + offsetY, playerCoords.z, 0)
                local ped               = CreatePed(26, pedModel, playerCoords.x + offsetX, playerCoords.y + offsetY, offsetZ + 0.5, 268.9422, true, true)
                PlaceObjectOnGroundProperly(ped)
                SetEntityAsMissionEntity(ped)
                SetBlockingOfNonTemporaryEvents(ped, true)
                local pedHealth     = GetEntityHealth(ped)
                local waitForPed    = 0
                local pedTask       = true
                local offX , offY   = getRandomOffset()
                while pedTask do
                    Citizen.Wait(500)
                    if sellStarted then
                        local pedCoords     = GetEntityCoords(ped)
                        local playerCoords  = GetEntityCoords(GetPlayerPed(-1))
                        local distance      = #(pedCoords - playerCoords)
                        TaskGoToCoordAnyMeans(ped, playerCoords.x + offX, playerCoords.y + offY, playerCoords.z, 1.5, 0, 0, 786603, 0xbf800000)
                        pedHealth   = GetEntityHealth(ped)
                        waitForPed  = waitForPed + 1
                        if distance <= 5.0 or waitForPed >= 75 or pedHealth < 100 then
                            pedTask = false
                        end
                    else
                        SetPedAsNoLongerNeeded(ped)
                    end
                end
                if sellStarted then
                    if waitForPed >= 50 or pedHealth < 1.0 then
                        SetPedAsNoLongerNeeded(ped)
                        DeletePed(ped)
                    else
                        TaskTurnPedToFaceEntity(ped, GetPlayerPed(-1), 2000)
                        table.insert(buyerArray, ped)
                        Citizen.Wait(500)
                    end
                end
            end
        end
        
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if sellStarted and not selling then
            createBuyer()
            while not buyerReady do Citizen.Wait(100) end
            ESX.ShowHelpNotification(_U('press_sell'))
            if IsControlJustReleased(1, 38) then
                selling = true
                ESX.TriggerServerCallback('ak47_drugdealerv2:checkItem', function(cb)
                    if cb then
                        if math.random(1, 100) <= Config.RejectPercentage then
                            playAnimBack()
                            PlayAmbientSpeech1(buyerNpc, 'Generic_Insult_High','Speech_Params_Force')
                            TriggerEvent('ak47_drugdealerv2:notify', _U('reject_msg'))
                        else
                            playAnim()
                            PlayAmbientSpeech1(buyerNpc, 'GENERIC_THANKS','SPEECH_PARAMS_STANDARD')
                            if tostring(GetResourceState('ak47_gangs')) == 'started' then
                                TriggerServerEvent("ak47_drugdealerv2:trysell", GetEntityCoords(GetPlayerPed(-1)), GetStreet(), exports['ak47_gangs']:getPlayerGang())
                            else
                                TriggerServerEvent("ak47_drugdealerv2:trysell", GetEntityCoords(GetPlayerPed(-1)), GetStreet())
                            end
                        end
                        endSell()
                    else
                        TriggerEvent('ak47_drugdealerv2:notify', _U('no_drugs'))
                        ExecuteCommand(Config.StopSell)
                    end
                end)
            end
        else
            Citizen.Wait(1000)
        end
    end
end)

function endSell()
    SetPedAsNoLongerNeeded(buyerNpc)
    buyerReady = false
    Citizen.Wait(2000)
    selling = false
    for i = 1, #buyerArray, 1 do
        if buyerArray[i] == buyerNpc then
            table.remove(buyerArray, i)
        end
    end
end

RegisterCommand(Config.StopSell, function()
    TriggerEvent('ak47_drugdealerv2:notify', _U('cancelling'))
    sellStarted     = false
    buyerReady      = false
    selling         = false
    for i = 1, #buyerArray, 1 do
        PlayAmbientSpeech1(buyerArray[i], 'Generic_Insult_High','Speech_Params_Force')
        SetPedAsNoLongerNeeded(buyerArray[i])
    end
    buyerArray = {}
    TriggerServerEvent('ak47_drugdealerv2:sellend')
end)

function createBuyer()
    if sellStarted then
        local currentPos    = GetEntityCoords(GetPlayerPed(-1))
        buyerNpc            = GetClosestBuyerPed(currentPos, buyerArray)
        local pedCoords     = GetEntityCoords(buyerNpc)
        while not buyerReady do
            local sellerPed = GetPlayerPed(-1)
            currentPos      = GetEntityCoords(sellerPed)
            pedCoords       = GetEntityCoords(buyerNpc)
            TaskGoToCoordAnyMeans(buyerNpc, currentPos.x + 1.0, currentPos.y, currentPos.z, 1.5, 0, 0, 786603, 0xbf800000)
            if #(currentPos - pedCoords) <= 1.5 then
                TaskTurnPedToFaceEntity(buyerNpc, sellerPed, 2000)
                TaskTurnPedToFaceEntity(sellerPed, buyerNpc, 2000)
                Citizen.Wait(2000)
                buyerReady  = true
            end
            Citizen.Wait(1000)
        end
    end
end

function GetClosestBuyerPed(coords, peds)
    local closestDistance = -1
    local closestPed      = -1
    local peds = buyerArray
    while #peds == 0 do Citizen.Wait(10) peds = buyerArray end
    for i=1, #peds, 1 do
        local pedCoords     = GetEntityCoords(peds[i])
        local distance      = GetDistanceBetweenCoords(pedCoords, coords.x, coords.y, coords.z, true)
        if closestDistance == -1 or closestDistance > distance then
            closestPed      = peds[i]
            closestDistance = distance
        end
    end
    return closestPed
end

function playAnim()
    local pid = PlayerPedId()
    TaskStandStill(pid, 8000)
    RequestAnimDict('amb@world_human_security_shine_torch@male@enter')
    RequestAnimDict('amb@world_human_security_shine_torch@male@exit')
    while (not HasAnimDictLoaded('amb@world_human_security_shine_torch@male@enter')) do Citizen.Wait(0) end
    while (not HasAnimDictLoaded('amb@world_human_security_shine_torch@male@exit')) do Citizen.Wait(0) end
    TaskPlayAnim(pid, 'amb@world_human_security_shine_torch@male@enter', 'enter', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    AddPropToPed(pid, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 45.0, 0.0)
    Wait(2000)
    deleteProp()
    AddPropToPed(buyerNpc, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 90.0, 0.0)
    TaskPlayAnim(buyerNpc, 'amb@world_human_security_shine_torch@male@exit', 'exit', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    Wait(2000)
    deleteProp()
    TaskPlayAnim(buyerNpc, 'amb@world_human_security_shine_torch@male@enter', 'enter', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    AddPropToPed(buyerNpc, 'xs_prop_arena_cash_pile_s', 60309, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    Wait(2000)
    deleteProp()
    AddPropToPed(pid, 'xs_prop_arena_cash_pile_s', 60309, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    TaskPlayAnim(pid, 'amb@world_human_security_shine_torch@male@exit', 'exit', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    Wait(2000)
    deleteProp()
    RemoveAnimDict('amb@world_human_security_shine_torch@male@enter')
    RemoveAnimDict('amb@world_human_security_shine_torch@male@exit')
end

function playAnimBack()
    local pid = PlayerPedId()
    TaskStandStill(pid, 8000)
    RequestAnimDict('amb@world_human_security_shine_torch@male@enter')
    RequestAnimDict('amb@world_human_security_shine_torch@male@exit')
    while (not HasAnimDictLoaded('amb@world_human_security_shine_torch@male@enter')) do Citizen.Wait(0) end
    while (not HasAnimDictLoaded('amb@world_human_security_shine_torch@male@exit')) do Citizen.Wait(0) end
    TaskPlayAnim(pid, 'amb@world_human_security_shine_torch@male@enter', 'enter', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    AddPropToPed(pid, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 45.0, 0.0)
    Wait(2000)
    deleteProp()
    AddPropToPed(buyerNpc, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 90.0, 0.0)
    TaskPlayAnim(buyerNpc, 'amb@world_human_security_shine_torch@male@exit', 'exit', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    Wait(2000)
    deleteProp()
    TaskPlayAnim(buyerNpc, 'amb@world_human_security_shine_torch@male@enter', 'enter', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    AddPropToPed(buyerNpc, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 45.0, 0.0)
    Wait(2000)
    deleteProp()
    AddPropToPed(pid, 'prop_meth_bag_01', 60309, 0.0, 0.0, 0.0, 0.0, 45.0, 0.0)
    TaskPlayAnim(pid, 'amb@world_human_security_shine_torch@male@exit', 'exit', 1.0, 1.0, 0.001, 120, 0.005, 0, 0, 0)
    Wait(2000)
    deleteProp()
    RemoveAnimDict('amb@world_human_security_shine_torch@male@enter')
    RemoveAnimDict('amb@world_human_security_shine_torch@male@exit')
end

function AddPropToPed(ped, prop1, bone, off1, off2, off3, rot1, rot2, rot3)
    local x, y, z = table.unpack(GetEntityCoords(ped))
    if not HasModelLoaded(prop1) then
        LoadPropDict(prop1)
    end
    prop = CreateObject(GetHashKey(prop1), x, y, z + .02, true, true, true)
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, bone), off1, off2, off3, rot1, rot2, rot3, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(prop1)
end

function LoadPropDict(model)
    while not HasModelLoaded(GetHashKey(model)) do
        RequestModel(GetHashKey(model))
        Wait(10)
    end
end

function deleteProp()
    DeleteObject(prop)
end

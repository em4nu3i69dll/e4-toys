local hombros = {
    { clavicula = 64729, brazo = 45509 },
    { clavicula = 10706, brazo = 40269 },
}
local arriba = vector3(0.0, 0.0, 1.0)
local femenino = joaat('mp_f_freemode_01')
local radio = math.min(math.max(Config.distancia, 1.0), 30.0)
local puestos, cargas, modelos = {}, {}, {}
for id, figura in ipairs(Juguetes) do
    modelos[id] = joaat(figura.modelo)
end

local function unitario(v)
    local longitud = #v
    if longitud > 0.0001 then return v / longitud end
end

local function fijar(objeto, ped, hombro, hueso)
    local origen = GetPedBoneCoords(ped, hombro.clavicula, 0.0, 0.0, 0.0)
    local x = unitario(GetPedBoneCoords(ped, hombro.clavicula, 1.0, 0.0, 0.0) - origen)
    local y = unitario(GetPedBoneCoords(ped, hombro.clavicula, 0.0, 1.0, 0.0) - origen)
    local z = unitario(GetPedBoneCoords(ped, hombro.clavicula, 0.0, 0.0, 1.0) - origen)
    local brazo = GetPedBoneCoords(ped, hombro.brazo, 0.0, 0.0, 0.0)
    local frente = GetEntityForwardVector(ped)
    frente = unitario(vector3(frente.x, frente.y, 0.0))
    local exterior = brazo - origen
    exterior = unitario(vector3(exterior.x, exterior.y, 0.0))
    if not (x and y and z and frente and exterior) then return false end

    local function localAlHueso(v)
        return vector3(v.x * x.x + v.y * x.y + v.z * x.z,
            v.x * y.x + v.y * y.y + v.z * y.z,
            v.x * z.x + v.y * z.y + v.z * z.z)
    end

    local alturas = Config.alturaHombro
    local altura = GetEntityModel(ped) == femenino and alturas.freemodeFemenino or alturas.freemode
    local apoyo = localAlHueso(brazo - origen - exterior * 0.044 + arriba * altura)
    local frenteLocal = localAlHueso(-frente)
    local derechaLocal = localAlHueso(vector3(-frente.y, frente.x, 0.0))
    local arribaLocal = localAlHueso(arriba)
    local rx = math.asin(math.max(-1.0, math.min(1.0, frenteLocal.z)))
    local ry, rz = 0.0, math.atan(derechaLocal.y, derechaLocal.x)
    if math.abs(math.cos(rx)) > 0.000001 then
        ry = math.atan(-derechaLocal.z, arribaLocal.z)
        rz = math.atan(-frenteLocal.x, frenteLocal.y)
    end
    AttachEntityToEntity(objeto, ped, hueso, apoyo.x, apoyo.y, apoyo.z,
        math.deg(rx), math.deg(ry), math.deg(rz), false, false, false, true, 2, true)
    return IsEntityAttachedToEntity(objeto, ped)
end

local function retirar(slot)
    if not slot then return end
    if DoesEntityExist(slot.objeto) then DeleteEntity(slot.objeto) end
end

local function modeloListo(modelo, ahora, pendientes)
    if not IsModelInCdimage(modelo) or not IsModelValid(modelo) then return false end
    if HasModelLoaded(modelo) then return true end
    pendientes[modelo] = true
    local carga = cargas[modelo]
    if not carga then
        RequestModel(modelo)
        cargas[modelo] = { vence = ahora + 5000 }
    elseif not carga.reintento and ahora >= carga.vence then
        SetModelAsNoLongerNeeded(modelo)
        carga.reintento = ahora + 10000
    elseif carga.reintento and ahora >= carga.reintento then
        RequestModel(modelo)
        cargas[modelo] = { vence = ahora + 5000 }
    end
    return false
end

local function actualizar(slot, ped, lado, id, ahora, pendientes)
    if slot and slot.ped == ped and slot.id == id and DoesEntityExist(slot.objeto)
        and IsEntityAttachedToEntity(slot.objeto, ped) then return slot end
    retirar(slot)

    local modelo = modelos[id]
    if not modelo then return end
    local hombro = hombros[lado]
    local hueso = GetPedBoneIndex(ped, hombro.clavicula)
    if hueso < 0 or GetPedBoneIndex(ped, hombro.brazo) < 0 then return end
    if not modeloListo(modelo, ahora, pendientes) then return end

    RequestModel(modelo)
    local posicion = GetEntityCoords(ped)
    local objeto = CreateObjectNoOffset(modelo, posicion.x, posicion.y, posicion.z, false, false, false)
    SetModelAsNoLongerNeeded(modelo)
    if objeto == 0 then return end
    SetEntityCollision(objeto, false, false)
    if fijar(objeto, ped, hombro, hueso) then
        return { id = id, ped = ped, objeto = objeto }
    end
    DeleteEntity(objeto)
end

CreateThread(function()
    while true do
        local propio = PlayerPedId()
        local posicion = GetEntityCoords(propio)
        local ahora = GetGameTimer()
        local visibles, pendientes = {}, {}
        for _, jugador in ipairs(GetActivePlayers()) do
            local id = GetPlayerServerId(jugador)
            local seleccion = GlobalState[ClaveHombros .. id]
            if type(seleccion) == 'number' and seleccion > 0 then
                local ped = GetPlayerPed(jugador)
                if ped ~= 0 and DoesEntityExist(ped) and not IsEntityDead(ped)
                    and (ped == propio or #(GetEntityCoords(ped) - posicion) <= radio) then
                    visibles[id] = true
                    local slots = puestos[id] or {}
                    slots[1] = actualizar(slots[1], ped, 1, seleccion // 10, ahora, pendientes)
                    slots[2] = actualizar(slots[2], ped, 2, seleccion % 10, ahora, pendientes)
                    puestos[id] = slots
                end
            end
        end

        for id, slots in pairs(puestos) do
            if not visibles[id] then
                retirar(slots[1])
                retirar(slots[2])
                puestos[id] = nil
            end
        end
        for modelo in pairs(cargas) do
            if not pendientes[modelo] then
                SetModelAsNoLongerNeeded(modelo)
                cargas[modelo] = nil
            end
        end
        Wait(300)
    end
end)

AddEventHandler('onResourceStop', function(recurso)
    if recurso ~= GetCurrentResourceName() then return end
    for _, slots in pairs(puestos) do
        retirar(slots[1])
        retirar(slots[2])
    end
    for modelo in pairs(cargas) do
        SetModelAsNoLongerNeeded(modelo)
    end
end)

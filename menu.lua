local abierto = false

local function cerrar()
    if not abierto then return end
    abierto = false
    SetNuiFocus(false, false)
    SendNUIMessage({ tipo = 'cerrar' })
end

RegisterNetEvent('e4toys:menu', function(seleccion)
    if source ~= 65535 or abierto then return end
    abierto = true
    SendNUIMessage({
        tipo = 'abrir',
        idioma = Config.idioma,
        figuras = Juguetes,
        seleccion = seleccion,
    })
    SetNuiFocus(true, true)
end)

RegisterNetEvent('e4toys:seleccion', function(seleccion, ticket)
    if source ~= 65535 or not abierto then return end
    SendNUIMessage({ tipo = 'seleccion', seleccion = seleccion, ticket = ticket })
end)

RegisterNUICallback('hombro', function(datos, responder)
    if not abierto or type(datos) ~= 'table' then
        responder({ ok = false })
        return
    end
    TriggerServerEvent('e4toys:hombro', datos.lado, datos.id, datos.ticket)
    responder({ ok = true })
end)

RegisterNUICallback('cerrar', function(_, responder)
    cerrar()
    responder({ ok = true })
end)

AddEventHandler('onResourceStop', function(recurso)
    if recurso == GetCurrentResourceName() then cerrar() end
end)

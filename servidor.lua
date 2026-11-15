local equipados = {}
local nombres = {}
for id, figura in ipairs(Juguetes) do
    nombres[id] = ('%d %s'):format(id, figura.nombre)
end
local lista = table.concat(nombres, ' · ')

local idioma = ({
    es = {
        ayuda = 'Usá /e4toy <número> [izq|der] o /e4toy off [izq|der].',
        figuras = 'Figuras',
    },
    en = {
        ayuda = 'Use /e4toy <number> [left|right] or /e4toy off [left|right].',
        figuras = 'Figures',
    },
    pt = {
        ayuda = 'Use /e4toy <número> [esq|dir] ou /e4toy off [esq|dir].',
        figuras = 'Figuras',
    },
})[Config.idioma] or {
    ayuda = 'Use /e4toy <number> [left|right] or /e4toy off [left|right].',
    figuras = 'Figures',
}

local lados = { izq = 1, left = 1, esq = 1, der = 2, right = 2, dir = 2 }

local function ayuda(jugador)
    TriggerClientEvent('chat:addMessage', jugador, {
        args = { 'E4 Toys', ('%s %s: %s'):format(idioma.ayuda, idioma.figuras, lista) },
    })
end

local function guardar(jugador, izquierda, derecha, ticket)
    local seleccion = izquierda * 10 + derecha
    if (equipados[jugador] or 0) ~= seleccion then
        equipados[jugador] = seleccion > 0 and seleccion or nil
        GlobalState[ClaveHombros .. jugador] = equipados[jugador]
    end
    if ticket then TriggerClientEvent('e4toys:seleccion', jugador, seleccion, ticket) end
end

local function elegir(jugador, lado, id, ticket)
    local seleccion = equipados[jugador] or 0
    local izquierda, derecha = seleccion // 10, seleccion % 10
    if lado == 1 then
        guardar(jugador, id, derecha, ticket)
    else
        guardar(jugador, izquierda, id, ticket)
    end
    if not ticket then TriggerClientEvent('e4toys:seleccion', jugador, equipados[jugador] or 0, 0) end
end

RegisterNetEvent('e4toys:hombro', function(lado, id, ticket)
    local jugador = source
    if (lado ~= 1 and lado ~= 2) or type(id) ~= 'number' or (id ~= 0 and not Juguetes[id])
        or type(ticket) ~= 'number' or ticket < 1 or ticket % 1 ~= 0 then return end
    elegir(jugador, lado, id, ticket)
end)

RegisterCommand('e4toy', function(jugador, argumentos)
    if jugador <= 0 then return end
    if #argumentos == 0 then
        TriggerClientEvent('e4toys:menu', jugador, equipados[jugador] or 0)
        return
    end
    local accion = (argumentos[1] or ''):lower()
    local lado = argumentos[2] and lados[argumentos[2]:lower()]
    local id = accion:match('^%d$') and tonumber(accion)
    if #argumentos > 2 or (argumentos[2] and not lado) or (accion ~= 'off' and not Juguetes[id]) then
        ayuda(jugador)
        return
    end

    if accion == 'off' and not lado then
        guardar(jugador, 0, 0)
        TriggerClientEvent('e4toys:seleccion', jugador, 0, 0)
    else
        elegir(jugador, lado or 2, accion == 'off' and 0 or id)
    end
end, false)

AddEventHandler('playerDropped', function()
    guardar(source, 0, 0)
end)

AddEventHandler('onResourceStop', function(recurso)
    if recurso ~= GetCurrentResourceName() then return end
    for jugador in pairs(equipados) do
        GlobalState[ClaveHombros .. jugador] = nil
    end
end)

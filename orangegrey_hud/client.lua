local showHud = true
local kills = 0

-- Hide default HUD components we don't want
local function hideDefaultHud()
  HideHudComponentThisFrame(1)   -- Wanted Stars
  HideHudComponentThisFrame(2)   -- Weapon icon
  HideHudComponentThisFrame(3)   -- Cash (we show custom)
  HideHudComponentThisFrame(4)   -- MP cash
  HideHudComponentThisFrame(6)   -- Vehicle name
  HideHudComponentThisFrame(7)   -- Area name
  HideHudComponentThisFrame(8)   -- Vehicle class
  HideHudComponentThisFrame(9)   -- Street name
  HideHudComponentThisFrame(13)  -- Cash change
  HideHudComponentThisFrame(17)  -- Save Game
  HideHudComponentThisFrame(20)  -- Weapon stats
end

-- Toggle with command for testing
RegisterCommand('hud', function()
  showHud = not showHud
  SendNUIMessage({ type = 'toggle', show = showHud })
  if showHud then SetNuiFocus(false,false) end
end)

-- Start visible
CreateThread(function()
  Wait(500)
  SendNUIMessage({ type = 'toggle', show = showHud })
end)

-- Track kills locally (simple: death events from player as killer)
AddEventHandler('gameEventTriggered', function(name, args)
  if name == 'CEventNetworkEntityDamage' then
    local victim = args[1]
    local attacker = args[2]
    local isFatal = args[6] == 1
    if isFatal and attacker == PlayerPedId() then
      kills = kills + 1
    end
  end
end)

local function round(n)
  return math.floor(n + 0.5)
end

CreateThread(function()
  while true do
    if showHud then
      hideDefaultHud()

      local ped = PlayerPedId()
      local hp = GetEntityHealth(ped)
      local maxHp = GetEntityMaxHealth(ped)
      local armor = GetPedArmour(ped)

      -- Normalize health to 0-100 (GTA adds +100 offset)
      local healthPct = 0
      if maxHp > 0 then
        healthPct = ((hp - 100.0) / (maxHp - 100.0)) * 100.0
      end
      healthPct = math.max(0.0, math.min(100.0, healthPct))

      local armorPct = math.max(0.0, math.min(100.0, (armor / 100.0) * 100.0))

      -- Stamina
      local stamina = 100.0 - GetPlayerSprintStaminaRemaining(PlayerId())
      stamina = math.max(0.0, math.min(100.0, stamina))

      -- Oxygen: based on underwater time remaining
      local oxygen = 100.0
      if IsPedSwimmingUnderWater(ped) then
        local timeLeft = GetPlayerUnderwaterTimeRemaining(PlayerId()) -- seconds 0..10 typically
        oxygen = math.max(0.0, math.min(100.0, (timeLeft / 10.0) * 100.0))
      end

      -- Money and id
      local serverId = GetPlayerServerId(PlayerId())
      -- Use stat cash (SP) as a placeholder; most servers fetch ESX/QBCore money differently.
      -- To keep this standalone, we read wallet cash from native.
      local money = 0
      -- Fallback: show 0 (server frameworks can send NUI message to override)

      SendNUIMessage({
        type = 'update',
        health = round(healthPct),
        armor = round(armorPct),
        stamina = round(stamina),
        oxygen = round(oxygen),
        money = money,
        kills = kills,
        serverId = serverId
      })
    else
      -- When hidden we still hide default cash flashes etc.
      hideDefaultHud()
    end
    Wait(200)
  end
end)

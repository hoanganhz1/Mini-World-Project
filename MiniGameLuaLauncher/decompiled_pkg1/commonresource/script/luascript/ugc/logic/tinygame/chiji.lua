local cur_gametime = 0
local circle_index = 0
local circle_state = 0
local prepare_time = 600
local StableTime0 = 600
local SafeRadius0 = 409600
local safe_shape = 1
local shrink_shape = 2
local safe_centerX = 0
local safe_centerZ = 0
local SafeRadius = 0
local shrink_centerX = 0
local shrink_centerZ = 0
local ShrinkRadius = 0
local circle_effect = 1
local cur_aliveplayers = 0
local cur_totalplayers = 0
local cur_shrink_t = 0
local MAX_CIRCLE_INDEX = 1000000
local AlreadySetBattleEnd = false
local chiji_timer = 0
local graphicsarr = {}

local function GetSafeZoneRadius(index)
  if index == 0 then
    local sx, sz, ex, ez = CurWorld:getRangeXZ(0, 0, 0, 0)
    local dx = ex - sx
    if dx == 0 then
      dx = 64000
    end
    local dz = ez - sz
    if dz == 0 then
      dz = 64000
    end
    return math.sqrt(dx * dx + dz * dz) * 0.5
  elseif index == MAX_CIRCLE_INDEX then
    return 100
  else
    local radius = SafeRadius0 * math.pow(0.5, index - 1)
    if radius < 100 then
      radius = 100
    end
    return radius
  end
end

local function CircleStableTime(index)
  local n = index
  local m = 0
  if n < 1 then
    n = 1
  end
  if 5 < n then
    m = n - 5
    n = 5
  end
  local t = StableTime0 * math.pow(0.7, n - 1)
  if 0 < m then
    t = t * math.pow(0.8, m)
  end
  t = math.floor(t / 20) * 20
  if t < 100 then
    t = 100
  end
  return t
end

local function CircleShrinkTime(index)
  if index == MAX_CIRCLE_INDEX then
    return 100
  end
  local t0 = (GetSafeZoneRadius(0) - GetSafeZoneRadius(1)) / 200
  local t = math.floor(t0 * math.pow(0.7, index - 1)) * 20
  if t < 100 then
    t = 100
  end
  return t
end

function wes_player_init(player)
  player:getLivingAttrib():addBuff(999, 1)
  return 1
end

function wes_gameload()
  return 1
end

function wes_gamestart()
  cur_gametime = 0
  circle_index = 0
  circle_state = 0
  AlreadySetBattleEnd = false
  GameVM.MapMark:deleteShape(safe_shape)
  GameVM.MapMark:deleteShape(shrink_shape)
  GameVM.Game:removeRenderGlobalEffect(circle_effect)
  safe_shape = -1
  shrink_shape = -1
  StableTime0 = ClientCurGame:getRuleOptionVal(37) * 20
  SafeRadius0 = ClientCurGame:getRuleOptionVal(36) * 16 * 100
  local r = GetSafeZoneRadius(0) / 1.6
  if r < SafeRadius0 then
    SafeRadius0 = r
  end
  circle_effect = -1
  cur_aliveplayers = 0
  cur_totalplayers = 0
  local _, ret = GameVM.MiniTimer:createTimer("chiji_timer")
  chiji_timer = ret
  return 1
end

wes_gamestart_client = wes_gamestart

local function GetCircleState(gametime)
  local accumtime = 0
  for i = 1, MAX_CIRCLE_INDEX - 1 do
    local new_accumtime = accumtime + CircleStableTime(i)
    if gametime < new_accumtime then
      return i, 0, gametime - accumtime
    end
    accumtime = new_accumtime
    new_accumtime = accumtime + CircleShrinkTime(i)
    if gametime < new_accumtime then
      return i, 1, gametime - accumtime
    end
    accumtime = new_accumtime
  end
  return MAX_CIRCLE_INDEX, 0, 0
end

local function GetShrinkCircleParam(t)
  local r = ShrinkRadius + (SafeRadius - ShrinkRadius) * t
  local cx = shrink_centerX + (safe_centerX - shrink_centerX) * t
  local cz = shrink_centerZ + (safe_centerZ - shrink_centerZ) * t
  return cx, cz, r
end

local function DrawChijiCircle(t)
  local cx, cz, r = GetShrinkCircleParam(t)
  if circle_effect < 0 then
    circle_effect = 1
    GameVM.Game:addRenderGlobalEffect("particles/Fog.ent", circle_effect)
  end
  if 0 <= circle_effect then
    GameVM.Game:setRenderGlobalEffectPos(circle_effect, cx / 100, 0, cz / 100)
    GameVM.Game:setRenderGlobalEffectScale(circle_effect, r / 400, 1, r / 400)
  end
  if safe_shape < 0 then
    safe_shape = 1
    shrink_shape = 2
    GameVM.MapMark:newShape(MMARK_CIRCLE, false, 255, 255, 255, 255, safe_shape)
    GameVM.MapMark:newShape(MMARK_CIRCLE, false, 0, 255, 0, 255, shrink_shape)
  end
  GameVM.MapMark:updateCircle(safe_shape, safe_centerX / 100, safe_centerZ / 100, SafeRadius / 100)
  GameVM.MapMark:updateCircle(shrink_shape, cx / 100, cz / 100, r / 100)
  return cx, cz, r
end

function wes_gamerun_client()
  return 0
end

function CheckPlayersAliveChange()
  local nplayers = ClientCurGame:requireArrayOfPlayers(-1, 1)
  local nalive = 0
  for i = 1, nplayers do
    local player = ClientCurGame:getIthPlayerInArray(i - 1)
    if 0 < player:getLivingAttrib():getHP() then
      nalive = nalive + 1
    end
  end
  if nalive ~= cur_aliveplayers or nplayers ~= cur_totalplayers then
    cur_aliveplayers = nalive
    if nplayers > cur_totalplayers then
      cur_totalplayers = nplayers
    end
    GameEventQue:postCurPlayerNum(cur_aliveplayers, cur_totalplayers)
    return true
  else
    return false
  end
end

function wes_gamerun()
  cur_gametime = cur_gametime + 1
  if cur_gametime == prepare_time then
    if safe_shape < 0 then
      safe_shape = 1
      shrink_shape = 2
      GameVM.MapMark:newShape(MMARK_CIRCLE, false, 255, 255, 255, 255, safe_shape)
      GameVM.MapMark:newShape(MMARK_CIRCLE, false, 0, 255, 0, 255, shrink_shape)
    end
    GameVM.MapMark:showShape(safe_shape, true)
    GameVM.MapMark:showShape(shrink_shape, true)
    local sx, sz, ex, ez = CurWorld:getRangeXZ(0, 0, 0, 0)
    local sptx, spty, sptz = WorldMgr:getSpawnPoint(0, 0, 0)
    if sx == ex then
      safe_centerX = sptx * 100
    else
      safe_centerX = (sx + ex) / 2
    end
    if sz == ez then
      safe_centerZ = sptz * 100
    else
      safe_centerZ = (sz + ez) / 2
    end
  end
  local newindex, newstate, newoffset = 0, 0, cur_gametime
  if cur_gametime >= prepare_time then
    newindex, newstate, newoffset = GetCircleState(cur_gametime - prepare_time)
    if circle_index == MAX_CIRCLE_INDEX or newindex > circle_index and SafeRadius == 100 then
      newindex, newstate, newoffset = MAX_CIRCLE_INDEX, 0, 0
    end
  end
  if newindex > circle_index then
    shrink_centerX = safe_centerX
    shrink_centerZ = safe_centerZ
    ShrinkRadius = GetSafeZoneRadius(circle_index)
    SafeRadius = GetSafeZoneRadius(newindex)
    if circle_index == 0 then
      local w = ShrinkRadius / 1.5
      safe_centerX = math.random(shrink_centerX - w + SafeRadius, shrink_centerX + w - SafeRadius)
      safe_centerZ = math.random(shrink_centerZ - w + SafeRadius, shrink_centerZ + w - SafeRadius)
    else
      local theta = math.rad(math.random() * 360)
      local r = math.random() * (ShrinkRadius - SafeRadius)
      safe_centerX = r * math.cos(theta) + shrink_centerX
      safe_centerZ = r * math.sin(theta) + shrink_centerZ
    end
    GameVM.Chat:sendSystemMsg(GetS(8021), 1)
  elseif newstate > circle_state then
    GameVM.Chat:sendSystemMsg(GetS(8022), 1)
  end
  local brect = false
  if newindex ~= circle_index or newstate ~= circle_state then
    brect = true
  end
  circle_index = newindex
  circle_state = newstate
  cur_shrink_t = 0
  if 0 < circle_index then
    if 0 < circle_state then
      cur_shrink_t = newoffset / CircleShrinkTime(circle_index)
    end
    if cur_gametime % 20 == 0 then
      local cx, cz, r = DrawChijiCircle(cur_shrink_t)
      local dislen = SafeRadius * SafeRadius
      local nplayers = ClientCurGame:requireArrayOfPlayers(-1, 1)
      for i = 1, nplayers do
        local player = ClientCurGame:getIthPlayerInArray(i - 1)
        if player ~= nil then
          local uin = player:getUin()
          local x, y, z = player:getPosition(0, 0, 0)
          if dislen < (x - safe_centerX) * (x - safe_centerX) + (z - safe_centerZ) * (z - safe_centerZ) then
            if not graphicsarr[uin] then
              local graphdata = {
                pos = {
                  x = safe_centerX / 100,
                  y = 7,
                  z = safe_centerZ / 100
                },
                size = 1,
                color = 16711680,
                id = 1,
                Type = GRAPHICS.GRAPHICS_ARROW_POS
              }
              local _ = GameVM.Graphics:createGraphicsArrowByActorToPos(uin, graphdata, {
                x = 0,
                y = 1,
                z = 0
              }, 100)
              graphicsarr[uin] = 1
            end
          else
            if graphicsarr[uin] then
              GameVM.Graphics:removeGraphicsByObjID(uin, 1, 4)
            end
            graphicsarr[uin] = nil
          end
          local playerattr = player:getLivingAttrib()
          if (x - cx) * (x - cx) + (z - cz) * (z - cz) > r * r then
            local bufflv = circle_index
            if 5 < bufflv then
              bufflv = 5
            end
            if not playerattr:hasBuff(101) then
              playerattr:addBuff(101, bufflv)
            end
          else
            playerattr:removeBuff(101)
          end
        end
      end
      if brect then
        local totaltime
        if circle_state == 0 then
          totaltime = CircleStableTime(circle_index)
        else
          totaltime = CircleShrinkTime(circle_index)
        end
        local msgid = circle_state + 1
        if circle_index == MAX_CIRCLE_INDEX then
          msgid = 5
        end
        local msg = ""
        if msgid == 1 then
          msg = "\230\177\161\230\159\147\229\140\186\229\188\128\229\167\139\230\148\182\231\188\169\229\128\146\232\174\161\230\151\182:"
        elseif msgid == 2 then
          msg = "\230\177\161\230\159\147\229\140\186\230\148\182\231\188\169\229\174\140\230\175\149\229\128\146\232\174\161\230\151\182:"
        elseif msgid == 3 then
          msg = "\230\177\161\230\159\147\229\140\186\230\173\163\229\156\168\230\148\182\231\188\169\229\128\146\232\174\161\230\151\182:"
        end
        GameVM.MiniTimer:startBackwardTimer(chiji_timer, totaltime / 20, false)
        GameVM.MiniTimer:showTimerWnd(nil, chiji_timer, msg)
      end
    end
  elseif cur_gametime == 2 then
    GameVM.MiniTimer:startBackwardTimer(chiji_timer, prepare_time / 20, false)
    GameVM.MiniTimer:showTimerWnd(nil, chiji_timer, "\229\174\137\229\133\168\229\140\186\231\148\159\230\136\144\229\128\146\232\174\161\230\151\182:")
  end
  if CurMainPlayer ~= nil and 0 < CurMainPlayer:getGameResults() and OnBattleEnd and not AlreadySetBattleEnd then
    G_Battle_UI.reopen.isShow = false
    AlreadySetBattleEnd = true
    wes_gameend()
  end
  return 0
end

function wes_player_die(player, killedby)
  player:setGameRanking(cur_aliveplayers)
  if killedby ~= 1 then
    local x, y, z = player:getPosition(0, 0, 0)
    local cx, cz, r = GetShrinkCircleParam(cur_shrink_t)
    if (x - cx) * (x - cx) + (z - cz) * (z - cz) > r * r then
      GameVM.Chat:sendSystemMsg(player:getNickname() .. GetS(8034), 1)
    else
      GameVM.Chat:sendSystemMsg(player:getNickname() .. GetS(8036), 1)
    end
  end
end

function wes_gameend()
  if CurMainPlayer == nil then
    return 1
  end
  local ranking = CurMainPlayer:getGameRanking()
  if ranking == 0 then
    ranking = 1
  end
  G_Battle_UI.leftTitle.text = GetS(8032) .. tostring(ranking)
  G_Battle_UI.rightTitle.text = "/" .. cur_totalplayers
  if ranking == 1 then
    G_Battle_UI.leftDesc.text = GetS(8028)
  else
    G_Battle_UI.leftDesc.text = GetS(8029)
  end
  G_Battle_UI.leftLittleDesc.text = GetS(8030) .. ranking
  G_Battle_UI.rightLittleDesc.text = GetS(8031) .. CurMainPlayer:getGameScore()
  G_Battle_UI.battleBtn.isShow = false
  G_Battle_UI.result.isShow = false
  G_Battle_UI.resultBkg.isShow = false
  getglobal("GasInfo"):Hide()
  return 1
end

wes_gameend_client = wes_gameend

local cur_gametime = 0
local circle_index = 0
local circle_state = 0
local prepare_time = 1200
local StableTime0 = 1200
local SafeRadius0 = 16000
local safe_shape = 0
local shrink_shape = 0
local safe_centerX = 0
local safe_centerZ = 0
local SafeRadius = 0
local shrink_centerX = 0
local shrink_centerZ = 0
local ShrinkRadius = 0
local circle_effect = -1
local cur_aliveplayers = 0
local cur_totalplayers = 0
local cur_shrink_t = 0
local MAX_CIRCLE_INDEX = 1000000
local AlreadySetBattleEnd = false
local chestgen_percent = 1.2
local chestgen_items = {
  {
    prob = 70,
    items = {
      [12002] = {prob = 100, num = 2}
    },
    items = {
      [12004] = {prob = 100, num = 1}
    },
    items = {
      [12005] = {prob = 100, num = 1}
    }
  },
  {
    prob = 150,
    items = {
      [12050] = {prob = 100, num = 1}
    },
    items = {
      [12051] = {prob = 100, num = 15}
    },
    items = {
      [15000] = {prob = 100, num = 1}
    },
    items = {
      [12280] = {prob = 100, num = 1}
    },
    items = {
      [15000] = {prob = 100, num = 1}
    },
    items = {
      [15002] = {prob = 100, num = 1}
    },
    items = {
      [15003] = {prob = 100, num = 15}
    },
    items = {
      [15003] = {prob = 100, num = 15}
    },
    items = {
      [15003] = {prob = 100, num = 15}
    },
    items = {
      [15004] = {prob = 100, num = 1}
    }
  },
  {
    prob = 50,
    items = {
      [12201] = {prob = 100, num = 1}
    },
    items = {
      [12202] = {prob = 100, num = 1}
    },
    items = {
      [12203] = {prob = 100, num = 1}
    },
    items = {
      [12204] = {prob = 100, num = 1}
    },
    items = {
      [12211] = {prob = 100, num = 1}
    },
    items = {
      [12212] = {prob = 100, num = 1}
    },
    items = {
      [12213] = {prob = 100, num = 1}
    },
    items = {
      [12214] = {prob = 100, num = 1}
    },
    items = {
      [12214] = {prob = 100, num = 1}
    },
    items = {
      [12221] = {prob = 100, num = 1}
    },
    items = {
      [12222] = {prob = 100, num = 1}
    },
    items = {
      [12223] = {prob = 100, num = 1}
    },
    items = {
      [12224] = {prob = 100, num = 1}
    }
  },
  {
    prob = 50,
    items = {
      [12543] = {prob = 100, num = 1}
    },
    items = {
      [12540] = {prob = 100, num = 1}
    },
    items = {
      [12550] = {prob = 100, num = 1}
    },
    items = {
      [12569] = {prob = 100, num = 1}
    },
    items = {
      [12568] = {prob = 100, num = 1}
    }
  },
  {
    prob = 20,
    items = {
      [11048] = {prob = 100, num = 1}
    },
    items = {
      [11055] = {prob = 100, num = 1}
    }
  }
}

function GetSafeZoneRadius(index)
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

function CircleStableTime(index)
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

function CircleShrinkTime(index)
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
  GetGameInfo():SetMinimapRenderMode(1)
  return 1
end

function wes_gamestart()
  cur_gametime = 0
  circle_index = 0
  circle_state = 0
  AlreadySetBattleEnd = false
  ClientCurGame:setCameraDepth(5, 300000)
  MapMarkMgr:deleteShape(safe_shape)
  MapMarkMgr:deleteShape(shrink_shape)
  if CurWorld:getRenderer() ~= nil then
    CurWorld:getRenderer():removeGlobalEffect(circle_effect)
  end
  safe_shape = MapMarkMgr:newShape(MMARK_CIRCLE, false, 255, 255, 255)
  shrink_shape = MapMarkMgr:newShape(MMARK_CIRCLE, false, 255, 0, 0)
  GetGameInfo():SetMinimapRenderMode(1)
  local r = GetSafeZoneRadius(0) / 1.6
  if r < SafeRadius0 then
    SafeRadius0 = r
  end
  circle_effect = -1
  cur_aliveplayers = 0
  cur_totalplayers = 0
  need_sendvars = false
  return 1
end

wes_gamestart_client = wes_gamestart

function GetRandomItemFromTable(items)
  local sumprob = 0
  for k, v in pairs(items) do
    sumprob = sumprob + v.prob
  end
  local oneGroupItems
  local prob = math.random(sumprob)
  sumprob = 0
  for k, v in pairs(items) do
    sumprob = sumprob + v.prob
    if prob <= sumprob then
      oneGroupItems = v.items
      break
    end
  end
  sumprob = 0
  for k, v in pairs(oneGroupItems) do
    sumprob = sumprob + v.prob
  end
  local prob = math.random(sumprob)
  sumprob = 0
  for k, v in pairs(oneGroupItems) do
    sumprob = sumprob + v.prob
    if prob <= sumprob then
      return k, v.num
    end
  end
  return 0, 0
end

function wes_on_chunkgen(chunkx, chunkz)
  if CurWorld == nil then
    return
  end
  local chestNum = math.floor(chestgen_percent)
  local prob = chestgen_percent - chestNum
  if prob ~= 0 and prob > math.random() then
    chestNum = chestNum + 1
  end
  print("kekeke wes_on_chunkgen chestNum", chestNum)
  for i = 1, chestNum do
    local x, y, z = CurWorld:getChunkProperSpawnPos(chunkx, 0, chunkz)
    if y < 0 then
      return
    end
    local placedir = math.random(0, 3)
    print("kekeke wes_on_chunkgen", x, y, z)
    CurWorld:setBlockAll(x, y, z, 1035, placedir)
    local chest = CurWorld:getContainerMgr():getStorageBox(x, y, z)
    if chest then
      local nitemtype = 1
      for i = 1, nitemtype do
        local itemid, num = GetRandomItemFromTable(chestgen_items)
        print("kekeke wes_on_chunkgen", itemid)
        if 0 < itemid then
          chest:setItem(i - 1, itemid, num)
        end
      end
    else
      print("kekeke wes_on_chunkgen chest is nil")
    end
  end
end

function GetCircleState(gametime)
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

function GetShrinkCircleParam(t)
  local r = ShrinkRadius + (SafeRadius - ShrinkRadius) * t
  local cx = shrink_centerX + (safe_centerX - shrink_centerX) * t
  local cz = shrink_centerZ + (safe_centerZ - shrink_centerZ) * t
  return cx, cz, r
end

function DrawChijiCircle(t)
  MapMarkMgr:updateCircle(safe_shape, safe_centerX, safe_centerZ, SafeRadius)
  local cx, cz, r = GetShrinkCircleParam(t)
  MapMarkMgr:updateCircle(shrink_shape, cx, cz, r)
  if CurMainPlayer ~= nil then
    if circle_effect < 0 then
      circle_effect = CurWorld:getRenderer():addGlobalEffect("particles/Fog.ent")
    end
    if 0 <= circle_effect then
      CurWorld:getRenderer():setGlobalEffectPos(circle_effect, cx, 0, cz)
      local dr = r
      if 14500 < r then
        dr = 14500
      end
      CurWorld:getRenderer():setGlobalEffectScale(circle_effect, dr / 400, 1, dr / 400)
    end
    local CompassSafeCircle = getglobal("CompassCircle1")
    if CompassSafeCircle then
      CompassSafeCircle:Show()
      local x, y = ClientCurGame:world2RadarPos(safe_centerX, safe_centerZ)
      CompassSafeCircle:SetCircle(x, y, ClientCurGame:world2RadarDist(SafeRadius))
    end
    local CompassShrinkCircle = getglobal("CompassCircle2")
    if CompassShrinkCircle then
      CompassShrinkCircle:Show()
      local x, y = ClientCurGame:world2RadarPos(cx, cz)
      CompassShrinkCircle:SetCircle(x, y, ClientCurGame:world2RadarDist(r))
    end
    local CompassHint = getglobal("CompassHintLine")
    local showhint = false
    if CurMainPlayer ~= nil then
      local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
      if (x - safe_centerX) * (x - safe_centerX) + (z - safe_centerZ) * (z - safe_centerZ) > SafeRadius * SafeRadius then
        showhint = true
        CompassHint:Show()
        local x, y = ClientCurGame:world2RadarPos(safe_centerX, safe_centerZ)
        CompassHint:SetLine(0, 0, x, y)
      end
      if (x - cx) * (x - cx) + (z - cz) * (z - cz) > r * r then
        ShowScreenEffect(3, true, 0.04)
      else
        getglobal("ScreenEffectFrame"):Hide()
      end
    end
    if not showhint then
      CompassHint:Hide()
    end
  end
  return cx, cz, r
end

function wes_gamerun_client()
  if WorldMgr:getScriptVar(0) ~= circle_index or WorldMgr:getScriptVar(1) ~= circle_state then
    cur_gametime = 0
    circle_index = WorldMgr:getScriptVar(0)
    circle_state = WorldMgr:getScriptVar(1)
    ShrinkRadius = WorldMgr:getScriptVar(2)
    shrink_centerX = WorldMgr:getScriptVar(3)
    shrink_centerZ = WorldMgr:getScriptVar(4)
    SafeRadius = WorldMgr:getScriptVar(5)
    safe_centerX = WorldMgr:getScriptVar(6)
    safe_centerZ = WorldMgr:getScriptVar(7)
    MapMarkMgr:showShape(safe_shape, true)
    MapMarkMgr:showShape(shrink_shape, true)
  else
    cur_gametime = cur_gametime + 1
  end
  if cur_aliveplayers ~= WorldMgr:getScriptVar(8) or cur_totalplayers ~= WorldMgr:getScriptVar(9) then
    cur_aliveplayers = WorldMgr:getScriptVar(8)
    cur_totalplayers = WorldMgr:getScriptVar(9)
    if 0 < cur_totalplayers then
      GameEventQue:postCurPlayerNum(cur_aliveplayers, cur_totalplayers)
    end
  end
  if CurMainPlayer ~= nil and 0 < CurMainPlayer:getGameResults() then
    if OnBattleEnd and not AlreadySetBattleEnd then
      AlreadySetBattleEnd = true
      wes_gameend()
    end
    return 0
  end
  if circle_index == 0 then
    if cur_gametime % 20 == 0 then
      GameEventQue:postGasTimer(4, cur_gametime / 20, 0, prepare_time / 20)
    end
    return 0
  end
  cur_shrink_t = 0
  if 0 < circle_state then
    cur_shrink_t = cur_gametime / CircleShrinkTime(circle_index)
    if 1 < cur_shrink_t then
      cur_shrink_t = 1
    end
  end
  DrawChijiCircle(cur_shrink_t)
  if cur_gametime % 20 == 0 then
    local totaltime
    if circle_state == 0 then
      totaltime = CircleStableTime(circle_index)
    else
      totaltime = CircleShrinkTime(circle_index)
    end
    if totaltime < cur_gametime then
      cur_gametime = totaltime
    end
    local msgid = circle_state + 1
    if circle_index == MAX_CIRCLE_INDEX then
      msgid = 5
    end
    GameEventQue:postGasTimer(msgid, cur_gametime / 20, 0, totaltime / 20)
  end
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
    MapMarkMgr:showShape(safe_shape, true)
    MapMarkMgr:showShape(shrink_shape, true)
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
    ClientCurGame:sendChat(GetS(8021), 1)
  elseif newstate > circle_state then
    ClientCurGame:sendChat(GetS(8022), 1)
  end
  local need_sendvars = CheckPlayersAliveChange()
  if newindex ~= circle_index or newstate ~= circle_state or need_sendvars then
    WorldMgr:setScriptVar(0, newindex)
    WorldMgr:setScriptVar(1, newstate)
    WorldMgr:setScriptVar(2, ShrinkRadius)
    WorldMgr:setScriptVar(3, shrink_centerX)
    WorldMgr:setScriptVar(4, shrink_centerZ)
    WorldMgr:setScriptVar(5, SafeRadius)
    WorldMgr:setScriptVar(6, safe_centerX)
    WorldMgr:setScriptVar(7, safe_centerZ)
    WorldMgr:setScriptVar(8, cur_aliveplayers)
    WorldMgr:setScriptVar(9, cur_totalplayers)
    WorldMgr:sendScriptVars2Client()
  end
  circle_index = newindex
  circle_state = newstate
  cur_shrink_t = 0
  if 0 < circle_index then
    if 0 < circle_state then
      cur_shrink_t = newoffset / CircleShrinkTime(circle_index)
    end
    local cx, cz, r = DrawChijiCircle(cur_shrink_t)
    if cur_gametime % 20 == 0 then
      local nplayers = ClientCurGame:requireArrayOfPlayers(-1, 1)
      for i = 1, nplayers do
        local player = ClientCurGame:getIthPlayerInArray(i - 1)
        local x, y, z = player:getPosition(0, 0, 0)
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
      GameEventQue:postGasTimer(msgid, newoffset / 20, 0, totaltime / 20)
    end
  elseif cur_gametime % 20 == 0 then
    GameEventQue:postGasTimer(4, newoffset / 20, 0, prepare_time / 20)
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
      ClientCurGame:sendChat(player:getNickname() .. GetS(8034), 1)
    else
      ClientCurGame:sendChat(player:getNickname() .. GetS(8036), 1)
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

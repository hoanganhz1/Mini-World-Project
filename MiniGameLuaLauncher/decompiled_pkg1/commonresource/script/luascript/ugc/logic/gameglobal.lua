function _G.isTypeError(typename, ...)
  if not typename then
    return true
  end
  local paramCount = select("#", ...)
  if 0 < paramCount then
    local tb = {
      ...
    }
    local value
    for i = 1, paramCount do
      value = tb[i]
      if type(value) ~= typename then
        if typename == "number" and (value == math.huge or value == -math.huge or tostring(value) == "-nan(ind)") then
          return false
        end
        return true
      end
    end
  end
  return false
end

local PlayerNpcInteract = {}

function SetPlayerNpcInteract(uin, shopid)
  PlayerNpcInteract[tostring(uin)] = shopid
end

function GetPlayerNpcInteract(uin)
  if not uin then
    return
  end
  uin = tostring(uin)
  return PlayerNpcInteract[uin]
end

local eventdata = {}

function eventdata.event_player_inited()
  print("event_player_inited  ")
end

function eventdata.event_player_revived(event)
  if WorldMgr then
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:PlayerRevived(event.eventobjid)
    end
  end
end

function eventdata.event_player_enterteam(event)
  SSMgrPlayer:OnPlayerJoinTeam(event.eventobjid)
end

function eventdata.event_player_leavegame(event)
  SSMgrPlayer:OnPlayerLeave(event.eventobjid)
  SetPlayerNpcInteract(event.eventobjid, nil)
  local rankingMgr = UGCGetInst("RankingMgr")
  if rankingMgr then
    rankingMgr:OnPlayerLeave(event.eventobjid)
  end
  GameVmInterface:OnPlayerLeave(event.eventobjid)
end

function eventdata.event_player_defeatactor(event)
  local rankingMgr = UGCGetInst("RankingMgr")
  if rankingMgr then
    rankingMgr:OnPlayerDefeatActor(event)
  end
end

function eventdata.event_player_dead(event)
  local rankingMgr = UGCGetInst("RankingMgr")
  if rankingMgr then
    rankingMgr:OnPlayerDie(event)
  end
end

function _G.RegisterInternalEvents()
  if _G.GameVM and _G.GameVM.ScriptSupportEvent then
    _G.GameVM.ScriptSupportEvent:register(eventdata)
  end
end

local Primaryevent = {}

function Primaryevent.event_player_entergame(event)
  SSMgrPlayer:OnPlayerEnter(event.eventobjid)
  if WorldMgr then
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:InitPlayerBackpack(event.eventobjid)
    end
  end
end

function _G.RegisterPrimaryEvent()
  if _G.GameVM and _G.GameVM.ScriptSupportEvent then
    _G.GameVM.ScriptSupportEvent:register(Primaryevent)
  end
end

function _G.SpecialActorBodyDetal(body, monsterid)
  if not body then
    return
  end
  if monsterid == 3509 or monsterid == 3122 or monsterid == 3882 or monsterid == 3884 then
    body:showNecklace(1)
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3435 or monsterid == 10035 or monsterid == 10036 or monsterid == 10003 then
    body:setNeedAlpha(true)
  elseif 3873 <= monsterid and monsterid <= 3877 then
    for i = 1, 4 do
      body:showSkin("ball0" .. i, monsterid - 3873 == i - 1)
    end
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3411 or monsterid == 3412 or monsterid == 3413 or monsterid == 3421 or monsterid == 3882 or monsterid == 3401 then
    ActorBody:clearEquipItems(body:getModel())
    body:showNecklace(0)
    body:showSaddle(0)
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3410 or monsterid == 3405 or monsterid == 3406 or monsterid == 3422 or monsterid == 3896 or monsterid == 3891 then
    ActorBody:clearEquipItems(body:getModel())
    body:showNecklace(0)
    body:showSaddle(1)
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3416 or monsterid == 3417 then
    body:showSkin("part1", monsterid == 3417)
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3414 or monsterid == 3415 then
    body:setNeedUpdateSkin(true)
  elseif monsterid == 3101 then
    local eqname = {
      "helmet0",
      "shoe0",
      "legging0",
      "breast0"
    }
    for j = 1, 4 do
      for i = 1, 7 do
        local name = eqname[j] .. i
        body:showSkin(name, false)
      end
    end
    body:setNeedUpdateSkin(true)
  elseif 3200 <= monsterid and monsterid <= 3202 then
    local eqname = {
      "head",
      "breast",
      "leg",
      "shoe",
      "back",
      ""
    }
    local proname = {
      "base",
      "pro",
      "eq"
    }
    local num = {
      7,
      6,
      6,
      6,
      6,
      2
    }
    for i = 1, 6 do
      for j = 1, 3 do
        for k = 1, num[i] do
          local name = eqname[i] .. "_" .. proname[j] .. "_" .. k - 1
          body:showSkin(name, k == 2)
        end
      end
    end
    body:setNeedUpdateSkin(true)
  elseif 3885 <= monsterid and monsterid <= 3890 then
    body:setIsMonsterSkin(true)
  elseif 3233 <= monsterid and monsterid <= 3234 then
    body:showAllSkins(false)
    body:showSkin("body", true)
    body:showSkin("shoe_base1", true)
    body:showSkin("leg_base1", false)
    body:showSkin("head_base_1", true)
    body:showSkin("breast_base_1", true)
    if CurrentEditDef.ID == 3233 then
      body:showSkin("face7", true)
    elseif CurrentEditDef.ID == 3234 then
      body:showSkin("face1", true)
    end
  else
    local horseDef = DefMgr:getHorseDef(monsterid)
    if horseDef then
      body:setIsMonsterSkin(false)
      body:showSkin("part1", false)
      body:showSkin("part2", false)
      body:showSaddle(horseDef.SaddleModel)
      body:setNeedUpdateSkin(true)
    end
  end
  local monsterdef = DefMgr:getMonsterDef(monsterid)
  if monsterdef and monsterdef.ModelType / 10000 == MONSTER_SKIN_MODEL then
    body:setIsMonsterSkin(true)
  end
end

function check_apiid_ver_conditions_in_cloudsever(condition_configs, default_)
  if condition_configs then
    local authuin = WorldMgr:getRealOwnerUin()
    if condition_configs.super_uin_list then
      local uin = authuin
      local pos_ = string.find("," .. condition_configs.super_uin_list .. ",", "," .. uin .. ",")
      if pos_ then
        return true
      end
    end
    if condition_configs.device_ids then
      local deviceId = GetClientInfo():getDeviceID() or ""
      if deviceId ~= "" and deviceId ~= "0" then
        local pos_ = string.find("," .. condition_configs.device_ids .. ",", "," .. deviceId .. ",")
        if pos_ then
          return true
        end
      end
    end
    if condition_configs.uin_list then
      local uin = authuin
      local pos_ = string.find("," .. condition_configs.uin_list .. ",", "," .. uin .. ",")
      if pos_ then
      else
        return false
      end
    end
    if condition_configs.creator_limit and condition_configs.creator_limit == 1 then
      if isAbroadEvn() then
        return false
      end
      local creatorInfo = GetInst("CreationCenterHomeService"):GetMyCreatorInfo()
      if not creatorInfo or creatorInfo.idType ~= 2 then
        return false
      end
    end
    if condition_configs.versions_yes then
      local finder_ = "," .. GetClientInfo():clientVersionStr() .. ","
      local ret = string.find("," .. (condition_configs.versions_yes.versions or "") .. ",", finder_)
      local secS = {
        apiids = condition_configs.versions_yes.apiids
      }
      if ret and check_apiid_ver_conditions(secS) then
        print("in versions_yes")
        return true
      end
    elseif condition_configs.versions_no then
      local finder_ = "," .. GetClientInfo():clientVersionStr() .. ","
      local ret = string.find("," .. (condition_configs.versions_no.versions or "") .. ",", finder_)
      local secS = {
        apiids = condition_configs.versions_no.apiids
      }
      if ret and check_apiid_ver_conditions(secS) then
        print("in versions_no")
        return false
      end
    end
    if condition_configs.apiids then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      local ret = string.find("," .. condition_configs.apiids .. ",", finder_)
      if ret then
      else
        print("apiids check fail")
        return false
      end
    elseif condition_configs.apiids_no then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      local ret = string.find("," .. condition_configs.apiids_no .. ",", finder_)
      if ret then
        print("apiids_no check fail")
        return false
      end
    end
    if condition_configs.version_min then
      local version_min_ = GetClientInfo():clientVersionFromStr(condition_configs.version_min)
      local version_now_ = GetClientInfo():clientVersion()
      print("version=" .. version_min_ .. "/" .. version_now_)
      if version_min_ > version_now_ then
        print("version_min check fail")
        return false
      end
    end
    if condition_configs.version_max then
      local version_max_ = GetClientInfo():clientVersionFromStr(condition_configs.version_max)
      local version_now_ = GetClientInfo():clientVersion()
      print("version=" .. version_max_ .. "/" .. version_now_)
      if version_max_ < version_now_ then
        print("version_max check fail")
        return false
      end
    end
    if condition_configs.lang then
      local lang_ = get_game_lang()
      print("lang=" .. lang_ .. " | " .. condition_configs.lang)
      if lang_ == condition_configs.lang then
      else
        print("lang check fail")
        return false
      end
    end
    if condition_configs.langs then
      local finder_ = "," .. get_game_lang() .. ","
      local ret = string.find("," .. condition_configs.langs .. ",", finder_)
      print("langs=" .. finder_ .. " | " .. condition_configs.langs)
      if ret then
      else
        print("langs check fail")
        return false
      end
    end
    if condition_configs.start_time then
      local now_ = getServerTime()
      local start_time_ = uu.get_time_stamp(condition_configs.start_time)
      if now_ < start_time_ then
        print("start_time check fail")
        return false
      end
    end
    if condition_configs.end_time then
      local now_ = getServerTime()
      local end_time_ = uu.get_time_stamp(condition_configs.end_time)
      if now_ > end_time_ then
        print("end_time check fail")
        return false
      end
    end
    if condition_configs.close_start_time then
      local now_ = getServerNow()
      local close_start_time_ = uu.get_time_stamp(condition_configs.close_start_time)
      if now_ > close_start_time_ then
        if condition_configs.close_end_time then
          local close_end_time_ = uu.get_time_stamp(condition_configs.close_end_time)
          if now_ < close_end_time_ then
            Log("close_time check fail")
            return false
          end
        else
          Log("close_time check fail")
          return false
        end
      end
    end
    if condition_configs.countrys and AccountManager.account and AccountManager.account.svrinfo then
      local finder_ = "," .. AccountManager.account.svrinfo.country .. ","
      local ret = string.find("," .. condition_configs.countrys .. ",", finder_)
      if ret then
      else
        return false
      end
    elseif condition_configs.noCountrys and AccountManager.account and AccountManager.account.svrinfo then
      local finder_ = "," .. AccountManager.account.svrinfo.country .. ","
      local ret = string.find("," .. condition_configs.noCountrys .. ",", finder_)
      if ret then
        return false
      end
    end
    if condition_configs.userPkgs then
      local userPkgs = string.split(condition_configs.userPkgs, ",")
      local curUserPkgs = get_game_userPkgs()
      local isFind = find_game_userPkgs(userPkgs, curUserPkgs)
      if not isFind then
        return false
      end
    elseif condition_configs.noUserPkgs then
      local noUserPkgs = string.split(condition_configs.noUserPkgs, ",")
      local curUserPkgs = get_game_userPkgs()
      local isFind = find_game_userPkgs(noUserPkgs, curUserPkgs)
      if isFind then
        return false
      end
    end
    if condition_configs.isExtLink and condition_configs.isExtLink == 1 then
      local cfg = GetInst("VisualCfgMgr"):GetCfg("activity")
      if cfg and cfg.activity and cfg.activity.extLinksCfg and cfg.activity.extLinksCfg.extLinksFlag then
        return false
      end
    end
    return true
  elseif default_ then
    return true
  else
    return false
  end
end

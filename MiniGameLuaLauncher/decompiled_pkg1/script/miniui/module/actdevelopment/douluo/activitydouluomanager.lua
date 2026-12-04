local ActivityDouluoManager = Class("ActivityDouluoManager", ClassList.ActivityBaseManager)
local instance

function ActivityDouluoManager:GetInst()
  if instance == nil then
    instance = ClassList.ActivityDouluoManager.instance()
  end
  return instance
end

function ActivityDouluoManager:Init()
  if self.isInit then
    return
  end
  self.isInit = true
  self.rankMapId = nil
  self.needReq = false
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    self:OnEnterWorld()
    self.curMapId = CurWorld:getOWID()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    local config_stage = GetInst("ActivityDouluoManager").config_stage
    if config_stage then
      for index, stage in pairs(config_stage) do
        for k, map in pairs(stage.map) do
          if tonumber(map.mapID) == tonumber(self.curMapId) then
            self.needReq = true
            GetInst("ActivityDouluoService"):ReqFinishMap()
            break
          end
        end
      end
    end
    self:GameBackToUI()
    self.rankMapId = nil
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    GetInst("ActivityDouluoManager"):UpdateRankData(param.itemId)
  end)
end

function ActivityDouluoManager:UpdateRankData(itemId)
  if not (CurWorld and self.rankMapId) or self.rankMapId ~= CurWorld:getOWID() then
    return
  end
  if self.config_parse.giftId ~= tostring(itemId) and self.config_parse.fail ~= tostring(itemId) then
    return
  end
  local curTime = AccountManager:getSvrTime() or os.time()
  if GetInst("ActivityDouluoManager").UpdateRankTime and curTime - GetInst("ActivityDouluoManager").UpdateRankTime < 570 then
    return
  end
  GetInst("ActivityDouluoManager").UpdateRankTime = curTime
  local param = {}
  param.victory = tostring(itemId) == self.config_parse.giftId and 1 or 2
  param.rolename = AccountManager:getNickName()
  local headIndex = AccountManager:getRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  param.portrait = headIndex
  param.headframe = getkv("head_frame_id")
  GetInst("ActivityDouluoService"):ReqUpdateRank(param)
end

function ActivityDouluoManager:GameBackToUI()
  GetInst("ActivityDouluoManager").delayReq = true
  threadpool:delay(0.2, function()
    if self.backUI_ID then
      global_jump_ui(self.backUI_ID)
      self.backUI_ID = nil
    end
  end)
end

function ActivityDouluoManager:SetBackUI(UI_ID)
  self.super:SetBackUI(UI_ID)
end

function ActivityDouluoManager:OnEnterWorld()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_bindAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_getAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_helpAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_pailianAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage1AutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage2AutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage3AutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_teamAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_rankingAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_shopAutoGen", true)
end

function ActivityDouluoManager:InitUI()
end

function ActivityDouluoManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityDouluoManager:InitMissionConfg(config_parse, init)
  if not config_parse or not config_parse[24] then
    if init then
      self:ReqConfig()
    end
    return
  end
  self.config_parse = config_parse[24]
  self.config_stage = self.config_parse.stage
  self.config_rank = self.config_parse.rank
  self.config_badge = self.config_parse.badge_level
  self:configShopSet(self.config_parse.store)
  self:replaceSubscribleTitleByMutilLang(self.config_parse.appointList)
  if self:isEnd() then
    return
  end
  self:SetActivityIcon()
  self:OpenSlapFace()
  self:setDailyFirstEnter()
end

function ActivityDouluoManager:SetActivityIcon()
  if self:isEnd() then
    return
  end
  local subscribe_state = self:overseaInTimeRange(self.config_parse.ready_rewards.startTime, self.config_parse.ready_rewards.endTime)
  local activity_state1 = self:overseaInTimeRange(self.config_stage[1].startTime, self.config_stage[1].endTime)
  local activity_state2 = self:overseaInTimeRange(self.config_stage[2].startTime, self.config_stage[2].endTime)
  local activity_state3 = self:overseaInTimeRange(self.config_stage[3].startTime, self.config_stage[3].endTime)
  if getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex") then
    if subscribe_state == 1 then
      getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetTexture("ui/mobile/effect/douluo_subscribe.png")
    elseif activity_state3 == 1 then
      getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetTexture("ui/mobile/effect/douluo_enter3.png")
    elseif activity_state2 == 1 then
      getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetTexture("ui/mobile/effect/douluo_enter2.png")
    else
      getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetTexture("ui/mobile/effect/douluo_enter2.png")
    end
    getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetUVAnimation(90, true)
  end
end

function ActivityDouluoManager:configShopSet(store)
  self.configShop = store
  self.configDressList = {}
  self.configFragmentList = {}
  self.configItemList = {}
  for key, value in ipairs(store.goods) do
    value.shopId = key
    if value.type == 1 then
      table.insert(self.configDressList, value)
    elseif value.type == 2 then
      table.insert(self.configFragmentList, value)
    elseif value.type == 3 then
      table.insert(self.configItemList, value)
    end
  end
end

function ActivityDouluoManager:ReqConfig(callback)
  threadpool:work(function()
    ShowLoadLoopFrame(true, "ActivityDouluoManager:ReqConfig", 15)
    GetInst("ActivityDouluoService"):ReqMissionLuaConfig(function(ret)
      self:ResConfig(ret, callback)
    end)
  end)
end

function ActivityDouluoManager:ResConfig(ret, callback)
  if ret and type(ret) == "table" then
    self.config = ret
    local config_parse = {}
    for k, v in pairs(self.config) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    self:InitMissionConfg(config_parse)
    if callback then
      callback()
    end
    ShowLoadLoopFrame(false)
  else
    ShowLoadLoopFrame(false)
    print("\230\150\151\231\189\151\230\180\187\229\138\168\233\133\141\231\189\174\232\191\148\229\155\158\230\149\176\230\141\174\228\184\186\231\169\186")
  end
end

function ActivityDouluoManager:getConfig()
  return self.config_parse
end

function ActivityDouluoManager:GetCurrencyItemId()
  return 16007
end

function ActivityDouluoManager:GetAppointList()
  if self.config_parse then
    return self.config_parse.appointList
  end
end

function ActivityDouluoManager:GetPlayUrl()
  if self.config_parse then
    local key = "url_" .. get_game_lang() or 0
    local url = self.config_parse.ready_rewards[key] and self.config_parse.ready_rewards[key] or self.config_parse.ready_rewards.url
    return url
  end
end

function ActivityDouluoManager:GetRaiderVideoUrl()
  if self.config_parse then
    local key = "url_" .. get_game_lang() or 0
    local url = self.config_parse.raiders_config[key] and self.config_parse.raiders_config[key] or self.config_parse.raiders_config.url
    return url
  end
end

function ActivityDouluoManager:OpenMainUI(p)
  local param = p or {}
  self:ReqConfig(function()
    if self:isEnd() then
      return
    end
    local conditionConfig = {}
    conditionConfig.langs = self.config_parse.langs
    conditionConfig.countrys = self.config_parse.countrys
    conditionConfig.version_min = self.config_parse.versionMin
    conditionConfig.apiids = self.config_parse.appid
    if not check_apiid_ver_conditions(conditionConfig) then
      ShowGameTips(GetS(50374))
      return
    end
    local activity_state = self:overseaInTimeRange(self.config_parse.ready_rewards.startTime, self.config_parse.ready_rewards.endTime)
    if activity_state == 1 then
      self:OpenSubscribeUI()
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/activity_douluo_comtitle"
      })
      GetInst("MiniUIManager"):OpenUI("activity_douluo_main", "miniui/miniworld/activity_douluo_main", "activity_douluo_mainAutoGen", param)
    end
  end)
  self:calculateRefreshTime()
end

function ActivityDouluoManager:OpenSubscribeUI(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_subscribe", "miniui/miniworld/activity_douluo_subscribe", "activity_douluo_subscribeAutoGen", param)
end

function ActivityDouluoManager:OpenHelpUI(param)
  GetInst("MiniUIManager"):OpenUI("activity_douluo_help", "miniui/miniworld/activity_douluo_main", "activity_douluo_helpAutoGen", param)
end

function ActivityDouluoManager:OpenBindPhoneUI(param)
  GetInst("MiniUIManager"):OpenUI("activity_douluo_bind", "miniui/miniworld/activity_douluo_main", "activity_douluo_bindAutoGen", param)
end

function ActivityDouluoManager:OpenGetUI(itemId, itemNum, callback, pick_type)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_get", "miniui/miniworld/activity_douluo_main", "activity_douluo_getAutoGen", {
    itemId = itemId,
    itemNum = itemNum,
    callback = callback,
    pick_type = pick_type
  })
end

function ActivityDouluoManager:OpenTogetherUI(isFull)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_together", "miniui/miniworld/activity_douluo_main", "activity_douluo_togetherAutoGen", {isFull = isFull})
end

function ActivityDouluoManager:OpenTicketPage()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_juexingmovie_homepage",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("main_juexingmovie_tickt", "miniui/miniworld/activity_juexingmovie_homepage", "main_juexingmovie_ticktAutoGen", {
    fullScreen = {
      Type = "HasBlankSpace"
    }
  })
end

function ActivityDouluoManager:OpenShop()
  self:loadNeedShopGainRes()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_shop", "miniui/miniworld/activity_douluo_shop", "activity_douluo_shopAutoGen")
end

function ActivityDouluoManager:OpenRank()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_rank",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_ranking", "miniui/miniworld/activity_douluo_rank", "activity_douluo_rankingAutoGen")
end

function ActivityDouluoManager:OpenMainAndRank(p)
  local param = p or {}
  self:ReqConfig(function()
    if self:isEnd() then
      return
    end
    local activity_state = self:overseaInTimeRange(self.config_parse.ready_rewards.startTime, self.config_parse.ready_rewards.endTime)
    if activity_state == 1 then
      self:OpenSubscribeUI()
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/activity_douluo_comtitle"
      })
      GetInst("MiniUIManager"):OpenUI("activity_douluo_main", "miniui/miniworld/activity_douluo_main", "activity_douluo_mainAutoGen", param)
    end
    GetInst("MiniUIManager"):OpenUI("activity_douluo_ranking", "miniui/miniworld/activity_douluo_rank", "activity_douluo_rankingAutoGen")
  end)
end

function ActivityDouluoManager:OpenTeam()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_team",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_team", "miniui/miniworld/activity_douluo_team", "activity_douluo_teamAutoGen")
end

function ActivityDouluoManager:OpenVideo(stage, inType)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_video", "miniui/miniworld/activity_douluo_video", "activity_douluo_videoAutoGen", {stage = stage, inType = inType})
end

function ActivityDouluoManager:OpenStage1()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_stage1", "miniui/miniworld/activity_douluo_stage1", "activity_douluo_stage1AutoGen")
  local hadPlay = getkv("douluo_stage1_video")
  if not hadPlay then
    setkv("douluo_stage1_video", true)
  end
end

function ActivityDouluoManager:OpenStage2()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_stage2", "miniui/miniworld/activity_douluo_stage2", "activity_douluo_stage2AutoGen")
  local hadPlay = getkv("douluo_stage2_video")
  if not hadPlay then
    setkv("douluo_stage2_video", true)
  end
end

function ActivityDouluoManager:OpenStage3()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_douluo_main",
    "miniui/miniworld/activity_douluo_stage2",
    "miniui/miniworld/activity_douluo_comtitle"
  })
  GetInst("MiniUIManager"):OpenUI("activity_douluo_stage3", "miniui/miniworld/activity_douluo_stage3", "activity_douluo_stage3AutoGen")
  local hadPlay = getkv("douluo_stage3_video")
  if not hadPlay then
    setkv("douluo_stage3_video", true)
  end
end

function ActivityDouluoManager:OpenSlapFace()
end

function ActivityDouluoManager:isEnd()
  if self.config_parse then
    local activity_state = self:overseaInTimeRange(self.config_parse.startTime, self.config_parse.endTime)
    if activity_state == 1 then
      return false
    end
  end
  return true
end

function ActivityDouluoManager:replaceSubscribleTitleByMutilLang(list)
  if not list then
    return
  end
  for _, item in pairs(list) do
    item.title = GetS(55081)
    item.note = GetS(55078)
  end
end

function ActivityDouluoManager:overseaInTimeRange(startTime, endTime)
  startTime = startTime and uu.get_time_stamp(startTime)
  endTime = endTime and uu.get_time_stamp(endTime)
  local currentTime = getServerNow()
  if startTime <= currentTime and endTime >= currentTime then
    return 1
  elseif endTime < currentTime then
    return 2
  else
    return 0
  end
end

function ActivityDouluoManager:overseaInTimeRange(startTime, endTime)
  startTime = startTime and uu.get_time_stamp(startTime)
  endTime = endTime and uu.get_time_stamp(endTime)
  local currentTime = getServerNow()
  if startTime <= currentTime and endTime >= currentTime then
    return 1
  elseif endTime < currentTime then
    return 2
  else
    return 0
  end
end

function ActivityDouluoManager:calculateRefreshTime()
  local currentTime1 = getServerNow()
  local utcdate = os.date("!*t", currentTime1)
  local utcRefreshTime = os.time({
    year = utcdate.year,
    month = utcdate.month,
    day = utcdate.day + 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  local localRefreshDate = os.date("%m-%d:%H:%M", utcRefreshTime + GameZoneCsv:getTimeZone(get_game_country()) * 60)
  return localRefreshDate
end

function ActivityDouluoManager:isDailyFirstEnter()
  local cacheKey = string.format("%s%s", "ActivityDouLuoDaLu", os.date("%Y-%m-%d", getServerNow()))
  return getkv(cacheKey) or 0
end

function ActivityDouluoManager:setDailyFirstEnter()
  local cacheKey = string.format("%s%s", "ActivityDouLuoDaLu", os.date("%Y-%m-%d", getServerNow()))
  return setkv(cacheKey, 1)
end

local IsShopLuaLoaded = false

function ActivityDouluoManager:loadNeedShopGainRes()
  local tbShopLuas = {
    "ui/mobile/mvc/shop/shopGain/ShopGainModel.lua",
    "ui/mobile/mvc/shop/shopGain/ShopGainView.lua",
    "ui/mobile/mvc/shop/shopGain/ShopGainCtrl.lua"
  }
  if not IsShopLuaLoaded then
    pcall(gFunc_LogTimeStamp, "ActivityDouLuoManager loadNeedShopGainRes start")
    for i, luapath in ipairs(tbShopLuas) do
      g_LuaPreLoadMgr:LoadALuaFile(luapath)
    end
    IsShopLuaLoaded = true
    pcall(gFunc_LogTimeStamp, "ActivityDouLuoManager loadNeedShopGainRes end")
  end
end

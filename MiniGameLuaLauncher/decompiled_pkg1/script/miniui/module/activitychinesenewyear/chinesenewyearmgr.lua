local chinesenewyearMgr = Class("chinesenewyearMgr")
local instance, configYearbeast, configTangyear, configMlbxtr, configShangyuan, configMoneyGod, configMarket, configDressList, configFragmentList, configItemList
local control = 0
local apiid = "999999"
local versionMin = "0.0.0"
local startTime, endTime

function chinesenewyearMgr:GetInst()
  if instance == nil then
    instance = ClassList.chinesenewyearMgr.instance()
  end
  return instance
end

function chinesenewyearMgr:Init()
  SandboxLua.eventDispatcher:CreateEvent(nil, "ITEM_ADD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ITEM_ADD", function(context)
    local param = context:GetParamData()
    local mapId = tostring(CurWorld:getOWID())
    local configMapId = tostring(GetInst("chinesenewyearMgr").configTangyear.mapId)
    if GetInst("chinesenewyearMgr").configTangyear and tostring(param.itemId) == GetInst("chinesenewyearMgr").configTangyear.giftId and mapId == configMapId then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("main_tangyear")
      if ctrl then
        ctrl:reportTask3()
      else
        GetInst("chinesenewyearMgr"):reqMission(2, 1, {event = 31, value = 1}, nil)
      end
    end
    configMapId = tostring(GetInst("chinesenewyearMgr").configShangyuan.mapId)
    local giftId = GetInst("chinesenewyearMgr").configShangyuan.giftId
    if GetInst("chinesenewyearMgr").configShangyuan and tostring(param.itemId) == giftId and mapId == configMapId then
      GetInst("TangDynastyDataManager"):ReqLanternEvent(nil, {event = 30, value = 12935})
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    self:GameBackToUI()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    self:OnEnterWorld()
  end)
end

function chinesenewyearMgr:GameBackToUI()
  if GetInst("chinesenewyearMgr").backUI_ID then
    global_jump_ui(GetInst("chinesenewyearMgr").backUI_ID)
    GetInst("chinesenewyearMgr").backUI_ID = nil
  end
end

function chinesenewyearMgr:SetBackUI(UI_ID)
  GetInst("chinesenewyearMgr").backUI_ID = UI_ID
end

function chinesenewyearMgr:OnEnterWorld()
  GetInst("MiniUIManager"):CloseUI("main_shangyuan_festivalAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_khbycsAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_tangyearAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_yearbeastAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_hbjsAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_mlbxtrAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_mapAutoGen")
end

function chinesenewyearMgr:configMarketSet(store)
  self.configMarket = store
  self.configDressList = {}
  self.configFragmentList = {}
  self.configItemList = {}
  self.configMonsterId = store.monsterId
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

function chinesenewyearMgr:openYearbeastUI(param)
  if not self.configTangyear then
    ShowGameTips(GetS(102091))
    GetInst("UserTaskDataManager"):ReqConfig()
  elseif self:getActivityTimeState(self.configTangyear.startTime, self.configTangyear.endTime) ~= 1 then
    ShowGameTips(GetS(102025))
  else
    standReportEvent("9806", "CARNIVAL_MAINPAGE", "LionPage", "click")
    GetInst("MiniUIManager"):OpenUI("main_tangyear", "miniui/miniworld/activity_Water_Carnival", "main_tangyearAutoGen", param)
  end
end

function chinesenewyearMgr:openTangyearUI(param)
end

function chinesenewyearMgr:openMlbxtrUI(param)
  if not self.configMlbxtr then
    ShowGameTips(GetS(102091))
    GetInst("UserTaskDataManager"):ReqConfig()
  elseif self:getActivityTimeState(self.configMlbxtr.startTime, self.configMlbxtr.endTime) ~= 1 then
    ShowGameTips(GetS(102025))
  else
    standReportEvent("9806", "CARNIVAL_MAINPAGE", "WaterCarnivalPage", "click")
    GetInst("TangDynastyService"):OpenUI("main_Carnival_01", param)
  end
end

function chinesenewyearMgr:openShangyuanUI(param)
  if not self.configShangyuan then
    ShowGameTips(GetS(102091))
    GetInst("UserTaskDataManager"):ReqConfig()
  elseif self:getActivityTimeState(self.configShangyuan.startTime, self.configShangyuan.endTime) ~= 1 then
    ShowGameTips(GetS(102025))
  else
    GetInst("TangDynastyDataManager"):ReqLanternStatus(function(ret)
      print("yaoxinqun------------ReqLanternStatus", ret)
      if ret and ret.ret == 0 then
        standReportEvent("9806", "CARNIVAL_MAINPAGE", "SniperGodPage", "click")
        GetInst("MiniUIManager"):OpenUI("main_shangyuan_festival", "miniui/miniworld/activity_Water_Carnival", "main_shangyuan_festivalAutoGen")
      end
    end)
  end
end

function chinesenewyearMgr:checkMoneyGodIsOpen()
  if not self.configMoneyGod then
    return false
  end
  if self:getActivityTimeState(self.configMoneyGod.startTime, self.configMoneyGod.endTime) ~= 1 then
    return false
  else
    return true
  end
end

function chinesenewyearMgr:openMoneyGodUI(param)
end

function chinesenewyearMgr:openMarketUI(param)
  if not self.configMarket then
    ShowGameTips(GetS(102091))
    GetInst("UserTaskDataManager"):ReqConfig()
  elseif self:getActivityTimeState(self.configMarket.startTime, self.configMarket.endTime) ~= 1 then
    ShowGameTips(GetS(102025))
  else
    standReportEvent("9806", "CARNIVAL_MAINPAGE", "GiftBarzaarPage", "click")
    GetInst("MiniUIManager"):OpenUI("main_GiftFair", "miniui/miniworld/activity_Water_Carnival", "main_hbjsAutoGen", param)
  end
end

function chinesenewyearMgr:openMainMapUI(param)
  if not self.startTime then
    ShowGameTips(GetS(102091))
    GetInst("UserTaskDataManager"):ReqConfig()
  elseif self:getActivityTimeState(self.startTime, self.endTime) ~= 1 then
    ShowGameTips(GetS(102025))
  else
    GetInst("MiniUIManager"):OpenUI("main_map", "miniui/miniworld/activity_Water_Carnival_map", "main_mapAutoGen", param)
  end
end

function chinesenewyearMgr:openHelpUI(param)
  GetInst("MiniUIManager"):OpenUI("main_popup_help", "miniui/miniworld/activity_Water_Carnival", "main_popup_helpAutoGen", param)
end

function chinesenewyearMgr:getActivityTimeState(startStr, endStr)
  local function split(str, reps)
    local resultStrList = {}
    
    string.gsub(str, "[^" .. reps .. "]+", function(w)
      table.insert(resultStrList, w)
    end)
    return resultStrList
  end
  
  local startT = split(startStr, " ")
  local endT = split(endStr, " ")
  local startYMD = split(startT[1], "-")
  local endYMD = split(endT[1], "-")
  local startHMS = split(startT[2], ":")
  local endHMS = split(endT[2], ":")
  local startTime = os.time({
    year = startYMD[1],
    month = startYMD[2],
    day = startYMD[3],
    hour = startHMS[1],
    min = startHMS[2],
    sec = startHMS[3]
  })
  local endTime = os.time({
    year = endYMD[1],
    month = endYMD[2],
    day = endYMD[3],
    hour = endHMS[1],
    min = endHMS[2],
    sec = endHMS[3]
  })
  local now = getServerTime()
  if startTime <= now and endTime >= now then
    return 1
  elseif endTime < now then
    return 2
  else
    return 0
  end
end

function chinesenewyearMgr:reqMission(act_type, mission_type, param, call_back)
  local s1 = http_getS1()
  local act = ""
  if act_type == 1 then
    act = "share_mission_status"
  elseif act_type == 2 then
    act = "share_mission_event"
  elseif act_type == 3 then
    act = "share_mission_getaward"
  elseif act_type == 4 then
    act = "share_mission_exchange"
  elseif act_type == 5 then
    act = "share_exchange_status"
  end
  local mission = ""
  if mission_type == 1 then
    mission = "tang_year"
  elseif mission_type == 2 then
    mission = "year_beast"
  elseif mission_type == 3 then
    mission = "tang_people"
  elseif mission_type == 4 then
    mission = "share_activity"
  elseif mission_type == 5 then
    mission = "red_packet"
  end
  local url = string.format("%sminiw/mission?act=%s&mission_type=%s&%s&lang=%s&timezone=%s&uin=%s&ver=%s", g_http_root, act, mission, s1, get_game_lang(), GameZoneCsv:getTimeZone(get_game_country()), AccountManager:getUin(), GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil")
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. tostring(value)
    end
  end
  ns_http.func.rpc_string_raw_ex(url, call_back, nil, nil, true)
end

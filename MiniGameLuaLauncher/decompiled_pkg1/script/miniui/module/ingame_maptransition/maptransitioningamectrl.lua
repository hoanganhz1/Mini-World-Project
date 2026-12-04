local MapTransitionInGameCtrl = Class("MapTransitionInGameCtrl", ClassList.UIBaseCtrl)

function MapTransitionInGameCtrl:Create(param)
  return ClassList.MapTransitionInGameCtrl.new(param)
end

function MapTransitionInGameCtrl:Init(param)
  self.define.worldType = {
    [0] = "survival",
    [1] = "creation",
    [4] = "editmode",
    [5] = "playmode"
  }
  self.define.tagUrl = {
    "ui://w6oja461jcc3a",
    "ui://w6oja461jcc3b",
    "ui://w6oja461submc"
  }
  self.define.guideTime = 6
  self.define.isClickMainBtn = false
  self.define.bClicked = false
  self.define.clickTime = 0
end

function MapTransitionInGameCtrl:Start()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view:InitMainBtnGrapRect()
end

function MapTransitionInGameCtrl:Refresh()
  if not self:IsShowTransitionBtn() then
    if GetInst("MiniUIManager"):IsShown("MapTransitionInGame") then
      GetInst("MiniUIManager"):CloseUI("MapTransitionInGameAutoGen")
    end
    return
  end
  self.view.widgets.transitionBtn:setVisible(true)
  self.define.guideTime = 6
  self:UpdateGuide()
  self.model:UpdateMaplist()
  self.view:UpdateTitle()
  local config = self.model:GetConfig()
  local tagurl = self.define.tagUrl[config.tag]
  self.view:UpdateMainBtnPicture(tagurl)
  self.view.widgets.tips:setVisible(false)
  if not IsUIFrameShown("LoadingFrame") then
    self.model:SetIsTransition(false)
  end
  self:UpdateMapList()
  standReportEvent(1003, "MAP_QUICK_SWITCH", "panel_button", "view")
end

function MapTransitionInGameCtrl:Reset()
end

function MapTransitionInGameCtrl:MainBtn_OnClick()
  if not getkv("MapSwitchGuide") then
    self.view.widgets.guide:setVisible(false)
    GetInst("MiniUIScheduler"):unreg(self.mSchedulerCheckMove)
    self.mSchedulerCheckMove = nil
    setkv("MapSwitchGuide", 1)
    return
  end
  if not getkv("SwitchMap") then
    self.view.widgets.tips:setVisible(true)
    standReportEvent(1003, "MAP_QUICK_SWITCH", "popup", "view")
    return
  end
  if not self.define.bClicked then
    self.define.bClicked = true
    clickTime = os.time()
  elseif os.time() - clickTime > 3 then
    self.define.bClicked = false
  else
    ShowGameTips(GetS(50280))
    return
  end
  if self.model:GetIsTransition() then
    ShowGameTips(GetS(50280))
    return
  end
  if self.define.IsSearchMap then
    ShowGameTips(GetS(50280))
    return
  end
  standReportEvent(1003, "MAP_QUICK_SWITCH", "panel_button", "click")
  self:TransitionMap()
end

function MapTransitionInGameCtrl:TransitionMap(obj, context)
  if not getkv("SwitchMap") then
    setkv("SwitchMap", 1)
    self.view.widgets.tips:setVisible(false)
    standReportEvent(1003, "MAP_QUICK_SWITCH", "popup", "click")
    self.define.isPlaybtnClick = true
  end
  if not ifNetworkStateOK() then
    ShowGameTips(GetS(282))
    return
  end
  local config = self.model:GetConfig()
  local maplist = self.model:GetMapList()
  if #maplist <= 0 then
    ShowGameTips(GetS(50280))
    return
  end
  local random = math.random(1, #maplist)
  local worldid = maplist[random]
  if config.mappool == 2 then
    worldid = worldid.map_type
  end
  self.define.IsSearchMap = true
  
  local function callback(map)
    self.define.IsSearchMap = false
    if map and map[1] then
      local version = GetClientInfo():GetClientVersion()
      local mapVersion = GetClientInfo():clientVersionFromStr(map[1].client_ver)
      if version > mapVersion then
        self.define.secletMapID = worldid
        EnterMainMenuInfo.TransitionMap = true
        EnterMainMenuInfo.TransitionWorldID = worldid
        self.model:SetIsTransition(true)
        if IsRoomOwner() then
          AccountManager:sendToClientKickInfo(2)
        end
        GoToMainMenu()
      else
        ShowGameTips(GetS(4028), 3)
      end
    end
  end
  
  ReqMapInfo({worldid}, callback)
end

function MapTransitionInGameCtrl:UpdateMapList()
  local interval = 3
  local repeatTimes = 5
  local scheduler
  
  local function callback()
    local mapList = self.model:GetMapList()
    if 0 < #mapList then
      GetInst("MiniUIScheduler"):unreg(scheduler)
    else
      self.model:UpdateMaplist()
    end
  end
  
  scheduler = GetInst("MiniUIScheduler"):regGloabel(callback, interval, repeatTimes, nil, false)
end

function MapTransitionInGameCtrl:CloseBtn_OnClick()
  self.view.widgets.tips:setVisible(false)
end

function MapTransitionInGameCtrl:UpdateGuide()
  if getkv("MapSwitchGuide") then
    return
  end
  local interval = 1
  local repeatTimes = 7
  
  local function callback()
    self.define.guideTime = self.define.guideTime - 1
    if self.define.guideTime >= 1 then
      self.view:UpdateGuide(self.define.guideTime)
    else
      self.view.widgets.guide:setVisible(false)
      setkv("MapSwitchGuide", 1)
      GetInst("MiniUIScheduler"):unreg(self.mSchedulerCheckMove)
      self.mSchedulerCheckMove = nil
    end
  end
  
  self.mSchedulerCheckMove = GetInst("MiniUIScheduler"):regGloabel(callback, interval, repeatTimes, nil, false)
end

function MapTransitionInGameCtrl:IsShowTransitionBtn()
  local config = self.model:GetConfig()
  if not next(config) then
    return false
  end
  if not check_apiid_ver_conditions(config) then
    return false
  end
  if config.confirm then
    local countData = getkv("TransitionTips")
    if countData then
      if countData.time then
        local nowtime = getServerTime()
        if nowtime / 86400 > countData.time / 86400 then
          countData.number = 0
        else
          countData.number = countData.number + 1
        end
      else
        countData.number = 0
      end
      if tonumber(countData.number) > config.confirm then
        return false
      end
    else
      countData = {}
      countData.time = getServerTime()
      countData.number = 1
      setkv("TransitionTips", countData)
    end
  end
  if CurWorld then
    local owid = CurWorld:getOWID()
    local mapType
    if mapservice.mapInfoCache[owid] then
      local map = mapservice.mapInfoCache[owid]
      mapType = self.define.worldType[map.worldtype]
    elseif AccountManager:findWorldDesc(owid) then
      local worldinfo = AccountManager:findWorldDesc(owid)
      mapType = self.define.worldType[worldinfo.worldtype]
    end
    if mapType and config[mapType] == 0 then
      return false
    end
  end
  if config.register_day and AccountManager.get_account_create_time then
    local createTime = AccountManager:get_account_create_time()
    local register_day = "," .. config.register_day .. ","
    local minDays = tonumber(string.sub(register_day, 3, 3))
    local maxDays = tonumber(string.sub(register_day, -3, -3))
    local createDay = (getServerNow() - createTime) / 86400
    if minDays > createDay or maxDays < createDay then
      return false
    end
  end
  return true
end

function MapTransitionInGameCtrl:MultiplayerReport(event, reportmsg)
  if not self.model:GetIsTransition() then
    return
  end
  if self.define.isPlaybtnClick then
    standReportEvent(1003, "MAP_QUICK_SWITCH", "popup", event, reportmsg)
  else
    standReportEvent(1003, "MAP_QUICK_SWITCH", "panel_button", event, reportmsg)
  end
  self.define.isPlaybtnClick = false
end

function MapTransitionInGameCtrl:GetIsTransition()
  return self.model:GetIsTransition()
end

function MapTransitionInGameCtrl:SetIsTransition(value)
  self.model:SetIsTransition(value)
end

function MapTransitionInGameCtrl:GetIsPlaybthClick()
  return self.define.isPlaybtnClick
end

local OverseaGuideMgr = Class("OverseaGuideMgr")
local instance

function OverseaGuideMgr:GetInst()
  if not _G.OverseaGuideMgr or not instance then
    instance = ClassList.OverseaGuideMgr.instance()
    _G.OverseaGuideMgr = instance
    instance:Init()
  end
  return _G.OverseaGuideMgr
end

function OverseaGuideMgr:Init()
  self.scene_id = "420"
  self.card_id = "MINI_NEW_GUIDE_MODE"
  self.comp_id = "Checkpoint"
  self.event_id = "active"
  self.map_id = 9999902
  self.guide_state = false
  self.cur_step = 0
  self.cur_time = 0
  self.last_time = 0
  self.guide_over = false
  self.report_type = 0
end

function OverseaGuideMgr:SetReportType(reporttype)
  self.report_type = reporttype
end

function OverseaGuideMgr:GetReportType()
  return self.report_type
end

function OverseaGuideMgr:ResetGuideOver()
  self.guide_over = false
end

function GetOverseaGuideMapId()
  local inst = GetInst("OverseaGuideMgr")
  return inst.map_id
end

function OverseaGuideMgr:CheckGuideState()
  self:SetGuideState(self:GetConfigIsOpen())
end

function OverseaGuideMgr:CheckGuideMapProgress()
  if not self:CheckHaveGuideMap() then
    self:RemoveGuideMapProgress()
  end
end

function OverseaGuideMgr:SetGuideState(state)
  self.guide_state = state
end

function OverseaGuideMgr:GetGuideState()
  if IsStandAloneMode() then
    local history = AccountManager:load_from_file("history")
    if history and next(history) then
      return self.guide_state
    else
      return false
    end
  else
    return self.guide_state
  end
end

function OverseaGuideMgr:IsGuideOver()
  return self.guide_over
end

function OverseaGuideMgr:GetVersionOpen()
  if IsStandAloneMode() then
    local history = AccountManager:load_from_file("history")
    if history and next(history) then
      return true
    else
      return false
    end
  end
  return ABTestMgr.IsABHitExpAccount("work_novice_survival_tutorial")
end

function OverseaGuideMgr:ABTestCallBack(abTest)
  if abTest then
    local needGuide = false
    if ns_version and ns_version.survivaltutorial_config then
      local data = ns_version.survivaltutorial_config
      if data.control == 0 then
        needGuide = false
      else
        needGuide = check_apiid_ver_conditions(data)
      end
    end
    return needGuide
  else
    return false
  end
end

function OverseaGuideMgr:GetConfigIsOpen()
  if self.guide_over then
    return false
  end
  local needGuide = self:GetVersionOpen()
  if needGuide then
    local uin = AccountManager:getUin()
    local keyName = "GuideMap_" .. tostring(uin)
    needGuide = getkv(keyName) == 1
  end
  return needGuide
end

function OverseaGuideMgr:ReportKeyEvent(param)
  standReportEvent(self.scene_id, self.card_id, self.comp_id, self.event_id, param)
end

function OverseaGuideMgr:ClearLastTime()
  self.last_time = 0
end

LuaGameEventTb.addListener("checkpoint", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  self.cur_step = data.step
  local curtime = os.time()
  if self.last_time == 0 then
    self.last_time = curtime
  else
    self.last_time = self.cur_time
  end
  self.cur_time = curtime
  local param = {}
  param.cid = tostring(self.map_id)
  param.game_session_id = get_game_session_id()
  param.standby1 = self.cur_step
  param.standby2 = self.cur_time - self.last_time
  self:ReportKeyEvent(param)
end)
LuaGameEventTb.addListener("newworld", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  self:CreateNewWorld()
end)
LuaGameEventTb.addListener("skipguide", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  self:ReportCurStepData("Skip_guide", 2)
  self:CreateNewWorld()
end)
LuaGameEventTb.addListener("resetlocation", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  self:ReportCurStepData("Reset_location", 1)
end)

function OverseaGuideMgr:ReportCurStepData(eventcode, paramcount)
  local step = self.cur_step
  self.last_time = self.cur_time
  if self.last_time == 0 then
    self.last_time = curtime
  else
    self.last_time = self.cur_time
  end
  self.cur_time = os.time()
  local param = {}
  param.cid = tostring(self.map_id)
  param.game_session_id = get_game_session_id()
  param.standby1 = step
  if 2 <= paramcount then
    param.standby2 = self.cur_time - self.last_time
  end
  standReportEvent(self.scene_id, self.card_id, eventcode, self.event_id, param)
end

function OverseaGuideMgr:EnterGuideWorld(callback, userdata, notRemoveProgress)
  getglobal("CreateWorldFrame"):Hide()
  local uin = AccountManager:getUin()
  local ishave = self:CheckHaveGuideMap()
  if self:GetGuideState() and not ishave then
    local name = GetS(55282)
    AccountManager:createWorldByDocument(8, self.map_id, uin, name)
    local guide_condition = GetInst("GuideCondition")
    local guide_config = GetInst("GuideConfig")
    if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
      guide_condition:SetCreateSurvivalTimes()
    end
  end
  if not notRemoveProgress and ishave then
    self:RemoveGuideMapProgress()
  end
  self.guide_state = false
  self.cur_time = 0
  if not ClientCurGame or ClientCurGame:isInGame() then
    GetClientInfo():gotoGame("none")
  end
  getglobal("GuideTipsFrame"):Hide()
  HideLobby()
  if getglobal("LoginScreenFrame"):IsShown() then
    getglobal("LoginScreenFrame"):Hide()
  end
  if AccountManager:requestEnterWorld(uin) then
    if callback then
      callback(true, userdata)
    end
    ShowLoadingFrame()
  end
end

function OverseaGuideMgr:DeleteGuideWorld()
  local uin = AccountManager:getUin()
  local worldInfo = AccountManager:findWorldDesc(uin)
  if worldInfo == nil then
    return
  end
  GetInst("UploadMapMgr"):CancelUploadMap(uin)
  local isSuccess = AccountManager:requestDeleteWorld(uin)
  if isSuccess then
    self:RemoveGuideMapProgress()
  end
end

function OverseaGuideMgr:CheckHaveGuideMap()
  local uin = AccountManager:getUin()
  local worldInfo = AccountManager:findWorldDesc(uin)
  if worldInfo == nil then
    return false
  else
    return true
  end
end

function OverseaGuideMgr:CreateNewWorld()
  GetClientInfo():gotoGame("none")
  self.guide_over = true
  self:DeleteGuideWorld()
  GoToMainMenu()
  CreateWorldFrameReset(nil, nil, true)
  GuideEnterAdvMap({type = 1})
  self:RemoveGuideMapProgress()
  getglobal("GuideTargetFrame"):Hide()
  showSlot = false
end

function OverseaGuideMgr:RemoveGuideMapProgress()
  if ArchiveMgr then
    local uin = AccountManager:getUin()
    ArchiveMgr:removeArchDataInfoByOwid(uin)
  end
end

function IsGuideMap(mapid)
  local uin = AccountManager:getUin()
  if tonumber(mapid) == uin or tonumber(mapid) == GetOverseaGuideMapId() then
    return true
  else
    return false
  end
end

local showSlot = false
LuaGameEventTb.addListener("pointslot1", function(eventname, data)
  SetGuideArrowPointByParent("ToolShortcut1", 48, 48)
  showSlot = true
end)
LuaGameEventTb.addListener("hidepointslot1", function(eventname, data)
  getglobal("GuideTargetFrame"):Hide()
  showSlot = false
end)
LuaGameEventTb.addListener("clickbox", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  if self.cur_step >= 9 then
    return
  end
  
  local function closeCall()
    local boxframe = getglobal("StorageBoxFrame")
    if boxframe:IsShown() then
      local num = ClientBackpack:getGridNum(STORAGE_START_INDEX)
      CurMainPlayer:moveItem(STORAGE_START_INDEX, MOUSE_PICKITEM_INDEX, num)
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, SHORTCUT_START_INDEX, num)
      getglobal("GuideTargetFrame"):Hide()
      boxframe:Hide()
      getglobal("StorageRightBox"):setEnableState(true)
      getglobal("StorageLeftBox"):setEnableState(true)
      getglobal("GuideTargetFrame"):Hide()
      getglobal("GuideMaskFrame"):Hide()
    end
  end
  
  local item = getglobal("StorageRightBoxStorageItem1")
  local realtop = item:GetRealTop()
  local realleft = item:GetRealLeft()
  local width = item:GetWidth()
  local height = item:GetHeight()
  local edge = UIFrameMgr:GetScreenEdge()
  if 0 < edge then
    edge = edge / UIFrameMgr:GetScreenScaleX()
  else
    edge = 0
  end
  getglobal("StorageRightBox"):setEnableState(false)
  getglobal("StorageLeftBox"):setEnableState(false)
  SetGuideArrowPointByParent("StorageRightBoxStorageItem1", 55, 55)
  SetGuideMaskByParent("StorageRightBoxStorageItem1", closeCall)
  AccountManager:setCurGuideStep(100)
end)
LuaGameEventTb.addListener("clickworkbench", function(eventname, data)
  local self = GetInst("OverseaGuideMgr")
  if self.cur_step >= 10 then
    return
  end
  local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
  if not ComposeMain or not ComposeMain.rootNode then
    return
  end
  if not ComposeMain.rootNode:isVisible() then
    return
  end
  GetInst("MiniUIScheduler"):regGloabel(function()
    local MiniUICraftMain = ComposeMain:getCurrentShowPageCode()
    if not MiniUICraftMain then
      return
    end
    getglobal("PlayMainFrameBackpack"):Disable()
    
    local function closeCall()
      local MiniUICraftMain = ComposeMain:getCurrentShowPageCode()
      if not MiniUICraftMain then
        return
      end
      MiniUICraftMain:onMakeBtnClick()
    end
    
    local makeBtn = MiniUICraftMain:GetMakeBtn()
    local rect = GetMiniUINodeToRootRect(makeBtn)
    local edge = UIFrameMgr:GetScreenEdge()
    if 0 < edge then
      edge = edge / UIFrameMgr:GetScreenScaleX()
    else
      edge = 0
    end
    local x = rect.x + rect.width / 2 - edge
    local y = rect.y + rect.height / 2
    SetGuideArrowPoint(x, y, 130, 55, "topleft")
    SetGuideMask(x, y, 130, 55, closeCall, "topleft")
    AccountManager:setCurGuideStep(100)
    threadpool:work(function()
      threadpool:wait(0.5)
      MiniUICraftMain:onTabClick(1)
      local gridIndex = MiniUICraftMain:getGridIndexByItemId(535)
      MiniUICraftMain:clickItemCallback(gridIndex)
    end)
  end, 0, 0, 0.1, false)
end)
LuaGameEventTb.addListener("getcord", function(eventname, data)
end)
LuaGameEventTb.addListener("getfence", function(eventname, data)
  getglobal("MItemTipsFrame"):Hide()
  GetInst("MiniUIManager"):HideUI("MiniUIComposeMain")
  getglobal("PlayMainFrameBackpack"):Enable()
  getglobal("GuideTargetFrame"):Hide()
  getglobal("GuideMaskFrame"):Hide()
end)
local showFinger = false
LuaGameEventTb.addListener("startmove", function(eventname, data)
  if GetClientInfo():isMobile() then
    ShowFinger2()
    showFinger = true
  end
end)
LuaGameEventTb.addListener("finishmove", function(eventname, data)
  if showFinger then
    CloseFinger2()
    showFinger = false
  end
end)
LuaGameEventTb.addListener("closebackpack", function(eventname, data)
  if showSlot then
    getglobal("GuideTargetFrame"):Show()
  end
end)

function OverseaGuideMgr:QuiteGuideMap()
  getglobal("PlayMainFrameBackpack"):Enable()
end

OverseaGuideMgr:GetInst()

local activity_revisitCtrl = Class("activity_revisitCtrl", ClassList.UIBaseCtrl)

function activity_revisitCtrl:Create(param)
  return ClassList.activity_revisitCtrl.new(param)
end

function activity_revisitCtrl:Init(param)
  self.super:Init(param)
  self.reVisitDay = param and param.day or 1
end

function activity_revisitCtrl:Start()
  print("activity_revisitCtrl:Start()")
  local param = self.model:GetIncomingParam()
  local standby = 0
  if param and param.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqian", "view", {standby1 = standby})
  self.super:Start()
  self.view:InitView()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view.widgets.langCtrl:setSelectedIndex(get_game_lang())
end

function activity_revisitCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(4)
end

function activity_revisitCtrl:Reset()
  self.super:Reset()
end

function activity_revisitCtrl:FGUIHandleEvent(eventName)
end

function activity_revisitCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1, UIEventType_Click, function(obj, context)
    if self.N1Click then
      self:N1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n30, UIEventType_Click, function(obj, context)
    if self.N30Click then
      self:N30Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n31, UIEventType_Click, function(obj, context)
    if self.N31Click then
      self:N31Click(obj, context)
    end
  end)
end

function activity_revisitCtrl:N1Click(obj, context)
  print("activity click revist")
  GetInst("MiniUIManager"):CloseUI("activity_revisitAutoGen")
end

function activity_revisitCtrl:N31Click(obj, context)
  ShowGameTips(GetS(41013))
  local param = self.model:GetIncomingParam()
  local standby = 0
  if param and param.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqiancheck", "view", {standby1 = standby, standby2 = 1})
end

function activity_revisitCtrl:N30Click(obj, context)
  local param = self.model:GetIncomingParam()
  local standby = 0
  if param and param.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqiancheck", "view", {standby1 = standby, standby2 = 0})
  self:ReqRevisit(self.reVisitDay, self:handler(self, self.ReVisitBack))
  self:StandByClickReceive(self.reVisitDay)
end

function activity_revisitCtrl:ReVisitBack(msg)
  local obj = safe_string2table(msg)
  activity_home_patService:onGetSignMsg(msg)
  if obj and obj.ret and obj.ret == 0 then
    GetInst("MiniUIManager"):OpenUI("activity_reward", "miniui/miniworld/daily_check_in", "activity_rewardAutoGen", obj)
    GetInst("MiniUIManager"):PopupUI("activity_rewardAutoGen")
    ShowGameTips(GetS(1000919))
  elseif obj and obj.msg then
    ShowGameTips(obj.msg)
  end
  GetInst("MiniUIManager"):CloseUI("activity_revisitAutoGen")
end

function activity_revisitCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_revisitCtrl:ReqRevisit(reVisitDay, call_back)
  activity_home_patService:SetSignIndex(reVisitDay)
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local reqParam = {
    week_day = reVisitDay,
    timezone = activity_home_patService:GetTimeZone(),
    act = "hw_daily_sign",
    signtime = activity_home_patDataMgr:getServerTime()
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    local msgTab = safe_string2table(msg)
    if call_back ~= nil then
      call_back(msg)
    end
    activity_home_patService:onGetSignMsg(msg)
    if msgTab and msgTab.ret == 0 and msgTab.msg then
      print("get add sign  msg.msg is", msgTab.msg)
    elseif msgTab.msg then
      print("msg error", msgTab.msg)
    end
  end)
end

function activity_revisitCtrl:StandByClickReceive(idx)
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local signList = activity_home_patDataMgr:GetSignInList()
  local rewardIdStr = ""
  local rewardNumStr = ""
  if not signList[idx]["1"] then
    rewardIdStr = signList[idx].showId
    rewardNumStr = signList[idx].showNum
  else
    local rewardIDTable = {}
    local rewardNumTable = {}
    for i = 1, 3 do
      table.insert(rewardIDTable, signList[idx][tostring(i)].id)
      table.insert(rewardNumTable, signList[idx][tostring(i)].num)
    end
    rewardIdStr = table.concat(rewardIDTable, ",")
    rewardNumStr = table.concat(rewardNumTable, ",")
  end
  local reportInfo = {
    act_id = 2,
    slot = idx,
    standby1 = rewardIdStr,
    standby2 = rewardNumStr,
    standby3 = 1
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "RewardConfirm", "click", reportInfo)
end

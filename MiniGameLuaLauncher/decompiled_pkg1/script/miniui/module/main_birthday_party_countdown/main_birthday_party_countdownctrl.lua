local main_birthday_party_countdownCtrl = Class("main_birthday_party_countdownCtrl", ClassList.UIBaseCtrl)

function main_birthday_party_countdownCtrl:Create(param)
  return ClassList.main_birthday_party_countdownCtrl.new(param)
end

function main_birthday_party_countdownCtrl:Init(param)
  self.super:Init(param)
end

function main_birthday_party_countdownCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_birthday_party_countdownCtrl:Refresh()
  self.super:Refresh()
  self.endTime = nil
  self:RefreshSubscribeBtn()
  if self.model:GetIncomingParam().from == "mobpush" then
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 1, standby2 = 2})
  elseif self.model:GetIncomingParam().from == "share" then
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 2})
  end
  self:ReportEvent("-", "view")
  self:ReportEvent("SetupButton", "view")
end

function main_birthday_party_countdownCtrl:Reset()
  self.super:Reset()
end

function main_birthday_party_countdownCtrl:FGUIHandleEvent(eventName)
end

function main_birthday_party_countdownCtrl:Btn_closeClick(eventName)
  GetInst("MiniUIManager"):CloseUI("main_birthday_party_countdownAutoGen")
end

function main_birthday_party_countdownCtrl:Btn_detailClick(eventName)
  local tips = self.view.widgets.tips
  if tips:isVisible() then
    tips:setVisible(false)
  else
    tips:setVisible(true)
  end
  self:ReportEvent("Question", "click")
end

function main_birthday_party_countdownCtrl:RefreshSubscribeBtn()
  local endTime = self.model:GetSubscribeEndTime()
  if endTime and 0 < endTime then
    local now = getServerTime()
    if endTime < now then
      self.model:SetSubscribeStatus(0)
    end
  end
  local controller = self.view.root:getController("c1")
  local status = self.model:GetSubscribeStatus()
  if status == 0 then
    controller:setSelectedIndex(0)
    self.view.widgets.btn_remind:setTouchable(true)
  elseif status == 1 then
    controller:setSelectedIndex(1)
    self.view.widgets.btn_remind:setTouchable(false)
  end
end

function main_birthday_party_countdownCtrl:Btn_remindClick(eventName)
  if not self.bRemindClick then
    local comp = self.view.root:getChild("mask")
    if comp then
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      end
      self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
        self.bRemindClick = false
      end, 1, -1, nil, false)
    end
  end
  if self.bRemindClick then
    ShowGameTipsWithoutFilter(GetS(1110109))
    return
  end
  self.bRemindClick = true
  if GetClientInfo():isAndroid() then
    if MINIW__CheckHasPermission and MINIW__CheckHasPermission(DevicePermission_Calendar) then
    else
      MessageBox(5, GetS(1110110), function(btn)
        if btn == "left" and MINIW__OpenSystemSetting and GetClientInfo():isAndroid() then
          MINIW__OpenSystemSetting()
        end
      end)
      return
    end
  elseif not GetClientInfo():isApple() or SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(DevicePermission_Calendar) then
  else
    MessageBox(5, GetS(1110110), function(btn)
      if btn == "left" and SdkManager.OpenSystemSetting and GetClientInfo():isApple() then
        SdkManager:OpenSystemSetting()
      end
    end)
    return
  end
  local data = BirthdayPartyMgr:GetPlayerData()
  if data then
    if not data.birthday_ts then
      print("birthday_ts is nil")
    end
    local startTime = data.birthday_ts
    local endTime = data.birthday_ts + 86399
    local t = {
      [1] = {
        startTime = os.date("%Y-%m-%d %H:%M", startTime),
        endTime = os.date("%Y-%m-%d %H:%M", endTime),
        title = GetS(1110106),
        notes = GetS(1110107)
      }
    }
    self.endTime = endTime
    if GetClientInfo():isPC() then
      ShowGameTipsWithoutFilter(GetS(1110108))
    elseif GetClientInfo():isAndroid() then
      threadpool:work(function()
        InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToMusicSubscribe"):setSignature("(Ljava/lang/String;I)V"):addString(JSON:encode(t)):addInt(4):build():invokeStatic()
      end)
    elseif GetClientInfo():isApple() and SdkManager.startToMusicSubscribe then
      SdkManager:startToMusicSubscribe(JSON:encode(t), 4)
    end
  end
end

function main_birthday_party_countdownCtrl:SubscribeCallBack(code)
  if code == 0 then
    ShowGameTipsWithoutFilter(GetS(102065))
    self:ReportEvent("SetupButton", "click", {standby1 = 0})
    return
  end
  if code == 1 then
    ShowGameTipsWithoutFilter(GetS(102064))
    self.model:SetSubscribeStatus(code)
    self.model:SetSubscribeEndTime(self.endTime)
    self:RefreshSubscribeBtn()
    self:ReportEvent("SetupButton", "click", {standby1 = 1})
  end
end

function main_birthday_party_countdownCtrl:ReportEvent(componentID, event_code, ext)
  standReportEvent("9801", "BIRTHDAY_COUNTDOWN", componentID, event_code, ext)
end

return main_birthday_party_countdownCtrl

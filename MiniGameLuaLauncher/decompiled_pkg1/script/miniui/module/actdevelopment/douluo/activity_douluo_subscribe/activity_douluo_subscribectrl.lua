local activity_douluo_subscribeCtrl = Class("activity_douluo_subscribeCtrl", ClassList.UIBaseCtrl)

function activity_douluo_subscribeCtrl:Create(param)
  return ClassList.activity_douluo_subscribeCtrl.new(param)
end

function activity_douluo_subscribeCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_douluo_subscribeCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_subscribeCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_subscribeCtrl:Refresh()
  self.super:Refresh()
  GetClientInfo():setMusicPause(true)
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg then
    self:ReqMainDatasCallback(mainMsg)
  else
    self.view.widgets.confirmBtn:setVisible(false)
    self.view.widgets.getAward:setVisible(false)
  end
  local module = AccountManager:getRoleModel()
  local param = {
    role_module = tostring(module) .. "_" .. skinId,
    role_name = AccountManager:getNickName()
  }
  GetInst("ActivityDouluoService"):ReqMainDatas(param, self:handler(self, self.ReqMainDatasCallback))
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local sm = string.sub(config_parse.stage[1].startTime, 6, 7)
  local sd = string.sub(config_parse.stage[1].startTime, 9, 10)
  self.view.widgets.activitytime:setText(string.format(GetS(103410), sm, sd))
  local itemId = config_parse.ready_rewards.rewards[1].id
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    self.view.widgets.tips:setText(string.format(GetS(103409), itemDef.Name .. "x" .. config_parse.ready_rewards.rewards[1].num))
  end
  self.view:ShowBodyView()
  standReportEvent("9814", "MINI_DOULUO_ORDERPAGE", "-", "view")
end

function activity_douluo_subscribeCtrl:Reset()
  self.super:Reset()
  self.view:RoleViewReset()
  GetClientInfo():setMusicPause(false)
end

function activity_douluo_subscribeCtrl:PlayVideo()
  local path = GetInst("ActivityDouluoManager"):GetPlayUrl()
  local objectid = 1000
  threadpool:delay(0.2, function()
    if GetInst("MiniUIManager"):IsShown("activity_douluo_subscribe") then
      VideoControlMgrLua:PlayInGLoader(self.view.widgets.loader_video, path, objectid)
    end
  end)
end

function activity_douluo_subscribeCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_subscribeCtrl:RefreshView(msg)
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_subscribe") then
    return
  end
  self.view.widgets.confirmBtn:setVisible(true)
  self.view.widgets.getAward:setVisible(true)
  self.view.widgets.tips:setVisible(true)
  local tpPopupController = self.view.root:getController("c1")
  if msg.is_booking == 0 then
    tpPopupController:setSelectedIndex(0)
  elseif msg.rewards_status[5] == 0 then
    standReportEvent("9814", "MINI_DOULUO_ORDERPAGE", "DrawButton", "view")
    tpPopupController:setSelectedIndex(1)
  else
    tpPopupController:setSelectedIndex(2)
    self.view.widgets.tips:setVisible(false)
  end
end

function activity_douluo_subscribeCtrl:ReqMainDatasCallback(msg)
  self.mMsg = msg
  self:RefreshView(msg)
end

function activity_douluo_subscribeCtrl:ReqBookingCallback(msg)
  self.mMsg = msg
  self:RefreshView(msg)
end

function activity_douluo_subscribeCtrl:ReqPickRewardsCallback(msg)
  local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local num = config_parse.ready_rewards.rewards[1].num
  local itemId = config_parse.ready_rewards.rewards[1].id
  GetInst("ActivityDouluoManager"):OpenGetUI(itemId, num)
  self.mMsg = msg
  self:RefreshView(msg)
end

function activity_douluo_subscribeCtrl:VideoPlayFinshCallBack(videoType)
end

function activity_douluo_subscribeCtrl:SubscribeCallBack(code)
  if code == 0 then
    ShowGameTipsWithoutFilter(GetS(102065))
  else
    ShowGameTipsWithoutFilter(GetS(102064))
    GetInst("ActivityDouluoService"):ReqBooking(self:handler(self, self.ReqBookingCallback))
  end
end

function activity_douluo_subscribeCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_subscribeAutoGen", true)
end

function activity_douluo_subscribeCtrl:GetPhonePermission()
  local calendar = 0
  if GetClientInfo():isAndroid() then
    if MINIW__CheckHasPermission and MINIW__CheckHasPermission(DevicePermission_Calendar) then
      calendar = 1
    else
      calendar = 0
    end
  elseif GetClientInfo():isApple() then
    if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(DevicePermission_Calendar) then
      calendar = 1
    else
      calendar = 0
    end
  end
  return calendar
end

function activity_douluo_subscribeCtrl:ConfirmBtnClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_ORDERPAGE", "OrderButton", "click")
  if not self.mMsg then
    return
  end
  local t = GetInst("ActivityDouluoManager"):GetAppointList()
  if GetClientInfo():isPC() then
    self:SubscribeCallBack(1)
    return
  end
  local calendar = self:GetPhonePermission()
  if calendar == 0 then
    if MINIW__RequestPermission and GetClientInfo():isAndroid() then
      MINIW__RequestPermission(DevicePermission_Calendar)
    elseif SdkManager.RequestPermission and GetClientInfo():isApple() then
      SdkManager:RequestPermission(DevicePermission_Calendar)
    end
    return
  end
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToMusicSubscribe"):setSignature("(Ljava/lang/String;I)V"):addString(JSON:encode(t)):addInt(5):build():invokeStatic()
    end)
  elseif GetClientInfo():isApple() then
    self:SubscribeCallBack(1)
    return
  end
end

function activity_douluo_subscribeCtrl:GetAwardClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_ORDERPAGE", "DrawButton", "click")
  if not self.mMsg then
    return
  end
  if self.mMsg.rewards_status[5] == 0 then
    local pick_type = 5
    GetInst("ActivityDouluoService"):ReqPickRewards(pick_type, self:handler(self, self.ReqPickRewardsCallback))
  end
end

function activity_douluo_subscribeCtrl:Btn_closeClick(obj, context)
  self:closeView()
end

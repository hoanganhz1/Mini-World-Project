local dailyPageWeekendGiftNodeCtrl = Class("dailyPageWeekendGiftNodeCtrl", ClassList.activityMainPageNodeCtrl)
local LoadingTimeOut = 5

local function LogActWeekendGift(...)
  print("[Act_WeekendGift]", ...)
end

local instance

function dailyPageWeekendGiftNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageWeekendGiftNodeCtrl.instance()
  end
  return instance
end

function dailyPageWeekendGiftNodeCtrl:CreateObj()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_universe"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activityPopup_weekend"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in"
  })
  local dailyObject = UIPackage:createObject("activity_center_daily", "contentWeekendGift")
  dailyObject:setName("contentWeekendGift")
  local viewClass = ClassList.dailyPageWeekendGiftNodeView:GetInst()
  local modelClass = ClassList.dailyPageWeekendGiftNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function dailyPageWeekendGiftNodeCtrl:AddClickEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_help, UIEventType_Click, function(obj, context)
    if self.OnClickHelpBtn then
      self:OnClickHelpBtn(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check01, UIEventType_Click, function(obj, context)
    if self.OnClickCheck01 then
      self:OnClickCheck01(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check02, UIEventType_Click, function(obj, context)
    if self.OnClickCheck02 then
      self:OnClickCheck02(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_check03, UIEventType_Click, function(obj, context)
    if self.OnClickCheck03 then
      self:OnClickCheck03(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_weekend_open, UIEventType_Click, function(obj, context)
    if self.OnClickStartActivity then
      self:OnClickStartActivity(obj, context)
    end
  end)
end

function dailyPageWeekendGiftNodeCtrl:ReqWeekendPackageV2Data()
  LogActWeekendGift("[RespWeekendPackageV2Data]\232\175\183\230\177\130")
  GetInst("WeekendPackagev2DataManager"):WeekendGiftReqGiftStatusV2(cc.handler(self, self.RespWeekendPackageV2Data))
end

function dailyPageWeekendGiftNodeCtrl:RespWeekendPackageV2Data(ret, isOK)
  LogActWeekendGift("[RespWeekendPackageV2Data]\232\191\148\229\155\158 isOK=", isOK, ",ret=", ret)
  self.model:UpdateData()
  self:UpateDisplay(false)
  self:ReqNotifyOption()
  GetInst("MiniUIScheduler"):regPrivate(self.view.root, cc.handler(self, self.OnUpdateReceiveBtnStatus), 1, nil, 0, false)
end

function dailyPageWeekendGiftNodeCtrl:UpateDisplay(isHistory)
  self.view:DisplayView(true)
  self:InitNotifyOption(isHistory)
  self:UpdateGiftLevel(isHistory)
  self:OnUpdateReceiveBtnStatus(isHistory)
end

function dailyPageWeekendGiftNodeCtrl:Refresh()
  self.super.Refresh(self)
  self.model:InitData()
  self.view:InitView()
  local data = self.model:GetData()
  if not data or next(data) == nil then
    LogActWeekendGift("\228\184\128\229\188\128\229\167\139\230\178\161\230\156\137\230\149\176\230\141\174\239\188\140\229\133\136\233\154\144\232\151\143")
    self.view:DisplayView(false)
  else
    LogActWeekendGift("\228\189\191\231\148\168\228\184\138\228\184\128\230\172\161\231\154\132\230\149\176\230\141\174")
    self:UpateDisplay(true)
  end
  self:ReqWeekendPackageV2Data()
  standReportEvent("2105", "BOX", "", "view")
  local data = self.model:GetData()
  if GetInst("WeekendPackagev2DataManager"):InOpenGiftTime() and data.rotate_level == 0 then
    standReportEvent("2105", "TREASURE", "GetButton", "view", {
      standby1 = data.gift_level
    })
  end
  standReportEvent("2105", "REMIND", "CheckButton", "view")
  standReportEvent("2105", "REMIND", "PushBox", "view")
end

function dailyPageWeekendGiftNodeCtrl:OnClickHelpBtn()
  standReportEvent("2105", "BOX", "RuleButton", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp_universe"
  })
  GetInst("MiniUIManager"):OpenUI("help_panel", "miniui/miniworld/activityPopup_weekend", "help_panelAutoGen")
end

function dailyPageWeekendGiftNodeCtrl:Btn_debug_help_openClick()
  GetInst("MiniUIManager"):OpenUI("activity_help", "miniui/miniworld/daily_check_in", "activity_home_helpAutoGen", {
    helpType = activity_home_help_type.Time_limited_gift
  })
end

function dailyPageWeekendGiftNodeCtrl:OnUpdateReceiveBtnStatus()
  local data = self.model:GetData()
  local rotate_level = data.rotate_level or 0
  if activity_Time_limited_gift_time_change then
    activity_Time_limited_gift_time_change = false
    rotate_level = 0
  end
  self.view:UpdateReceiveBtn({
    isOpen = GetInst("WeekendPackagev2DataManager"):InOpenGiftTime(),
    rotateLevel = data.rotate_level or 0,
    push = data.subscribe_push,
    calendar = data.subscribe_calendar
  })
end

function reportGiftLevelEvent()
end

function dailyPageWeekendGiftNodeCtrl:UpdateGiftLevel(isHistory)
  local giftLevel = self.model:GetGiftLevel()
  local E_FirstWeekend = self.define.E_FirstWeekend
  local selectIdx = getkv("firstweekend") or E_FirstWeekend.Yes
  if isHistory then
  else
    if 1 < giftLevel then
      selectIdx = E_FirstWeekend.No
      setkv("firstweekend", selectIdx)
    end
    standReportEvent("2105", "TREASURE", "TreasureBox", "view", {standby1 = giftLevel})
    if giftLevel == 2 then
      standReportEvent("2105", "REMIND", "CalendarBox", "view")
    end
  end
  LogActWeekendGift("[UpdateGiftLevel]giftLevel=", giftLevel, ",selectIdx=", ",isHistory=", isHistory ~= nil)
  self.view:SetRewardLevel(giftLevel, self.model:GetRewards(giftLevel), self.model:GetRewards(giftLevel + 1))
  self.view:SetFirstWeekend(selectIdx)
end

function dailyPageWeekendGiftNodeCtrl:InitNotifyOption()
  local data = self.model:GetData()
  self.view:InitNotifyOption({
    push = data.subscribe_push,
    calendar = data.subscribe_calendar
  })
end

function dailyPageWeekendGiftNodeCtrl:UpateNotifyOption()
  local data = self.model:GetData()
  self.view:SetNotifyBtnStatus({
    push = data.subscribe_push,
    calendar = data.subscribe_calendar
  })
end

function dailyPageWeekendGiftNodeCtrl:OnRemove()
  self.super.OnRemove(self)
end

function dailyPageWeekendGiftNodeCtrl:RespNotifyOption(ret)
  if ret.ret ~= 0 then
    LogActWeekendGift("\232\191\148\229\155\158\230\156\141\229\138\161\229\153\168-\233\128\154\231\159\165\233\128\137\233\161\185-\229\164\177\232\180\165 code=", ret.ret)
    return
  end
  LogActWeekendGift("\232\191\148\229\155\158\230\156\141\229\138\161\229\153\168-\233\128\154\231\159\165\233\128\137\233\161\185 data=", ret.msg)
  self.model:SetNotifyOptionData(ret.msg)
  self:UpdateGiftLevel()
  self:UpateNotifyOption()
end

function dailyPageWeekendGiftNodeCtrl:OnClickCheck01()
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(1000233))
    return
  end
  local data = self.model:GetData()
  local push, calendar = self:GetPhonePermission()
  if data.subscribe_push == 0 then
    if push == 0 then
      MessageBox(5, GetS(1000222), function(btn)
        if btn == "left" then
          if MINIW__OpenSystemSetting and GetClientInfo():isAndroid() then
            MINIW__OpenSystemSetting()
          elseif SdkManager.OpenSystemSetting and GetClientInfo():isApple() then
            SdkManager:OpenSystemSetting()
          end
        end
      end)
      return
    end
    standReportEvent("2105", "REMIND", "PushBox", "click", {standby1 = 1})
    WeekendGiftReqGiftSetOptionV2(1, data.subscribe_calendar, cc.handler(self, self.RespNotifyOption))
  else
    standReportEvent("2105", "REMIND", "PushBox", "click", {standby1 = 3})
    WeekendGiftReqGiftSetOptionV2(0, data.subscribe_calendar, cc.handler(self, self.RespNotifyOption))
  end
  self:StandbyPushClick()
end

function dailyPageWeekendGiftNodeCtrl:OnClickCheck02()
  self:OnClickCheck01()
end

function dailyPageWeekendGiftNodeCtrl:OnClickCheck03()
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(1000233))
    return
  end
  local data = self.model:GetData()
  local push, calendar = self:GetPhonePermission()
  if data.subscribe_calendar == 0 then
    if calendar == 0 then
      if MINIW__RequestPermission and GetClientInfo():isAndroid() then
        MINIW__RequestPermission(DevicePermission_Calendar)
      elseif SdkManager.RequestPermission and GetClientInfo():isApple() then
        local kv = getkv("firstweekend_check") or 0
        if kv == 0 then
          setkv("firstweekend_check", 1)
          SdkManager:RequestPermission(DevicePermission_Calendar)
          return
        end
        MessageBox(5, GetS(1000223), function(btn)
          if btn == "left" then
            SdkManager:RequestPermission(DevicePermission_Calendar)
          end
        end)
      end
      return
    end
    setkv("firstweekend_check", 1)
    if GetClientInfo():isAndroid() then
      threadpool:work(function()
        InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToSubscribe"):setSignature("()V"):build():invokeStatic()
      end)
      return
    elseif GetClientInfo():isApple() then
      SdkManager:startToSubscribe()
      return
    end
  else
    standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 3})
    WeekendGiftReqGiftSetOptionV2(data.subscribe_push, 0, cc.handler(self, self.RespNotifyOption))
  end
  self:StandbyCalendarClick()
end

function WeekendSubscribeSDKCallback(param)
  local ctrl = ClassList.dailyPageWeekendGiftNodeCtrl:GetInst()
  local data = ctrl.model:GetData()
  if data.subscribe_calendar ~= tonumber(param) then
    WeekendGiftReqGiftSetOptionV2(data.subscribe_push, tonumber(param), cc.handler(ctrl, ctrl.RespNotifyOption))
  end
  if tonumber(param) == 0 then
    standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 2})
  else
    standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 1})
  end
end

function dailyPageWeekendGiftNodeCtrl:GetPhonePermission()
  local push = 0
  local calendar = 0
  if GetClientInfo():isAndroid() then
    if MINIW__CheckHasPermission and MINIW__CheckHasPermission(7) then
      push = 1
    else
      push = 0
    end
  elseif GetClientInfo():isApple() then
    if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(7) then
      push = 1
    else
      push = 0
    end
  end
  if GetClientInfo():isAndroid() then
    if MINIW__CheckHasPermission and MINIW__CheckHasPermission(DevicePermission_Calendar) then
      calendar = 1
    else
      calendar = 0
    end
  elseif GetClientInfo():isApple() then
    local kv = getkv("firstweekend_check") or 0
    if kv == 0 then
      return push, calendar
    end
    if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(DevicePermission_Calendar) then
      calendar = 1
    else
      calendar = 0
    end
  end
  LogActWeekendGift("\232\191\148\229\155\158\230\137\139\230\156\186\230\157\131\233\153\144-\233\128\154\231\159\165\233\128\137\233\161\185 push=", push, ",push=", calendar)
  return push, calendar
end

function dailyPageWeekendGiftNodeCtrl:OnClickStartActivity()
  local data = self.model:GetData()
  local push, calendar = self:GetPhonePermission()
  
  local function openFunc()
    if self.sending then
      ShowGameTipsWithoutFilter(GetS(1000213))
      return
    end
    self.sending = true
    WeekendGiftGiftRotateV2(function(ret)
      self.sending = false
      if ret.ret == 0 then
        local data = self.model:GetData()
        standReportEvent("2105", "TREASURE", "GetButton", "click", {
          standby1 = data.gift_level,
          standby2 = 1,
          standby3 = ret.msg.award[1].id
        })
        SetGameRewardFrameInfo(GetS(3160), ret.msg.award, "")
      end
      if calendar == 1 then
        if GetClientInfo():isAndroid() then
          threadpool:work(function()
            InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToSubscribe"):setSignature("()V"):build():invokeStatic()
          end)
        else
          SdkManager:startToSubscribe()
        end
      end
    end)
  end
  
  local kv = getkv("weekend_open_notice") or 0
  if kv == 1 then
    openFunc()
    return
  end
  local finalPush = data.subscribe_push
  if data.subscribe_push == 1 and push == 0 then
    finalPush = 0
  end
  local finalcalendar = data.subscribe_calendar
  if data.subscribe_calendar == 1 and calendar == 0 then
    finalcalendar = 0
  end
  
  local function PopUpMessageBox(title, registerFunc)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("MessageBoxCheckBox", "miniui/miniworld/MessageBox", "MessageBoxCheckBoxAutoGen", {
      content = title,
      checkBoxFunc = function()
        local kv = getkv("weekend_open_notice") or 0
        if kv == 0 then
          setkv("weekend_open_notice", 1)
          return
        end
        if kv == 1 then
          setkv("weekend_open_notice", 0)
          return
        end
      end,
      sureFunc = function()
        openFunc()
      end,
      cancelFunc = function()
        if registerFunc then
          registerFunc()
        end
      end,
      sureTxt = GetS(1000226),
      cancelTxt = GetS(1000227)
    })
  end
  
  if finalPush == 0 then
    PopUpMessageBox(GetS(1000225), function()
      self:OnClickCheck01()
    end)
    return
  end
  if finalcalendar == 0 then
    PopUpMessageBox(GetS(1000228), function()
      self:OnClickCheck03()
    end)
    return
  end
  openFunc()
end

function dailyPageWeekendGiftNodeCtrl:ReqNotifyOption()
  if GetClientInfo():isPC() then
    return
  end
  local data = self.model:GetData()
  local push, calendar = self:GetPhonePermission()
  local finalPush = data.subscribe_push
  if data.subscribe_push == 1 and push == 0 then
    finalPush = 0
  end
  local finalcalendar = data.subscribe_calendar
  if data.subscribe_calendar == 1 and calendar == 0 then
    finalcalendar = 0
  end
  if finalPush ~= data.subscribe_push or finalcalendar ~= data.subscribe_calendar then
    WeekendGiftReqGiftSetOptionV2(finalPush, finalcalendar, cc.handler(self, self.RespNotifyOption))
  end
end

function dailyPageWeekendGiftNodeCtrl:StandbyPushClick()
  local slot = CLassList.DailyPageNodeModel:GetInst():GetPageIndex("WeekendGift")
  local reportInfo = {
    act_id = 3,
    standby1 = 1,
    slot = slot
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "CheckBox", "click", reportInfo)
end

function dailyPageWeekendGiftNodeCtrl:StandbyCalendarClick()
  local slot = CLassList.DailyPageNodeModel:GetInst():GetPageIndex("WeekendGift")
  local reportInfo = {
    act_id = 3,
    standby1 = 2,
    slot = slot
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "CheckBox", "click", reportInfo)
end

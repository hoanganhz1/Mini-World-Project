local Time_limited_giftCtrl = Class("Time_limited_giftCtrl", ClassList.UIBaseCtrl)

function Time_limited_giftCtrl:Create(param)
  return ClassList.Time_limited_giftCtrl.new(param)
end

function Time_limited_giftCtrl:Init(param)
  self.super:Init(param)
end

function Time_limited_giftCtrl:Start()
  self.tipsInfo = self.view.root:getChild("Title_info03")
  self.super:Start()
  self.view:InitView()
  self:UpdateTime()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:UpdateTime()
  end, 1, nil, 0, false)
  standReportEvent("2105", "BOX", "", "view")
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  if GetInst("WeekendPackagev2DataManager"):InOpenGiftTime() and data.rotate_level == 0 then
    standReportEvent("2105", "TREASURE", "GetButton", "view", {
      standby1 = data.gift_level
    })
  end
  standReportEvent("2105", "REMIND", "CheckButton", "view")
  standReportEvent("2105", "REMIND", "PushBox", "view")
  self:CheckPermission()
  self.view.widgets.btn_weekend_Inspection:setVisible(false)
end

function Time_limited_giftCtrl:Btn_weekend_helpClick()
  standReportEvent("2105", "BOX", "RuleButton", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp_universe"
  })
  GetInst("MiniUIManager"):OpenUI("help_panel", "miniui/miniworld/activityPopup_weekend", "help_panelAutoGen")
end

function Time_limited_giftCtrl:Btn_debug_help_openClick()
  GetInst("MiniUIManager"):OpenUI("activity_help", "miniui/miniworld/daily_check_in", "activity_home_helpAutoGen", {
    helpType = activity_home_help_type.Time_limited_gift
  })
end

function Time_limited_giftCtrl:UpdateTime()
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  if activity_Time_limited_gift_time_change then
    data.rotate_level = 0
    activity_Time_limited_gift_time_change = nil
  end
  if GetInst("WeekendPackagev2DataManager"):InOpenGiftTime() then
    if data.rotate_level == 0 then
      self.view.root:getController("giftBtn"):setSelectedIndex(2)
    else
      self.view.root:getController("giftBtn"):setSelectedIndex(1)
      if data.subscribe_push == 0 then
        self.tipsInfo:setText(GetS(1000229))
      elseif data.subscribe_calendar == 0 then
        self.tipsInfo:setText(GetS(1000230))
      else
        self.tipsInfo:setText(GetS(1000232))
      end
      return
    end
  else
    self.view.root:getController("giftBtn"):setSelectedIndex(0)
    self.view.widgets.title_Time:setText(GetInst("WeekendPackagev2DataManager"):GetCountDownTime())
  end
  if data.subscribe_push == 0 then
    self.tipsInfo:setText(GetS(1000229))
  elseif data.subscribe_calendar == 0 then
    self.tipsInfo:setText(GetS(1000230))
  else
    self.tipsInfo:setText(GetS(1000231))
  end
end

function Time_limited_giftCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(5)
  self.view.root:setOpaque(false)
  self:RefreshGiftLevel()
  self:RefreshBtnStatusOnStart()
end

function Time_limited_giftCtrl:RefreshGiftLevel()
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  self.view.root:getController("TpLevel"):setSelectedIndex(data.gift_level - 1)
  standReportEvent("2105", "TREASURE", "TreasureBox", "view", {
    standby1 = data.gift_level
  })
  if data.gift_level == 2 then
    standReportEvent("2105", "REMIND", "CalendarBox", "view")
  end
  local kv = getkv("firstweekend") or 0
  if data.gift_level > 1 then
    setkv("firstweekend", 1)
    kv = 1
  end
  if kv == 0 then
    self.view.root:getController("initlevel"):setSelectedIndex(0)
  else
    self.view.root:getController("initlevel"):setSelectedIndex(1)
  end
  local config = ns_ma.weekend_packagev2
  local rewards = config.subscribe_award[data.gift_level]
  if data.gift_level == 1 or data.gift_level == 2 then
    local nextrewards = config.subscribe_award[data.gift_level + 1]
    self.view.widgets.down_reward01Icon_loader:setTexture(MiniuiGetItemIconTexture(nextrewards[1].itemId))
    self.view.widgets.down_reward02Icon_loader:setTexture(MiniuiGetItemIconTexture(nextrewards[2].itemId))
    if nextrewards[3] then
      self.view.widgets.down_reward03Icon_loader:setTexture(MiniuiGetItemIconTexture(nextrewards[3].itemId))
    end
    self.view.widgets.up_reward01Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[1].itemId))
    self.view.widgets.up_reward02Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[2].itemId))
    if rewards[3] then
      self.view.widgets.up_reward03Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[3].itemId))
    end
  else
    self.view.widgets.up_reward04Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[1].itemId))
    self.view.widgets.up_reward05Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[2].itemId))
    if rewards[3] then
      self.view.widgets.up_reward06Icon_loader:setTexture(MiniuiGetItemIconTexture(rewards[3].itemId))
    end
  end
end

function Time_limited_giftCtrl:RefreshBtnStatusOnStart()
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  self.view.widgets.frame_Tips:setVisible(true)
  if data.subscribe_push == 0 and data.subscribe_calendar == 0 then
    if data.gift_level == 1 then
      self.view.widgets.frame_Tips:setPosition(937, 350)
    else
      self.view.widgets.frame_Tips:setPosition(937, 328)
    end
  elseif data.subscribe_push == 0 then
    self.view.widgets.frame_Tips:setPosition(937, 328)
  elseif data.subscribe_calendar == 0 then
    self.view.widgets.frame_Tips:setPosition(937, 356)
  else
    self.view.widgets.frame_Tips:setVisible(false)
  end
  self.view.widgets.btn_weekend_check01:getController("c1"):setSelectedIndex(data.subscribe_push)
  self.view.widgets.btn_weekend_check02:getController("c1"):setSelectedIndex(data.subscribe_push)
  self.view.widgets.btn_weekend_check03:getController("c1"):setSelectedIndex(data.subscribe_calendar)
  threadpool:work(function()
    threadpool:wait(2)
    if GetInst("MiniUIManager"):GetCtrl("Time_limited_gift") then
      GetInst("MiniUIManager"):GetCtrl("Time_limited_gift"):HideTips()
    end
  end)
end

function Time_limited_giftCtrl:HideTips()
  self.view.widgets.frame_Tips:setVisible(false)
end

function Time_limited_giftCtrl:RefreshBtnStatus()
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  self.view.widgets.btn_weekend_check01:getController("c1"):setSelectedIndex(data.subscribe_push)
  self.view.widgets.btn_weekend_check02:getController("c1"):setSelectedIndex(data.subscribe_push)
  self.view.widgets.btn_weekend_check03:getController("c1"):setSelectedIndex(data.subscribe_calendar)
end

function Time_limited_giftCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function Time_limited_giftOptionCallback(ret)
  print("Time_limited_giftOptionCallback", ret)
  if ret.ret ~= 0 then
    return
  end
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
  data.subscribe_push = ret.msg.subscribe_push
  data.subscribe_calendar = ret.msg.subscribe_calendar
  data.gift_level = ret.msg.gift_level
  data.rotate_level = ret.msg.rotate_level
  if GetInst("MiniUIManager"):GetCtrl("Time_limited_gift") then
    GetInst("MiniUIManager"):GetCtrl("Time_limited_gift"):RefreshGiftLevel()
    GetInst("MiniUIManager"):GetCtrl("Time_limited_gift"):RefreshBtnStatus()
  end
end

function Time_limited_giftCtrl:FGUIHandleEvent(eventName)
end

function Time_limited_giftCtrl:Btn_weekend_check01Click()
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(1000233))
    return
  end
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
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
    WeekendGiftReqGiftSetOptionV2(1, data.subscribe_calendar, Time_limited_giftOptionCallback)
  else
    standReportEvent("2105", "REMIND", "PushBox", "click", {standby1 = 3})
    WeekendGiftReqGiftSetOptionV2(0, data.subscribe_calendar, Time_limited_giftOptionCallback)
  end
end

function Time_limited_giftCtrl:Btn_weekend_check02Click()
  self:Btn_weekend_check01Click()
end

function Time_limited_giftCtrl:Btn_weekend_check03Click()
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(1000233))
    return
  end
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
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
    else
      SdkManager:startToSubscribe()
    end
  else
    standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 3})
    WeekendGiftReqGiftSetOptionV2(data.subscribe_push, 0, Time_limited_giftOptionCallback)
  end
end

function Time_limited_giftCtrl:GetPhonePermission()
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
  return push, calendar
end

function Time_limited_giftCtrl:Btn_weekend_openClick()
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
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
        local data = GetInst("WeekendPackagev2DataManager"):GetData()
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
      "miniui/miniworld/common"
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
      self:Btn_weekend_check01Click()
    end)
    return
  end
  if finalcalendar == 0 then
    PopUpMessageBox(GetS(1000228), function()
      self:Btn_weekend_check03Click()
    end)
    return
  end
  openFunc()
end

function Time_limited_giftCtrl:CheckPermission()
  if GetClientInfo():isPC() then
    return
  end
  local data = GetInst("WeekendPackagev2DataManager"):GetData()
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
    WeekendGiftReqGiftSetOptionV2(finalPush, finalcalendar, Time_limited_giftOptionCallback)
  end
end

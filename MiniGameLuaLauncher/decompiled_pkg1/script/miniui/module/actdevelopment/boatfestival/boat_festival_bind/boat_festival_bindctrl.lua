local boat_festival_bindCtrl = Class("boat_festival_bindCtrl", ClassList.UIBaseCtrl)

function boat_festival_bindCtrl:Create(param)
  return ClassList.boat_festival_bindCtrl.new(param)
end

function boat_festival_bindCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_bindCtrl:Start()
  self.super:Start()
end

function boat_festival_bindCtrl:Refresh()
  self.super:Refresh()
  self.view.controller_n1c1:setSelectedIndex(0)
  NewAccountHelper:RegisterCoolTimeFunc(function(curCoolTime, isCoolFinish)
    self:coolTimerCb(curCoolTime, isCoolFinish)
  end)
  self.view.root:makeFullScreen()
  self:SetAwardCount()
  standReportEvent("9812", "BOAT_FESTIVAL_BIND_PHONE", "-", "view")
end

function boat_festival_bindCtrl:Reset()
  self.super:Reset()
  NewAccountHelper:RegisterCoolTimeFunc(nil)
end

function boat_festival_bindCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_bindCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("boat_festival_bindAutoGen", true)
end

function boat_festival_bindCtrl:N0Btn_agreeClick(obj, context)
  local mobile = self.view.widgets.n0Edit_phone:getText() or ""
  mobile = string.gsub(mobile, "^%s*(.-)%s*$", "%1")
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(NewAccountHelper.ACCOUNT_TAG_PHONE, mobile)
  if checkResult then
    LoginManager:RunnInThread(function()
      self:checkPhoneBindStatus(mobile)
    end)
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function boat_festival_bindCtrl:checkPhoneBindStatus(mobile)
  ShowNoTransparentLoadLoop()
  local code, msg = NewAccountService:CheckChangeBindStatus(NewAccountHelper.ACCOUNT_TAG_PHONE, mobile)
  if code then
    if code == ErrorCode.OK then
      self.view.widgets.n1Edit_phone:setText(mobile)
      self.view.controller_c1:setSelectedIndex(1)
    elseif code == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
      self.view.controller_c1:setSelectedIndex(2)
    else
      NewAccountHelper:ShowCommonRespTips(code, msg)
    end
  else
    NewAccountHelper:ShowCommonRespTips(code, msg)
  end
  HideNoTransparentLoadLoop()
end

function boat_festival_bindCtrl:N1Btn_verificateClick(obj, context)
  local mobile = self.view.widgets.n0Edit_phone:getText() or ""
  mobile = string.gsub(mobile, "^%s*(.-)%s*$", "%1")
  LoginManager:RunnInThread(function()
    ShowNoTransparentLoadLoop()
    local code = NewAccountService:SendVerifyCode(NewAccountHelper.ACCOUNT_TAG_PHONE, NewAccountHelper.FEATURE_CHANGE, NewAccountHelper.FEATURE_SUB_BIND, mobile)
    if code then
      if code == ErrorCode.OK then
        self:startCoolTimer()
      elseif not NewAccountHelper:ShowCommonRespTips(code) then
        ShowGameTipsWithoutFilter(GetS(771))
      end
    else
      ShowGameTipsWithoutFilter(GetS(771))
    end
    HideNoTransparentLoadLoop()
  end)
end

function boat_festival_bindCtrl:startCoolTimer()
  NewAccountHelper:StartCoolTimer()
  self.view.controller_n1c1:setSelectedIndex(1)
end

function boat_festival_bindCtrl:coolTimerCb(curCoolTime, isCoolFinish)
  if isCoolFinish then
    self.view.controller_n1c1:setSelectedIndex(0)
  else
    self.view.controller_n1c1:setSelectedIndex(1)
    self.view.widgets.n1Btn_verificate_gray:setTitle(GetS(103146, curCoolTime))
  end
end

function boat_festival_bindCtrl:N1Btn_submitClick(obj, context)
  local mobile = self.view.widgets.n0Edit_phone:getText() or ""
  mobile = string.gsub(mobile, "^%s*(.-)%s*$", "%1")
  local verifyCode = self.view.widgets.n1Edit_verification:getText() or ""
  verifyCode = string.gsub(verifyCode, "^%s*(.-)%s*$", "%1")
  LoginManager:RunnInThread(function()
    ShowNoTransparentLoadLoop()
    local code, uin = NewAccountService:StartVerify(NewAccountHelper.ACCOUNT_TAG_PHONE, NewAccountHelper.FEATURE_CHANGE, NewAccountHelper.FEATURE_SUB_BIND, mobile, verifyCode)
    if code then
      if code == ErrorCode.OK then
        standReportEvent("9812", "BOAT_FESTIVAL_BIND_PHONE", "SubmitButton", "click", {standby1 = 1})
        local tips = NewAccountHelper:GetBindSuccessTips(NewAccountHelper.ACCOUNT_TAG_PHONE, NewAccountHelper.FEATURE_NORMAL, NewAccountHelper.FEATURE_SUB_BIND)
        ShowGameTipsWithoutFilter(tips)
        local ctrl = GetInst("MiniUIManager"):GetCtrl("boat_festival_main")
        if ctrl then
          ctrl:checkBindPhone()
        end
        GetInst("MiniUIManager"):CloseUI("boat_festival_bindAutoGen", true)
      elseif not NewAccountHelper:ShowCommonRespTips(code) then
        standReportEvent("9812", "BOAT_FESTIVAL_BIND_PHONE", "SubmitButton", "click", {standby1 = 0})
        ShowGameTipsWithoutFilter(GetS(771))
      end
    else
      standReportEvent("9812", "BOAT_FESTIVAL_BIND_PHONE", "SubmitButton", "click", {standby1 = 0})
      ShowGameTipsWithoutFilter(GetS(771))
    end
    HideNoTransparentLoadLoop()
  end)
end

function boat_festival_bindCtrl:N1Btn_backClick(obj, context)
  self.view.controller_c1:setSelectedIndex(0)
end

function boat_festival_bindCtrl:N2Btn_goOnClick(obj, context)
  local mobile = self.view.widgets.n0Edit_phone:getText() or ""
  mobile = string.gsub(mobile, "^%s*(.-)%s*$", "%1")
  self.view.widgets.n1Edit_phone:setText(mobile)
  self.view.controller_c1:setSelectedIndex(1)
end

function boat_festival_bindCtrl:SetAwardCount()
  local config_parse = GetInst("BoatFestivalManager").config_parse
  if config_parse and config_parse.bind_phone then
    self.view.widgets.n0label_count:setText(config_parse.bind_phone.rewards.num)
    self.view.widgets.n1label_count:setText(config_parse.bind_phone.rewards.num)
  end
end

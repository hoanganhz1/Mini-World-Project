local activity_douluo_bindCtrl = Class("activity_douluo_bindCtrl", ClassList.UIBaseCtrl)

function activity_douluo_bindCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_douluo_bindCtrl:Create(param)
  return ClassList.activity_douluo_bindCtrl.new(param)
end

function activity_douluo_bindCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_bindCtrl:Start()
  self.super:Start()
  self.view:InitView()
  NewAccountHelper:RegisterCoolTimeFunc(function(curCoolTime, isCoolFinish)
    self:coolTimerCb(curCoolTime, isCoolFinish)
  end)
end

function activity_douluo_bindCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
  standReportEvent("9814", "MINI_DOULUO_BIND_PHONE", "-", "view")
end

function activity_douluo_bindCtrl:RefreshView()
  local param = self.model:GetIncomingParam()
  local c1 = self.view.root:getController("c1")
  c1:setSelectedIndex(0)
  if not param.bBindPhone then
    self.view.widgets.confirmBtn:setTitle(GetS(103336))
  else
    self.view.widgets.confirmBtn:setTitle(GetS(103341))
  end
  local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
  local tex = MiniuiGetItemIconTexture(itemId)
  if tex then
    self.view.widgets.priceLoader:setTexture(tex)
  end
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local num = config_parse.bind_phone.rewards[1].num
  self.view.widgets.count:setText("X" .. tostring(num))
end

function activity_douluo_bindCtrl:coolTimerCb(curCoolTime, isCoolFinish)
  local c1 = self.view.root:getController("c1")
  if isCoolFinish then
    c1:setSelectedIndex(2)
  else
    c1:setSelectedIndex(3)
    self.view.widgets.title_input01:setText(GetInst("ActivityDouluoModel"):GetPhoneNum())
    self.view.widgets.title_input03:setText(GetInst("ActivityDouluoModel"):GetPhoneNum())
    self.view.widgets.btn_authCode:setTitle(string.format(GetS(103406), curCoolTime))
  end
end

function activity_douluo_bindCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_bindCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_bindCtrl:ReqPickRewardsCallback(msg)
  local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local num = config_parse.bind_phone.rewards[1].num
  GetInst("ActivityDouluoManager"):OpenGetUI(itemId, num)
  if GetInst("MiniUIManager"):GetCtrl("activity_douluo_main") then
    GetInst("MiniUIManager"):GetCtrl("activity_douluo_main"):RefreshMainView(msg)
  end
  self:closeView()
end

function activity_douluo_bindCtrl:checkPhoneBindStatus(mobile)
  ShowNoTransparentLoadLoop()
  local c1 = self.view.root:getController("c1")
  local code, msg = NewAccountService:CheckChangeBindStatus(NewAccountHelper.ACCOUNT_TAG_PHONE, mobile)
  if code then
    if code == ErrorCode.OK then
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
    elseif code == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
      c1:setSelectedIndex(1)
    else
      NewAccountHelper:ShowCommonRespTips(code, msg)
    end
  else
    NewAccountHelper:ShowCommonRespTips(code, msg)
  end
  HideNoTransparentLoadLoop()
end

function activity_douluo_bindCtrl:startCoolTimer()
  NewAccountHelper:StartCoolTimer()
  local c1 = self.view.root:getController("c1")
  local mobile = self.view.widgets.title_input01:getText() or ""
  c1:setSelectedIndex(3)
  self.view.widgets.title_input03:setText(mobile)
end

function activity_douluo_bindCtrl:ConfirmBtnClick(obj, context)
  local param = self.model:GetIncomingParam()
  local c1 = self.view.root:getController("c1")
  if not param.bBindPhone then
    c1:setSelectedIndex(2)
  else
    local pick_type = 2
    GetInst("ActivityDouluoService"):ReqPickRewards(pick_type, self:handler(self, self.ReqPickRewardsCallback))
  end
end

function activity_douluo_bindCtrl:Btn_green03Click(obj, context)
  local mobile = self.view.widgets.title_input01:getText() or ""
  if not mobile or mobile == "" then
    ShowGameTipsWithoutFilter(GetS(103337))
    return
  end
  GetInst("ActivityDouluoModel"):SetPhoneNum(mobile)
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(NewAccountHelper.ACCOUNT_TAG_PHONE, mobile)
  if checkResult then
    LoginManager:RunnInThread(function()
      self:checkPhoneBindStatus(mobile)
    end)
  else
    ShowGameTipsWithoutFilter(GetS(checkStringID))
  end
end

function activity_douluo_bindCtrl:Btn_yellow03Click(obj, context)
  local mobile = self.view.widgets.title_input01:getText() or ""
  mobile = string.gsub(mobile, "^%s*(.-)%s*$", "%1")
  local verifyCode = self.view.widgets.title_input02:getText() or ""
  LoginManager:RunnInThread(function()
    ShowNoTransparentLoadLoop()
    local code, uin = NewAccountService:StartVerify(NewAccountHelper.ACCOUNT_TAG_PHONE, NewAccountHelper.FEATURE_CHANGE, NewAccountHelper.FEATURE_SUB_BIND, mobile, verifyCode)
    if code then
      if code == ErrorCode.OK then
        local tips = NewAccountHelper:GetBindSuccessTips(NewAccountHelper.ACCOUNT_TAG_PHONE, NewAccountHelper.FEATURE_NORMAL, NewAccountHelper.FEATURE_SUB_BIND)
        ShowGameTipsWithoutFilter(tips)
        local pick_type = 2
        GetInst("ActivityDouluoService"):ReqPickRewards(pick_type, self:handler(self, self.ReqPickRewardsCallback))
        standReportEvent("9814", "MINI_DOULUO_BIND_PHONE", "SubmitButton", "click", {standby1 = 1})
        GetInst("MiniUIManager"):CloseUI("activity_douluo_bindAutoGen", true)
      elseif not NewAccountHelper:ShowCommonRespTips(code) then
        ShowGameTipsWithoutFilter(GetS(771))
        standReportEvent("9814", "MINI_DOULUO_BIND_PHONE", "SubmitButton", "click", {standby1 = 0})
      end
    else
      ShowGameTipsWithoutFilter(GetS(771))
      standReportEvent("9814", "MINI_DOULUO_BIND_PHONE", "SubmitButton", "click", {standby1 = 0})
    end
    HideNoTransparentLoadLoop()
  end)
end

function activity_douluo_bindCtrl:Btn_yellow02Click(obj, context)
  local c1 = self.view.root:getController("c1")
  local mobile = self.view.widgets.title_input01:getText() or ""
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

function activity_douluo_bindCtrl:Btn_green01Click(obj, context)
  self:closeView()
end

function activity_douluo_bindCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_bindAutoGen", true)
end

function activity_douluo_bindCtrl:FrameClosebtnClick(obj, context)
  self:closeView()
end

function activity_douluo_bindCtrl:Btn_txtClick(obj, context)
  open_http_link(ns_version.find_account_link, "posting", 3)
end

local MiniUIMobileMain = Class("MiniUIMobileMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMobileMain")

function MiniUIMobileMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMobileModel:new()
  self.view = ClassList.MiniUIMobileView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIMobileMain:init(param)
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 60
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMobileMain:onShow()
  self:setOperateUI(true)
  self:ReportMobileStandData("-", "view")
  self:ReportMobileStandData("PhoneNumInput", "view")
  self:ReportMobileStandData("VeriCodeInput", "view")
  self:ReportMobileStandData("VeriCodeSend", "view")
  self:ReportMobileStandData("Login", "view")
  self:ReportMobileStandData("Back", "view")
end

function MiniUIMobileMain:onHide()
  self:setOperateUI(false)
end

function MiniUIMobileMain:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMobileMain:unRegister()
end

function MiniUIMobileMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick()
    self:ReportMobileStandData("Back", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_mobile, UIEventType_GainFocus, function(obj, context)
    self:ReportMobileStandData("PhoneNumInput", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_mobile, UIEventType_LostFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_code, UIEventType_GainFocus, function(obj, context)
    self:ReportMobileStandData("VeriCodeInput", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_code, UIEventType_LostFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_get_code, UIEventType_Click, function(obj, context)
    self:onClickGetCode()
    self:ReportMobileStandData("VeriCodeSend", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agree, UIEventType_Click, function(obj, context)
    self:onClickAgree()
    self:ReportMobileStandData("Login", "click")
  end)
end

function MiniUIMobileMain:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileMain")
end

function MiniUIMobileMain:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileMain")
end

function MiniUIMobileMain:onClickGetCode()
  local mobile = self.view.input_mobile:getText() or ""
  if CheckMobileValid(mobile) then
    LoginManager:RunnInThread(function()
      local code, msg = AccountManager:phone_check(mobile)
      print("onClickGetCode code ", code)
      print("onClickGetCode msg ", msg)
      if code == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
        self:GetPhoneVercode(mobile, true)
      elseif code == ErrorCode.OK then
        local incomingData = self.model:getIncomingParam()
        if incomingData and incomingData.lastParam and incomingData.lastParam.gaming then
          ShowGameTips(GetS(120132), 3)
        else
          self:showRegisterTips(mobile)
        end
      elseif msg and type(msg) == "string" then
        ShowGameTips(msg, 3)
      else
        ShowGameTips(GetS(771), 3)
      end
    end)
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMobileMain:showRegisterTips(mobile)
  local param = {}
  param.showType = "main_popuptips_btn"
  param.title = GetS(4739)
  param.context = GetS(120133)
  param.text_o = GetS(120134)
  param.text_w = GetS(970)
  
  function param.callback_o(...)
    LoginManager:RunnInThread(function()
      self:GetPhoneVercode(mobile, false)
    end)
  end
  
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_TIPS, param)
end

function MiniUIMobileMain:GetPhoneVercode(phoneNum, bLogin)
  bLogin = bLogin or false
  self.model:SetCurIsLoginType(bLogin)
  local type = bLogin and 1 or 0
  print("GetLoginPhoneVercode bLogin ", bLogin)
  print("GetLoginPhoneVercode type ", type)
  local code, msg = AccountManager:request_send_sms_verifycode(phoneNum, type)
  print("GetLoginPhoneVercode login code ", code)
  print("GetLoginPhoneVercode login msg ", msg)
  if code == ErrorCode.OK then
    self:coolTimeUpdate()
  else
    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
  end
end

function MiniUIMobileMain:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMobileMain:coolTimeUpdate()
  local time = self.countDownTime
  self.view:setBtnCoolDown(true)
  self:closeCoolTimer()
  self.coolTimerGid = threadpool:timer(self.countDownTime, 1, function()
    time = time - 1
    self.view:setCoolDownTime(time)
    if time <= 0 then
      self:closeCoolTimer()
      self.view:setBtnCoolDown(false)
    end
  end, nil)
end

function MiniUIMobileMain:onClickAgree()
  local mobile = self.view.input_mobile:getText() or ""
  if CheckMobileValid(mobile) then
    local code = self.view.input_code:getText() or ""
    if CheckVCValid(code) then
      local isLogin = self.model:GetCurIsLoginType()
      if isLogin then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_PHONE_VERCODE_LOGIN, {phone = mobile, verfyCode = code})
      else
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_REGISTERED, {phone = mobile, verfyCode = code})
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMobileMain:ReportMobileStandData(oID, evCode)
end

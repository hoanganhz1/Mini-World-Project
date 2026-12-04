local MiniUIMobileBindMain = Class("MiniUIMobileBindMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMobileBindMain")

function MiniUIMobileBindMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMobileBindModel:new()
  self.view = ClassList.MiniUIMobileBindView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIMobileBindMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.BindType = {Bind = 2, UnBind = 3}
  self.coolTimerGid = 0
  self.countDownTime = 60
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMobileBindMain:onShow()
  self:setOperateUI(true)
end

function MiniUIMobileBindMain:onHide()
  self:setOperateUI(false)
end

function MiniUIMobileBindMain:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMobileBindMain:unRegister()
end

function MiniUIMobileBindMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_mobile, UIEventType_LostFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.input_code, UIEventType_LostFocus, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_get_code, UIEventType_Click, function(obj, context)
    LoginManager:RunnInThread(function()
      self:onClickGetCode()
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_next, UIEventType_Click, function(obj, context)
    LoginManager:RunnInThread(function()
      self:onClickNext()
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind, UIEventType_Click, function(obj, context)
    LoginManager:RunnInThread(function()
      self:onClickBind()
    end)
  end)
end

function MiniUIMobileBindMain:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileBindMain")
end

function MiniUIMobileBindMain:onBtnReturnClick(obj, context)
  local select_index = self.view:getSelectdIndex()
  if 1 <= select_index then
    select_index = select_index - 1
    self.view:updateSelectdIndex(select_index)
  else
    self:onReturnLastView()
  end
end

function MiniUIMobileBindMain:onReturnLastView()
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileBindMain")
end

function MiniUIMobileBindMain:onClickGetCode()
  local mobile = self.view.input_mobile:getText() or ""
  local bindType = self.model:getBindType()
  if CheckMobileValid(mobile) then
    self:coolTimeUpdate()
    local result
    if bindType == self.define.BindType.Bind then
      result = LoginManager:OnPhoneVerifyCode(mobile, bindType - 1)
    else
      result = LoginManager:OnPhoneVerifyCodeNew(mobile, bindType)
    end
    print("MiniUIMobileBindMain/RequestVCBtn_OnClick phone = , bind = , result = ", mobile, bindType, result)
    if result == ErrorCode.OK then
      ShowGameTips(GetS(3431), 3)
      self:coolTimeUpdate()
    else
      ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMobileBindMain:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMobileBindMain:coolTimeUpdate()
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

function MiniUIMobileBindMain:onClickNext()
  local mobile = self.view.input_mobile:getText() or ""
  local bindType = self.model:getBindType()
  if CheckMobileValid(mobile) then
    if bindType == self.define.BindType.Bind then
      local result = LoginManager:OnCheckPhoneBind(mobile)
      print("MiniUIMobileBindMain/RequestVCBtn_OnClick phone = , bind = , result = ", mobile, bindType, result)
      if result == ErrorCode.OK then
        self:onNextPage()
      elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
        self:showBindRepetTips(mobile)
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      self:onNextPage()
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMobileBindMain:onNextPage()
  local mobile = self.view.input_mobile:getText() or ""
  self.view:setMobileText(mobile)
  self.view:updateSelectdIndex(1)
end

function MiniUIMobileBindMain:onClickBind()
  local mobile = self.view.input_mobile:getText() or ""
  local bindType = self.model:getBindType()
  if CheckMobileValid(mobile) then
    local code = self.view.input_code:getText() or ""
    if CheckVCValid(code) then
      local result
      if bindType == self.define.BindType.Bind then
        result = LoginManager:OnPhoneBind(mobile, code)
      else
        result = LoginManager:OnPhoneUnBind(mobile, code)
      end
      if result == ErrorCode.OK then
        ShowGameTips(GetS(bindType == self.define.BindType.UnBind and 100214 or 3428), 3)
        self:onReturnLastView()
        if bindType == self.define.BindType.Bind then
          self:showBindScuessTips()
        end
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMobileBindMain:showBindRepetTips(mobile)
  local param = {}
  param.showType = "BindRepet"
  param.mobile = mobile
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_CONFIRM, param)
end

function MiniUIMobileBindMain:showBindScuessTips()
  local param = {}
  param.showType = "main_popuptips_title"
  param.title = GetS(1000134)
  param.context = GetS(1000141)
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_TIPS, param)
end

function MiniUIMobileBindMain:setBindTypeView(bindType)
  if bindType == self.define.BindType.Bind then
    self.model:setBindType(bindType)
    self.view:setBindTypeView(0)
  else
    self.model:setBindType(bindType)
    self.view:setBindTypeView(1)
    self:onNextPage()
  end
end

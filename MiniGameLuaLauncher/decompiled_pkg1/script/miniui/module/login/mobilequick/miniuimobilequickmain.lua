local MiniUIMobileQuickMain = Class("MiniUIMobileQuickMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMobileQuickMain")

function MiniUIMobileQuickMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMobileQuickModel:new()
  self.view = ClassList.MiniUIMobileQuickView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIMobileQuickMain:init(param)
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 60
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMobileQuickMain:onShow()
  self:setOperateUI(true)
end

function MiniUIMobileQuickMain:onHide()
  self:setOperateUI(false)
end

function MiniUIMobileQuickMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUIMobileQuickMain:unRegister()
end

function MiniUIMobileQuickMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_login, UIEventType_Click, function(obj, context)
    self:onBtnLoginClick(obj, context)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.policy_content, UIEventType_ClickLink, function(obj, context)
    local idx = tonumber(context:getDataValue())
    if idx == 0 then
      self:onBtnPolicyJumpClick()
    else
      local url = GetNewPolicyJumpURL(idx)
      open_http_link(url, "posting", 1)
    end
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_otherLogin, UIEventType_Click, function(obj, context)
    self:onBtnElseLoginClick(obj, context)
  end)
end

function MiniUIMobileQuickMain:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileQuickMain")
end

function MiniUIMobileQuickMain:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileQuickMain")
end

function MiniUIMobileQuickMain:onBtnLoginClick(obj, context)
  if self.view:isPolicySelect() then
    LoginManager:CallJavaMobileOneClickLogin()
  else
    ShowGameTipsWithoutFilter(GetS(3837), 3)
    self.view:PlayBlink()
  end
end

function MiniUIMobileQuickMain:onBtnElseLoginClick(obj, context)
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_MOBILE, {
    lastView = LoginManager.EVENT_FLOATLOGIN_DLG_MOBILE_QUICK,
    lastParam = self.model:getIncomingParam()
  })
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileQuickMain")
end

function MiniUIMobileQuickMain:onBtnPolicyJumpClick(obj, context)
  local url = self.model:getPolicyLink()
  if url and 0 < #url then
    LoginManager:GoH5Link(url)
  end
end

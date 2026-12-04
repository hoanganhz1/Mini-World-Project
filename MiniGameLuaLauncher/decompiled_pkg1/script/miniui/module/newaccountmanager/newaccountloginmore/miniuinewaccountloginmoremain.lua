local MiniUINewAccountLoginMoreMain = Class("MiniUINewAccountLoginMoreMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountLoginMoreMain")

function MiniUINewAccountLoginMoreMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountLoginMoreModel:new()
  self.view = ClassList.MiniUINewAccountLoginMoreView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountLoginMoreMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.type then
    param.type = NewAccountHelper.PASSWORD_TAG_NUMBER
  end
  if not param.questionList then
    param.questionList = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginMoreMain:Refresh(param)
end

function MiniUINewAccountLoginMoreMain:onShow()
  self:setOperateUI(true)
end

function MiniUINewAccountLoginMoreMain:onHide()
  self:setOperateUI(false)
  g_open_accountmanagerui_source = 0
  g_from_activity_ui_open_account_manager_ui = 0
end

function MiniUINewAccountLoginMoreMain:onRemove()
  self:setOperateUI(false)
  self.view:onRemove()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountLoginMoreMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_login, UIEventType_Click, function(obj, context)
    if self.view.btn_policy_check:isVisible() and not self.view.btn_policy_check:isSelected() then
      ShowGameTipsWithoutFilter(GetS(3837))
      return
    end
    self:onClickButtonLogin()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.policy_content, UIEventType_ClickLink, function(obj, context)
    local idx = tonumber(context:getDataValue())
    local url = GetNewPolicyJumpURL(idx)
    open_http_link(url, "posting", 1)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_password, UIEventType_Click, function(obj, context)
    self:onClickButtonChangeLoginType(NewAccountHelper.PASSWORD_TAG_NUMBER)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_question, UIEventType_Click, function(obj, context)
    self:onClickButtonChangeLoginType(NewAccountHelper.PASSWORD_TAG_QUESTION)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_wechat, UIEventType_Click, function(obj, context)
    self:onClickButtonQQWeChat("wechat")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_qq, UIEventType_Click, function(obj, context)
    self:onClickButtonQQWeChat("qq")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_forget, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD, {})
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_eye, UIEventType_Click, function(obj, context)
    self:onClickButtonPasswordHide(obj)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_key, UIEventType_Changed, function(obj, context)
    self:onClickButtonQuestionSel(obj, context)
  end)
end

function MiniUINewAccountLoginMoreMain:onClickButtonLogin()
  local curLoginType = self.model:getLoginType()
  local uin = self.view:getInputUin()
  local pwd = self.view:getInputPassword()
  local questionPassword = self.model:getQuestionPassword()
  local bRight, stringId = NewAccountHelper:CheckUinValid(uin)
  if not bRight then
    ShowGameTipsWithoutFilter(GetS(stringId))
    return
  end
  if curLoginType == NewAccountHelper.PASSWORD_TAG_QUESTION then
    bRight = NewAccountHelper:CheckQuestionIdValid(questionPassword.key)
    if not bRight then
      ShowGameTipsWithoutFilter(GetS(9016))
      return
    end
  end
  bRight, stringId = NewAccountHelper:CheckLoginPasswordValid(pwd)
  if not bRight then
    ShowGameTipsWithoutFilter(GetS(stringId))
    return
  end
  LoginManager:RunnInThread(function()
    NewAccountService:SwitchAccountInputLogin(curLoginType, uin, pwd, questionPassword.key)
  end)
end

function MiniUINewAccountLoginMoreMain:onClickButtonChangeLoginType(loginType)
  local curLoginType = self.model:getLoginType()
  if curLoginType == loginType then
    return
  end
  self.model:setLoginType(loginType)
  self.view:updateLoginView(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginMoreMain:onClickButtonPasswordHide(obj)
  self.view:setPasswordDesensitization(not obj:isSelected())
end

function MiniUINewAccountLoginMoreMain:onClickButtonQQWeChat(loginType)
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {loginType = loginType})
end

function MiniUINewAccountLoginMoreMain:onClickButtonQuestionSel(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = self.model:getQuestionList()
    local key = self.model:getQuestionPassword().key or 0
    
    local function callback(obj, context)
      local keydata = obj:getCustomData() or IDList[1]
      if keydata and keydata.key then
        self.model:setQuestionPassword(keydata.key, "")
        self.view:updateSelectKeyItem(keydata.key)
      end
    end
    
    self.view:showPopupMenu(obj, context, IDList, key, callback)
  end
end

function MiniUINewAccountLoginMoreMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountLoginMoreMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end

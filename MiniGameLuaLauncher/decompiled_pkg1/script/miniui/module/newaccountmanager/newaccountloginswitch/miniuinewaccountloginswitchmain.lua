local MiniUINewAccountLoginSwitchMain = Class("MiniUINewAccountLoginSwitchMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountLoginSwitchMain")

function MiniUINewAccountLoginSwitchMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountLoginSwitchModel:new()
  self.view = ClassList.MiniUINewAccountLoginSwitchView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountLoginSwitchMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.current then
    param.current = {}
  end
  if not param.history then
    param.history = {}
  end
  self:parseAccountData(param)
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginSwitchMain:Refresh(param)
end

function MiniUINewAccountLoginSwitchMain:parseAccountData(param)
  if not param or type(param) ~= "table" then
    return
  end
  for k, v in pairs(param.history) do
    if param.current.Uin == v.Uin then
      param.current = v
      v.bCurLoginStatus = true
      break
    end
  end
end

function MiniUINewAccountLoginSwitchMain:onShow()
  self:setOperateUI(true)
  NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "-", "view")
end

function MiniUINewAccountLoginSwitchMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountLoginSwitchMain:onRemove()
  self:setOperateUI(false)
  self.view:onRemove()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountLoginSwitchMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_sel_item, UIEventType_Changed, function(obj, context)
    self:onClickButtonChanged(obj, context)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_login, UIEventType_Click, function(obj, context)
    self:onClickButtonLogin()
    NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "LogIn", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_more_login, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_LOGIN_MORE, {})
    NewAccountHelper:PushDlgOrder(self.className)
    NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "SwitchOtherAccountLogin", "click")
  end)
end

function MiniUINewAccountLoginSwitchMain:onClickButtonChanged(obj, context)
  local selected = obj:isSelected()
  if selected then
    local list = self.model:getHistoryAccount() or {}
    self.view:showPopupMenu(obj, context, list, function(obj, context, data)
      self:selectItemCallback(obj, context, data)
    end, function(obj, context, data)
      self:delItemCallback(obj, context, data)
    end)
  end
end

function MiniUINewAccountLoginSwitchMain:selectItemCallback(obj, context, data)
  self.model:setCurSelData(data)
  self.view:refreshSelItem(data)
  NewAccountHelper:ReportNewAccountStandData("SWITCH_ACCOUNT", "AccountDropList", "click")
end

function MiniUINewAccountLoginSwitchMain:delItemCallback(obj, context, data)
  local current = self.model:getCurrentAccount()
  local history = self.model:getHistoryAccount()
  NewAccountHelper:DelAccountDataCheck(data.Uin, current, history, function(stringID)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_COMMON_TIPS, {
      title = GetS(35973),
      content = {
        normal = GetS(stringID)
      },
      next = {
        title = GetS(969),
        func = function(params)
          self:startDelete(data.Uin, current, history)
        end,
        params = {}
      },
      cancle = {
        event = nil,
        title = GetS(970),
        params = {}
      }
    })
  end, function(stringID)
    ShowGameTipsWithoutFilter(GetS(stringID))
  end)
end

function MiniUINewAccountLoginSwitchMain:startDelete(uin, current, history)
  NewAccountService:DelAccountData(uin, function(stringID, laterCurrent, laterHistory)
    ShowGameTipsWithoutFilter(GetS(stringID))
    if current and uin == current.Uin then
      if AccountManager:isLogin() then
        self:closeView()
        if g_returnToLoginFrame then
          g_returnToLoginFrame()
        end
      else
        self:DelItemRefresh(laterCurrent, laterHistory)
        LoginScreenFrameShowLoginBtn()
      end
    else
      if AccountManager:isLogin() then
      else
        LoginScreenFrameShowLoginBtn()
      end
      self:DelItemRefresh(laterCurrent, laterHistory)
    end
  end, function(stringID)
    ShowGameTipsWithoutFilter(GetS(stringID))
  end)
end

function MiniUINewAccountLoginSwitchMain:DelItemRefresh(current, history)
  self.model:setCurrentAccount(current)
  self.model:setHistoryAccount(history)
  self.model:setCurSelData(current)
  self:parseAccountData(self.model:getIncomingParam())
  self.view:updateView(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginSwitchMain:onClickButtonLogin()
  local curNeedLoginData = self.model:getCurSelData()
  local currentRecord = self.model:getCurrentAccount()
  LoginManager:RunnInThread(function()
    if NewAccountService:SwitchAccountLogin(currentRecord, curNeedLoginData) then
    end
  end)
end

function MiniUINewAccountLoginSwitchMain:closeView()
  NewAccountHelper:ClearDlgOrder()
end

function MiniUINewAccountLoginSwitchMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountLoginSwitchMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end

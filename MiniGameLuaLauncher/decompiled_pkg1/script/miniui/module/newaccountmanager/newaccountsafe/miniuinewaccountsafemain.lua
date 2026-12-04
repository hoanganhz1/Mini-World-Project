local MiniUINewAccountSafeMain = Class("MiniUINewAccountSafeMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountSafeMain")

function MiniUINewAccountSafeMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountSafeModel:new()
  self.view = ClassList.MiniUINewAccountSafeView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountSafeMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountSafeMain:Refresh(param)
end

function MiniUINewAccountSafeMain:onShow()
  self:setOperateUI(true)
end

function MiniUINewAccountSafeMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountSafeMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountSafeMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_loginoff, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_LOGINOFF, {})
    NewAccountHelper:PushDlgOrder(self.className)
  end)
end

function MiniUINewAccountSafeMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountSafeMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end

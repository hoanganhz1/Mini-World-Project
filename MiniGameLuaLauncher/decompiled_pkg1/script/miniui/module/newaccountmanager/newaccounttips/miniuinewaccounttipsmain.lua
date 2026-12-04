local MiniUINewAccountTipsMain = Class("MiniUINewAccountTipsMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountTipsMain")

function MiniUINewAccountTipsMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountTipsModel:new()
  self.view = ClassList.MiniUINewAccountTipsView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountTipsMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.content then
    param.content = {normal = "", warn = ""}
    if not param.next then
      param.next = {}
    end
    if not param.cancle then
      param.cancle = {}
    end
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountTipsMain:Refresh(param)
end

function MiniUINewAccountTipsMain:onShow()
  self:setOperateUI(true)
end

function MiniUINewAccountTipsMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountTipsMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountTipsMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_sure, UIEventType_Click, function(obj, context)
    self:onClickButtonSure()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_cancle, UIEventType_Click, function(obj, context)
    self:onClickButtonCancle()
  end)
end

function MiniUINewAccountTipsMain:onClickButtonSure()
  local nextOp = self.model:getIncomingParam().next
  local result = self.model:getIncomingParam().result
  if result then
    nextOp.params = nextOp.params or {}
    nextOp.params.result = result
  end
  NewAccountHelper:HandleCloseViewEvent(nextOp)
  NewAccountHelper:RemoveDlgOrder(self.className)
end

function MiniUINewAccountTipsMain:onClickButtonCancle()
  local cancleOp = self.model:getIncomingParam().cancle
  NewAccountHelper:HandleCloseViewEvent(cancleOp)
  NewAccountHelper:RemoveDlgOrder(self.className)
end

function MiniUINewAccountTipsMain:onClickButtonClose()
  local cancleOp = self.model:getIncomingParam().cancle
  NewAccountHelper:HandleCloseViewEvent(cancleOp)
  NewAccountHelper:RemoveDlgOrder(self.className)
end

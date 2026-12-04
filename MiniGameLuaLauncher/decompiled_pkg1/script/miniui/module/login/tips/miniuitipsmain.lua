local MiniUITipsMain = Class("MiniUITipsMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUITipsMain")

function MiniUITipsMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUITipsModel:new()
  self.view = ClassList.MiniUITipsView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUITipsMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  if param then
    if param.title ~= nil then
      self:setTipsTitle(param.title)
    end
    if param.context ~= nil then
      self:setTipsContext(param.context)
    end
    if param.text_o ~= nil then
      self:setBtnOText(param.text_o)
    end
    if param.text_w ~= nil then
      self:setBtnWText(param.text_w)
    end
    if param.sortingOrder ~= nil then
      self.rootNode:setSortingOrder(param.sortingOrder)
    end
  end
end

function MiniUITipsMain:onShow()
  self:setOperateUI(true)
end

function MiniUITipsMain:onHide()
  self:setOperateUI(false)
end

function MiniUITipsMain:onRemove()
  self:setOperateUI(false)
end

function MiniUITipsMain:unRegister()
end

function MiniUITipsMain:registerEventCallbacks()
  if self.view.closeBtn ~= nil then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:onClickButtonClose()
    end)
  end
  if self.view.btn_return ~= nil then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
      self:onBtnReturnClick()
    end)
  end
  if self.view.btn_o ~= nil then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_o, UIEventType_Click, function(obj, context)
      self:onClickButtonO()
    end)
  end
  if self.view.btn_w ~= nil then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_w, UIEventType_Click, function(obj, context)
      self:onClickButtonW()
    end)
  end
end

function MiniUITipsMain:onClickButtonClose(obj, context)
  if self.view.btn_return ~= nil then
    LoginManager:ClearReturnEvent()
  end
  GetInst("MiniUIManager"):CloseUI("MiniUITipsMain")
end

function MiniUITipsMain:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUITipsMain")
end

function MiniUITipsMain:onClickButtonO(obj, context)
  local data = self.model:getIncomingParam()
  if data and data.callback_o then
    data.callback_o()
  end
  self:onClickButtonClose()
end

function MiniUITipsMain:onClickButtonW(obj, context)
  local data = self.model:getIncomingParam()
  if data and data.callback_w then
    data.callback_w()
  end
  self:onClickButtonClose()
end

function MiniUITipsMain:setTipsTitle(title)
  self.view:setTipsTitle(title)
end

function MiniUITipsMain:setTipsContext(context)
  self.view:setTipsContext(context)
end

function MiniUITipsMain:setBtnOText(text)
  self.view:setBtnOText(text)
end

function MiniUITipsMain:setBtnWText(text)
  self.view:setBtnWText(text)
end

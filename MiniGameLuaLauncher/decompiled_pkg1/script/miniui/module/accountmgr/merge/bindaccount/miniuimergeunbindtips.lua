local MiniUIMergeUnbindTips = Class("MiniUIMergeUnbindTips", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeUnbindTips")

function MiniUIMergeUnbindTips:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeUnbindTipsModel:new()
  self.view = ClassList.MiniUIMergeUnbindTipsView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeUnbindTips:init(param)
  if not self.rootNode then
    return
  end
  self.onConfirmCallFunc = nil
  self.onCancelCallFunc = nil
  if param then
    self.onConfirmCallFunc = param.onConfirmCallFunc
    self.onCancelCallFunc = param.onCancelCallFunc
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeUnbindTips:onShow()
end

function MiniUIMergeUnbindTips:onHide()
end

function MiniUIMergeUnbindTips:onRemove()
end

function MiniUIMergeUnbindTips:onClosePanel(obj, context)
  if self.onCancelCallFunc then
    self.onCancelCallFunc()
    self.onCancelCallFunc = nil
  end
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeUnbindTips)
end

function MiniUIMergeUnbindTips:onConfirm(obj, context)
  if self.onConfirmCallFunc then
    self.onConfirmCallFunc()
    self.onConfirmCallFunc = nil
  end
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeUnbindTips")
end

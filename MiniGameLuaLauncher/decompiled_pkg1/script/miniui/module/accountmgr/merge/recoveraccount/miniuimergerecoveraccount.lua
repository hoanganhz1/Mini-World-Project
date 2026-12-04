local MiniUIMergeRecoverAccount = Class("MiniUIMergeRecoverAccount", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeRecoverAccount")

function MiniUIMergeRecoverAccount:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeRecoverAccountModel:new()
  self.view = ClassList.MiniUIMergeRecoverAccountView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeRecoverAccount:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeRecoverAccount:onShow()
end

function MiniUIMergeRecoverAccount:onHide()
end

function MiniUIMergeRecoverAccount:onRemove()
end

function MiniUIMergeRecoverAccount:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeRecoverAccount)
end

function MiniUIMergeRecoverAccount:onRecoverFromEmail(obj, context)
end

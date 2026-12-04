local MiniUIMergeSetPwdTips = Class("MiniUIMergeSetPwdTips", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeSetPwdTips")

function MiniUIMergeSetPwdTips:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeSetPwdTipsModel:new()
  self.view = ClassList.MiniUIMergeSetPwdTipsView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeSetPwdTips:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeSetPwdTips:onShow()
end

function MiniUIMergeSetPwdTips:onHide()
end

function MiniUIMergeSetPwdTips:onRemove()
end

function MiniUIMergeSetPwdTips:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeSetPwdTips)
end

function MiniUIMergeSetPwdTips:onSavePassword(obj, context)
  GetInst("MergeAccountMgr"):SaveMergeAccount2File(AccountManager:getUin(), AccountManager:getNickName(), self.model:getPassword())
  self:onClosePanel()
end

local MiniUIPaswdManageView = Class("MiniUIPaswdManageView", ClassList.UIBaseView)

function MiniUIPaswdManageView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIPaswdManageView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.btn_changePaswd = self.root:getChild("n97")
  widgets.btn_findUid = self.root:getChild("n96")
  widgets.text_changeBtn = self.root:getChildByPath("n97.n4")
end

function MiniUIPaswdManageView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIPaswdManageView:OnShow()
end

function MiniUIPaswdManageView:ShowBtnChangePaswdText(text)
  if text then
    self.widgets.text_changeBtn:setText(text)
  end
end

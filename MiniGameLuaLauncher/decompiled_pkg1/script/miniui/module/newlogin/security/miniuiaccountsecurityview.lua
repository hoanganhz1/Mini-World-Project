local MiniUIAccountSecurityView = Class("MiniUIAccountSecurityView", ClassList.UIBaseView)

function MiniUIAccountSecurityView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountSecurityView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.btn_accountDelete = self.root:getChild("n98")
end

function MiniUIAccountSecurityView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIAccountSecurityView:OnShow()
end

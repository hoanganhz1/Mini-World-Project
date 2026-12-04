local MiniUILoginView = Class("MiniUILoginView", ClassList.UIBaseView)

function MiniUILoginView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.title = self.root:getChild("title1")
  widgets.btn_guest = self.root:getChild("n39")
  widgets.btn_login = self.root:getChild("n38")
  widgets.btn_register = self.root:getChild("n49")
  widgets.btn_facebook = self.root:getChild("n40")
  widgets.btn_apple = self.root:getChild("n41")
  widgets.btn_google = self.root:getChild("n42")
  widgets.btn_right_line = self.root:getChild("n43")
end

function MiniUILoginView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUILoginView:OnShow()
end

function MiniUILoginView:UpdateUI(bindstate)
end

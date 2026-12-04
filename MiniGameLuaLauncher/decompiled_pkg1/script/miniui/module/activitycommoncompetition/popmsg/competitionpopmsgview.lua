local view = Class("CompetitionPopMsgView", ClassList.UIBaseView)

function view:Create(param)
  return ClassList.CompetitionPopMsgView.new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(4005)
end

function view:GetHandleNodes()
  local widgets = {}
  widgets.titleTxt = self.root:getChild("titile_activity")
  widgets.closeBtn = self.root:getChild("btn_close")
  local content = self.root:getChild("content")
  widgets.contentTxt = content:getChild("desc")
  self.widgets = widgets
end

function view:SetContent(content)
  self.widgets.contentTxt:setText(GenerateUBBStr(content))
end

function view:SetTitle(title)
  self.widgets.titleTxt:setText(title)
end

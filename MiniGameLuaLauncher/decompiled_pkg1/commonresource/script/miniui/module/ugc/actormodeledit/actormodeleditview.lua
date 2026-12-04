local ActorModelEditView = Class("ActorModelEditView", ClassList.UIBaseView)

function ActorModelEditView:Create(param)
  return ClassList.ActorModelEditView.new(param)
end

function ActorModelEditView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function ActorModelEditView:Refresh()
  self:SetVisible(true)
  self.widgets.selectFrame:setVisible(false)
  self.widgets.loadModelFrame:setVisible(false)
  self.widgets.editFrame:setVisible(false)
  self.widgets.selectModelFrame:setVisible(false)
end

function ActorModelEditView:Reset()
  self:SetVisible(false)
end

function ActorModelEditView:InitView()
  self.widgets = {}
  self.widgets.selectFrame = self.root:getChildByPath("select")
  self.widgets.loadModelFrame = self.root:getChildByPath("loadModelFrame")
  self.widgets.editFrame = self.root:getChildByPath("edit")
  self.widgets.selectModelFrame = self.root:getChildByPath("selectModelFrame")
end

function ActorModelEditView:SetVisible(flag)
  self.root:setVisible(flag)
end

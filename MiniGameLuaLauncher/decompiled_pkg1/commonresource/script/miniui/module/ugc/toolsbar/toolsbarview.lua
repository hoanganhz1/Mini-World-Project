local ToolsBarView = Class("ToolsBarView", ClassList.UIBaseView)

function ToolsBarView:Create(param)
  return ClassList.ToolsBarView.new(param)
end

function ToolsBarView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_PARENT)
  self.root:SetFrameLevel(1)
  self.root:makeFullScreen()
end

function ToolsBarView:InitView()
  self.btnAuto = self.root:getChild("btnAuto")
  self.btnAuto:setVisible(false)
end

function ToolsBarView:OnRemove()
end

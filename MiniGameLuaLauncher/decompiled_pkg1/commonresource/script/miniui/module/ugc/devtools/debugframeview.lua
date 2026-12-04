local DebugFrameView = Class("DebugFrameView", ClassList.UIBaseView)

function DebugFrameView:Create(param)
  return ClassList.DebugFrameView.new(param)
end

function DebugFrameView:Init()
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2301)
  end
end

function DebugFrameView:InitView()
  self.widgets = {}
  self.widgets.debugSwitchBtn = self.root:getChild("debugSwitchBtn")
  self.widgets.debugInfoBtn = self.root:getChild("debugInfoBtn")
  self.widgets.debugSwitchOpenText = self.root:getChildByPath("debugSwitchBtn.open")
  self.widgets.debugSwitchCloseText = self.root:getChildByPath("debugSwitchBtn.close")
end

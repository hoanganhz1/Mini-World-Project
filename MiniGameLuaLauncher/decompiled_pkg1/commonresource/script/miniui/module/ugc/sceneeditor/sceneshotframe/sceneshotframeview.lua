local SceneShotFrameView = Class("SceneShotFrameView", ClassList.UIBaseView)

function SceneShotFrameView:Create(param)
  return ClassList.SceneShotFrameView.new(param)
end

function SceneShotFrameView:Init(param)
  self.super:Init(param)
end

function SceneShotFrameView:InitView()
  self:SetHighFrameLevel()
  self.root:makeFullScreen()
end

function SceneShotFrameView:SetHighFrameLevel()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(7)
end

function SceneShotFrameView:SetVisible(flag)
  self.root:setVisible(flag)
end

local BattleDeathFrameView = Class("BattleDeathFrameView", ClassList.UIBaseView)

function BattleDeathFrameView:Create(param)
  return ClassList.BattleDeathFrameView.new(param)
end

function BattleDeathFrameView:Init(param)
  if self.root then
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(4000)
  end
end

function BattleDeathFrameView:OnStart(param)
  self.widgets.battleDeathFrameNativeAd = self.root:getChild("m2_BattleDeathFrameNativeAd")
end

function BattleDeathFrameView:setBattleDeathFrameTime(text)
  self.widgets.battleDeathFrameTime:setText(text)
end

function BattleDeathFrameView:getNativeAdWH()
  return self.widgets.battleDeathFrameNativeAd:getWidth(), self.widgets.battleDeathFrameNativeAd:getHeight(), self.root:getWidth(), self.root:getHeight()
end

function BattleDeathFrameView:Hide()
  self.root:setVisible(false)
end

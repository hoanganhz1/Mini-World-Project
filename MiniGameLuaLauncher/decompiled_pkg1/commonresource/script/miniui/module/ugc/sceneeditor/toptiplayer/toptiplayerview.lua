local TopTipLayerView = Class("TopTipLayerView", ClassList.UIBaseView)

function TopTipLayerView:Create(param)
  return ClassList.TopTipLayerView.new(param)
end

function TopTipLayerView:Init(param)
  self.super:Init(param)
end

function TopTipLayerView:InitView()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcTipsMask)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TopTipLayerView:ShowMask()
  self.widgets.mask:setVisible(true)
end

function TopTipLayerView:HideMask()
  self.widgets.mask:setVisible(false)
end

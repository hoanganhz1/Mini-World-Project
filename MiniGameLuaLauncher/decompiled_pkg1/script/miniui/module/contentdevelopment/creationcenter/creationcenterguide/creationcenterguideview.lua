local CreationCenterGuideView = Class("CreationCenterGuideView", ClassList.UIBaseView)

function CreationCenterGuideView:Create(param)
  return ClassList.CreationCenterGuideView.new(param)
end

function CreationCenterGuideView:Init(param)
  self.super:Init(param)
end

function CreationCenterGuideView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local offset = UIFrameMgr:GetScreenEdge()
  if 0 < offset then
    self.widgets.tabBg:setWidth(self.widgets.tabBg:getSourceSize().width + offset)
  end
  self.widgets.ToCondition = self.root:getChild("ToCondition")
  if self.widgets.ToCondition then
    self.widgets.ToCondition:setVisible(false)
  end
  self.widgets.BubbleUI = self.root:getChild("BubbleUI")
  if self.widgets.BubbleUI then
    self.widgets.BubbleUI:setVisible(false)
    for i = 1, 2 do
      local bubble = self.widgets.BubbleUI:getChild("Bubble" .. i)
      bubble:setVisible(false)
    end
  end
end

function CreationCenterGuideView:ShowGuideUI(showType)
  if showType == self.define.GuideTypeEnum.ToCondition then
    self.widgets.ToCondition:setVisible(true)
  elseif showType == self.define.GuideTypeEnum.BubbleUI1 or showType == self.define.GuideTypeEnum.BubbleUI2 then
    self.widgets.BubbleUI:setVisible(true)
    for i = 1, 2 do
      local bubble = self.widgets.BubbleUI:getChild("Bubble" .. i)
      bubble:setVisible(1 == i and showType == self.define.GuideTypeEnum.BubbleUI1 or 2 == i and showType == self.define.GuideTypeEnum.BubbleUI2)
    end
  end
end

function CreationCenterGuideView:HideGuideUI()
  if self.widgets.ToCondition then
    self.widgets.ToCondition:setVisible(false)
  end
  if self.widgets.BubbleUI then
    self.widgets.BubbleUI:setVisible(false)
    for i = 1, 2 do
      local bubble = self.widgets.BubbleUI:getChild("Bubble" .. i)
      bubble:setVisible(false)
    end
  end
end

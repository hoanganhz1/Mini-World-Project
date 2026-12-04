local CreationCenterGuideCtrl = Class("CreationCenterGuideCtrl", ClassList.UIBaseCtrl)

function CreationCenterGuideCtrl:Create(param)
  return ClassList.CreationCenterGuideCtrl.new(param)
end

function CreationCenterGuideCtrl:Init(param)
  self.super:Init(param)
  self.define.GuideTypeEnum = {
    ToCondition = 1,
    BubbleUI1 = 2,
    BubbleUI2 = 3,
    allCount = 3
  }
  self.haveShowUICount = 0
  if param then
    self.showType = param.showType
  end
end

function CreationCenterGuideCtrl:Start()
  self.super:Start()
  self.view:InitView()
  if self.showType then
    self:ShowGuideUI(self.showType)
  end
end

function CreationCenterGuideCtrl:Refresh()
  self.super:Refresh()
end

function CreationCenterGuideCtrl:Reset()
  self.super:Reset()
end

function CreationCenterGuideCtrl:FGUIHandleEvent(eventName)
end

function CreationCenterGuideCtrl:ToConditionCloseBtnClick(obj, context)
  self:CloseGuideUI(self.define.GuideTypeEnum.ToCondition)
end

function CreationCenterGuideCtrl:ToConditionIconBtnClick(obj, context)
  OpenDeveloperLink(1, 2)
  self:CloseGuideUI(self.define.GuideTypeEnum.ToCondition)
end

function CreationCenterGuideCtrl:BubbleUIBubbleBtnClick(obj, context)
  self:CloseGuideUI(self.define.GuideTypeEnum.BubbleUI1)
end

function CreationCenterGuideCtrl:BubbleUIBubble1GoBtnClick(obj, context)
  StartCreatingBtn_OnClick()
  self:CloseGuideUI(self.define.GuideTypeEnum.BubbleUI1)
end

function CreationCenterGuideCtrl:ShowGuideUI(showType)
  self.haveShowUICount = self.haveShowUICount + 1
  self.view:ShowGuideUI(showType)
  if showType == self.define.GuideTypeEnum.BubbleUI1 or showType == self.define.GuideTypeEnum.BubbleUI2 then
    if self.scheduler then
      GetInst("MiniUIScheduler"):unreg(self.scheduler)
      self.scheduler = nil
    end
    self.scheduler = GetInst("MiniUIScheduler"):regGloabel(function()
      GetInst("MiniUIScheduler"):unreg(self.scheduler)
      self.scheduler = nil
      self:CloseGuideUI(showType)
    end, 0, 0, 3, false)
    if showType == self.define.GuideTypeEnum.BubbleUI1 then
      local CreationCenterMainCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
      if CreationCenterMainCtrl and CreationCenterMainCtrl.view and CreationCenterMainCtrl.model then
        local posIndex = 1
        local leftData = CreationCenterMainCtrl.model:GetLeftTabData()
        for key, value in pairs(leftData) do
          if value.moduleId == 2 then
            posIndex = value.index
            break
          end
        end
        local tablist = CreationCenterMainCtrl.view.widgets.tablist
        local itemIndex = tablist:childIndexToItemIndex(posIndex)
        if itemIndex then
          local tablistPos = tablist:getPosition()
          local itemSize = {w = 205, h = 66}
          self:SetBubblePos({
            x = tablistPos.x + itemSize.w,
            y = tablistPos.y + (posIndex - 0.5) * itemSize.h
          })
        end
      end
    end
    if showType == self.define.GuideTypeEnum.BubbleUI2 then
      local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
      if mCtrl and mCtrl.view then
        local worksCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.CREATIVE_MANAGE)
        if worksCtrl and worksCtrl.view and worksCtrl.view.widgets and worksCtrl.view.widgets.worksStartBtn then
          self:SetBubble2Pos(worksCtrl.view.widgets.worksStartBtn)
        end
      end
    end
  end
end

function CreationCenterGuideCtrl:CloseGuideUI(closeType, isForceClose)
  local toCondition = self.view.widgets.ToCondition
  if closeType == self.define.GuideTypeEnum.ToCondition and toCondition and toCondition:isVisible() then
    toCondition:setVisible(false)
    self.haveShowUICount = self.haveShowUICount - 1
  end
  local bubbleUi = self.view.widgets.BubbleUI
  if (closeType == self.define.GuideTypeEnum.BubbleUI1 or closeType == self.define.GuideTypeEnum.BubbleUI2) and bubbleUi and bubbleUi:isVisible() then
    bubbleUi:setVisible(false)
    for i = 1, 2 do
      local bubble = bubbleUi:getChild("Bubble" .. i)
      bubble:setVisible(false)
    end
    self.haveShowUICount = self.haveShowUICount - 1
  end
  if isForceClose or not isForceClose and self.haveShowUICount <= 0 then
    if self.scheduler then
      GetInst("MiniUIScheduler"):unreg(self.scheduler)
      self.scheduler = nil
    end
    GetInst("CreationCenterGuideService"):CloseGuideUI()
  end
end

function CreationCenterGuideCtrl:SetBubblePos(pos)
  local bubbleUi = self.view.widgets.BubbleUI
  if bubbleUi and bubbleUi:isVisible() then
    local bubble = bubbleUi:getChild("Bubble1")
    if bubble then
      local bSizeH = bubble:getSize().height
      bubble:setPosition(pos.x, pos.y - bSizeH / 2)
    end
  end
end

function CreationCenterGuideCtrl:SetBubble2Pos(relativeNode)
  local bubbleUi = self.view.widgets.BubbleUI
  if bubbleUi and bubbleUi:isVisible() then
    local bubble = bubbleUi:getChild("Bubble2")
    if bubble then
      local pos = relativeNode:getPosition()
      bubble:setPosition(pos.x + 21, pos.y + 88)
    end
  end
end

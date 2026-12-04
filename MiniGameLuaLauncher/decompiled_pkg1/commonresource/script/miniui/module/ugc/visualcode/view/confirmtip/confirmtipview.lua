local confirmTipView = Class("confirmTipView", ClassList.UIBaseView)

function confirmTipView:Create(param)
  return ClassList.confirmTipView.new(param)
end

function confirmTipView:Init(param)
  self.super:Init(param)
end

function confirmTipView:InitView()
  self.widgets.autoWidthText = self.root:getChild("autoWidth")
  self.widgets.justHightText = self.root:getChild("justHight")
  self.widgets.bg = self.root:getChild("bg")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
end

function confirmTipView:SetShowText(text)
  self.widgets.autoWidthText:setText(text)
  self.widgets.justHightText:setText(text)
  local size1 = self.widgets.autoWidthText:getTextSize()
  local size2 = self.widgets.justHightText:getTextSize()
  local baseWidth = 496
  local baseHeight = 272
  local maxWidth, maxHeight = 654, 512
  local size, text
  if maxWidth < size1.width then
    size = size2
    text = self.widgets.justHightText
    self.widgets.autoWidthText:setVisible(false)
    self.widgets.justHightText:setVisible(true)
  else
    size = size1
    text = self.widgets.autoWidthText
    self.widgets.autoWidthText:setVisible(true)
    self.widgets.justHightText:setVisible(false)
  end
  local minTextWidth = 400
  local minTextHeight = 44
  if minTextWidth < size.width then
    baseWidth = baseWidth + size.width - minTextWidth
  end
  if minTextHeight < size.height then
    baseHeight = baseHeight + size.height - minTextHeight
  end
  baseWidth = math.min(baseWidth, maxWidth)
  baseHeight = math.min(baseHeight, maxHeight)
  self.widgets.bg:setSize(baseWidth, baseHeight)
  local bgPos = self.widgets.bg:getPosition()
  local bgSize = self.widgets.bg:getSize()
  text:setPosition(bgPos.x - size.width / 2, bgPos.y - bgSize.height / 2 + 48)
end

function confirmTipView:SetBtnInfo(leftIcon, rightIcon, leftText, rightText, leftTextColor, rightTextColor)
  if leftIcon then
    self.widgets.cancelBtn:setIcon(leftIcon)
  end
  if rightIcon then
    self.widgets.okBtn:setIcon(rightIcon)
  end
  if leftText then
    self.widgets.cancelBtn:setTitle(leftText)
  end
  local title = self.widgets.cancelBtn:getChild("title")
  if title then
    if leftTextColor and leftTextColor.r and leftTextColor.g and leftTextColor.b then
      title:setColor(leftTextColor)
    else
      title:setColor({
        r = 0,
        g = 0,
        b = 0
      })
    end
  end
  if rightText then
    self.widgets.okBtn:setTitle(rightText)
  end
  local title = self.widgets.okBtn:getChild("title")
  if title then
    if rightTextColor and rightTextColor.r and rightTextColor.g and rightTextColor.b then
      title:setColor(rightTextColor)
    else
      title:setColor({
        r = 0,
        g = 0,
        b = 0
      })
    end
  end
end

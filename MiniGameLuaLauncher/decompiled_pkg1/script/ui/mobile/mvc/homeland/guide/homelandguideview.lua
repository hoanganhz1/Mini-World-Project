local HomeLandGuideView = Class("HomeLandGuideView", ClassList.UIBaseView)

function HomeLandGuideView:Create(param)
  return ClassList.HomeLandGuideView.new(param)
end

function HomeLandGuideView:Init()
  self.Bkg = self:GetChild("Bkg", self.root)
  self.FrameMask = self:GetChild("FrameMask", self.root)
  self.FrameThumb = self:GetChild("FrameThumb", self.root)
  self.FrameTips = self:GetChild("FrameTips", self.root)
  self.FrameTipsMask = self:GetChild("BkgMask", self.FrameTips)
  self.FrameTipsIcon = self:GetChild("Icon", self.FrameTips)
  self.FrameTipsArrow = self:GetChild("Arrows", self.FrameTips)
  self.FrameTipsLine = self:GetChild("Line", self.FrameTips)
  self.FrameTipsTitle = self:GetChild("Title", self.FrameTips)
  self.FrameTipsDesc = self:GetChild("Content", self.FrameTips)
  self.ClickTip = self:GetChild("ClickTips", self.FrameTips)
  self.FrameRole = self:GetChild("FrameRole", self.root)
  self.FrameRoleIcon = self:GetChild("Icon", self.FrameRole)
end

local function applyPos(tFrame, config)
  if config.size then
    tFrame:SetSize(config.size.width, config.size.height)
  end
  if config.anchor then
    local anchor = config.anchor
    tFrame:SetPoint(anchor.point, anchor.relativeTo, anchor.relativePoint, anchor.x, anchor.y)
  end
end

function HomeLandGuideView:RefreshUI()
  local config = self.define.guideSteps[self.define.guideIndex]
  if config then
    if config.bkg then
      self.Bkg:Show()
    else
      self.Bkg:Hide()
    end
    if config.mask then
      self.FrameMask:Show()
      if config.mask.framelevel then
        self.FrameMask:SetFrameLevel(config.mask.framelevel)
      end
    else
      self.FrameMask:Hide()
    end
    if config.thumb then
      self.FrameThumb:Show()
      if config.thumb.framelevel then
        self.FrameThumb:SetFrameLevel(config.thumb.framelevel)
      end
    else
      self.FrameThumb:Hide()
    end
    if config.tips then
      self.FrameTips:Show()
      applyPos(self.FrameTips, config.tips)
      if config.tips.mask then
        self.FrameTipsMask:Hide()
        applyPos(self.FrameTipsMask, config.tips.mask)
      else
        self.FrameTipsMask:Hide()
      end
      if config.tips.title then
        self.FrameTipsTitle:Show()
        applyPos(self.FrameTipsTitle, config.tips.title)
        self.FrameTipsTitle:SetText(config.tips.title.str)
      else
        self.FrameTipsTitle:Hide()
      end
      if config.tips.line then
        self.FrameTipsLine:Show()
        applyPos(self.FrameTipsLine, config.tips.line)
      else
        self.FrameTipsLine:Hide()
      end
      if config.tips.desc then
        self.FrameTipsDesc:Show()
        applyPos(self.FrameTipsDesc, config.tips.desc)
        self.FrameTipsDesc:SetText(config.tips.desc.str)
      else
        self.FrameTipsDesc:Hide()
      end
      if config.tips.icon then
        self.FrameTipsIcon:Show()
        applyPos(self.FrameTipsIcon, config.tips.icon)
        self.FrameTipsIcon:SetTexture(config.tips.icon.imgpath)
      else
        self.FrameTipsIcon:Hide()
      end
      if config.tips.arrow then
        self.FrameTipsArrow:Show()
        applyPos(self.FrameTipsArrow, config.tips.arrow)
        self.FrameTipsArrow:SetAngle(config.tips.arrow.rotateAngle)
      else
        self.FrameTipsArrow:Hide()
      end
      if config.tips.clicktip then
        self.ClickTip:Show()
        applyPos(self.ClickTip, config.tips.clicktip)
        self.ClickTip:SetText(config.tips.clicktip.str)
        self.ClickTip:SetTextColor(config.tips.clicktip.color.r, config.tips.clicktip.color.g, config.tips.clicktip.color.b)
        self.ClickTip:SetFontSize(config.tips.clicktip.FontSize)
      else
        self.ClickTip:Hide()
      end
    else
      self.FrameTips:Hide()
    end
    if config.role then
      self.FrameRole:Show()
      applyPos(self.FrameRoleIcon, config.role)
    else
      self.FrameRole:Hide()
    end
  end
end

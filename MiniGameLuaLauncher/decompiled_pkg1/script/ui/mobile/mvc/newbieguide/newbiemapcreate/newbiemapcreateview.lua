local NewbieMapCreateView = Class("NewbieMapCreateView", ClassList.UIBaseView)

function NewbieMapCreateView:Create(params)
  return ClassList.NewbieMapCreateView.new(params)
end

function NewbieMapCreateView:Init(param)
  self.super:Init(param)
  Log("=======NewbieMapCreateView:Init()=======")
  self.widget = {}
  self.widget.mapCreateView = getglobal("NewbieMapCreate")
  self.widget.pageContainer = self:GetChild("Container", self.widget.mapCreateView)
  self.widget.leftBt = self:GetChild("PreBt", self.widget.pageContainer)
  self.widget.rightBt = self:GetChild("NextBtn", self.widget.pageContainer)
  self.widget.pageDesc = self:GetChild("PageDesc", self.widget.pageContainer)
  self.widget.pageNum = self:GetChild("PageNum", self.widget.pageContainer)
  self.widget.surBt = self:GetChild("SureBtn", self.widget.pageContainer)
  self.widget.page1 = self:GetChild("Page1", self.widget.pageContainer)
  self.widget.page2 = self:GetChild("Page2", self.widget.pageContainer)
end

function NewbieMapCreateView:Show()
  Log("=======NewbieMapCreateView:Show()=======")
end

function NewbieMapCreateView:Refresh()
  Log("=======NewbieMapCreateView:Refresh()=======")
end

function NewbieMapCreateView:RefreshLeftBtShow(bShow)
  if bShow then
    if not self.widget.leftBt:IsShown() then
      self.widget.leftBt:Show()
    end
  elseif self.widget.leftBt:IsShown() then
    self.widget.leftBt:Hide()
  end
end

function NewbieMapCreateView:RefreshRightBtShow(bShow)
  if bShow then
    if not self.widget.rightBt:IsShown() then
      self.widget.rightBt:Show()
    end
  elseif self.widget.rightBt:IsShown() then
    self.widget.rightBt:Hide()
  end
end

function NewbieMapCreateView:RefreshSureBtShow(bShow)
  if bShow then
    if not self.widget.surBt:IsShown() then
      self.widget.surBt:Show()
    end
  elseif self.widget.surBt:IsShown() then
    self.widget.surBt:Hide()
  end
end

function NewbieMapCreateView:RefreshIndexViewShow(showIndex)
  if not self.widget.page1 or not self.widget.page2 then
    return
  end
  local curShowIndex = showIndex or 1
  if curShowIndex == 1 then
    self.widget.page1:Show()
    self.widget.page2:Hide()
  else
    self.widget.page1:Hide()
    self.widget.page2:Show()
  end
end

function NewbieMapCreateView:RefreshMainContent(cfg)
  if not cfg then
    return Log("RefreshMainContent cfg is nil")
  end
  self:RefreshPageDesc(cfg.pageDesc)
  if cfg.images then
    self:RefreshFirstPage(cfg)
  else
    self:RefreshOtherPage(cfg)
  end
end

function NewbieMapCreateView:RefreshFirstPage(cfg)
  local page = self.widget.page1
  if not page then
    return
  end
  local modelName = "Model"
  local modelBkgName = "Bkg"
  local modelSBkgName = "SmallBkg"
  local modelBigTipName = "BigTip"
  local modelSmallTipName = "SmallTip"
  local modelSmallTipMaxNum = 3
  local model, modelBkg, modelSBkg, modelBigTip, modelSmallTip
  local intervalV1 = 30
  local intervalV2 = 7
  local realIntervalV = 0
  local posStartY = 0
  for index = 1, #cfg.images do
    realIntervalV = intervalV1
    posStartY = intervalV1
    model = self:GetChild(modelName .. index, page)
    if model then
      modelBkg = self:GetChild(modelBkgName, model)
      if modelBkg then
        modelBkg:SetTexture(cfg.images[index], true)
      end
      modelSBkg = self:GetChild(modelSBkgName, model)
      if modelSBkg then
        modelSBkg:SetTextureHuiresXml("ui/mobile/texture0/noviceguide.xml")
        modelSBkg:SetTexUV(cfg.sgs[index])
      end
      if cfg.text and cfg.text[index] then
        modelBigTip = self:GetChild(modelBigTipName, model)
        if modelBigTip then
          modelBigTip:SetText(cfg.text[index][1] or "")
        end
        if 3 < #cfg.text[index] then
          realIntervalV = intervalV1 * 0.5
          posStartY = realIntervalV
        end
        for i = 1, modelSmallTipMaxNum do
          modelSmallTip = self:GetChild(modelSmallTipName .. i, model)
          if modelBigTip and modelSmallTip then
            if cfg.text[index][i + 1] then
              modelSmallTip:SetPoint("topleft", modelBigTip:GetName(), "bottomleft", 0, posStartY)
              modelSmallTip:Show()
              modelSmallTip:SetText(cfg.text[index][i + 1])
            else
              modelSmallTip:Hide()
            end
            posStartY = posStartY + (intervalV2 + modelSmallTip:GetHeight())
          end
        end
      end
    end
  end
end

function NewbieMapCreateView:RefreshOtherPage(cfg)
  local page = self.widget.page2
  if not page then
    return
  end
  local contentName = "Content"
  local capctureBkgName = "CapctureBkg"
  local fingerArrowName = "FingerArrow"
  local descFrameName = "Desc"
  local detailName = "Detail"
  local pointArrowName = "PointArrow"
  local descMaxNum = 3
  local content, capctureBkg, descFrame, detail, fingerArrow, pointArrow
  local arrowOffsetX = 0
  content = self:GetChild(contentName, page)
  if content and cfg.text and cfg.text[1] then
    for i = 1, descMaxNum do
      descFrame = self:GetChild(descFrameName .. i, content)
      if descFrame then
        detail = self:GetChild(detailName, descFrame)
        if detail then
          if cfg.text[1][i] then
            detail:Show()
            detail:SetText(cfg.text[1][i])
          else
            detail:Hide()
          end
        end
      end
    end
  end
  capctureBkg = self:GetChild(capctureBkgName, content)
  if capctureBkg and cfg.capBg then
    capctureBkg:SetTexture(cfg.capBg, true)
  end
  fingerArrow = self:GetChild(fingerArrowName, page)
  if fingerArrow then
    if not cfg.arrow then
      fingerArrow:Hide()
    else
      fingerArrow:Show()
      fingerArrow:SetWidth(cfg.arrow.w or 170)
      fingerArrow:SetHeight(cfg.arrow.h or 64)
      pointArrow = self:GetChild(pointArrowName, fingerArrow)
      if pointArrow then
        pointArrow:SetAngle(cfg.arrow.angle or 0)
        arrowOffsetX = pointArrow:GetAnchorOffsetX()
        pointArrow:SetAnchorOffset(arrowOffsetX, cfg.arrow.aPY or 0)
      end
      fingerArrow:SetAnchorOffset(cfg.arrow.px or 0, cfg.arrow.py or 0)
    end
  end
end

function NewbieMapCreateView:RefreshPageNum(curPageIndex, totalPageNum)
  if self.widget.pageNum and self.widget.pageNum:IsShown() then
    self.widget.pageNum:SetText(curPageIndex .. "/" .. totalPageNum)
  end
end

function NewbieMapCreateView:RefreshPageDesc(desc)
  if self.widget.pageDesc and self.widget.pageDesc:IsShown() then
    self.widget.pageDesc:SetText(desc or "")
  end
end

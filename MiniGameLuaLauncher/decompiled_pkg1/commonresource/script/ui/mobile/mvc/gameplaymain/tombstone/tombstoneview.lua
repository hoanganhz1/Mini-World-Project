local TombStoneView = Class("TombStoneView", ClassList.UIBaseView)

function TombStoneView:Create(param)
  return ClassList.TombStoneView.new(param)
end

function TombStoneView:Init()
  self.tombStoneTitle = self:GetChild("EditTitle")
  self.tombStoneTitleBg = self:GetChild("LinkEditBkg")
  self.tombStoneFontStringTitle = self:GetChild("TitleStr")
  self.tombStoneContent1 = self:GetChild("Content1")
  self.tombStoneContent2 = self:GetChild("Content2")
  self.tombStoneSaveBtn = self:GetChild("SaveBtn")
  self.tombStoneCloseBtn = self:GetChild("CloseBtn")
  self.tombStoneEmptyBg = self:GetChild("EmptyBg")
  self.tombStoneMask = self:GetChild("Mask")
  self.tombStoneNewMask = self:GetChild("NewMask")
  self.tombStoneLine = self:GetChild("Line")
  self.tombStonePattern = self:GetChild("Pattern")
  self.tombStoneNewTitle = self:GetChild("NewTitle")
  self.tombStoneNewContent = self:GetChild("NewContent")
end

function TombStoneView:GetEditTitleContent()
  if self.tombStoneTitle:IsShown() then
    return self.tombStoneTitle:GetText()
  elseif self.tombStoneFontStringTitle:IsShown() then
    return self.tombStoneFontStringTitle:GetText()
  end
end

function TombStoneView:SetEditTitleContent(titleStr)
  if self.tombStoneTitle:IsShown() then
    self.tombStoneTitle:SetText(titleStr)
  elseif self.tombStoneFontStringTitle:IsShown() then
    self.tombStoneFontStringTitle:SetText(titleStr)
  end
end

function TombStoneView:SetContent1(str1)
  self.tombStoneContent1:SetText(str1)
end

function TombStoneView:SetContent2(str2)
  self.tombStoneContent2:SetText(str2)
end

function TombStoneView:EnableEidtTitle(flag)
  self.tombStoneTitle:enableEdit(flag)
end

function TombStoneView:ShowTitleFrameByType(isCanEdit)
  if isCanEdit then
    self.tombStoneTitleBg:Show()
    self.tombStoneTitle:Show()
    self.tombStoneFontStringTitle:Hide()
    self.tombStoneSaveBtn:Show()
  else
    self.tombStoneTitle:Hide()
    self.tombStoneTitleBg:Hide()
    self.tombStoneSaveBtn:Hide()
    self.tombStoneFontStringTitle:Show()
  end
end

function TombStoneView:ShowOrHideEmptyBg(isShow)
  if isShow then
    self.tombStoneEmptyBg:Show()
  else
    self.tombStoneEmptyBg:Hide()
  end
end

function TombStoneView:UpdateShowUI(blockid)
  if blockid == 585 or blockid == 586 then
    self.tombStoneMask:Hide()
    self.tombStoneNewMask:Show()
    self:ShowOrHideEmptyBg(false)
    self.tombStoneFontStringTitle:Hide()
    self.tombStoneCloseBtn:SetPoint("bottomright", "TombStoneNewMask", "bottomright", -147, -607)
    if blockid == 586 then
      self.tombStoneLine:Show()
      self.tombStonePattern:Hide()
      self.tombStoneNewTitle:Show()
      self.tombStoneNewContent:Show()
      if OpenContainer and OpenContainer.getTombStoneTitle and OpenContainer.getTombStoneContent then
        self.tombStoneNewTitle:SetText(OpenContainer:getTombStoneTitle())
        self.tombStoneNewContent:SetText(OpenContainer:getTombStoneContent())
      end
    else
      self.tombStoneLine:Hide()
      self.tombStonePattern:Show()
      self.tombStoneNewTitle:Hide()
      self.tombStoneNewContent:Hide()
    end
  else
    self.tombStoneMask:Show()
    self.tombStoneNewMask:Hide()
    self:ShowOrHideEmptyBg(true)
    self.tombStoneFontStringTitle:Show()
    self.tombStoneCloseBtn:SetPoint("topright", "TombStoneMask", "topright", -3, 85)
    self.tombStoneLine:Hide()
    self.tombStonePattern:Hide()
    self.tombStoneNewTitle:Hide()
    self.tombStoneNewContent:Hide()
  end
end

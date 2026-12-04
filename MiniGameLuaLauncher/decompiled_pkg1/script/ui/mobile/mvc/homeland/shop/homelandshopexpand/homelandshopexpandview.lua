local HomelandShopExpandView = Class("HomelandShopExpandView", ClassList.UIBaseView)

function HomelandShopExpandView:Create(param)
  return ClassList.HomelandShopExpandView.new(param)
end

function HomelandShopExpandView:Init()
  self.leftPanel = getglobal("HomelandShopExpandLeft")
  self.leftLv = getglobal("HomelandShopExpandLeftLv")
  self.leftSize = getglobal("HomelandShopExpandLeftSize")
  self.leftIcon = getglobal("HomelandShopExpandLeftIcon")
  self.upgradeBtn = getglobal("HomelandShopExpandLeftUpgradeBtn")
  self.leftPriceIcon = getglobal("HomelandShopExpandLeftUpgradeBtnPriceIcon")
  self.leftPriceNum = getglobal("HomelandShopExpandLeftUpgradeBtnPriceNum")
  self.leftDesc = getglobal("HomelandShopExpandLeftDesc")
  self.rightPanel = getglobal("HomelandShopExpandRight")
  self.rightLv = getglobal("HomelandShopExpandRightLv")
  self.rightSize = getglobal("HomelandShopExpandRightSize")
  self.rightIcon = getglobal("HomelandShopExpandRightIcon")
  self.rightDesc = getglobal("HomelandShopExpandRightDesc")
  self.fullPanel = getglobal("HomelandShopExpandFullLevel")
  self.fullLv = getglobal("HomelandShopExpandFullLevelLv")
  self.fullSize = getglobal("HomelandShopExpandFullLevelSize")
  self.fullIcon = getglobal("HomelandShopExpandFullLevelIcon")
end

function HomelandShopExpandView:InitView()
  self.leftPanel:Hide()
  self.rightPanel:Hide()
  self.fullPanel:Hide()
end

function HomelandShopExpandView:UpdatePanel(curLvData, nextLvData, isFullLv)
  if isFullLv then
    self.leftPanel:Hide()
    self.rightPanel:Hide()
    self.fullPanel:Show()
    self.fullLv:SetText(GetS(curLvData.Title))
    self.fullSize:SetText(GetS(curLvData.BuildSize))
    self.fullIcon:SetTexture("ui/mobile/texture0/bigtex/img_home_lv" .. curLvData.BuildID .. ".png")
  else
    self.leftPanel:Show()
    self.rightPanel:Show()
    self.fullPanel:Hide()
    self.leftLv:SetText(GetS(curLvData.Title))
    self.leftSize:SetText(GetS(curLvData.BuildSize))
    self.leftIcon:SetTexture("ui/mobile/texture0/bigtex/img_home_lv" .. curLvData.BuildID .. ".png")
    homelandFrameCostIconDeal(self.leftPriceIcon, nextLvData.CostType, nextLvData.CostItemID)
    self.leftPriceNum:SetText(nextLvData.CostNum)
    self.leftDesc:SetText(GetS(41604, nextLvData.NeedHomeLv))
    local textw = self.leftPriceNum:GetTextExtentWidth(self.leftPriceNum:GetText())
    self.leftPriceIcon:SetPoint("bottom", self.upgradeBtn:GetName(), "bottom", -textw / 2 - 1, -16)
    self.rightLv:SetText(GetS(nextLvData.Title))
    self.rightSize:SetText(GetS(nextLvData.BuildSize))
    self.rightIcon:SetTexture("ui/mobile/texture0/bigtex/img_home_lv" .. nextLvData.BuildID .. ".png")
    self.rightDesc:SetText(GetS(41605, nextLvData.Add or 0))
  end
end

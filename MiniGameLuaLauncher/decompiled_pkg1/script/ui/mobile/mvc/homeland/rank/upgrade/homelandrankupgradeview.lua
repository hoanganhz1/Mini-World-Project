local HomelandRankUpgradeView = Class("HomelandRankUpgradeView", ClassList.UIBaseView)

function HomelandRankUpgradeView:Create(param)
  return ClassList.HomelandRankUpgradeView.new(param)
end

function HomelandRankUpgradeView:Init()
  getglobal("HomelandRankUpgradeBodyTitleName"):SetText(GetS(41314))
  self.CurrentLvFont = getglobal("HomelandRankUpgradeBodyCurrentLvFont")
  self.NextLvFont = getglobal("HomelandRankUpgradeBodyNextLvFont")
  self.CurAnimalsFont = getglobal("HomelandRankUpgradeBodyCurAnimalsFont")
  self.NextAnimalsFont = getglobal("HomelandRankUpgradeBodyNextAnimalsFont")
  self.MaterialTitle = getglobal("HomelandRankUpgradeBodyMaterialTitle")
  self.MaterialBkg = getglobal("HomelandRankUpgradeBodyMaterialBkg")
  self.MaterialIcon = getglobal("HomelandRankUpgradeBodyMaterialIcon")
  self.MaterialNum = getglobal("HomelandRankUpgradeBodyMaterialNum")
  self.MaterialBtn = getglobal("HomelandRankUpgradeBodyMaterialBtn")
  self.Tips = getglobal("HomelandRankUpgradeBodyTips")
  self.Arrow1 = getglobal("HomelandRankUpgradeBodyArrow1")
  self.Arrow2 = getglobal("HomelandRankUpgradeBodyArrow2")
  self.HomelandLv = getglobal("HomelandRankUpgradeBodyHomelandLv")
  self.HomelandLvTitle = getglobal("HomelandRankUpgradeBodyHomelandLvTitle")
  self.headIcon = getglobal("HomelandRankUpgradeBodyIcon")
  self.CostIcon = getglobal("HomelandRankUpgradeBodyUpgradeBtnIcon")
  self.CostNum = getglobal("HomelandRankUpgradeBodyUpgradeBtnNum")
  self.upgradebtn = getglobal("HomelandRankUpgradeBodyUpgradeBtn")
  self.maxTexture = getglobal("HomelandRankUpgradeBodyMaxTexture")
  self.maxTextureTip = getglobal("HomelandRankUpgradeBodyMaxTextureTip")
end

function HomelandRankUpgradeView:UpdateFrameInfo(viewData, nextData)
  print("HomelandRankUpgradeView:UpdateFrameInfo", viewData)
  self.CurrentLvFont:SetText(viewData.Level .. " " .. GetS(479))
  self.CurAnimalsFont:SetText(viewData.AnimalMaxNum)
  if viewData.ConditionHomeLv then
    self.Tips:Show()
    self.Tips:SetText(GetS(43017, viewData.ConditionHomeLv), 61, 69, 70)
    local curHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    local homeColor = curHomeLv < viewData.ConditionHomeLv and "#cEF2D2D" or "#c0AAA1A"
    local levelText = homeColor .. curHomeLv .. "#c3D4546/" .. viewData.ConditionHomeLv
    self.HomelandLv:SetText(levelText)
  else
    self.Tips:SetText(GetS(43037), 61, 69, 70)
  end
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    local iconPath = "ui/roleicons/" .. def.Icon .. ".png"
    self.headIcon:SetTexture(iconPath, true)
  end
  if viewData.NextLevel and viewData.Level < viewData.NextLevel then
    self.MaterialBtn:Enable(true)
    self.Arrow1:Show()
    self.Arrow2:Show()
    self.NextLvFont:Show()
    self.NextAnimalsFont:Show()
    self.MaterialTitle:Show()
    self.MaterialBkg:Show()
    self.MaterialIcon:Show()
    self.MaterialNum:Show()
    self.maxTexture:Hide()
    self.maxTextureTip:Hide()
    self.HomelandLvTitle:Show()
    self.HomelandLv:Show()
    self.NextLvFont:SetText(nextData.Level .. " " .. GetS(479))
    self.NextAnimalsFont:SetText(nextData.AnimalNum)
    local def = ItemDefCsv:get(viewData.CostItemID)
    if def then
      self.MaterialBtn:SetClientID(viewData.CostItemID)
      SetItemIcon(self.MaterialIcon, viewData.CostItemID)
      local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(viewData.CostItemID)
      local needNum = viewData.CostItemNum or 0
      local color = ""
      if nowNum < needNum then
        color = "#cEF2D2D"
      else
        color = "#c3D4546"
      end
      self.MaterialNum:SetText(color .. tostring(nowNum) .. "#n#c3D4546/" .. tostring(needNum))
    else
      self.MaterialIcon:Hide()
      self.MaterialNum:Hide()
    end
    self.upgradebtn:Show()
    homelandFrameCostIconDeal(self.CostIcon, viewData.CostType)
    self.CostNum:SetText(viewData.CostNum)
  else
    self.MaterialBtn:Disable(true)
    self.Arrow1:Hide()
    self.Arrow2:Hide()
    self.NextLvFont:Hide()
    self.NextAnimalsFont:Hide()
    self.MaterialTitle:Hide()
    self.MaterialBkg:Hide()
    self.MaterialIcon:Hide()
    self.HomelandLvTitle:Hide()
    self.HomelandLv:Hide()
    self.MaterialNum:Hide()
    self.maxTexture:Show()
    self.maxTextureTip:Show()
    self.upgradebtn:Hide()
    self.HomelandLv:SetText("#c3D4546" .. GetInst("HomeLandDataManager"):GetMasterHomeLevel())
  end
end

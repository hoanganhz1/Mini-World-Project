local FarmlandUnlockView = Class("FarmlandUnlockView", ClassList.UIBaseView)
local ScreenHeight_View = 0

function FarmlandUnlockView:Create(param)
  return ClassList.FarmlandUnlockView.new(param)
end

function FarmlandUnlockView:Init()
  self.titleText = getglobal("FarmlandUnlockTopPanelName")
  self.tips = getglobal("FarmlandUnlockTip")
  self.curLand = getglobal("FarmlandUnlockCurLand")
  self.nextLand = getglobal("FarmlandUnlockNextLand")
  self.Arrow = getglobal("FarmlandUnlockArrow1")
  self.levelTitle = getglobal("FarmlandUnlockLevelTitle")
  self.levelInfo = getglobal("FarmlandUnlockLevel")
  self.meterialBtn = getglobal("FarmlandUnlockMaterialBtn")
  self.materialTitle = getglobal("FarmlandUnlockMaterialTitle")
  self.materialBkg = getglobal("FarmlandUnlockMaterialBkg")
  self.materialIcon = getglobal("FarmlandUnlockMaterialIcon")
  self.materialNum = getglobal("FarmlandUnlockMaterialNum")
  self.upBtn = getglobal("FarmlandUnlockOkBtn")
  self.CostIcon = getglobal("FarmlandUnlockOkBtnCostIcon")
  self.CostNum = getglobal("FarmlandUnlockOkBtnCostText")
  self.okbtnTxt = getglobal("FarmlandUnlockOkBtnUp")
  self.top = getglobal("FarmlandUnlockTopPanel")
  self.headIcon = getglobal("FarmlandUnlockIcon")
  self.maxTexture = getglobal("FarmlandUnlockMaxTexture")
  self.maxTextureTip = getglobal("FarmlandUnlockMaxTextureTip")
  self:ScaleAdjust()
end

function FarmlandUnlockView:SetTitleText()
  self.titleText:SetText(GetS(41253))
end

function FarmlandUnlockView:SetUnlockInfo(farmlandId)
  local farmDef = DefMgr:getFarmInfoDef(farmlandId)
  self.curLand:SetText(farmlandId)
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    local iconPath = "ui/roleicons/" .. def.Icon .. ".png"
    self.headIcon:SetTexture(iconPath, true)
  end
  if farmDef then
    local needHomeLv = farmDef.NeedHomeLv
    local curHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    local costType = farmDef.CostType
    local costNum = farmDef.CostNum
    local homeColor = needHomeLv > curHomeLv and "#cEF2D2D" or "#c0AAA1A"
    local levelText = homeColor .. curHomeLv .. "#c3D4546/" .. needHomeLv
    self.nextLand:Show()
    self.materialTitle:Show()
    self.materialBkg:Show()
    self.materialIcon:Show()
    self.materialNum:Show()
    self.Arrow:Show()
    self.meterialBtn:Enable(true)
    local tipsText = GetS(43008, needHomeLv)
    self.tips:SetText(tipsText, 61, 69, 70)
    self.nextLand:SetText(farmDef.FarmlandID + 1)
    self.levelInfo:SetText(levelText)
    local def = ItemDefCsv:get(farmDef.CostItemID)
    if def then
      self.meterialBtn:SetClientID(farmDef.CostItemID)
      SetItemIcon(self.materialIcon, farmDef.CostItemID)
      local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(farmDef.CostItemID)
      local needNum = farmDef.CostItemNum or 0
      local color = ""
      if nowNum < needNum then
        color = "#cEF2D2D"
      else
        color = "#c3D4546"
      end
      self.materialNum:SetText(color .. tostring(nowNum) .. "#n#c3D4546/" .. tostring(needNum))
    else
      self.materialIcon:Hide()
      self.materialNum:Hide()
    end
    self.levelTitle:Show()
    self.levelInfo:Show()
    self.CostIcon:Show()
    self.CostNum:Show()
    self.upBtn:Show()
    self.maxTexture:Hide()
    self.maxTextureTip:Hide()
    self.okbtnTxt:Show()
    homelandFrameCostIconDeal(self.CostIcon, costType)
    self.CostNum:SetText(costNum)
    local textw = self.CostNum:GetTextExtentWidth(self.CostNum:GetText())
    self.CostIcon:SetPoint("center", self.upBtn:GetName(), "center", -textw / 2 - 1, 13)
    if get_game_lang() == gb_enumLang.LANGUAGE_THA then
      self.CostNum:SetPoint("left", self.CostIcon:GetName(), "right", 2, 0)
    else
      self.CostNum:SetPoint("left", self.CostIcon:GetName(), "right", 2, 0)
    end
  else
    self.tips:SetText(GetS(43036), 61, 69, 70)
    self.levelInfo:Hide()
    self.nextLand:Hide()
    self.materialTitle:Hide()
    self.materialBkg:Hide()
    self.materialIcon:Hide()
    self.materialNum:Hide()
    self.Arrow:Hide()
    self.CostIcon:Hide()
    self.CostNum:Hide()
    self.upBtn:Hide()
    self.levelTitle:Hide()
    self.maxTexture:Show()
    self.maxTextureTip:Show()
    self.okbtnTxt:Hide()
    self.meterialBtn:Disable(false)
  end
end

function FarmlandUnlockView:ScaleAdjust()
  local fScale = UIFrameMgr:GetScreenScale()
  if ScreenHeight_View == GetScreenHeight() / fScale then
    return
  end
  ScreenHeight_View = GetScreenHeight() / fScale
  local offsetHeight = getglobal("FarmlandUnlockBoard"):GetRealHeight2() + self.top:GetRealHeight2() - 10
  self.top:SetPoint("top", self.top:GetParent(), "top", 0, (ScreenHeight_View - offsetHeight) / 2)
end

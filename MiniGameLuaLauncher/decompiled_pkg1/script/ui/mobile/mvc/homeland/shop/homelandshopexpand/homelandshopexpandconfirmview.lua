local HomelandShopExpandConfirmView = Class("HomelandShopExpandConfirmView", ClassList.UIBaseView)

function HomelandShopExpandConfirmView:Create(param)
  return ClassList.HomelandShopExpandConfirmView.new(param)
end

function HomelandShopExpandConfirmView:Init()
  getglobal("HomelandShopExpandConfirmTitleFrameName"):SetText(GetS(41093))
  self.icon = getglobal("HomelandShopExpandConfirmInfoIcon")
  self.tips = getglobal("HomelandShopExpandConfirmInfoTips")
  self.materialTitle = getglobal("HomelandShopExpandConfirmInfoCostText")
  self.materialBkg = getglobal("HomelandShopExpandConfirmInfoCostIconBkg")
  self.materialIcon = getglobal("HomelandShopExpandConfirmInfoCostIcon")
  self.materialNum = getglobal("HomelandShopExpandConfirmInfoCostNum")
  self.moneyIcon = getglobal("HomelandShopExpandConfirmSureBtnCostIcon")
  self.moneyNum = getglobal("HomelandShopExpandConfirmSureBtnCostText")
  self.btnSure = getglobal("HomelandShopExpandConfirmSureBtn")
  self.maxInfo = getglobal("HomelandShopExpandConfirmSureBtnMax")
  self.materialDetailsFrame = getglobal("HomelandShopExpandConfirmMaterialDetails")
  self.materialDetailsIcon = self:GetChild("Icon", self.materialDetailsFrame)
  self.materialDetailsName = self:GetChild("Name", self.materialDetailsFrame)
  self.materialDetailsDesc = self:GetChild("Desc", self.materialDetailsFrame)
end

function HomelandShopExpandConfirmView:InitView(data)
  if not data then
    self.materialTitle:Hide()
    self.materialBkg:Hide()
    self.materialIcon:Hide()
    self.materialNum:Hide()
    self.moneyIcon:Hide()
    self.moneyNum:Hide()
    self.maxInfo:Show()
    self.btnSure:Disable()
  else
    self.materialTitle:Show()
    self.moneyIcon:Show()
    self.moneyNum:Show()
    self.maxInfo:Hide()
    self.btnSure:Enable()
    local costId = data.CostItemID
    local costNum = data.CostNum
    local costType = data.CostType
    self.icon:SetTexture("ui/mobile/texture0/bigtex/img_home_lv" .. data.BuildID .. ".png")
    self.tips:SetText(GetS(55742) .. "Lv." .. (data.NeedHomeLv or 0))
    local materialType = data.CostItemID
    local itemDef = ItemDefCsv:get(costId)
    if itemDef then
      self.materialBkg:Show()
      self.materialIcon:Show()
      self.materialNum:Show()
      SetItemIcon(self.materialIcon, costId)
      local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(costId)
      local needNum = data.CostItemNum or 0
      local color = ""
      if nowNum < needNum then
        color = "#cEF2D2D"
      else
        color = "#c3D4546"
      end
      self.materialNum:SetText(color .. tostring(nowNum) .. "#n#c3D4546/" .. tostring(needNum))
      SetItemIcon(self.materialDetailsIcon, costId)
      self.materialDetailsName:SetText(itemDef.Name)
      self.materialDetailsDesc:SetText(itemDef.Desc)
    else
      self.materialBkg:Hide()
      self.materialIcon:Hide()
      self.materialNum:Hide()
    end
    homelandFrameCostIconDeal(self.moneyIcon, data.CostType)
    self.moneyNum:SetText(costNum)
  end
end

function HomelandShopExpandConfirmView:setMaterialDetails(visible)
  if visible then
    self.materialDetailsFrame:Show()
  else
    self.materialDetailsFrame:Hide()
  end
end

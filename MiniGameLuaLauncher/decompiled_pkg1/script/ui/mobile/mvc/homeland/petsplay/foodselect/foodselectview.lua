local FoodSelectView = Class("FoodSelectView", ClassList.UIBaseView)

function FoodSelectView:Create(param)
  return ClassList.FoodSelectView.new(param)
end

function FoodSelectView:Init()
  self.EmptyIcon = getglobal("FoodSelectEmptyIcon")
  self.EmptyTip = getglobal("FoodSelectEmptyTip")
  self.FoodSelectTip = getglobal("FoodSelectTip")
  self.listview = getglobal("FoodSelectListView")
  self.lastSelectFoodUI = nil
end

function FoodSelectView:Reset()
  self.lastSelectFoodUI = nil
end

function FoodSelectView:ShowUI(isEmpty)
  if isEmpty then
    self.EmptyIcon:Show()
    self.EmptyTip:Show()
    self.listview:Hide()
    self.FoodSelectTip:Hide()
  else
    self.EmptyIcon:Hide()
    self.EmptyTip:Hide()
    self.listview:Show()
    self.FoodSelectTip:Show()
  end
end

function FoodSelectView:ShowTotalWeightUI(weight, Maxbear_load)
  local str = "#c0aaa1a" .. weight .. "#n"
  if Maxbear_load < weight then
    str = "#cef2d2d" .. weight .. "#n"
  end
  self.FoodSelectTip:SetText(GetS(41687, str, Maxbear_load))
end

function FoodSelectView:RefreshList()
  local def = self.define.listViewDef
  self.listview:initData(def.listWidth, def.listHeight, 5, 1, false)
end

function FoodSelectView:ResetCellData(cell, data, state, selectedPetData)
  if data then
    local FoodIcon = self:GetChild("FoodIcon", cell)
    local FoodName = self:GetChild("FoodName", cell)
    local FoodDesc = self:GetChild("FoodDesc", cell)
    local Edit = self:GetChild("Edit", cell)
    local Bkg = self:GetChild("Bkg", cell)
    local SelectTag = self:GetChild("SelectTag", cell)
    local IconBkg = self:GetChild("IconBkg", cell)
    local FoodCount = self:GetChild("FoodCount", cell)
    local id = data.id or data.item_id
    local itemDef = ItemDefCsv:get(id)
    FoodIcon:SetTexture("items/" .. itemDef.Icon .. ".png")
    FoodName:SetText(itemDef.Name)
    FoodDesc:SetText(itemDef.Desc, 101, 116, 118)
    Edit:SetText(data.num)
    local itemnum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(id)
    if itemnum then
      FoodCount:SetText(itemnum)
    end
    local FoodWeight = self:GetChild("FoodWeight", cell)
    local FoodEnergy = self:GetChild("FoodEnergy", cell)
    if data.goods_extend and data.goods_extend.weight and data.goods_extend.power then
      FoodWeight:SetText(GetS(41686, data.goods_extend.weight))
      FoodEnergy:SetText(GetS(41700, data.goods_extend.power))
    end
    self:ShowSelectedState(cell, data.sid or data.goods_id, state, selectedPetData)
  end
end

function FoodSelectView:ShowSelectedState(cell, sid, state, selectedPetData)
  if cell then
    local Bkg = self:GetChild("Bkg", cell)
    local IconBkg = self:GetChild("IconBkg", cell)
    local FoodIcon = self:GetChild("FoodIcon", cell)
    local SelectBkg = self:GetChild("SelectBkg", cell)
    local SelectTag = self:GetChild("SelectTag", cell)
    local EditBkg = self:GetChild("EditBkg", cell)
    local Edit = self:GetChild("Edit", cell)
    local AddBtn = self:GetChild("AddBtn", cell)
    local SubtractBtn = self:GetChild("SubtractBtn", cell)
    Bkg:SetGray(false)
    IconBkg:SetGray(false)
    FoodIcon:SetGray(false)
    Edit:Hide()
    EditBkg:Hide()
    AddBtn:Hide()
    SubtractBtn:Hide()
    SelectBkg:Hide()
    SelectTag:Hide()
    if state == 1 then
      Edit:Show()
      EditBkg:Show()
      AddBtn:Show()
      SubtractBtn:Show()
      SelectBkg:Show()
      if self.lastSelectFoodUI and self.lastSelectFoodUI:GetClientID() ~= cell:GetClientID() then
        self:ShowSelectedState(self.lastSelectFoodUI, false)
      end
      self.lastSelectFoodUI = cell
    elseif state == 3 then
      Bkg:SetGray(true)
      IconBkg:SetGray(true)
      FoodIcon:SetGray(true)
      Edit:Show()
      EditBkg:Show()
      SelectTag:Show()
    elseif state == 4 then
      Bkg:SetGray(true)
      IconBkg:SetGray(true)
      FoodIcon:SetGray(true)
      Edit:Show()
      EditBkg:Show()
    end
    if selectedPetData and selectedPetData.sid and selectedPetData.sid == sid then
      Edit:SetText(selectedPetData.num)
      if 1 < selectedPetData.num then
        SubtractBtn:Enable(true)
      else
        SubtractBtn:Disable(true)
      end
      if selectedPetData.num < selectedPetData.maxNum then
        AddBtn:Enable(true)
      else
        AddBtn:Disable(true)
      end
    end
  end
end

local AltarAwardsEditView = Class("AltarAwardsEditView", ClassList.UIBaseView)

function AltarAwardsEditView:Create(param)
  return ClassList.AltarAwardsEditView.new(param)
end

function AltarAwardsEditView:Init(param)
  self.root = getglobal(param.define.uiName)
  self.define = param.define
  local top2Node = self:GetChild("Top2", self.root)
  local item = self:GetChild("Item1", top2Node)
  self.txtNum = self:GetChild("MaterialCount", top2Node)
  self.item = {}
  self.item.icon = self:GetChild("Icon", item)
  self.item.num = self:GetChild("Count", item)
  self.item.durbkg = self:GetChild("DurBkg", item)
  self.item.durbar = self:GetChild("Duration", item)
  self.btn = self:GetChild("BtnSave", top2Node)
  self.itemName = self:GetChild("Title2", top2Node)
end

function AltarAwardsEditView:freshList(data)
  self:_updateGridItem(self.item.icon, self.item.num, self.item.durbkg, self.item.durbar, data.obId)
  local str = data.curCount .. "/" .. data.obCount
  local bEnable = data.curCount >= data.obCount
  if not bEnable then
    str = "#cEF2D2D" .. data.curCount .. "#n/" .. data.obCount
  end
  self.txtNum:SetText(str, 61, 69, 70)
  self.btn:SetGray(not bEnable)
  self.item.icon:SetGray(not bEnable)
  local def = ItemDefCsv:get(data.obId)
  if def and self.itemName then
    self.itemName:SetText(def.Name)
  end
end

function AltarAwardsEditView:_updateGridItem(iconbtn, numtext, durbkg, dur, itemid)
  if not itemid or itemid == 0 then
    iconbtn:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    numtext:SetText("")
    durbkg:Hide()
    dur:Hide()
    return
  end
  SetItemIcon(iconbtn, itemid, "")
  iconbtn:SetOverlay(false)
  numtext:SetText("")
  durbkg:Hide()
  dur:Hide()
end

function AltarAwardsEditView:Close()
  self.root:Hide()
end

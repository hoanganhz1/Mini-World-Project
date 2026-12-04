local shopMountsWarehouseView = Class("shopMountsWarehouseView", ClassList.UIBaseView)

function shopMountsWarehouseView:Create(param)
  return ClassList.shopMountsWarehouseView.new(param)
end

function shopMountsWarehouseView:Init(param)
  self.super:Init(param)
end

function shopMountsWarehouseView:InitView()
  self.widgets.txtNone:setText(GetS(30708))
  self.widgets.txtGeneral:setText(GetS(30709))
  self.widgets.txtSenior:setText(GetS(30710))
  self.widgets.txtNumber:setText(GetS(30711))
  self.widgets.buttonJumpTitle:setText(GetS(30714))
end

function shopMountsWarehouseView:MountsItemRenderer(obj, idx, itemInfo, isShowRedTag)
  local item = tolua.cast(obj, "miniui.GButton")
  local accountItem = itemInfo.accountItem
  local itemDef = itemInfo.itemDef
  local icon = item:getChild("icon")
  local tip = item:getChild("n30")
  local redTag = item:getChild("redTag")
  local txtNum = item:getChild("txt_num")
  local txtName = item:getChild("txt_name")
  local txtDes = item:getChild("txt_des")
  txtName:setText(itemDef.Name)
  txtDes:setText(GenerateUBBStr(itemDef.Desc))
  txtNum:setText("X" .. accountItem.num)
  if itemDef.Icon and string.sub(itemDef.Icon, 1, 1) == "@" then
    icon:setIcon("ui/rideicons/" .. string.sub(itemDef.Icon, 2) .. ".png")
    tip:setVisible(true)
  else
    icon:setIcon("items/icon" .. accountItem.itemId .. ".png")
    tip:setVisible(false)
  end
  local uin = AccountManager and AccountManager:getUin() or 0
  local redTagRecord = getkv("HorseRedTag" .. uin .. accountItem.itemId) or false
  if isShowRedTag and not redTagRecord then
    redTag:setVisible(true)
  else
    redTag:setVisible(false)
  end
end

function shopMountsWarehouseView:ShowSortListChange(type)
  self.widgets.sortList:setVisible(false)
  self.widgets.bgNone:setVisible(false)
  self.widgets.bgGeneral:setVisible(false)
  self.widgets.bgSenior:setVisible(false)
  self.widgets.bgNumber:setVisible(false)
  local titleStr = ""
  if type == self.define.sortTypeTbl.none then
    self.widgets.bgNone:setVisible(true)
    titleStr = GetS(30708)
  elseif type == self.define.sortTypeTbl.general then
    self.widgets.bgGeneral:setVisible(true)
    titleStr = GetS(30709)
  elseif type == self.define.sortTypeTbl.senior then
    self.widgets.bgSenior:setVisible(true)
    titleStr = GetS(30710)
  elseif type == self.define.sortTypeTbl.number then
    self.widgets.bgNumber:setVisible(true)
    titleStr = GetS(30711)
  end
  self.widgets.txtTitle:setText(titleStr)
end

function shopMountsWarehouseView:ClickMountsListItem(obj, itemId)
  local item = tolua.cast(obj, "miniui.GButton")
  local redTag = item:getChild("redTag")
  if redTag:isVisible() then
    redTag:setVisible(false)
    local uin = AccountManager and AccountManager:getUin() or 0
    setkv("HorseRedTag" .. uin .. itemId, true)
  end
end

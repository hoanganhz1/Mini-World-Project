local shopMountsConvertView = Class("shopMountsConvertView", ClassList.UIBaseView)

function shopMountsConvertView:Create(param)
  return ClassList.shopMountsConvertView.new(param)
end

function shopMountsConvertView:Init(param)
  self.super:Init(param)
end

function shopMountsConvertView:InitView()
  self.widgets.okBtnTitle:setText(GetS(30707))
  self.widgets.buttonJumpTitle:setText(GetS(30715))
end

function shopMountsConvertView:FragmentItemRenderer(obj, idx, itemInfo, bSelect)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local txtNum = item:getChild("txtNum")
  local selIcon = item:getChild("n27")
  local chip = item:getChild("chip")
  if bSelect then
    selIcon:setVisible(true)
  else
    selIcon:setVisible(false)
  end
  txtNum:setText("X" .. itemInfo.itemNum)
  local itemDef = ItemDefCsv:get(itemInfo.itemId)
  if itemDef.Icon and string.sub(itemDef.Icon, 1, 1) == "@" then
    icon:setIcon("ui/rideicons/" .. string.sub(itemDef.Icon, 2) .. ".png")
    chip:setVisible(true)
  else
    chip:setVisible(false)
    icon:setIcon("items/icon" .. itemInfo.itemId .. ".png")
  end
end

function shopMountsConvertView:FragmentClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local mountsList = self.widgets.fragmentList
  local gird_index = mountsList:getChildIndex(item) + 1
  local items = mountsList:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    local selIcon = obj:getChild("n27")
    if gird_index == i then
      selIcon:setVisible(not selIcon:isVisible())
    end
  end
end

function shopMountsConvertView:SetHorsePointText(fragmentType)
  local itemId = fragmentType == 1 and 10031 or 10032
  local itemDef = ItemDefCsv:get(itemId)
  self.widgets.itemIcon:setIcon("items/icon" .. itemId .. ".png")
  self.widgets.itemName:setText(itemDef.Name)
  self.widgets.itemDes:setText(itemDef.Desc)
end

local BuySkinMsgBoxView = Class("BuySkinMsgBoxView", ClassList.UIBaseView)

function BuySkinMsgBoxView:Create(param)
  return ClassList.BuySkinMsgBoxView.new(param)
end

function BuySkinMsgBoxView:Init(param)
  self.super:Init(param)
end

function BuySkinMsgBoxView:InitView()
end

function BuySkinMsgBoxView:RefreshMsgView(title, note, costNum, costId)
  self.widgets.title:setText(title)
  self.widgets.content:setText(GenerateUBBStr(note))
  self.widgets.discount_num:setText(costNum)
  self.widgets.cost_num:setText("\195\151" .. costNum)
  MiniuiSetItemIcon(costId, self.widgets.sure_icon)
  self.widgets.button_combobox:setTouchable(false)
end

function BuySkinMsgBoxView:ShowCombobox()
  self.widgets.button_discount:setVisible(true)
  self.widgets.button_combobox:setVisible(true)
end

function BuySkinMsgBoxView:ListViewEnale()
  self.widgets.comboxboxIcon:setVisible(true)
  self.widgets.button_combobox:setTouchable(true)
end

function BuySkinMsgBoxView:ComboxboxListItemRenderer(obj, dicountData)
  local item = tolua.cast(obj, "miniui.GComponent")
  local txtTitle = item:getChild("title")
  local itemDef = dicountData and ItemDefCsv:get(dicountData.discount_id) or nil
  if itemDef == nil then
    return
  end
  txtTitle:setText(itemDef.Name)
end

function BuySkinMsgBoxView:ComboxboxListSelect(dicountData, index)
  index = index or 1
  local items = self.widgets.comboxboxList:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    if i == index then
      v:getController("mycombobox"):setSelectedIndex(1)
    else
      v:getController("mycombobox"):setSelectedIndex(0)
    end
  end
  self:RefreshDiscountNum(dicountData)
  local itemDef = dicountData and ItemDefCsv:get(dicountData.discount_id) or nil
  if itemDef == nil then
    return
  end
  self.widgets.comboxboxTxt:setText(itemDef.Name)
end

function BuySkinMsgBoxView:RefreshDiscountNum(dicountData)
  local costNum = tonumber(self.widgets.discount_num:getText())
  local discountNum = costNum
  local discountIndex = 0
  local isChecked = self.widgets.button_discount:isSelected()
  if isChecked and dicountData then
    discountNum = dicountData.discount_type ~= 3 and costNum - dicountData.discount_num or costNum * (dicountData.discount_rate / 100)
    discountNum = math.ceil(discountNum)
    discountIndex = dicountData.index
    self.widgets.button_sure:getController("disCount"):setSelectedIndex(1)
  else
    self.widgets.button_sure:getController("disCount"):setSelectedIndex(0)
  end
  GetInst("SkinDiscountManager"):SetSkinDiscountId(discountIndex, discountNum)
  local strContent = string.gsub(self.widgets.content:getText(), self.widgets.cost_num:getText(), "\195\151" .. discountNum)
  self.widgets.content:setText(strContent)
  self.widgets.cost_num:setText("\195\151" .. discountNum)
end

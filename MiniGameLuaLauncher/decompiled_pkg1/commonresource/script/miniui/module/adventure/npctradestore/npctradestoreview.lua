local NpcTradeStoreView = Class("NpcTradeStoreView", ClassList.UIBaseView)

function NpcTradeStoreView:Create(param)
  return ClassList.NpcTradeStoreView.new(param)
end

function NpcTradeStoreView:Init(param)
  self.curSelectShopItemIndex = 0
end

function NpcTradeStoreView:initView(param)
  local title = self.widgets.buyBtn:getChild("title")
  title:setText(GetS(3045))
end

function NpcTradeStoreView:ShowItemSelectState(list, itemIndex)
  local items = list:getChildren()
  for i, v in ipairs(items or {}) do
    local item = tolua.cast(v, "miniui.GButton")
    if itemIndex == i then
      item:getController("m1_status"):setSelectedIndex(1)
    else
      item:getController("m1_status"):setSelectedIndex(0)
    end
  end
end

function NpcTradeStoreView:SetIconObjIcon(icon, id)
  if icon then
    icon:setVisible(true)
  end
  local tex = MiniuiGetModelIconParams(id)
  if tex then
    icon:setTexture(tex)
  else
    tex = MiniuiGetItemIconTexture(id)
    if tex then
      icon:setTexture(tex)
    end
  end
end

function NpcTradeStoreView:SetBuyBtnGrayed(value)
  self.widgets.buyBtn:setGrayed(value)
  self.widgets.buyBtn:setTouchable(not value)
end

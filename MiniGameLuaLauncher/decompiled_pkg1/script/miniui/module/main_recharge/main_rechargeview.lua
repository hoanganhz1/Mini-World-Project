local main_RechargeView = Class("main_RechargeView", ClassList.UIBaseView)

function main_RechargeView:Create(param)
  return ClassList.main_RechargeView.new(param)
end

function main_RechargeView:Init(param)
  self.super:Init(param)
end

function main_RechargeView:InitView()
  self.widgets.frame3Title:setText(GetS(3058))
end

function main_RechargeView:ItemRenderer(obj, idx, itemData)
  local iconId = itemData.IconId
  local name = itemData.Name
  local cost = itemData.Cost
  local desc = itemData.Desc
  local tag = itemData.Tag
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setName(idx)
  local c1 = item:getController("c1")
  local label = item:getController("label")
  local itemName, itemDesc, itemCost
  if tag and 0 < tag then
    local tagBg = item:getChild("loader_label")
    local tagName = item:getChild("title_info03")
    tagBg:setURL("ui://c_shop/label_shop_set_hot")
    if tag == 1 then
      label:setSelectedIndex(0)
      tagName:setText(GetS(191))
    elseif tag == 2 then
      label:setSelectedIndex(0)
      tagName:setText(GetS(626))
    else
      label:setSelectedIndex(1)
    end
    c1:setSelectedIndex(1)
    itemName = item:getChild("title_info05")
    itemDesc = item:getChild("title_info07")
    itemCost = item:getChild("title_info06")
  else
    c1:setSelectedIndex(0)
    label:setSelectedIndex(1)
    itemName = item:getChild("title_info01")
    itemDesc = item:getChild("title_info04")
    itemCost = item:getChild("title_info02")
  end
  local icon_loader = item:getChild("loader_icon")
  MiniuiSetItemIcon(iconId, icon_loader)
  itemName:setText(name)
  local tmpDesc = GenerateUBBStr(desc)
  itemDesc:setText(tmpDesc)
  if GetClientInfo():getApiId() >= 300 then
    if GetClientInfo():getApiId() == 307 and GetHuaweiLoginFlag() then
      local prices = GetHuaweiPricesInfo()
      if prices then
        itemCost:setText(prices[i])
      end
    elseif GetClientInfo():getApiId() == 336 then
      local rate = vivoGetCurrencyRate()
      local code = vivoGetCurrencyCode()
      itemCost:setText(code .. " " .. string.format("%.2f", cost * rate))
    else
      itemCost:setText(GetS(457) .. string.format("%.2f", cost))
    end
  else
    itemCost:setText(string.format("%.2f", cost) .. GetS(454))
  end
  local c2 = item:getController("c2")
  local vipCost = item:getChild("title_info09")
  local vipIcon = item:getChild("loader_blue_qq")
  if isQQGame() then
    c2:setSelectedIndex(1)
    vipCost:setText(cost * 0.8 .. GetS(454))
    vipIcon:setURL("ui://C_QQVIP_icon/icon/vip_qq_blue_0_x34")
  elseif GetClientInfo():getApiId() == 109 then
    c2:setSelectedIndex(1)
    vipCost:setText(cost * 0.8 .. GetS(454))
    vipIcon:setURL("ui://C_QQVIP_icon/icon/vip_qq_yellow_0_x34")
  else
    c2:setSelectedIndex(0)
  end
end

local main_miniWorkerView = Class("main_miniWorkerView", ClassList.UIBaseView)

function main_miniWorkerView:Create(param)
  return ClassList.main_miniWorkerView.new(param)
end

function main_miniWorkerView:Init(param)
  self.super:Init(param)
end

function main_miniWorkerView:InitView()
  self.widgets.btn_taskTab:getController("tpTab"):setSelectedIndex(0)
  self.widgets.btn_shopTab:getController("tpTab"):setSelectedIndex(1)
  self.widgets.coinIcon:setIcon("items/icon" .. GetInst("MiniWorkerManger"):GetSpecialItemId() .. ".png")
  local taskConfig = GetInst("MiniWorkerManger"):getTaskConfig()
  local _, _, _, m, d = string.find(taskConfig.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(taskConfig.endTime, "(%d+)-(%d+)-(%d+)")
  self.widgets.title_time:setText(GetS(102909) .. string.format("%s/%s-%s/%s", m, d, m1, d1))
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_happytown_bg.png")
  self.widgets.loader_ground:setURL("ui/mobile/texture0/bigtex/img_happytown_ground.png")
  self.widgets.loader_townground:setURL("ui/mobile/texture0/bigtex/img_happytown_townground.png")
  self.widgets.loader_titleback:setURL("ui/mobile/texture0/bigtex/img_happytown_titleback.png")
  self.widgets.loader_map:setURL("ui/mobile/texture0/bigtex/img_happytown_map.png")
  self.widgets.loader_upimg:setURL("ui/mobile/texture0/bigtex/img_happytown_upimg.png")
  self.widgets.loader_avatar:setURL("ui/mobile/texture0/bigtex/img_happytown_avatar.png")
  self.root:makeFullScreen()
end

function main_miniWorkerView:TaskItemRenderer(obj, idx, itemInfo)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local txtNum = item:getChild("number")
  local title = item:getChild("title")
  local btn_type = item:getChild("btn_type")
  local itemId = itemInfo.bonus[1].itemId
  itemId = itemId == "mis_item_3" and GetInst("MiniWorkerManger"):GetSpecialItemId() or itemId
  local itemNum = itemInfo.bonus[1].num
  title:setText(itemInfo.name .. [[

(]] .. itemInfo.progress .. "/" .. itemInfo.target .. ")")
  txtNum:setText("X" .. itemNum)
  icon:setIcon("items/icon" .. itemId .. ".png")
  btn_type:setTouchable(true)
  if itemInfo.status == 0 then
    btn_type:getController("tpTab"):setSelectedIndex(0)
  elseif itemInfo.status == 1 then
    btn_type:getController("tpTab"):setSelectedIndex(1)
  else
    btn_type:setTouchable(false)
    btn_type:getController("tpTab"):setSelectedIndex(2)
  end
end

function main_miniWorkerView:ShopItemRenderer(obj, idx, itemInfo, isUnlock)
  local item = tolua.cast(obj, "miniui.GButton")
  local itemIcon = item:getChild("itemIcon")
  local txtNum = item:getChild("itemNum")
  local txtName = item:getChild("itemName")
  local btn_type = item:getChild("btn_type")
  local buy_icon = item:getChildByPath("btn_type.buy_icon")
  local btn_price = item:getChildByPath("btn_type.buy_price")
  local itemId = itemInfo.items[1].id
  local itemNum = itemInfo.items[1].num
  local price = itemInfo.price
  local fname = ItemDefCsv:get(itemId).Name
  local strlen, bdef = getStringLength(fname, 18)
  if bdef then
    fname = string.sub(fname, 1, strlen) .. "..."
  end
  txtName:setText(fname)
  local tex = MiniuiGetItemIconTexture(itemId) or ""
  itemIcon:setTexture(tex)
  txtNum:setText("X" .. itemNum)
  buy_icon:setIcon("items/icon" .. GetInst("MiniWorkerManger"):GetSpecialItemId() .. ".png")
  btn_price:setText("X" .. price)
  if isUnlock then
    btn_type:setTouchable(false)
    btn_type:getController("buttonType"):setSelectedIndex(1)
  else
    btn_type:setTouchable(true)
    btn_type:getController("buttonType"):setSelectedIndex(0)
  end
end

local VipEntrySellView = Class("VipEntrySellView", ClassList.UIBaseView)

function VipEntrySellView:Create(param)
  return ClassList.VipEntrySellView.new(param)
end

function VipEntrySellView:Init(param)
  self.super:Init(param)
end

function VipEntrySellView:InitView()
end

function VipEntrySellView:IniListView(count)
  self.widgets.list_custom:setVirtual()
  self.widgets.list_custom:setNumItems(count)
end

function VipEntrySellView:InitMenulist(count)
  self.widgets.comboBox.menulist:setVirtual()
  self.widgets.comboBox.menulist:setNumItems(count)
end

function VipEntrySellView:ListItemRender(sender, data)
  sender = tolua.cast(sender, "miniui.GComponent")
  local common_data = data.Items[1]
  local itemDefs = GetInst("BroadcastMgr"):GetBroadcastItemDefs(data)
  local loader = sender:getChild("btn_custom"):getChild("icon")
  loader:setURL("items/" .. common_data.photo .. ".png")
  loader:setPosition(66, 51)
  loader:setScale(1.5, 1.5)
  local name = sender:getChild("name")
  local showName = 0 < #itemDefs and itemDefs[1].Name or common_data.Name
  name:setText(showName)
  local btn_buy = sender:getChild("btn_buy_my")
  local icon = btn_buy:getChild("loader_icon")
  local path = "ui://common/common_icon0/icon_bean"
  if common_data.CostType == 0 then
  elseif common_data.CostType == 2 then
    path = "ui://common/common_icon0/icon_coin"
  end
  icon:setURL(path)
  local price = btn_buy:getChild("title")
  price:setText(common_data.CostNum)
end

function VipEntrySellView:SetMenuHeadTitle(data)
  local title = self.widgets.comboBox.selectBtn:getChild("title")
  title:setText(data.title or "")
end

function VipEntrySellView:MenulistItemRender(sender, data)
  sender = tolua.cast(sender, "miniui.GButton")
  local title = sender:getChild("title")
  title:setText(data.title or "")
end

function VipEntrySellView:SetItemSelectSelect(idx)
  local childs = self.widgets.list_custom:getChildren()
  for i, v in ipairs(childs) do
    local selCtl = v:getController("selStatus")
    if selCtl then
      local statusCode = i == idx and 1 or 0
      selCtl:setSelectedIndex(statusCode)
    end
  end
end

function VipEntrySellView:SetDetailVisible(bVisible)
  for k, v in pairs(self.widgets.exhibitions or {}) do
    if v then
      v:setVisible(bVisible)
    end
  end
end

function VipEntrySellView:UpdateItemDetail(data, userinfo)
  self:SetDetailVisible(data ~= nil)
  local ctrl = self.widgets.exhibitions.entryItem:getController("moveCtrl")
  ctrl:setSelectedIndex(0)
  if not data then
    return
  end
  local common_data = data.Items[1]
  local itemDefs = GetInst("BroadcastMgr"):GetBroadcastItemDefs(data)
  local timeSec, timeStr = GetInst("BroadcastMgr"):GetExperienceTime(data.BroadcastID)
  self.widgets.exhibitions.timeIcon:setVisible(0 < timeSec)
  self.widgets.exhibitions.lefttime:setVisible(0 < timeSec)
  if 0 < timeSec then
    self.widgets.exhibitions.lefttime:setText("\233\153\144\230\151\182\228\189\147\233\170\140\239\188\154\229\137\169\228\189\153" .. timeStr)
  end
  local showName = 0 < #itemDefs and itemDefs[1].Name or common_data.Name
  self.widgets.exhibitions.name:setText(showName)
  self.widgets.exhibitions.showIcon:setVisible(false)
  self.widgets.exhibitions.showText:setVisible(false)
  local loaderBack = self.widgets.exhibitions.entryItem:getChildByPath("loaderBack")
  local loaderHead = self.widgets.exhibitions.entryItem:getChildByPath("loaderHead")
  local loaderHeadBox = self.widgets.exhibitions.entryItem:getChildByPath("loaderHeadBox")
  local name = self.widgets.exhibitions.entryItem:getChildByPath("name")
  local content = self.widgets.exhibitions.entryItem:getChildByPath("content")
  local loaderAni = self.widgets.exhibitions.entryItem:getChildByPath("loaderAni")
  G_VipNamePreFixEntrency(name, userinfo.uin, userinfo.name, name:getColor())
  HeadCtrl:SetPlayerHeadIcoByUin(loaderHead, userinfo.uin, userinfo.model, userinfo.skin, userinfo.hasAvatar)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(loaderHeadBox, userinfo.frameid)
  local id = data.BroadcastID
  loaderBack:setURL("ui://t_shop/entryRes/" .. id .. "/back")
  content:setText(GetS(common_data.WelcomeID))
  loaderAni:setURL("ui://t_shop/entryRes/" .. id .. "/frameAni")
  ctrl:setSelectedIndex(1)
  self.widgets.exhibitions.buyChannle:setText(common_data.Access)
end

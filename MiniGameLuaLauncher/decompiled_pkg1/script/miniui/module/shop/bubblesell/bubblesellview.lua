local BubbleSellView = Class("BubbleSellView", ClassList.UIBaseView)

function BubbleSellView:Create(param)
  return ClassList.BubbleSellView.new(param)
end

function BubbleSellView:Init(param)
  self.super:Init(param)
end

function BubbleSellView:InitView()
end

function BubbleSellView:IniListView(count)
  self.widgets.list_custom:setVirtual()
  self.widgets.list_custom:setNumItems(count)
end

function BubbleSellView:InitMenulist(count)
  self.widgets.comboBox.menulist:setVirtual()
  self.widgets.comboBox.menulist:setNumItems(count)
end

function BubbleSellView:ListItemRender(sender, data)
  sender = tolua.cast(sender, "miniui.GComponent")
  local common_data = data.Items[1]
  local itemDefs = GetInst("ChatBubbleMgr"):GetChatBubbleItemDefs(data)
  local loader = sender:getChild("btn_custom"):getChild("icon")
  loader:setURL("ui/chatbubble/" .. common_data.photo .. ".png")
  loader:setPosition(66, 51)
  local title = sender:getChild("btn_custom"):getChild("title")
  title:setText(GetS(common_data.SentenceID))
  local color = {
    r = common_data.Color[1] or 255,
    g = common_data.Color[2] or 255,
    b = common_data.Color[3] or 255
  }
  title:setColor(color)
  title:setPosition(66, 51)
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

function BubbleSellView:SetMenuHeadTitle(data)
  local title = self.widgets.comboBox.selectBtn:getChild("title")
  title:setText(data.title or "")
end

function BubbleSellView:MenulistItemRender(sender, data)
  sender = tolua.cast(sender, "miniui.GButton")
  local title = sender:getChild("title")
  title:setText(data.title or "")
end

function BubbleSellView:SetItemSelectSelect(idx)
  local childs = self.widgets.list_custom:getChildren()
  for i, v in ipairs(childs) do
    local selCtl = v:getController("selStatus")
    if selCtl then
      local statusCode = i == idx and 1 or 0
      selCtl:setSelectedIndex(statusCode)
    end
  end
end

function BubbleSellView:SetDetailVisible(bVisible)
  for k, v in pairs(self.widgets.exhibitions or {}) do
    if v then
      v:setVisible(bVisible)
    end
  end
end

function BubbleSellView:UpdateItemDetail(data)
  self:SetDetailVisible(data ~= nil)
  if not data then
    return
  end
  local common_data = data.Items[1]
  local itemDefs = GetInst("ChatBubbleMgr"):GetChatBubbleItemDefs(data)
  local showName = 0 < #itemDefs and itemDefs[1].Name or common_data.Name
  self.widgets.exhibitions.name:setText(showName)
  local timeSec, timeStr = GetInst("ChatBubbleMgr"):GetExperienceTime(data.BubbleID)
  self.widgets.exhibitions.timeIcon:setVisible(0 < timeSec)
  self.widgets.exhibitions.lefttime:setVisible(0 < timeSec)
  if 0 < timeSec then
    self.widgets.exhibitions.lefttime:setText("\233\153\144\230\151\182\228\189\147\233\170\140\239\188\154\229\137\169\228\189\153" .. timeStr)
  end
  self.widgets.exhibitions.showIcon:setURL("ui/chatbubble/" .. common_data.photo .. ".png")
  self.widgets.exhibitions.showText:setText(GetS(common_data.SentenceID))
  local color = {
    r = common_data.Color[1] or 255,
    g = common_data.Color[2] or 255,
    b = common_data.Color[3] or 255
  }
  self.widgets.exhibitions.showText:setColor(color)
  local scale = 1.5
  self.widgets.exhibitions.showIcon:setScale(scale, scale)
  self.widgets.exhibitions.showText:setScale(scale, scale)
  self.widgets.exhibitions.buyChannle:setText(common_data.Access)
end

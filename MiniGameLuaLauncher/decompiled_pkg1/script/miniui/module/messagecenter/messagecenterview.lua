local MessageCenterView = Class("MessageCenterView", ClassList.UIBaseView)

function MessageCenterView:Create(param)
  return ClassList.MessageCenterView.new(param)
end

function MessageCenterView:Init(param)
  self.super:Init(param)
end

function MessageCenterView:InitView()
end

function MessageCenterView:SetGroupShow(idx)
  self.widgets.groupSelCtrl:setSelectedIndex(idx)
end

function MessageCenterView:SetNoMsgShow(idx)
  self.widgets.noMsgCtrl:setSelectedIndex(idx)
end

function MessageCenterView:SetOptionVisible(idx)
  self.widgets.optionSelCtrl:setSelectedIndex(idx)
end

function MessageCenterView:SetMapTags(count)
  if self.widgets.tabList then
    self.widgets.tabList:setVirtual()
    self.widgets.tabList:setNumItems(count)
  end
end

function MessageCenterView:OnTabListItemRenderer(idx, sender, itemData, selIdx)
  sender = tolua.cast(sender, "miniui.GButton")
  sender:setTitle(itemData.title)
  sender:setSortingOrder(700)
  local ctrl = sender:getController("selStatus")
  ctrl:setSelectedIndex(idx == selIdx and 1 or 0)
  local total1 = 0
  local _, subs = GetInst("MessageCenterDataMgr"):GetTreeSubChannels(itemData.typeIdx, false)
  for i, v in ipairs(subs or {}) do
    local channelId = v.title_id
    local dataType = NewRedDotConst.E_DataType["MsgCenterC" .. channelId]
    local redDotData = NewRedDotMgr:GetRedDotData(dataType)
    total1 = total1 + redDotData.redDotNum
  end
  local total2 = GetInst("MessageCenterDataMgr"):GetTabMsgUnReadCount(itemData.typeIdx, false)
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\230\184\178\230\159\147\233\161\181\231\173\190 idx=", idx, ",total1=", total1, ",total2=", total2)
  NewRedDotMgr:UpdateUI(sender, NewRedDotConst.E_RedDotType.Bubble, total2)
end

function MessageCenterView:OnMsgGroupTabListItemRenderer(idx, sender, itemData)
end

function MessageCenterView:SetNoneTitle(sTitle)
  self.widgets.noneLoader:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  self.widgets.noneTitle:setText(sTitle or "")
end

function MessageCenterView:FitEdgeScreen()
  local edge = UIFrameMgr:GetScreenEdge() or 0
  self.root:makeFullScreen()
  if 0 < edge then
    local curWidth = self.root:getWidth()
    self.root:setWidth(curWidth - edge * 2)
    self.widgets.adaptGroup.leftback:setWidth(self.widgets.adaptGroup.leftback:getWidth() + edge)
    local leftbackPos = self.widgets.adaptGroup.leftback:getPosition()
    self.widgets.adaptGroup.leftback:setPosition(leftbackPos.x - edge, leftbackPos.y)
    self.widgets.adaptGroup.rightback:setWidth(self.widgets.adaptGroup.rightback:getWidth() + edge)
    local rightbackPos = self.widgets.adaptGroup.rightback:getPosition()
    self.widgets.adaptGroup.rightback:setPosition(rightbackPos.x + edge, rightbackPos.y)
  end
end

local MessageOptionView = Class("MessageOptionView", ClassList.UIBaseView)

function MessageOptionView:Create(param)
  return ClassList.MessageOptionView.new(param)
end

function MessageOptionView:Init(param)
  self.super:Init(param)
end

function MessageOptionView:InitView()
end

function MessageOptionView:InitContent(data)
  if #data <= 0 then
    return
  end
  self:InitContentList(self.widgets.contentSysItem, data[1])
  if #data <= 1 then
    return
  end
  self:InitContentList(self.widgets.contentInterItem, data[2])
end

function MessageOptionView:InitContentList(group, data)
  local count = #data.subItem or 0
  if group.list and 0 < count then
    group.list:setVirtual()
    group.list:setNumItems(count)
    local height = self.define.itemHeight * count
    group.list:setHeight(height)
  end
  group.title:setText(data.title)
  group.tips:setText(data.des)
  group.root:setVisible(0 < count)
end

function MessageOptionView:ContentItemRenderer(idx, sedner, itemData, length)
  sedner = tolua.cast(sedner, "miniui.GComponent")
  local itemTitle = sedner:getChild("title")
  itemTitle:setText(itemData.title)
  local pushSwitch = sedner:getChild("pushSwitch")
  local redTipSwitch = sedner:getChild("redTipSwitch")
  local redGroup = sedner:getChild("redGroup")
  local hidebottomIdx = idx == length and 1 or 0
  local ctrl = sedner:getController("hideBottomCtrl")
  ctrl:setSelectedIndex(hidebottomIdx)
  if itemData.switch then
    if itemData.switch[1] then
      self:SetContentSwitch(pushSwitch, GetInst("MessageCenterDataMgr"):GetItemValue(itemData.switch[1].id, itemData.switch[1].pos), function(bVisible)
        redGroup:setVisible(bVisible)
      end)
    end
    if itemData.switch[2] then
      self:SetContentSwitch(redTipSwitch, GetInst("MessageCenterDataMgr"):GetItemValue(itemData.switch[2].id, itemData.switch[2].pos))
    end
  end
end

function MessageOptionView:SetContentSwitch(switchButton, value, call)
  switchButton = tolua.cast(switchButton, "miniui.GButton")
  local switchCtrl = switchButton:getController("switch")
  switchCtrl:setSelectedIndex(value)
  if call then
    call(value == 1)
  end
end

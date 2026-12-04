local ChatEmojiView = Class("ChatEmojiView", ClassList.UIBaseView)

function ChatEmojiView:Create(param)
  return ClassList.ChatEmojiView.new(param)
end

function ChatEmojiView:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(3110)
  self.root:SetFrameStrata(FS_MEDIUM)
end

function ChatEmojiView:InitView(tabs, cfg)
  self:InitList(tabs, cfg)
end

function ChatEmojiView:TabButtonEvent()
  local idx = self.widgets.selectCtrl:getSelectedIndex()
  local luaIdx = idx + 1
  return luaIdx
end

function ChatEmojiView:InitList(tabs, cfg)
  self:SetTabsTitle(tabs, cfg)
  self:SetListVirtual()
  self:SetListCount(0)
end

function ChatEmojiView:SetListVirtual()
  if self.widgets.list then
    self.widgets.list:setVirtual()
  end
end

function ChatEmojiView:SetTabsTitle(tabs, cfg)
  if self.widgets.tabs then
    for i, v in ipairs(self.widgets.tabs) do
      v:setVisible(false)
    end
    for i, v in ipairs(tabs or {}) do
      local item = self.widgets.tabs[v]
      local btn = tolua.cast(item, "miniui.GButton")
      btn:setVisible(true)
      local sTitle = cfg and cfg[i] and cfg[i].sTitle or ""
      btn:setTitle(sTitle)
      local ctrl = btn:getController("needMember")
      local bVip = cfg and cfg[i] and cfg[i].bVip or false
      ctrl:setSelectedIndex(bVip and 1 or 0)
    end
  end
end

function ChatEmojiView:SetListCount(count)
  if self.widgets.list then
    self.widgets.list:setNumItems(count)
  end
end

function ChatEmojiView:ListItemRenderer(luaIdx, obj, itemData)
  obj = tolua.cast(obj, "miniui.GComponent")
  local loader = obj:getChild("loader")
  local icon = string.sub(itemData.icon, 0, -5)
  loader:setURL("ui://ChatEmoji/emoticon/" .. icon)
end

function ChatEmojiView:SetAligment(data)
  local aligto = data.aligment
  local anchorPos = aligto:localToGlobal({0, 0})
  local sizeAligeNode = {
    width = self.widgets.aligeNode:getWidth(),
    height = self.widgets.aligeNode:getHeight()
  }
  local targetPos = {
    x = anchorPos.x,
    y = anchorPos.y - sizeAligeNode.height
  }
  local localPos = self.widgets.aligeNode:globalToLocal(targetPos)
  self.widgets.aligeNode:setPosition(localPos.x, localPos.y)
  self:SetRangeRect(data.rect)
end

function ChatEmojiView:SetRangeRect(rect)
end

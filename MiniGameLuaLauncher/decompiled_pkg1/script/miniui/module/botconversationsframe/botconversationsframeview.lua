local BotConversationsFrameView = Class("BotConversationsFrameView", ClassList.UIBaseView)

function BotConversationsFrameView:Create(param)
  return ClassList.BotConversationsFrameView.new(param)
end

function BotConversationsFrameView:Init(param)
  self.super:Init(param)
end

function BotConversationsFrameView:GetHandleNodes()
  local component = self.root:getChild("c")
  self.widgets = {
    btn_bg = self.root:getChild("bg"),
    group_content = component,
    btn_content = component:getChild("bg"),
    txt_content = component:getChild("content"),
    img_content = component:getChild("icon"),
    label_content = component:getChild("name")
  }
end

function BotConversationsFrameView:Start()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(999)
  UIPackage:addPackage("miniui/miniworld/BotConversationsAtlas")
  self.icon_unknown = UIPackage:getItemURL("BotConversationsAtlas", "unknown")
end

function BotConversationsFrameView:Refresh(data)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(999)
  self.widgets.group_content:setX(data.GridX)
  self.widgets.group_content:setY(data.GridY)
  local iconName = "unknown"
  if data.ICON and data.ICON ~= "" then
    iconName = data.ICON
  end
  UIPackage:addPackage("miniui/miniworld/BotConversationsAtlas")
  local url = UIPackage:getItemURL("BotConversationsAtlas", iconName)
  if url == nil or url == "" then
    url = self.icon_unknown
  end
  self.widgets.img_content:setIcon(url)
  self.widgets.label_content:setText(StringDefCsv:get(90101))
  self.widgets.btn_bg:setVisible(data.NextCondition == 0)
  GetInst("MiniUIManager"):GetUI("BotConversationsFrameAutoGen"):setOperateUI(data.NextCondition == 0)
  ParseItemTipsString(self.widgets.txt_content, data.Content, "#FF8E2C", "#FF8E2C")
end

return BotConversationsFrameView

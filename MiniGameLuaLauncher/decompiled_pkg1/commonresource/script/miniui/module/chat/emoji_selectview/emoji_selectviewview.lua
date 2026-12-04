local emoji_SelectViewView = Class("emoji_SelectViewView", ClassList.UIBaseView)

function emoji_SelectViewView:Create(param)
  return ClassList.emoji_SelectViewView.new(param)
end

function emoji_SelectViewView:Init(param)
  self.super:Init(param)
end

function emoji_SelectViewView:InitView()
  local txt_check1 = self.widgets.contentTab_default:getChild("txt_check")
  local txt_check2 = self.widgets.contentTab_default:getChild("txt_uncheck")
  local txt_check3 = self.widgets.contentTab_hua:getChild("txt_check")
  local txt_check4 = self.widgets.contentTab_hua:getChild("txt_uncheck")
  local txt_check5 = self.widgets.contentTab_action:getChild("txt_check")
  local txt_check6 = self.widgets.contentTab_action:getChild("txt_uncheck")
  txt_check1:setText(g_ChatConfig.emojis[self.define.tabType.default].sTitle)
  txt_check2:setText(g_ChatConfig.emojis[self.define.tabType.default].sTitle)
  txt_check3:setText(g_ChatConfig.emojis[self.define.tabType.huaXiaoLou].sTitle)
  txt_check4:setText(g_ChatConfig.emojis[self.define.tabType.huaXiaoLou].sTitle)
  txt_check5:setText(g_ChatConfig.emojis[self.define.tabType.action].sTitle)
  txt_check6:setText(g_ChatConfig.emojis[self.define.tabType.action].sTitle)
end

function emoji_SelectViewView:ContentListItemRenderer(obj, info, page)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local iconStr = string.split(info.icon, ".")
  local iconUrl = string.format("ui://Chat/%s", iconStr[1])
  icon:setURL(iconUrl)
end

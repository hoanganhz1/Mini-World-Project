local emoji_SelectViewCtrl = Class("emoji_SelectViewCtrl", ClassList.UIBaseCtrl)

function emoji_SelectViewCtrl:Create(param)
  return ClassList.emoji_SelectViewCtrl.new(param)
end

function emoji_SelectViewCtrl:Init(param)
  self.super:Init(param)
  self.selectPage = 1
  self.define.tabType = {
    default = 1,
    huaXiaoLou = 2,
    action = 3
  }
end

function emoji_SelectViewCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function emoji_SelectViewCtrl:Refresh()
  self.super:Refresh()
  local List = g_ChatConfig.emojis[self.selectPage]
  self.view.widgets.contentList:setNumItems(#List)
  standReportEvent("1014", "CHAT_NEWS_BOX", "Expression", "view", {standby1 = "1"})
end

function emoji_SelectViewCtrl:Reset()
  self.super:Reset()
end

function emoji_SelectViewCtrl:FGUIHandleEvent(eventName)
end

function emoji_SelectViewCtrl:ContentTab_defaultClick()
  self.selectPage = self.define.tabType.default
  local List = g_ChatConfig.emojis[self.selectPage]
  self.view.widgets.contentList:setNumItems(#List)
  standReportEvent("1014", "CHAT_NEWS_BOX", "Expression", "view", {standby1 = "1"})
end

function emoji_SelectViewCtrl:ContentTab_huaClick()
  self.selectPage = self.define.tabType.huaXiaoLou
  local List = g_ChatConfig.emojis[self.selectPage]
  self.view.widgets.contentList:setNumItems(#List)
  standReportEvent("1014", "CHAT_NEWS_BOX", "Expression", "view", {standby1 = "2"})
end

function emoji_SelectViewCtrl:ContentTab_actionClick()
  self.selectPage = self.define.tabType.action
  local List = g_ChatConfig.emojis[self.selectPage]
  self.view.widgets.action_list:setNumItems(#List)
  standReportEvent("1014", "CHAT_NEWS_BOX", "Expression", "view", {standby1 = "3"})
end

function emoji_SelectViewCtrl:Close_buttonClick()
  GetInst("MiniUIManager"):CloseUI("emoji_SelectViewAutoGen")
end

function emoji_SelectViewCtrl:ContentListItemRenderer(comp, idx, obj)
  local List = g_ChatConfig.emojis[self.selectPage]
  self.view:ContentListItemRenderer(obj, List[idx + 1], self.selectPage)
end

function emoji_SelectViewCtrl:ContentListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local list = self.view.widgets.contentList
  if self.selectPage == self.define.tabType.action then
    list = self.view.widgets.action_list
  end
  local gird_index = list:getChildIndex(item) + 1
  local itemIndex = list:childIndexToItemIndex(gird_index) or 1
  local page = self.selectPage
  local callBack = self.model:GetIncomingParam().callback
  local pageCfg = g_ChatConfig.emojis[page]
  local select = pageCfg[itemIndex]
  local content = select.code
  if self.selectPage == self.define.tabType.action then
    content = EmojiBtnTemplate_StructureSendText(select, pageCfg.parsKey)
  end
  if callBack then
    callBack(select, self.selectPage, content)
  end
end

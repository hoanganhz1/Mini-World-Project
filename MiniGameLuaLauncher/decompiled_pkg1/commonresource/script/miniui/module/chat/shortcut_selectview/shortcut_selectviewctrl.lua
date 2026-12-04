local shortcut_SelectViewCtrl = Class("shortcut_SelectViewCtrl", ClassList.UIBaseCtrl)

function shortcut_SelectViewCtrl:Create(param)
  return ClassList.shortcut_SelectViewCtrl.new(param)
end

function shortcut_SelectViewCtrl:Init(param)
  self.super:Init(param)
end

function shortcut_SelectViewCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function shortcut_SelectViewCtrl:Refresh()
  self.super:Refresh()
  local x = self.model:GetIncomingParam().postion.x
  local y = self.model:GetIncomingParam().postion.y
  self.view.widgets.content:setPosition(x, y)
  local len = #self.model:GetListConfig()
  self.view.widgets.contentList:setNumItems(len)
  standReportEvent("1014", "CHAT_NEWS_BOX", "ShortcutList", "view")
end

function shortcut_SelectViewCtrl:Reset()
  self.super:Reset()
end

function shortcut_SelectViewCtrl:FGUIHandleEvent(eventName)
end

function shortcut_SelectViewCtrl:Close_buttonClick()
  GetInst("MiniUIManager"):CloseUI("shortcut_SelectViewAutoGen")
end

function shortcut_SelectViewCtrl:ContentListItemRenderer(comp, idx, obj)
  local List = self.model:GetListConfig()
  self.view:ContentListItemRenderer(obj, List[idx + 1], idx + 1)
end

function shortcut_SelectViewCtrl:ContentListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local contentList = self.view.widgets.contentList
  local gird_index = contentList:getChildIndex(item) + 1
  local itemIndex = contentList:childIndexToItemIndex(gird_index) or 1
  local callBack = self.model:GetIncomingParam().callback
  if callBack then
    callBack(gird_index)
  end
end

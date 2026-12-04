local StoreFromCommentCtrl = Class("StoreFromCommentCtrl", ClassList.UIBaseCtrl)

function StoreFromCommentCtrl:Create(param)
  return ClassList.StoreFromCommentCtrl.new(param)
end

function StoreFromCommentCtrl:Init(param)
  self.super:Init(param)
end

function StoreFromCommentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.model:InitDevelopData()
  self.view.widgets.storeLabels:setTouchable(false)
  local groups = self.model:GetGroups()
  self.view.widgets.storeLabels:setNumItems(#self.model:GetGroups())
  self.view.widgets.storeLabels:setTouchable(true)
  self:SetSelctTab(1)
end

function StoreFromCommentCtrl:Refresh()
  self.super:Refresh()
  self.model:InitDevelopData()
end

function StoreFromCommentCtrl:Reset()
  self.super:Reset()
end

function StoreFromCommentCtrl:Remove()
  self.super:Reset()
end

function StoreFromCommentCtrl:FGUIHandleEvent(eventName)
end

function StoreFromCommentCtrl:StoreLabelsItemRenderer(comp, idx, obj)
  local Group = self.model:GetPosGroupData(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if itemObj then
    self.view:LabelRenderer(itemObj, Group)
  end
end

function StoreFromCommentCtrl:AddbuttonClick(obj, context)
end

function StoreFromCommentCtrl:StoreLabelsClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  self:SetSelctTab(index)
end

function StoreFromCommentCtrl:SetSelctTab(luaindex, contentData)
  local c_index = luaindex - 1
  if 0 <= c_index and c_index < self.view.widgets.storeLabels:numChildren() then
    self.view.widgets.storeLabels:setSelectedIndex(c_index)
    self.view.widgets.storeLabels:scrollToView(c_index)
    local itemIndex = self.view.widgets.storeLabels:childIndexToItemIndex(c_index) + 1 or 1
    if itemIndex < 1 then
      itemIndex = 1
    end
    local Group = self.model:GetPosGroupData(itemIndex)
    local items = self.model:GetStoresItem(Group.GroupID)
    if 0 < #items then
      self.view.widgets.storesStorelist:setTouchable(false)
      self.view.widgets.storesStorelist:setNumItems(#items)
      self.view.widgets.storesStorelist:setTouchable(true)
    else
      self.view.widgets.storesStorelist:setTouchable(false)
      self.view.widgets.storesStorelist:setNumItems(0)
      self.view.widgets.storesStorelist:setTouchable(true)
    end
  end
end

function StoreFromCommentCtrl:StoresStorelistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  if not (0 <= index) or index < self.view.widgets.storeLabels:numChildren() then
  end
end

function StoreFromCommentCtrl:StoresStorelistItemRenderer(comp, idx, obj)
  local storeItem = self.model:GetStoreItemByIndex(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if itemObj then
    self.view:StoreItemRenderer(itemObj, storeItem)
  end
end

function StoreFromCommentCtrl:StoresAddButtonClick(obj, context)
end

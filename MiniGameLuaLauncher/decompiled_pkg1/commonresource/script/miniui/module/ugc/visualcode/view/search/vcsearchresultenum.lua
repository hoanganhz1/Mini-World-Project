local VCSearchResultEnum = ClassEx("VCSearchResultEnum")

function VCSearchResultEnum:Create(param)
  return ClassList.VCSearchResultEnum.new(param)
end

function VCSearchResultEnum:Init(param)
  self.root = param.root
  self:InitUI()
end

function VCSearchResultEnum:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.itemList = self.widgets.main:getChild("itemList")
  self.widgets.itemList:setVirtual()
  self.widgets.typeList = self.widgets.main:getChild("typeList")
  self.uiController = self.widgets.main:getController("c1")
end

function VCSearchResultEnum:RegisterUIEvents()
  FuiRegEventAutoRecycle(self.widgets.itemList, UIEventType_ClickItem, function(this, context)
    self:OnItemListItemClicked(this, context)
  end)
  FuiRegCallBack(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnItemListItemRenderer(comp, idx, obj)
  end)
  FuiRegCallBack(self.widgets.itemList, "GList.itemProvider", function(comp, idx)
    return self:OnItemListItemProvider(comp, idx)
  end)
end

function VCSearchResultEnum:UnRegisterUIEvents()
  UnFuiRegisterEvent(self.widgets.itemList, UIEventType_ClickItem)
end

function VCSearchResultEnum:OnShow(param)
  if not self.root then
    return
  end
  if self.uiController then
    self.uiController:setSelectedIndex(0)
  end
  self.root:setVisible(true)
  if not param then
    return
  end
  self.model = param.model
  self:RegisterUIEvents()
  self:InitBlockList(param)
end

function VCSearchResultEnum:OnHide()
  if not self.root then
    return
  end
  self.root:setVisible(false)
  self:UnRegisterUIEvents()
end

function VCSearchResultEnum:OnRemove()
end

function VCSearchResultEnum:InitBlockList(param)
  if not (param and param.resList) or #param.resList <= 0 then
    self.widgets.itemList:setNumItems(0)
    return
  end
  self.dataList = param.resList
  self.widgets.itemList:setLineGap(24)
  self.widgets.itemList:setColumnGap(16)
  self.widgets.itemList:setColumnCount(2)
  self.widgets.itemList:setAutoResizeItem(true)
  self.widgets.itemList:setNumItems(#self.dataList[1])
  self.widgets.itemList:scrollToView(0, false)
  self.widgets.itemList:setSelectedIndex(-1)
  self.widgets.typeList:setVisible(false)
end

function VCSearchResultEnum:OnItemListItemClicked(this, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local index = item:getCustomData()
  if self.dataList[1][index] and self.model.paramData then
    self.model:SetChecked(self.dataList[1][index].ID, true)
  end
end

function VCSearchResultEnum:OnItemListItemRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  local cellData = self.dataList[1][idx + 1]
  local title = obj:getChild("title")
  if title then
    title:setText(cellData.Name)
    title:setFontSize(18)
  end
  obj:setCustomData(idx + 1)
end

function VCSearchResultEnum:OnItemListItemProvider(comp, idx)
  return "ui://ugc_visualcode/roundedCheck"
end

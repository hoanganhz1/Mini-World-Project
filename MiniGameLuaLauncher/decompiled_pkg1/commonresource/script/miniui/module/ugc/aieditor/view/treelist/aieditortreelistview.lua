local AIEditorTreeListView = ClassEx("AIEditorTreeListView")

function AIEditorTreeListView:Create(param)
  return ClassList.AIEditorTreeListView.new(param)
end

function AIEditorTreeListView:Init(param)
  self.root = param.root
end

function AIEditorTreeListView:InitView()
  self.widgets = {}
  self.widgets.search = self.root:getChild("input")
  self.widgets.searchTips1 = self.root:getChild("inputTipIcon")
  self.widgets.searchTips2 = self.root:getChild("inputTipTxt")
  self.widgets.closeSearch = self.root:getChild("closeSearch")
  self.widgets.newTree = self.root:getChild("newTree")
  self.widgets.list = self.root:getChild("list")
  setNeedFilterText(self.widgets.search)
end

function AIEditorTreeListView:RefreshTips(flg)
  self.widgets.searchTips1:setVisible(flg)
  self.widgets.searchTips2:setVisible(flg)
  self.widgets.closeSearch:setVisible(not flg)
end

function AIEditorTreeListView:ListRender(data, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName("treelist_" .. idx)
  local name = obj:getChild("title")
  local selBg = obj:getChild("selBg")
  local info = obj:getChild("info")
  local more = obj:getChild("more")
  selBg:setVisible(data.isSelected)
  name:setText(data.name or "")
  if data.bindtext then
    if data.color then
      info:setColor(data.color)
    end
    info:setText(data.bindtext)
  else
    info:setText("")
  end
  self.cellTable[data.uuid] = obj
end

function AIEditorTreeListView:RenderList(num)
  self.cellTable = {}
  self.widgets.list:setNumItems(num)
end

function AIEditorTreeListView:UpdateName(uuid, text)
  local obj = self.cellTable[uuid]
  if obj then
    obj:getChild("title"):setText(text)
  end
end

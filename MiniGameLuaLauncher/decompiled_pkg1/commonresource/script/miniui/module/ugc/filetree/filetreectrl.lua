local FileTreeCtrl = Class("FileTreeCtrl", ClassList.UIBaseCtrl)

function FileTreeCtrl:Create(param)
  return ClassList.FileTreeCtrl.new(param)
end

function FileTreeCtrl:Init(param)
  self.super:Init(param)
  self.param = param
end

function FileTreeCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitCallBacks()
end

function FileTreeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.ClickCloseBtn then
      self:ClickCloseBtn()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tree, UIEventType_ClickItem, function(obj, context)
    if self.ClickTreeItem then
      self:ClickTreeItem(context)
    end
  end)
end

function FileTreeCtrl:InitCallBacks()
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tree, "GTree.treeNodeRender", function(comp, node, obj)
    if self.TreeNodeRenderer then
      self:TreeNodeRenderer(node, obj)
    end
  end)
end

function FileTreeCtrl:Refresh()
  self.super:Refresh()
  self:CreateTreeNode(self.param.data, self.view.widgets.tree:getRootNode())
end

function FileTreeCtrl:CreateTreeNode(data, node)
  if type(data) ~= "table" then
    return
  end
  for _, v in pairs(data) do
    if type(v) == "table" then
      local index = 0
      if not v.isFolder then
        local fileData = {
          fileName = v.fileName,
          fileDir = "\230\150\135\228\187\182\231\155\174\229\189\149",
          fileType = "\230\150\135\228\187\182\231\177\187\229\158\139",
          fileID = "\230\150\135\228\187\182ID"
        }
        self.model:AddData(fileData)
        index = self.model:GetDataCount()
      end
      local treeNode = self.view:CreateTreeNode(v, node, index)
      if v.isFolder then
        self:CreateTreeNode(v.data, treeNode)
      end
    end
  end
end

function FileTreeCtrl:ClickCloseBtn()
  GetInst("MiniUIManager"):CloseUI("FileTreeAutoGen")
end

function FileTreeCtrl:ClickTreeItem(context)
  local node = tolua.cast(context:getData(), "miniui.GButton"):treeNode()
  local data = node:getData()
  if data and data.index then
    local index = data.index
    local fileData = self.model:GetDataByIndex(index)
    print("******* FileTreeCtrl:ClickTreeItem, fileData:", fileData)
  end
end

function FileTreeCtrl:TreeNodeRenderer(node, obj)
  local btn = node:getCell()
  local data = node:getData()
  if node:isFolder() then
    btn:setText(data.fileName or "file")
  elseif "table" == type(data) then
    if node:getData().fileIcon then
      btn:setIcon(data.fileIcon)
    else
      btn:setIcon("ui://ugc_fileTree/file")
    end
    btn:setText(data.fileName or "file")
  else
    btn:setIcon("ui://ugc_fileTree/file")
    btn:setText(data)
  end
end

function FileTreeCtrl:Reset()
  self.super:Reset()
end

function FileTreeCtrl:FGUIHandleEvent(eventName)
end

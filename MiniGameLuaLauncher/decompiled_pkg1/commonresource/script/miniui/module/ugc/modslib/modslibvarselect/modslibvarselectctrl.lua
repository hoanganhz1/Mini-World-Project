local ModsLibVarSelectCtrl = ClassEx("ModsLibVarSelectCtrl", ClassList.UIBaseCtrl)

function ModsLibVarSelectCtrl:Create(param)
  return ClassList.ModsLibVarSelectCtrl.new(param)
end

function ModsLibVarSelectCtrl:Init(param)
  self.super:Init(param)
  self.define.TypeDef = {GLOBAL = 1, LOCAL = 2}
end

function ModsLibVarSelectCtrl:Start()
  self.super:Start()
end

function ModsLibVarSelectCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtn, UIEventType_Click, function(obj, context)
      self:OKBtnOnClick()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.varList, "GTree.treeNodeRender", function(comp, node, obj)
      self:renderTreeNode(node, obj)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.tableList, "GList.itemRenderer", function(comp, idx, obj)
      self.view:UpdateTableItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.tableList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.tableList:getSelectedIndex() + 1
      self.model:SetCurTabIndex(index)
      self:UpdateList()
    end)
  end
end

function ModsLibVarSelectCtrl:Refresh()
  self.super:Refresh()
  local dataList = GetInst("ModsLibPkgVarSelectInterface"):GetDataList()
  local dataTypeList = GetInst("ModsLibPkgVarSelectInterface"):GetDataTypeList()
  self.model:SetDataList(dataList)
  self.model:SetDataTypeList(dataTypeList)
  self.view.tableList:setNumItems(2)
  self.view.tableList:setSelectedIndex(0)
  self.model:SetCurTabIndex(1)
  self:UpdateList()
end

function ModsLibVarSelectCtrl:Reset()
  self.super:Reset()
end

function ModsLibVarSelectCtrl:OnRemove()
end

function ModsLibVarSelectCtrl:FGUIHandleEvent(eventName)
end

function ModsLibVarSelectCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("ModsLibVarSelectAutoGen")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.onClose then
    incomingParam:onClose()
  end
end

function ModsLibVarSelectCtrl:UpdateList()
  local dataList = self.model:GetCurDataList()
  local dataTypeList = self.model:GetDataTypeList()
  self:InitTreelist(dataList, dataTypeList)
end

function ModsLibVarSelectCtrl:OKBtnOnClick()
  GetInst("MiniUIManager"):CloseUI("ModsLibVarSelectAutoGen")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.onConfirm then
    incomingParam:onConfirm()
  end
end

function ModsLibVarSelectCtrl:GetTypeBtnName(nType)
  local param = DefMgr:getTriggerParamDef(nType)
  local name = ""
  if param then
    name = param.Desc
  end
  return name
end

function ModsLibVarSelectCtrl:InitTreelist(dataList, dataTypeList)
  self.view.varList:removeChildren()
  if not dataList or not dataTypeList then
    return
  end
  for nType, data in pairs(dataList) do
    local sTypeName = self:GetTypeBtnName(dataTypeList[nType])
    self:AddTreeNode(sTypeName, data, self.view.varList:getRootNode())
  end
end

function ModsLibVarSelectCtrl:AddTreeNode(sTypeName, data, root)
  local topNode = GTreeNode:create(true)
  topNode:setData(sTypeName .. "___tree")
  root:addChild(topNode)
  if nil ~= data then
    for i, node in ipairs(data) do
      local name = node and node.name
      name = name or ""
      self:AddLeafNode(name, topNode)
    end
  end
  self.view.varList:expandAll(topNode)
end

function ModsLibVarSelectCtrl:AddLeafNode(name, root)
  local topNode = GTreeNode:create(true)
  topNode:setData(name .. "___leaf")
  root:addChild(topNode)
end

function ModsLibVarSelectCtrl:renderTreeNode(node, obj)
  local cell = node:getCell()
  local name = node:getData()
  local leaf = cell:getController("leaf")
  local sufix = string.sub(name, -7)
  if leaf and sufix == "___tree" then
    leaf:setSelectedIndex(0)
  elseif leaf and sufix == "___leaf" then
    leaf:setSelectedIndex(1)
  end
  local len = string.len(name)
  cell:setText(string.sub(name, 1, len - 7))
end

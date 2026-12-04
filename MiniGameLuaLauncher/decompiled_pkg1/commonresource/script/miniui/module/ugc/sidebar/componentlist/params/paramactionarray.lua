local ParamActionArray = ClassEx("ParamActionArray", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamActionArray:Init(params)
  self.idx = 0
  self.value = self:GetValue()
  self.status = ParamTypeDef.ArrayItemStatus.Normal
  self.isRemove = false
  self.isRunAction = false
  self:CreateUI()
  self:RefreshUI()
end

function ParamActionArray:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "action_param")
  self.editBtn = self.uiNode:getChild("edit")
  self.addBtn = self.uiNode:getChild("add")
  self.preview = self.uiNode:getChild("preview")
  self.cancle = self.uiNode:getChild("cancle")
  self.stopAction = self.uiNode:getChild("stopAction")
  self.controller = self.uiNode:getController("status")
  self.editBtn:addEventListener(UIEventType_Click, function(context)
    self:OnEditItem()
  end)
  self.addBtn:addEventListener(UIEventType_Click, function(context)
    self:OnAddClick()
  end)
  self.cancle:addEventListener(UIEventType_Click, function(context)
    self:OnEditItem()
    self.editBtn:setSelected(false)
    self:UpdateActionStatus()
  end)
  self.preview:addEventListener(UIEventType_Click, function(context)
    local property = self:GetSceneNodeProperty()
    if property then
      local component = property:GetInstanceComponent()
      if component and component.Preview then
        component:Preview(nil, true)
        GetInst("SceneTreeInterface"):CloseSelectEffect()
        self.isRunAction = true
        self:UpdateActionStatus()
      end
    end
  end)
  self.stopAction:addEventListener(UIEventType_Click, function(context)
    GetInst("SceneTreeInterface"):OpenSelectEffect()
    self._msgHandler:dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  end)
  if not self.config.canEdit then
    self.editBtn:setVisible(false)
    self.addBtn:setVisible(false)
  else
    self.editBtn:setVisible(true)
    self.addBtn:setVisible(true)
  end
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  self:RefreshValue(self.value)
  self:UpdateActionStatus()
end

function ParamActionArray:CreateId()
  self.idx = self.idx + 1
  return self.idx
end

function ParamActionArray:OnEditItem()
  self.isRemove = not self.isRemove
  for index, child in ipairs(self.children) do
    if child.OnUpdateStatus then
      child:OnUpdateStatus(self.isRemove)
    end
  end
  self:UpdateActionStatus()
end

function ParamActionArray:GetName(property)
  local name = GetS("300500")
  local items = property:GetItems() or {}
  if #items == 0 then
    return name .. "1"
  else
    for index = 1, #items do
      local isExits = false
      local displayName = name .. tostring(index)
      for j = 1, #items do
        local item = items[j]
        if item and item.value.displayName and string.find(item.value.displayName, displayName) and not isExits then
          isExits = true
          break
        end
      end
      if not isExits then
        return displayName
      end
    end
    return name .. tostring(#items + 1)
  end
  return name
end

function ParamActionArray:OnAddItem(data)
  local property = self:GetSceneNodeProperty()
  if property and data.arrayIdx then
    local item = property:GetItemByIndex(data.arrayIdx)
    if item then
      local ActionItemConfig = UgcDeepCopy(ActionItemConfig or {})
      for key, value in pairs(item.value or {}) do
        if ActionItemConfig[key] then
          ActionItemConfig[key].value = value
        end
      end
      local child = GetInst("ParamsManager"):GetMergeItemData(ActionItemConfig, data.arrayIdx, self.componentId, self.id)
      local brief = self:CreateActionItemConfig(data.arrayIdx, item, child)
      self:AddChild(brief, true)
      self:UpdateActionStatus()
    end
  end
end

function ParamActionArray:OnAddClick()
  local property = self:GetSceneNodeProperty()
  if property then
    local items = property:GetItems()
    local curCmd = ClassList.SceneTreeCmdActionAdd.new({
      objId = GetInst("ParamsManager"):GetObjId(),
      componentId = self.componentId,
      propertyId = self.id,
      arrayIdx = #items + 1,
      displayName = self:GetName(property)
    })
    GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
  end
end

function ParamActionArray:OnRemoveItem(data)
  if not data or not data.arrayIdx then
    return
  end
  for index, luaNode in ipairs(self.children or {}) do
    if luaNode.componentId == data.componentId and luaNode.arrayIdx == data.arrayIdx then
      table.remove(self.children, index)
      luaNode:SetParent(nil)
      luaNode:ReturnPool()
      self:Refresh()
      self:RefreshRoot()
      local property = self:GetSceneNodeProperty()
      if property then
        for idx, luaNode in ipairs(self.children) do
          if luaNode.SetArrayIdx then
            luaNode:SetArrayIdx(idx)
          end
        end
        local items = property:GetItems()
        if #items == 0 then
          self:OnEditItem()
          self.editBtn:setSelected(false)
        end
      end
      self:UpdateActionStatus()
      return true
    end
  end
  return false
end

function ParamActionArray:RemoveItem(child)
  if not child or not child.arrayIdx then
    return
  end
  local data
  if child.config.item then
    data = {}
    child.config.item:ToCfg(data)
  end
  local property = self:GetSceneNodeProperty()
  if property then
    local curCmd = ClassList.SceneTreeCmdActionRemove.new({
      objId = GetInst("ParamsManager"):GetObjId(),
      componentId = self.componentId,
      propertyId = self.id,
      arrayIdx = child.arrayIdx,
      displayName = self:GetName(property),
      propertys = data
    })
    GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
  end
end

function ParamActionArray:RefreshUI()
  for index, value in ipairs(self.children or {}) do
    table.remove(self.children, index)
    child:SetParent(nil)
    child:ReturnPool()
  end
  self:Refresh()
  self:RefreshRoot()
  local property = self:GetSceneNodeProperty()
  if property then
    local items = property:GetItems()
    for idx, item in ipairs(items) do
      local ActionItemConfig = UgcDeepCopy(ActionItemConfig or {})
      for key, value in pairs(item.value or {}) do
        if ActionItemConfig[key] then
          ActionItemConfig[key].value = value
        end
      end
      local child = GetInst("ParamsManager"):GetMergeItemData(ActionItemConfig, idx, self.componentId, self.id)
      local brief = self:CreateActionItemConfig(idx, item, child)
      self:AddChild(brief, true)
    end
  end
end

function ParamActionArray:SetData(value)
  self.value = value
  self:SetComponentValue(value)
  self:RefreshValue(self.value)
end

function ParamActionArray:RegisterUIEvent()
end

function ParamActionArray:UnRegisterUIEvent()
end

function ParamActionArray:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamActionArray:RefreshValue(value)
end

function ParamActionArray:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Preview_Notify_Stop_Action] = function(eventName, param)
      self.isRunAction = false
      self:UpdateActionStatus()
    end
  }
  return events
end

function ParamActionArray:GetStatus()
  return self.isRemove
end

function ParamActionArray:CreateActionItemConfig(index, item, propertys)
  if not index or not propertys then
    return
  end
  local temp = {
    type = SceneTreeDefine.DataType.Array.type,
    itemType = SceneTreeDefine.DataType.Action.type,
    style = ComponentUIStyle.ActionItem,
    propertyType = ParamTypeDef.PropertyType.ArrayItem,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = index,
    propertys = propertys,
    switch = ActionItemConfig.isEnable.value,
    displayName = propertys.displayName,
    ActionType = ActionItemConfig.actionType.value,
    ActionItemConfig = ActionItemConfig or {},
    isRemove = self.isRemove,
    parent = self,
    item = item
  }
  return temp
end

function ParamActionArray:UpdateActionStatus()
  local property = self:GetSceneNodeProperty()
  if property then
    local items = property:GetItems()
    if 0 < #items then
      if self.editBtn:isSelected() then
        self.controller:setSelectedIndex(1)
      elseif self.isRunAction then
        self.controller:setSelectedIndex(3)
      else
        self.controller:setSelectedIndex(2)
      end
    else
      self.controller:setSelectedIndex(0)
    end
  end
  self:RefreshSize()
  self:RefreshRoot()
end

function ParamActionArray:SetActionBtnY(height)
  self.preview:setY(height)
  self.cancle:setY(height)
  self.stopAction:setY(height)
  return height + self.preview:getSize().height + 24
end

function ParamActionArray:RefreshSize()
  local height = self.baseHeight
  local childScale = 0
  for i, childParam in ipairs(self.children) do
    if childParam:IsVisiable() then
      childParam:SetY(height)
      height = height + childParam:GetSize().height * childParam.scale + 24 * childParam.scale
      childScale = childParam.scale
    end
  end
  local property = self:GetSceneNodeProperty()
  if property then
    local items = property:GetItems()
    if 0 < #items then
      height = self:SetActionBtnY(height)
    end
  end
  self.uiNode:setHeight(height)
end

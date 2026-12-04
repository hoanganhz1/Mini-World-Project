local ParamModelAttrArray = ClassEx("ParamModelAttrArray", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamModelAttrArray:Init(params)
  self.idx = 0
  self.value = self:GetValue()
  self.status = ParamTypeDef.ArrayItemStatus.Normal
  self.isRemove = false
  self:CreateUI()
  self:RefreshUI()
end

function ParamModelAttrArray:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "action_param")
  self.editBtn = self.uiNode:getChild("edit")
  self.addBtn = self.uiNode:getChild("add")
  self.editBtn:setVisible(false)
  self.addBtn:setVisible(false)
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  self:RefreshValue(self.value)
end

function ParamModelAttrArray:CreateId()
  if not self.children then
    return 1
  else
    return #self.children + 1
  end
end

function ParamModelAttrArray:OnAddItem(index)
  self.objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self.componentId)
    if component then
      local property = component:GetProperty(self.id)
      if property then
        local ItemConfig = UgcDeepCopy(ModelAttrItemConfig[self.config.itemConfigKey] or {})
        local item = property:CreateItem(index, true)
        ItemConfig.value = item.value
        local id = self:CreateId()
        local brief = self:CreateItemConfig(id, ItemConfig, item)
        self:AddChild(brief, true)
      end
    end
  end
end

function ParamModelAttrArray:OnRemoveItem()
  if not self.children or #self.children <= 0 then
    return
  end
  local index = #self.children
  if self.children[index] then
    local child
    child = self.children[index]
    child:SetParent(nil)
    child:ReturnPool()
    table.remove(self.children, index)
    self:Refresh()
    self:RefreshRoot()
    self.objId = GetInst("ParamsManager"):GetObjId()
    local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
    if sceneNode then
      local component = sceneNode:GetComponentByName(self.componentId)
      if component then
        local property = component:GetProperty(self.id)
        if property and child.config and child.config.item then
          local item = child.config.item
          property:DeleteItem(item)
        end
      end
    end
    return true
  end
  return false
end

function ParamModelAttrArray:RefreshUI()
  for index, value in ipairs(self.children or {}) do
    value:SetParent(nil)
    value:ReturnPool()
  end
  self.children = {}
  self:Refresh()
  self:RefreshRoot()
  self.objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self.componentId)
    if component then
      local property = component:GetProperty(self.id)
      if property then
        local items = property:GetItems()
        for idx, item in ipairs(items) do
          local ItemConfig = UgcDeepCopy(ModelAttrItemConfig[self.config.itemConfigKey] or {})
          ItemConfig.value = item.value
          local id = self:CreateId()
          local brief = self:CreateItemConfig(id, ItemConfig, item)
          self:AddChild(brief, true)
        end
      end
    end
  end
  self:RefreshVisibility()
end

function ParamModelAttrArray:SetData(value)
  self.value = value
  self:SetComponentValue(value)
  self:RefreshValue(self.value)
end

function ParamModelAttrArray:RegisterUIEvent()
end

function ParamModelAttrArray:UnRegisterUIEvent()
end

function ParamModelAttrArray:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamModelAttrArray:RefreshValue(value)
end

function ParamModelAttrArray:GetEvents()
  local events = {}
  return events
end

function ParamModelAttrArray:GetStatus()
  return self.isRemove
end

function ParamModelAttrArray:CreateItemConfig(index, propertys, item)
  if not index or not propertys then
    return
  end
  local temp = {
    type = SceneTreeDefine.DataType.Array.type,
    propertyType = ParamTypeDef.PropertyType.ArrayItem,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = index,
    parent = self,
    item = item
  }
  for key, value in pairs(propertys) do
    temp[key] = value
  end
  return temp
end

function ParamModelAttrArray:RefreshVisibility()
  local flag = true
  self.modelScriptNode = GetInst("ParamsManager"):GetParam("Model", "model")
  if self.modelScriptNode and self.modelScriptNode.IsShowMatAndColor then
    flag = self.modelScriptNode:IsShowMatAndColor(self.modelScriptNode.value)
    self:SetVisible(flag)
  end
  return flag
end

function ParamModelAttrArray:RefreshAttribute(submeshNum, valueTable)
  local flag = self:RefreshVisibility()
  if not flag then
    return
  end
  if not self.children then
    return
  end
  local deltaNum = submeshNum
  if submeshNum > #self.children then
    deltaNum = submeshNum - #self.children
    for i = 1, deltaNum do
      self:OnAddItem(i)
    end
  elseif submeshNum < #self.children then
    deltaNum = #self.children - submeshNum
    for i = deltaNum, 1, -1 do
      self:OnRemoveItem()
    end
  end
  for idx, luaNode in ipairs(self.children) do
    luaNode.arrayIdx = idx
  end
  if valueTable then
    for idx, luaNode in ipairs(self.children) do
      luaNode:SetComponentValue(valueTable[idx] or nil)
      luaNode:RefreshFromActor(valueTable[idx] or nil)
    end
  end
  self:SetValue()
end

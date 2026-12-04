local ParamsManager = ClassEx("ParamsManager")
local paramType = _G.ParamTypeDef.paramType
local instance

function ParamsManager:GetInst()
  if not instance then
    instance = ClassList.ParamsManager.instance()
  end
  return instance
end

function ParamsManager:Init()
  self._components = {}
  self.params = {}
  self.objId = nil
end

function ParamsManager:SetParamValue()
end

function ParamsManager:CreateComponent(params)
  local componentId = params.cfg.componentId
  local component = ClassList.ComponentRoot.new(params)
  return component
end

function ParamsManager:CreateParam(params)
  local cfg = params.cfg
  local componentId = cfg.componentId
  local propertyId = cfg.propertyId
  local paramTy = cfg.type
  local paramStyle = cfg.style
  local paramLuaNode = GetInst("NodePool"):GetClassType(paramTy, paramStyle).new(params)
  paramLuaNode:SetObjId(self.objId)
  table.insert(self.params, {
    luaNode = paramLuaNode,
    componentId = componentId,
    propertyId = propertyId,
    arrayIdx = cfg.arrayIdx,
    ItemKey = cfg.ItemKey,
    pointIdx = cfg.pointIdx,
    pointKey = cfg.pointKey
  })
  return paramLuaNode
end

function ParamsManager:GetParam(componentId, propertyId)
  for _, param in ipairs(self.params) do
    if not param.arrayIdx and not param.ItemKey and not param.pointIdx and not param.pointKey and param.componentId == componentId and param.propertyId == propertyId then
      return param.luaNode
    end
  end
end

function ParamsManager:GetArrayParam(componentId, propertyId, arrayIdx, arrayKey)
  for _, param in ipairs(self.params) do
    if not param.pointIdx and not param.pointKey and param.componentId == componentId and param.propertyId == propertyId and param.arrayIdx == arrayIdx and param.ItemKey == arrayKey then
      return param.luaNode
    end
  end
end

function ParamsManager:GetPathPointParam(componentId, propertyId, arrayIdx, arrayKey, pointIdx, pointKey)
  for _, param in ipairs(self.params) do
    if param.componentId == componentId and param.propertyId == propertyId and param.arrayIdx == arrayIdx and param.ItemKey == arrayKey and param.pointIdx == pointIdx and param.pointKey == pointKey then
      return param.luaNode
    end
  end
end

function ParamsManager:RemoveComponent(componentId)
  for i = #self.params, 1, -1 do
    local param = self.params[i]
    if param.componentId == componentId then
      table.remove(self.params, i)
    end
  end
end

function ParamsManager:RemoveParam(componentId, propertyId)
  for i = #self.params, 1, -1 do
    local param = self.params[i]
    if param.componentId == componentId and param.propertyId == propertyId then
      table.remove(self.params, i)
    end
  end
end

function ParamsManager:RemoveArrayParam(componentId, propertyId, arrayIdx, key)
  for i = #self.params, 1, -1 do
    local param = self.params[i]
    if param.componentId == componentId and param.propertyId == propertyId and param.arrayIdx == arrayIdx and param.ItemKey == key then
      table.remove(self.params, i)
    end
  end
end

function ParamsManager:RemovePathPointParam(componentId, propertyId, arrayIdx, key, pointIdx, pointKey)
  for i = #self.params, 1, -1 do
    local param = self.params[i]
    if param.componentId == componentId and param.propertyId == propertyId and param.arrayIdx == arrayIdx and param.ItemKey == key and param.pointIdx == pointIdx and param.pointKey == pointKey then
      table.remove(self.params, i)
    end
  end
end

function ParamsManager:GetComponentBeShrink()
end

function ParamsManager:GetFillData(property, componentId)
  local propertyId = property:GetName()
  local temp = {
    componentId = componentId,
    propertyId = property:GetName(),
    type = property:GetType(),
    value = property:GetValue(),
    displayName = property.displayName or property:GetName(),
    children = property.children,
    sort = property.sort or 10000,
    style = property.style,
    tips = property.tips,
    propertyType = ParamTypeDef.PropertyType.Normal,
    hide = property.hide
  }
  if property:GetType() == "Boolean" then
    temp.switchCloseShowChildren = property.switchCloseShowChildren
  elseif property:GetType() == "Number" then
    temp.style = temp.style or ComponentUIStyle.NumberButton
    temp.value = temp.value or 0
    temp.minValue = property.minValue or -(math.pow(2, 31) - 1)
    temp.maxValue = property.maxValue or math.pow(2, 31) - 1
    temp.format = property.format
    temp.stride = property.stride
  elseif property:GetType() == "Vector3" then
    local defualt = math.pow(2, 31) - 1
    temp.style = temp.style or ComponentUIStyle.Vector3Input
    temp.minValue = property.minValue or {
      x = -defualt,
      y = -defualt,
      z = -defualt
    }
    temp.maxValue = property.maxValue or {
      x = defualt,
      y = defualt,
      z = defualt
    }
    if type(temp.minValue) ~= "table" then
      temp.minValue = {}
    end
    if type(temp.maxValue) ~= "table" then
      temp.maxValue = {}
    end
    temp.minValue.x = temp.minValue.x or -defualt
    temp.minValue.y = temp.minValue.y or -defualt
    temp.minValue.z = temp.minValue.z or -defualt
    temp.maxValue.x = temp.maxValue.x or defualt
    temp.maxValue.y = temp.maxValue.y or defualt
    temp.maxValue.z = temp.maxValue.z or defualt
    temp.format = property.format
    temp.stride = property.stride
    temp.displayNames = property.displayNames
  elseif property:GetType() == "Enum" then
    temp.enumDef = property.enumDef
    temp.optionDesc = property.optionDesc
    temp.showTitle = property.showTitle
    temp.style = property.style or ComponentUIStyle.EnumDrapdown
  elseif property:GetType() == "CheckList" then
    temp.checkListDef = property.checkListDef
    temp.showTitle = property.showTitle
  elseif property:GetType() == "String" then
    temp.maxLength = property.maxLength or 10
    temp.multiLine = property.multiLine or false
  elseif property:GetType() == "Group" then
    temp.style = temp.style or ComponentUIStyle.Jump
    temp.output = UgcDeepCopy(property.output or {})
    temp.itemStyle = UgcDeepCopy(property.itemStyle or {})
  elseif property:GetType() == "Array" then
    temp.itemType = property.itemType or Mini.Action
    temp.maxNum = property.maxNum or 10000
    temp.canEdit = property.canEdit or false
    temp.itemConfigKey = property.itemConfigKey
  end
  return temp
end

function ParamsManager:getSceneNodeComponentList(sceneNode)
  if not sceneNode then
    return {}
  end
  local ret = {}
  local components = sceneNode:GetComponents()
  for idx, component in ipairs(components or {}) do
    local componentId = component.name
    local displayName = component.displayName or "displayName"
    local comp = {
      componentId = componentId,
      displayName = displayName,
      params = {}
    }
    table.insert(ret, comp)
    local propertys = component:GetProperties()
    for i, property in ipairs(propertys or {}) do
      if property:GetType() then
        local propertyId = property:GetName()
        local temp = self:GetFillData(property, componentId)
        if temp then
          comp.params[propertyId] = temp
        end
      end
    end
  end
  return ret
end

function ParamsManager:GenComponentListData(objId)
  if not objId then
    return {}
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local ret = {}
    local components = self:getSceneNodeComponentList(sceneNode)
    for _, component in ipairs(components or {}) do
      local tmpComponent = {
        children = {},
        componentId = component.componentId,
        displayName = component.displayName
      }
      table.insert(ret, tmpComponent)
      local tmpParams = {}
      for key, value in pairs(component.params or {}) do
        tmpParams[key] = true
      end
      local rootPropertys = {}
      local childPropertys = {}
      for propertyId, property in pairs(component.params or {}) do
        local children = property.children
        if children and 0 < #children then
          rootPropertys[propertyId] = true
          property.children = {}
          for _, childid in ipairs(children) do
            if childid ~= propertyId and component.params[childid] then
              local tmp = component.params[childid]
              table.insert(property.children, tmp)
              childPropertys[childid] = true
              tmpParams[childid] = nil
            end
          end
        end
      end
      for propertyId, _ in ipairs(rootPropertys) do
        if not childPropertys[propertyId] then
          table.insert(tmpComponent.children, component.params[propertyId])
        end
      end
      for propertyId, _ in pairs(tmpParams or {}) do
        table.insert(tmpComponent.children, component.params[propertyId])
      end
      table.sort(tmpComponent.children, function(a, b)
        return a.sort < b.sort
      end)
    end
    return ret
  end
  return {}
end

function ParamsManager:SetObjId(objId)
  self.objId = objId
end

function ParamsManager:GetObjId()
  return self.objId
end

function ParamsManager:GetMergeItemData(config, arrayIdx, componentId, propertyId)
  local tmpParams = {}
  for key, value in pairs(config or {}) do
    if type(config[key]) == "table" then
      tmpParams[key] = true
      config[key].propertyType = ParamTypeDef.PropertyType.ArrayItem
      config[key].componentId = componentId
      config[key].propertyId = propertyId
      config[key].arrayIdx = arrayIdx
      config[key].ItemKey = key
      config[key].sort = value.sort or 10000
    end
  end
  local newProperty = {}
  for propertyId, property in pairs(config or {}) do
    local children = property.ItemPropertys
    if children and 0 < #children then
      property.children = {}
      for _, childid in ipairs(children) do
        if childid ~= propertyId and config[childid] then
          local tmp = config[childid]
          table.insert(property.children, tmp)
          tmpParams[childid] = nil
        end
      end
    end
  end
  for propertyId, property in pairs(tmpParams or {}) do
    table.insert(newProperty, config[propertyId])
  end
  table.sort(newProperty, function(a, b)
    return a.sort < b.sort
  end)
  return newProperty
end

function ParamsManager:SetComponentValue(data)
  if not (data ~= nil and not data.value ~= nil and data.objId and data.propertyType and data.componentId) or not data.propertyId then
    return
  end
  self:SetComponentNilValue(data)
end

function ParamsManager:SetComponentNilValue(data)
  if not (data.objId and data.propertyType and data.componentId) or not data.propertyId then
    return
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(data.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(data.componentId)
    if component then
      local property = component:GetProperty(data.propertyId)
      if property then
        if data.propertyType == ParamTypeDef.PropertyType.Normal then
          property:SetValue(data.value)
        elseif data.propertyType == ParamTypeDef.PropertyType.ArrayBase then
        elseif data.propertyType == ParamTypeDef.PropertyType.ArrayItem then
          if data.arrayIdx and property:GetType() == SceneTreeDefine.DataType.Array.type then
            if data.key then
              local extraData = {
                objId = data.objId,
                componentId = data.componentId,
                propertyId = data.propertyId,
                arrayIdx = data.arrayIdx
              }
              property:SetItemMemberValue(data.arrayIdx, data.key, data.value, extraData)
            else
              property:SetItemValue(data.arrayIdx, data.value)
            end
          end
        elseif data.propertyType == ParamTypeDef.PropertyType.PathPoint and data.arrayIdx and data.key and data.pointIdx and data.pointKey then
          local item = property:GetItemByIndex(data.arrayIdx)
          if item then
            item:SetPathMemberValue(data.arrayIdx, data.pointIdx, data.pointKey, data.value)
          end
        end
      end
    end
  end
end

function ParamsManager:GetComponentInfo(componentName)
  if not componentName then
    return
  end
  if not self.configs or not self.configsMap then
    self.configs = {}
    self.configsMap = {}
    local csvConfig = GetInst("CsvConfig")
    local lineSize = csvConfig:GetLineNum("ComponentConfig")
    for i = 1, lineSize do
      local row = csvConfig:GetOneLineValues("ComponentConfig", i)
      table.insert(self.configs, row)
      if row.ScriptPath then
        self.configsMap[row.ScriptPath] = row
      end
    end
  end
  return self.configsMap[componentName]
end

local ParamJumpTolayer2 = ClassEx("ParamJumpTolayer2", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamJumpTolayer2:Init(params)
  self.value = self:GetValue() or false
  self:CreateUI()
end

function ParamJumpTolayer2:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "jump_to_layer2_param")
  self.turnToBtn = self.uiNode:getChild("n14")
  self.result = self.uiNode:getChild("result")
  self.turnToBtn:addEventListener(UIEventType_Click, function(context)
    self:jumpToLayer2()
  end)
  ClassList.ParamBase.CreateUI(self)
end

function ParamJumpTolayer2:RefreshStatus()
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self.componentId)
    if component then
      local property = component:GetProperty(self.id)
      local result = self:GetParamResult(property, self.componentId)
      self.result:setText(result or "")
    end
  end
end

function ParamJumpTolayer2:CreateChildren()
end

function ParamJumpTolayer2:jumpToLayer2()
  local data = {}
  data.components = {
    {
      id = self.componentId,
      componentId = self.componentId,
      children = self.config.children,
      propertyId = self.id
    }
  }
  data.displayName = self.config.displayName
  
  function data.callBack()
    if tolua.isnull(self.uiNode) then
      return
    end
    self:RefreshStatus()
  end
  
  if self.componentId == "ActionGroup" and self.id == "jump_jump2" then
    GetInst("ParamUIHelper"):SetLayer2Data("ActionGroup", "center")
  end
  if self.componentId == "Physics" and self.id == "colliderShapeEnter" then
    GetInst("ParamUIHelper"):SetLayer2Data(self.componentId, self.id)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_scenenode_params_layer2, data)
  local objId = GetInst("ParamsManager"):GetObjId()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenenode_params_layer2, {
    objId = objId,
    componentId = self.componentId,
    propertyId = self.id
  })
end

function ParamJumpTolayer2:GetPropertyDesc(property, componentId)
  if not property or not componentId then
    return ""
  end
  local result = ""
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local propertyId = property.name
    local component = sceneNode:GetComponentByName(componentId)
    if component then
      local property = component:GetProperty(propertyId)
      local fillData = GetInst("ParamsManager"):GetFillData(property, componentId)
      if fillData then
        if fillData.type == "Boolean" then
          result = fillData.value and "true" or "false"
        elseif fillData.type == "Number" then
          if fillData.format then
            result = string.format(fillData.format, fillData.value)
          else
            result = tostring(fillData.value)
          end
        elseif fillData.type == "Vector3" then
          if fillData.format then
            local format = string.format("%s,%s,%s", fillData.format, fillData.format, fillData.format)
            result = string.format(format, fillData.value.x, fillData.value.y, fillData.value.z)
          else
            result = string.format("%s,%s,%s", tostring(fillData.value.x), tostring(fillData.value.y), tostring(fillData.value.z))
          end
        elseif fillData.type == "Enum" then
          if fillData.value and fillData.enumDef then
            for key, value in pairs(fillData.enumDef or {}) do
              if value == fillData.value and fillData.optionDesc and fillData.optionDesc[key] then
                local name = fillData.optionDesc[key].displayName
                return tostring(name or fillData.displayName or "")
              end
            end
          end
          return ""
        elseif fillData.type == "CheckList" then
          result = ""
          for key, value in pairs(fillData.value or {}) do
            if value and fillData.checkListDef[key] then
              local data = fillData.checkListDef[key]
              result = result .. tostring(data.displayName or key) .. ","
            end
          end
        elseif fillData.type == "String" then
          result = fillData.value
        else
          if fillData.type == "Group" then
          else
          end
        end
      end
    end
  end
  return result
end

function ParamJumpTolayer2:split(input, delimiter)
  if type(delimiter) ~= "string" or #delimiter <= 0 then
    return {}
  end
  local start = 1
  local arr = {}
  while true do
    local _, pos = string.find(input, delimiter, start, true)
    if not pos then
      break
    end
    table.insert(arr, string.sub(input, start, pos))
    start = pos + 1
  end
  return arr
end

function ParamJumpTolayer2:GetParamResult(property, componentId)
  if not property.output or not property.output.format then
    return ""
  end
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if not sceneNode then
    return ""
  end
  local component = sceneNode:GetComponentByName(self.componentId)
  if not component then
    return ""
  end
  local array = self:split(property.output.format, "%s")
  local result = ""
  for index, input in ipairs(array) do
    local temp
    if property.output.children and property.output.children[index] then
      local propertyId = property.output.children[index]
      local childProperty = component:GetProperty(propertyId)
      if childProperty then
        if childProperty:GetType() == "Group" then
          temp = self:GetParamResult(childProperty, componentId)
        else
          temp = self:GetPropertyDesc(childProperty, componentId)
        end
      end
    end
    result = result .. string.format(input, tostring(temp))
  end
  return result
end

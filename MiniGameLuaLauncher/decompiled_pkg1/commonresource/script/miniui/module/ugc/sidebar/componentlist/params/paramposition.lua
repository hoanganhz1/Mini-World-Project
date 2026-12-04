local ParamPosition = ClassEx("ParamPosition", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamPosition:Init(params)
  self.value = UgcDeepCopy(self:GetValue())
  self.value = self:MyClamp(self.value)
  self.status = 0
  self.openNumberInput = false
  self:CreateUI()
end

function ParamPosition:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "position_param")
  self.selectBtn = self.uiNode:getChild("select")
  local titleMap = {
    "X",
    "Y",
    "Z"
  }
  for index = 1, 3 do
    local field = self.uiNode:getChild("field" .. index)
    local title = field:getChild("title")
    local bg = field:getChild("n21")
    field.scrollText = ClassList.VisualCodeScrollText.new({
      parent = field,
      rootNode = title,
      widthFromText = true
    })
    if self.config.displayNames and self.config.displayNames[index] then
      field.scrollText:SetText(self.config.displayNames[index])
    else
      field.scrollText:SetText(titleMap[index])
    end
    title:addEventListener(UIEventType_RollOver, function(context)
      field.scrollText:SetEnable(true)
    end)
    title:addEventListener(UIEventType_RollOut, function(context)
      field.scrollText:SetEnable(false)
    end)
    if self.depth == 1 then
      bg:setColor({
        r = 225,
        g = 225,
        b = 225
      })
    elseif self.depth == 2 then
      bg:setColor({
        r = 215,
        g = 215,
        b = 215
      })
    end
  end
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamPosition:RefreshValue(pos)
  local data = {
    pos.x,
    pos.y,
    pos.z
  }
  for index = 1, 3 do
    local field = self.uiNode:getChild("field" .. index)
    local text = field:getChild("input_txt")
    local value = data[index]
    if self.componentId == "Transform" and self.id == "position" and self.config.format == "%.0f" then
      value, _ = math.modf(value)
    end
    local result = tostring(value)
    if self.config.format then
      result = string.format(self.config.format, tonumber(result))
      if result == "-0" then
        result = "0"
      end
      text:setText(result)
    else
      text:setText(result)
    end
  end
  if self.layerNumber == ParamTypeDef.paramLayer.two then
    self.config.value = self.value
  end
end

function ParamPosition:RefreshStatus()
  self:RefreshValue(self.value)
end

function ParamPosition:SetData(data, key)
  self.value = data
  self.value = self:MyClamp(data)
  self.value = self:CheckAndUpdateScale(self.value, key)
end

function ParamPosition:OnValueChanged(value)
  if tolua.isnull(self.uiNode) then
    return
  end
  self.value = self:MyClamp(value)
  self:RefreshValue(self.value)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = self.value,
    itemKey = self.config.ItemKey,
    arrayIdx = self.arrayIdx,
    pointIdx = self.pointIdx
  })
end

function ParamPosition:SetButtonKeepPressing(btn, negative, index)
  local stride = self.config.stride
  stride = stride or 1
  local keys = {
    "x",
    "y",
    "z"
  }
  if not keys[index] then
    return
  end
  local key = keys[index]
  GetInst("ParamUIHelper"):SetButtonKeepPressing(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
      self:CheckPreviewActionStop()
      self.oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = self.oldData[key] + times * stride * negative
      self.value = self:MyClamp(self.value)
      self.value = self:CheckAndUpdateScale(self.value, key)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      self._msgHandler:dispatcher(SceneTreeDefine.common.params_transform_change, {
        objId = GetInst("ParamsManager"):GetObjId()
      })
    elseif eventType == UIEventType_TouchMove then
      local oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = oldData[key] + times * stride * negative
      self.value = self:MyClamp(self.value)
      self.value = self:CheckAndUpdateScale(self.value, key)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      self._msgHandler:dispatcher(SceneTreeDefine.common.params_transform_change, {
        objId = GetInst("ParamsManager"):GetObjId()
      })
      if self.componentId == "Physics" and self.id == "boxSize" then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
          objId = self.objId,
          componentId = self.componentId,
          propertyId = self.id,
          value = self.value,
          itemKey = self.config.ItemKey,
          arrayIdx = self.arrayIdx,
          pointIdx = self.pointIdx
        })
      end
    elseif eventType == UIEventType_TouchEnd then
      local newData = UgcDeepCopy(self:GetValue())
      self.value = newData
      self.value = self:CheckAndUpdateScale(self.value, key)
      self:CreateModifyPropertyCmd(UgcDeepCopy(self.value), self.oldData)
    end
  end)
end

function ParamPosition:SetButtonKeepDrag(btn, index)
  local stride = self.config.stride
  stride = stride or 1
  local keys = {
    "x",
    "y",
    "z"
  }
  if not keys[index] then
    return
  end
  local key = keys[index]
  GetInst("ParamUIHelper"):SetButtonKeepDrag(btn, function(times, eventType)
    if eventType == UIEventType_TouchBegin then
      self:CheckPreviewActionStop()
      self.oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = self.oldData[key] + times * stride
      self.value = self:MyClamp(self.value)
      self.value = self:CheckAndUpdateScale(self.value, key)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      self._msgHandler:dispatcher(SceneTreeDefine.common.params_transform_change, {
        objId = GetInst("ParamsManager"):GetObjId()
      })
    elseif eventType == UIEventType_TouchMove then
      local oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = oldData[key] + times * stride
      self.value = self:MyClamp(self.value)
      self.value = self:CheckAndUpdateScale(self.value, key)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      self._msgHandler:dispatcher(SceneTreeDefine.common.params_transform_change, {
        objId = GetInst("ParamsManager"):GetObjId()
      })
      if self.componentId == "Physics" and self.id == "boxSize" then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
          objId = self.objId,
          componentId = self.componentId,
          propertyId = self.id,
          value = self.value,
          itemKey = self.config.ItemKey,
          arrayIdx = self.arrayIdx,
          pointIdx = self.pointIdx
        })
      end
    elseif eventType == UIEventType_TouchEnd then
      local newData = UgcDeepCopy(self:GetValue())
      newData = self:CheckAndUpdateScale(newData, key)
      self:CreateModifyPropertyCmd(UgcDeepCopy(self.value), self.oldData)
    elseif eventType == UIEventType_Click then
      self:OpenNumberInputPanel(btn, index)
    end
  end)
end

function ParamPosition:RegisterUIEvent()
  for index = 1, 3 do
    local field = self.uiNode:getChild("field" .. index)
    local valueBtn = field:getChild("valueBtn")
    local subBtn = field:getChild("sub_btn")
    local addBtn = field:getChild("add_btn")
    local input_txt = field:getChild("input_txt")
    self:SetButtonKeepDrag(valueBtn, index)
    self:SetButtonKeepPressing(subBtn, -1, index)
    self:SetButtonKeepPressing(addBtn, 1, index)
  end
  self.selectClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.selectBtn, UIEventType_Click, function(obj, context)
    if self.status == 0 then
      self.status = 1
      self.baseHeight = 80
      self.uiNode:setSize(392, 80)
    elseif self.status == 1 then
      self.status = 0
      self.baseHeight = 368
      self.uiNode:setSize(392, 368)
    end
    self:SetValue()
  end)
end

function ParamPosition:UnRegisterUIEvent()
  if self.selectClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectBtn, self.selectClick)
    self.selectClick = nil
  end
end

function ParamPosition:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamPosition:GetEvents()
  local events = {
    [SceneEditorUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      if not self.openNumberInput then
        return
      end
      if tolua.isnull(self.uiNode) then
        return
      end
      if param.result == -0 then
        param.result = -0
      end
      local keys = {
        "x",
        "y",
        "z"
      }
      if self.curIndex and param and param.result and keys[self.curIndex] then
        self:CheckPreviewActionStop()
        local key = keys[self.curIndex]
        self.value[key] = param.result
        self.value = self:MyClamp(self.value)
        self.value = self:CheckAndUpdateScale(self.value, key)
        self:RefreshValue(self.value)
      end
    end,
    [SceneEditorUIDef.common.OnHide_NumberInput_View] = function(eventName, param)
      if not self.openNumberInput then
        return
      end
      if tolua.isnull(self.uiNode) then
        return
      end
      self.openNumberInput = false
      if self.originValue.x ~= self.value.x or self.originValue.y ~= self.value.y or self.originValue.z ~= self.value.z then
        self:CreateModifyPropertyCmd(UgcDeepCopy(self.value))
      end
      self.originValue = nil
    end,
    [SceneEditorUIDef.common.update_scenenode_inspector] = function(eventName, param)
      if self.componentId == "ActionGroup" and self.id == "center" then
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_Layer_2_Back)
      end
    end,
    [SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change] = function(eventName, param)
      local keyName = self.config.ItemKey or self.key
      if self.componentId ~= "ActionGroup" or self.id ~= "actionArray" or keyName ~= "paths" then
        return
      end
      local actionType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "actionType")
      if actionType == Mini.Action.ActionType.Path then
        local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "relativeType")
        local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
        local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(self.componentId, self.id, self.arrayIdx, "paths")
        local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
        for index, path in ipairs(paths or {}) do
          local pathValue = path:GetValue()
          if pathValue and type(pathValue.pos) == "table" then
            local time = pathValue.time
            local pos = pathValue.pos
            local displayName = pathValue.displayName
            local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
            if type(pos.x) == "number" then
              offset.x = offset.x + pos.x
            end
            if type(pos.y) == "number" then
              offset.y = offset.y + pos.y
            end
            if type(pos.z) == "number" then
              offset.z = offset.z + pos.z
            end
            local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, self.arrayIdx, index)
            GetInst("SceneTreeInterface"):UpdateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
            lastPathsOffset = offset
          end
        end
      end
    end
  }
  return events
end

function ParamPosition:OpenNumberInputPanel(node, index)
  if not index then
    return
  end
  local gpos = node:localToGlobal({
    x = node:getWidth() / 2,
    y = node:getHeight() / 2
  })
  local data = {
    self.value.x,
    self.value.y,
    self.value.z
  }
  local keys = {
    "x",
    "y",
    "z"
  }
  if not data[index] or not keys[index] then
    return
  end
  local decNumber = 2
  local enablePoint = false
  local hasPoint = false
  local defualtValue = tonumber(data[index])
  if self.config.format then
    for i = 0, 4 do
      local flag = "%." .. i .. "f"
      local startIdx, endIdx = string.find(self.config.format, flag)
      if startIdx and endIdx then
        enablePoint = true
        hasPoint = true
        decNumber = i
        defualtValue = tonumber(string.format(self.config.format, tonumber(data[index])))
      end
    end
  else
    enablePoint = true
    hasPoint = true
  end
  if tostring(defualtValue) == "-0" then
    defualtValue = 0
  end
  local key = keys[index]
  local cfg = {
    minValue = self.config.minValue[key],
    maxValue = self.config.maxValue[key],
    enablePoint = enablePoint,
    hasPoint = hasPoint,
    decNumber = decNumber,
    defaultValue = defualtValue,
    minValueClamp = true
  }
  self.curIndex = index
  self.openNumberInput = true
  self.originValue = UgcDeepCopy(self.value)
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_NumberInput_View, {
    cfg = cfg,
    gpos = gpos,
    uiNode = node
  })
end

function ParamPosition:MyClamp(value)
  if not value then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  if type(self.config.minValue) == "table" and type(self.config.maxValue) == "table" then
    return {
      x = clamp(value.x, self.config.minValue.x, self.config.maxValue.x),
      y = clamp(value.y, self.config.minValue.y, self.config.maxValue.y),
      z = clamp(value.z, self.config.minValue.z, self.config.maxValue.z)
    }
  end
  return {
    x = 0,
    y = 0,
    z = 0
  }
end

function ParamPosition:CheckAndUpdateScale(data, key)
  if not key or type(data) ~= "table" then
    return data
  end
  if self.componentId ~= "Transform" or self.id ~= "scale" then
    return data
  end
  local objId = GetInst("ParamsManager"):GetObjId()
  if not GetScaleEqually(objId) then
    return data
  end
  local oldData = UgcDeepCopy(self:GetValue())
  if oldData[key] == data[key] then
    return data
  end
  local diff = data[key] - oldData[key]
  local pecent = 0.1
  if oldData[key] ~= 0 then
    pecent = diff / oldData[key]
  end
  local keys = {
    "x",
    "y",
    "z"
  }
  for i = 1, 3 do
    local k = keys[i]
    local result = data[key]
    if oldData[k] ~= 0 then
      result = oldData[k] + oldData[k] * pecent
    end
    data[k] = result
  end
  return data
end

function ParamPosition:CheckPreviewActionStop()
  if self.componentId == "Transform" and GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  end
end

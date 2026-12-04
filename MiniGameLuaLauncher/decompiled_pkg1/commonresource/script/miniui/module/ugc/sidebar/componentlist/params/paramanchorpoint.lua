local ParamAnchorPoint = ClassEx("ParamAnchorPoint", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

local function is_equal(a, b, epsilon)
  return math.abs(a - b) < (epsilon or 1.0E-4)
end

function ParamAnchorPoint:Init(params)
  self.value = UgcDeepCopy(self:GetValue())
  self.value = self:MyClamp(self.value)
  self.planeType, self.planeIdx = self:GetPlaneIndex(self.value)
  if not self.planeType then
    self.planeType = 0
  end
  self.openNumberInput = false
  self:CreateUI()
end

function ParamAnchorPoint:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "anchorPoint_param")
  self.selector = self.uiNode:getChildByPath("center.selector")
  self.uiValue = self.uiNode:getChildByPath("center.value")
  self.reset = self.uiNode:getChild("reset")
  local titleMap = {
    "X",
    "Y",
    "Z"
  }
  for index = 1, 3 do
    local field = self.uiNode:getChild("field" .. index)
    local title = field:getChild("title")
    local bg = field:getChild("n21")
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
  end
  self.selector:addEventListener(UIEventType_Click, function(context)
    self:OnShowDropdown()
  end)
  self.reset:addEventListener(UIEventType_Click, function(context)
    local data = self:GetPlaneValue(0, 1)
    self:SetData(data)
  end)
  for index = 1, 9 do
    local btn = self.uiNode:getChildByPath("center.btn" .. index)
    btn:addEventListener(UIEventType_Click, function(context)
      if self.planeType == 0 and index ~= 5 then
        btn:setSelected(false)
        return
      end
      self.planeIdx = index
      local value = self:GetPlaneValue(self.planeType, self.planeIdx)
      if value then
        self:SetData(value)
      end
    end)
  end
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamAnchorPoint:RefreshValue(data)
  local pos = {
    data.x,
    data.y,
    data.z
  }
  for index = 1, 3 do
    local field = self.uiNode:getChild("field" .. index)
    local text = field:getChild("input_txt")
    local value = pos[index]
    local result = tostring(value)
    if result == "-0" then
      result = "0"
    end
    if self.config.format then
      text:setText(string.format(self.config.format, tonumber(result)))
    else
      text:setText(result)
    end
  end
  for index = 1, 9 do
    local btn = self.uiNode:getChildByPath("center.btn" .. index)
    btn:setSelected(false)
  end
  local cfg = AnchorPointConfig
  local planeType, planeIdx = self:GetPlaneIndex(data)
  if type(planeType) == "number" then
    if planeType == 0 then
      local title = cfg[0].title
      self.uiValue:setText(title or "")
    else
      local title = cfg[planeType].title
      self.uiValue:setText(title)
    end
    if type(planeIdx) == "number" then
      if planeType == 0 then
        local btn = self.uiNode:getChildByPath("center.btn5")
        btn:setSelected(true)
      elseif planeType <= 6 and 1 <= planeIdx and planeIdx <= 9 then
        local btn = self.uiNode:getChildByPath("center.btn" .. planeIdx)
        btn:setSelected(true)
      end
    end
  end
end

function ParamAnchorPoint:RefreshStatus()
  self:RefreshValue(self.value)
end

function ParamAnchorPoint:SetData(data)
  self.value = data
  self.value = self:MyClamp(data)
  self:CreateModifyPropertyCmd(UgcDeepCopy(self.value))
end

function ParamAnchorPoint:OnValueChanged(value)
  if tolua.isnull(self.uiNode) then
    return
  end
  self.value = self:MyClamp(value)
  local objId = GetInst("ParamsManager"):GetObjId()
  GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objId, Rainbow.Vector3f(self.value.x, self.value.y, self.value.z))
  self.planeType, self.planeIdx = self:GetPlaneIndex(self.value)
  self:RefreshValue(self.value)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Property_Change, {
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    value = self.value
  })
end

function ParamAnchorPoint:SetButtonKeepPressing(btn, negative, index)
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
      self.oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = self.oldData[key] + times * stride * negative
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      local objId = GetInst("ParamsManager"):GetObjId()
      GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objId, Rainbow.Vector3f(self.value.x, self.value.y, self.value.z))
    elseif eventType == UIEventType_TouchMove then
      local oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = oldData[key] + times * stride * negative
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      local objId = GetInst("ParamsManager"):GetObjId()
      GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objId, Rainbow.Vector3f(self.value.x, self.value.y, self.value.z))
    elseif eventType == UIEventType_TouchEnd then
      local newData = UgcDeepCopy(self:GetValue())
      self.value = newData
      self:CreateModifyPropertyCmd(UgcDeepCopy(self.value), self.oldData)
    end
  end)
end

function ParamAnchorPoint:SetButtonKeepDrag(btn, index)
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
      self.oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = self.oldData[key] + times * stride
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      local objId = GetInst("ParamsManager"):GetObjId()
      GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objId, Rainbow.Vector3f(self.value.x, self.value.y, self.value.z))
    elseif eventType == UIEventType_TouchMove then
      local oldData = UgcDeepCopy(self:GetValue())
      self.value[key] = oldData[key] + times * stride
      self.value = self:MyClamp(self.value)
      self:SetComponentValue(UgcDeepCopy(self.value))
      self:RefreshValue(self.value)
      local objId = GetInst("ParamsManager"):GetObjId()
      GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objId, Rainbow.Vector3f(self.value.x, self.value.y, self.value.z))
    elseif eventType == UIEventType_TouchEnd then
      local newData = UgcDeepCopy(self:GetValue())
      self:CreateModifyPropertyCmd(UgcDeepCopy(self.value), self.oldData)
    elseif eventType == UIEventType_Click then
      self:OpenNumberInputPanel(btn, index)
    end
  end)
end

function ParamAnchorPoint:RegisterUIEvent()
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
end

function ParamAnchorPoint:UnRegisterUIEvent()
end

function ParamAnchorPoint:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamAnchorPoint:GetEvents()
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
        local key = keys[self.curIndex]
        self.value[key] = param.result
        self:SetData(self.value)
        self:RefreshValue(self.value)
      end
    end,
    [SceneEditorUIDef.common.OnHide_NumberInput_View] = function(eventName, param)
      self.openNumberInput = false
    end,
    [SceneEditorUIDef.common.update_scenenode_inspector] = function(eventName, param)
      if self.componentId == "ActionGroup" and self.id == "center" then
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_Layer_2_Back)
      end
    end
  }
  return events
end

function ParamAnchorPoint:OpenNumberInputPanel(node, index)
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
  local decNumber = 1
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
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_NumberInput_View, {
    cfg = cfg,
    gpos = gpos,
    uiNode = node
  })
end

function ParamAnchorPoint:MyClamp(value)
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

function ParamAnchorPoint:OnSelectOptions(option)
  if option and 1 <= option and option <= 7 then
    local typ = option - 1
    local cfg = AnchorPointConfig
    self.planeType = typ
    local point
    if typ == 0 then
      self.planeIdx = 1
      point = UgcDeepCopy(cfg[typ][1])
    else
      self.planeIdx = 5
      point = UgcDeepCopy(cfg[typ][5])
    end
    local data = self:GetPlaneValue(self.planeType, self.planeIdx)
    self:SetData(data)
  end
end

function ParamAnchorPoint:OnShowDropdown()
  local options = {}
  for index = 0, 6 do
    if AnchorPointConfig[index] then
      local cfg = AnchorPointConfig[index]
      local param = {
        text = tostring(cfg.title or "")
      }
      table.insert(options, param)
    end
  end
  GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.selector, options, self, self.OnSelectOptions)
end

function ParamAnchorPoint:GetPlaneIndex(value)
  if type(value) ~= "table" then
    return self.planeType
  end
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local obj = sceneNode:GetInstanceObj()
    if obj then
      local actor = obj:GetActor()
      if actor then
        local size = actor:GetAABBSize()
        local cfg = AnchorPointConfig
        local order = {
          self.planeType
        }
        for index = 0, 6 do
          if index ~= self.planeType then
            table.insert(order, index)
          end
        end
        local position = sceneNode:GetPosition()
        local center = actor:GetAABBCenter()
        local size = actor:GetAABBSize()
        local cfg = AnchorPointConfig
        local transAnchor = {
          x = center.x - position.x,
          y = center.y - position.y,
          z = center.z - position.z
        }
        for _, planeType in ipairs(order) do
          for index, point in ipairs(cfg[planeType]) do
            local x = transAnchor.x
            local y = transAnchor.y
            local z = transAnchor.z
            if planeType ~= 0 then
              x = transAnchor.x + size.x * point[1]
              y = transAnchor.y + size.y * (point[2] - 0.5)
              z = transAnchor.z + size.z * point[3]
            end
            if is_equal(x, value.x) and is_equal(y, value.y) and is_equal(z, value.z) then
              return planeType, index
            end
          end
        end
      end
    end
  end
  return self.planeType
end

function ParamAnchorPoint:GetPlaneValue(planeType, planeIdx)
  if type(planeType) ~= "number" or type(planeIdx) ~= "number" then
    return
  end
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local obj = sceneNode:GetInstanceObj()
    if obj then
      local actor = obj:GetActor()
      if actor then
        local position = sceneNode:GetPosition()
        local center = actor:GetAABBCenter()
        local size = actor:GetAABBSize()
        local cfg = AnchorPointConfig
        local transAnchor = {
          x = center.x - position.x,
          y = center.y - position.y,
          z = center.z - position.z
        }
        if planeType == 0 then
          local x = transAnchor.x
          local y = transAnchor.y
          local z = transAnchor.z
          return {
            x = x,
            y = y,
            z = z
          }
        elseif cfg[planeType] and cfg[planeType][planeIdx] then
          local point = UgcDeepCopy(cfg[planeType][planeIdx])
          local x = transAnchor.x + size.x * point[1]
          local y = transAnchor.y + size.y * (point[2] - 0.5)
          local z = transAnchor.z + size.z * point[3]
          return {
            x = x,
            y = y,
            z = z
          }
        end
      end
    end
  end
end

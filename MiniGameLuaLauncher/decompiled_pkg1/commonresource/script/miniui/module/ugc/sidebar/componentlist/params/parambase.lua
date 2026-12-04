local ParamBase = ClassEx("ParamBase")
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")
local small = 0.86

function ParamBase:Init(params)
  self.scale = 1
  if params.cfg.propertyType == ParamTypeDef.PropertyType.Normal then
    self.id = params.cfg.propertyId or "zzz"
  elseif params.cfg.propertyType == ParamTypeDef.PropertyType.ArrayBase then
  elseif params.cfg.propertyType == ParamTypeDef.PropertyType.ArrayItem then
    self.id = params.cfg.propertyId or "zzz"
    self.arrayIdx = params.cfg.arrayIdx
  elseif params.cfg.propertyType == ParamTypeDef.PropertyType.PathPoint then
    self.id = params.cfg.propertyId or "zzz"
    self.arrayIdx = params.cfg.arrayIdx
    self.pointIdx = params.cfg.pointIdx
  end
  self.parentNode = nil
  self.componentId = params.componentId or params.cfg.componentId or "nocom"
  self.layerNumber = params.layerTy
  self.config = params.cfg
  self.baseHeight = 0
  self.depth = params.depth or 1
  self.objId = nil
  self.children = {}
end

function ParamBase:SetUiNodeProperty()
  self.uiNode:setName(string.format("param_%s_%s", self.componentId, self.id))
  if self.depth > 1 then
    self.scale = small
    self.uiNode:setScale(self.scale, self.scale)
  end
  self.baseHeight = self.uiNode:getHeight()
end

function ParamBase:CreateUI(isCompoentRoot)
  self.title = self.uiNode:getChildByPath("title.text") or self.uiNode:getChildByPath("title")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  local titlePanel = self.uiNode:getChild("title")
  if self.title then
    if isCompoentRoot then
      self.title:setText(self.config.displayName or "")
    else
      self.scrollText = ClassList.VisualCodeScrollText.new({
        parent = self.uiNode,
        rootNode = self.title,
        widthFromText = true
      })
      self.scrollText:SetText(self.config.displayName or "")
      self.title:addEventListener(UIEventType_RollOver, function(context)
        self.scrollText:SetEnable(true)
      end)
      self.title:addEventListener(UIEventType_RollOut, function(context)
        self.scrollText:SetEnable(false)
      end)
    end
  end
  if self.questionBtn then
    if self.config.tips and type(self.config.tips) == "string" and self.config.tips ~= "" then
      self.questionBtn:setVisible(true)
      GetInst("MiniUIEventDispatcher"):addEventListener(self.questionBtn, UIEventType_click, function(obj, context)
        GetInst("GameBaseSettingUIInterface"):ShowTip(self.questionBtn, self.config.tips)
      end)
    else
      self.questionBtn:setVisible(false)
    end
    if self.scrollText and titlePanel and self.title then
      local pos = titlePanel:getPosition()
      local list = self.title:getChild("list")
      local item = list:getChildAt(0)
      local title = item:getChild("title")
      local size = title:getTextSize()
      self.questionBtn:setX(math.min(pos.x + size.width, pos.x + 144))
    end
  end
  self:SetUiNodeProperty()
  self:CreateChildren()
  self:RefreshStatus()
  self:RefreshSize()
end

function ParamBase:SetParent(parentNode)
  self.parentNode = parentNode
end

function ParamBase:CreateChildren()
  local children = self.config.children or {}
  for i, child in ipairs(children) do
    if not child.hide then
      self:AddChild(child)
    end
  end
end

function ParamBase:AddChild(child, refresh)
  local width = self:GetSize().width * self.scale
  local data = {
    cfg = child,
    layerTy = self.layerNumber,
    depth = self.depth + 1
  }
  local param = ParamsManager:CreateParam(data)
  param:AddTo(self.uiNode)
  param:SetParent(self)
  if self.depth >= 1 then
    param:SetX(width * (1 - small) / 2)
    local bg = param.uiNode:getChild("bg")
    if bg then
      local colorValue = math.max(235 - self.depth * 10, 0)
      local color = {
        r = colorValue,
        g = colorValue,
        b = colorValue
      }
      bg:setColor(color)
    end
  end
  table.insert(self.children, param)
  if refresh then
    self:RefreshStatus()
    self:RefreshSize()
    self:RefreshRoot()
  end
end

function ParamBase:Refresh()
  for i, child in ipairs(self.children) do
    child:Refresh()
  end
  self:RefreshStatus()
  self:RefreshSize()
end

function ParamBase:RefreshStatus()
end

function ParamBase:RefreshSize()
  local height = self.baseHeight
  local childScale = 0
  for i, childParam in ipairs(self.children) do
    if childParam:IsVisiable() then
      childParam:SetY(height)
      height = height + childParam:GetSize().height * childParam.scale + 24 * childParam.scale
      childScale = childParam.scale
    end
  end
  self.uiNode:setHeight(height)
end

function ParamBase:SetValue()
  self:RefreshStatus()
  self:RefreshSize()
  self:RefreshRoot()
end

function ParamBase:AddTo(fuiNode)
  fuiNode:addChild(self.uiNode)
end

function ParamBase:SetY(y)
  self.uiNode:setY(y)
end

function ParamBase:SetX(x)
  self.uiNode:setX(x)
end

function ParamBase:SetHeight(height)
  self.uiNode:setHeight(height)
end

function ParamBase:GetSize()
  return self.uiNode:getSize()
end

function ParamBase:IsVisiable()
  return self.uiNode:isVisible()
end

function ParamBase:SetVisible(val)
  self.uiNode:setVisible(val)
end

function ParamBase:GetUINode()
  return self.uiNode
end

function ParamBase:ReturnPool()
  for i, child in ipairs(self.children) do
    child:ReturnPool()
  end
  if self.OnRemove then
    self:OnRemove()
  end
  self.uiNode:setScale(1, 1)
  self.uiNode:removeFromParent()
  if self.scrollText then
    self.scrollText:OnRemove()
  end
  if self.config.propertyType == ParamTypeDef.PropertyType.Normal then
    if self.id == self.componentId then
      ParamsManager:RemoveComponent(self.id)
    else
      ParamsManager:RemoveParam(self.componentId, self.id)
    end
  elseif self.config.propertyType == ParamTypeDef.PropertyType.ArrayBase then
  elseif self.config.propertyType == ParamTypeDef.PropertyType.ArrayItem then
    if self.id == self.componentId then
      ParamsManager:RemoveComponent(self.id)
    else
      ParamsManager:RemoveArrayParam(self.componentId, self.id, self.arrayIdx, self.config.ItemKey)
    end
  elseif self.config.propertyType == ParamTypeDef.PropertyType.PathPoint then
    ParamsManager:RemovePathPointParam(self.componentId, self.id, self.arrayIdx, self.config.ItemKey, self.config.pointIdx, self.config.pointKey)
  end
end

function ParamBase:RefreshRoot()
  if self.parentNode then
    self.parentNode:RefreshSize()
    self.parentNode:RefreshRoot()
  else
    self:RefreshLayer()
  end
end

function ParamBase:RefreshLayer()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.regularity_scenenode_inspector_layer, {
    layer = self.layerNumber
  })
end

function ParamBase:SetObjId(objId)
  self.objId = objId
end

function ParamBase:GetObjId()
  return self.objId
end

function ParamBase:GetValue(itemKey)
  local property = self:GetSceneNodeProperty()
  if property then
    if self.config.propertyType == ParamTypeDef.PropertyType.Normal then
      return property:GetValue()
    elseif self.config.propertyType == ParamTypeDef.PropertyType.ArrayBase then
    elseif self.config.propertyType == ParamTypeDef.PropertyType.ArrayItem then
      if property:GetType() == SceneTreeDefine.DataType.Array.type then
        if (itemKey or self.config.ItemKey) and self.arrayIdx then
          local item = property:GetItemByIndex(self.arrayIdx)
          if item and item.value then
            local key = itemKey or self.config.ItemKey
            return item.value[key]
          end
        elseif self.arrayIdx then
          local item = property:GetItemByIndex(self.arrayIdx)
          return item.value
        end
      else
        return item:GetValue()
      end
    elseif self.config.propertyType == ParamTypeDef.PropertyType.PathPoint and property:GetType() == SceneTreeDefine.DataType.Array.type then
      local itemKey = itemKey or self.config.ItemKey
      local pointKey = self.config.pointKey
      if self.arrayIdx and self.pointIdx and pointKey then
        local item = property:GetItemByIndex(self.arrayIdx)
        if item and item.value and item.value[itemKey] then
          local paths = item.value[itemKey]
          if paths and paths[self.pointIdx] and paths[self.pointIdx].value and paths[self.pointIdx].value[pointKey] then
            return paths[self.pointIdx].value[pointKey]
          end
        end
      end
    end
  end
  return self.config.value
end

function ParamBase:CreateModifyPropertyCmd(newData, oldData, key, extData)
  if oldData == nil then
    oldData = self:GetValue()
  end
  local curCmd = ClassList.SceneTreeCmdModifyProperty.new({
    newData = newData,
    oldData = oldData,
    key = key or self.config.ItemKey,
    objId = self.objId,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = self.arrayIdx,
    propertyType = self.config.propertyType,
    pointIdx = self.pointIdx,
    pointKey = self.config.pointKey,
    propertyType = self.config.propertyType,
    oldExtData = extData
  })
  GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
end

function ParamBase:SetComponentValue(value, key)
  local objId = GetInst("ParamsManager"):GetObjId()
  GetInst("ParamsManager"):SetComponentValue({
    value = value,
    key = key or self.config.ItemKey,
    objId = objId,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = self.arrayIdx,
    propertyType = self.config.propertyType,
    pointIdx = self.pointIdx,
    pointKey = self.config.pointKey
  })
end

function ParamBase:SetComponentNilValue(key)
  local objId = GetInst("ParamsManager"):GetObjId()
  GetInst("ParamsManager"):SetComponentNilValue({
    key = key or self.config.ItemKey,
    objId = objId,
    componentId = self.componentId,
    propertyId = self.id,
    arrayIdx = self.arrayIdx,
    propertyType = self.config.propertyType
  })
end

function ParamBase:PreviewComponentValue(value, key)
  local property = self:GetSceneNodeProperty()
  if property then
    if self.config.propertyType == ParamTypeDef.PropertyType.Normal then
      local comp = property:GetInstanceComponent()
      if comp then
        comp[self.id] = value
      end
    elseif self.config.propertyType == ParamTypeDef.PropertyType.ArrayItem then
      local array = property:GetInstanceComponentArray()
      if not array then
        return false
      end
      if self.arrayIdx > array:Size() then
        return false
      end
      if key then
        if array[self.arrayIdx] then
          array[self.arrayIdx][key] = value
        end
      else
        array[self.arrayIdx] = value
      end
    end
  end
end

function ParamBase:GetSceneNodeProperty()
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self.componentId)
    if component then
      return component:GetProperty(self.id)
    end
  end
end

local ParamPathArray = ClassEx("ParamPathArray", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")
local LIMIT_PATHS_COUNT = 30

function ParamPathArray:Init(params)
  self.value = self:GetValue()
  self.isRemove = false
  self:CreateUI()
  self:RefreshUI()
end

function ParamPathArray:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "action_param")
  self.editBtn = self.uiNode:getChild("edit")
  self.addBtn = self.uiNode:getChild("add")
  self.editBtn:addEventListener(UIEventType_Click, function(context)
    self:OnEditItem()
  end)
  self.addBtn:addEventListener(UIEventType_Click, function(context)
    self:OnAddClick()
  end)
  self.editBtn:setVisible(true)
  self.addBtn:setVisible(true)
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  self:RefreshValue(self.value)
  self:UpdateSize()
end

function ParamPathArray:GetItem(index)
  local property = self:GetSceneNodeProperty()
  if property and index then
    local item = property:GetItemByIndex(index)
    return item
  end
end

function ParamPathArray:NewPath(idx)
  local name = ""
  local item = self:GetItem(self.arrayIdx)
  if item then
    local path = item:GetPathByIndex(idx)
    if path and path.value then
      name = path.value.displayName or ""
    end
  end
  local PathPointConfig = {
    propertyType = ParamTypeDef.PropertyType.PathPoint,
    componentId = self.config.componentId,
    propertyId = self.id,
    arrayIdx = self.arrayIdx,
    ItemKey = self.config.ItemKey,
    pointIdx = idx,
    pointKey = "time",
    isRemove = self.isRemove,
    parent = self,
    style = ComponentUIStyle.PathPoint,
    type = "Number",
    default = 3,
    minValue = 0,
    maxValue = 999999,
    stride = 0.1,
    format = "%.1f",
    displayName = name
  }
  return PathPointConfig
end

function ParamPathArray:OnEditItem()
  self.isRemove = not self.isRemove
  for index, child in ipairs(self.children) do
    if child.OnUpdateStatus then
      child:OnUpdateStatus(self.isRemove)
    end
  end
  self:UpdateSize()
end

function ParamPathArray:OnAddClick()
  local item = self:GetItem(self.arrayIdx)
  if item and item.value and item.value.paths then
    local idx = item:GetPathSize()
    if idx >= LIMIT_PATHS_COUNT then
      ShowGameTips(GetS(300648))
      return
    end
    local curCmd = ClassList.SceneTreeCmdPathPointAdd.new({
      objId = GetInst("ParamsManager"):GetObjId(),
      componentId = self.componentId,
      propertyId = self.id,
      arrayIdx = self.arrayIdx,
      pointIdx = idx + 1,
      displayName = self:NewName()
    })
    GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
  end
end

function ParamPathArray:RemoveItem(child)
  if not (child and child.arrayIdx) or not child.pointIdx then
    return
  end
  local item = self:GetItem(child.arrayIdx)
  if item and item.value and item.value.paths and child.pointIdx then
    local path = item.value.paths[child.pointIdx]
    if path then
      local propertys = {}
      path:ToCfg(propertys)
      local curCmd = ClassList.SceneTreeCmdPathPointRemove.new({
        objId = GetInst("ParamsManager"):GetObjId(),
        componentId = self.componentId,
        propertyId = self.id,
        arrayIdx = child.arrayIdx,
        pointIdx = child.pointIdx,
        propertys = propertys and propertys.value
      })
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end
  end
end

function ParamPathArray:RefreshUI()
  for index = #self.children, 1, -1 do
    local child = self.children[index]
    table.remove(self.children, index)
    child:SetParent(nil)
    child:ReturnPool()
  end
  self:Refresh()
  self:RefreshRoot()
  local item = self:GetItem(self.arrayIdx)
  if item then
    local idx = item:GetPathSize()
    for i = 1, idx do
      local cfg = self:NewPath(i)
      self:AddChild(cfg, true)
    end
    self:UpdateSize()
  end
end

function ParamPathArray:RegisterUIEvent()
end

function ParamPathArray:UnRegisterUIEvent()
end

function ParamPathArray:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamPathArray:RefreshValue(value)
end

function ParamPathArray:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Notify_PathPoint_Add] = function(eventName, param)
      if type(param.pointIdx) ~= "number" then
        return
      end
      self:RefreshUI()
      self:RefreshPathPreview(false, param)
    end,
    [SceneEditorUIDef.common.Notify_PathPoint_Remove] = function(eventName, param)
      if type(param.pointIdx) ~= "number" then
        return
      end
      self:RefreshUI()
      self:RefreshPathPreview(true, param)
    end
  }
  return events
end

function ParamPathArray:RefreshPathPreview(isRemove, param)
  local objId = param.objId
  local pointIdx = param.pointIdx
  local arrayIdx = param.arrayIdx
  if not (objId and pointIdx) or not arrayIdx then
    return
  end
  local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "paths")
  local destoryPreviewSize = #paths
  if isRemove then
    destoryPreviewSize = destoryPreviewSize + 1
  end
  for index = 1, destoryPreviewSize do
    local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
    GetInst("SceneTreeInterface"):DestoryPreviewMesh(objId, extraData)
  end
  local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
  for index, path in ipairs(paths or {}) do
    local pathValue = path:GetValue()
    if pathValue and type(pathValue.pos) == "table" then
      local pos = pathValue.pos
      local displayName = pathValue.displayName
      local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
      offset.x = offset.x + pos.x
      offset.y = offset.y + pos.y
      offset.z = offset.z + pos.z
      local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
      GetInst("SceneTreeInterface"):CreateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
      lastPathsOffset = offset
    end
  end
end

function ParamPathArray:AddPathPointPreview(param)
  local objId = param.objId
  local pointIdx = param.pointIdx
  local arrayIdx = param.arrayIdx
  if not (objId and pointIdx) or not arrayIdx then
    return
  end
  local relativeType = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "relativeType")
  local isUseWorldPos = relativeType == Mini.Action.RelativeType.World
  local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "paths")
  local isAddToLast = pointIdx == #paths
  if isAddToLast then
    local curPathPointPos = Rainbow.Vector3f(0, 0, 0)
    for index, path in ipairs(paths or {}) do
      local pathValue = path:GetValue()
      if pathValue and type(pathValue.pos) == "table" then
        local pos = pathValue.pos
        local offset = Rainbow.Vector3f(curPathPointPos.x, curPathPointPos.y, curPathPointPos.z)
        if type(pos.x) == "number" then
          offset.x = offset.x + pos.x
        end
        if type(pos.y) == "number" then
          offset.y = offset.y + pos.y
        end
        if type(pos.z) == "number" then
          offset.z = offset.z + pos.z
        end
        curPathPointPos = offset
      end
    end
    local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, pointIdx)
    local displayName = param.displayName
    if type(param.propertys) == "table" and type(param.propertys.displayName) == "string" then
      displayName = param.propertys.displayName
    end
    GetInst("SceneTreeInterface"):CreateTransparentActor(objId, curPathPointPos, extraData, displayName, isUseWorldPos)
  else
    for index, path in ipairs(paths or {}) do
      local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
      GetInst("SceneTreeInterface"):DestoryPreviewMesh(objId, extraData)
    end
    local lastPathsOffset = Rainbow.Vector3f(0, 0, 0)
    for index, path in ipairs(paths or {}) do
      local pathValue = path:GetValue()
      if pathValue and type(pathValue.pos) == "table" then
        local pos = pathValue.pos
        local displayName = pathValue.displayName
        local offset = Rainbow.Vector3f(lastPathsOffset.x, lastPathsOffset.y, lastPathsOffset.z)
        offset.x = offset.x + pos.x
        offset.y = offset.y + pos.y
        offset.z = offset.z + pos.z
        local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
        GetInst("SceneTreeInterface"):CreateTransparentActor(param.objId, offset, extraData, displayName, isUseWorldPos)
        lastPathsOffset = offset
      end
    end
  end
end

function ParamPathArray:RemovePathPointPreview(param)
  local objId = param.objId
  local pointIdx = param.pointIdx
  local arrayIdx = param.arrayIdx
  local propertys = param.propertys
  if not (objId and pointIdx) or not arrayIdx then
    return
  end
  if type(propertys) ~= "table" and type(param.propertyId) ~= "string" then
    return
  end
  local extraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, pointIdx)
  GetInst("SceneTreeInterface"):DestoryPreviewMesh(objId, extraData)
  if type(propertys) ~= "table" then
    return
  end
  local pointPos = propertys.pos
  if type(pointPos) ~= "table" then
    return
  end
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.ResetTransActorExtraData) ~= "function" then
    return
  end
  local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, param.propertyId, arrayIdx, "paths")
  local curPathsSize = #paths
  if pointIdx > curPathsSize then
    return
  end
  for index = pointIdx, curPathsSize do
    local oldExtraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index + 1)
    local newExtraData = string.format("%d,%d,%d", Mini.Action.ActionType.Path, arrayIdx, index)
    local ret = curGame:ResetTransActorExtraData(objId, oldExtraData, newExtraData)
    if not ret then
      return
    end
  end
  local curProject = GetInst("SceneProjectMgr"):GetCurProject()
  if not curProject then
    return
  end
  local sceneNode = curProject:GetNodeByInstanceId(objId)
  if not sceneNode then
    return
  end
  local component = sceneNode:GetComponentByName(param.componentId)
  if not component then
    return
  end
  local property = component:GetProperty(param.propertyId)
  if not property then
    return
  end
  local item = property:GetItemByIndex(arrayIdx)
  if not item then
    return
  end
  for index, path in ipairs(paths or {}) do
    local pathValue = path:GetValue()
    if pathValue and type(pathValue.pos) == "table" then
      local pos = pathValue.pos
      if index == pointIdx then
        local pathsOffset = {
          x = pos.x + pointPos.x,
          y = pos.y + pointPos.y,
          z = pos.z + pointPos.z
        }
        item:SetPathMemberValue(arrayIdx, index, "pos", pathsOffset)
        return
      end
    end
  end
end

function ParamPathArray:GetStatus()
  return self.isRemove
end

function ParamPathArray:UpdateSize()
  self:RefreshSize()
  self:RefreshRoot()
end

function ParamPathArray:RefreshSize()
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

function ParamPathArray:NewName()
  local name = GetS(300647)
  local maxIdx = 0
  local item = self:GetItem(self.arrayIdx)
  if item then
    local paths = item:GetPaths()
    for _, path in ipairs(paths) do
      if path.value then
        local displayName = path.value.displayName
        local list = utils.split(displayName, name)
        if list and list[1] then
          local idx = tonumber(list[1])
          if idx and maxIdx <= idx then
            maxIdx = idx + 1
          end
        end
      end
    end
  end
  if maxIdx == 0 then
    maxIdx = 1
  end
  return name .. tostring(maxIdx)
end

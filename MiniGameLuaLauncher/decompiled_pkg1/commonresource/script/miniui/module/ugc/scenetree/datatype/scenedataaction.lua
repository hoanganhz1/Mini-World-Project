local SceneDataAction = ClassEx("SceneDataAction", ClassList.SceneDataType)

function SceneDataAction:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Action.type
  self.cfg = nil
  self.ownercomp = nil
  self.value = nil
  self.name = "ActionGroup"
  self.compArray = nil
  local item = Mini.Action()
  self.value = item:ToTable()
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
  end
  desc.isEnable = src.isEnable
  desc.isLoop = src.isLoop
  desc.isGoBack = src.isGoBack
  desc.goBackType = src.goBackType
  desc.actionType = src.actionType
  desc.speedX = src.speedX
  desc.speedY = src.speedY
  desc.speedZ = src.speedZ
  desc.angleX = src.angleX
  desc.angleY = src.angleY
  desc.angleZ = src.angleZ
  desc.runTime = src.runTime
  desc.distance = src.distance
  desc.endWaitTime = src.endWaitTime
  desc.startMsg = src.startMsg
  desc.stopMsg = src.stopMsg
  desc.beginType = src.beginType
  desc.delayTime = src.delayTime
  desc.relativeType = src.relativeType
  desc.scale = src.scale
  desc.scaleX = src.scaleX
  desc.scaleY = src.scaleY
  desc.scaleZ = src.scaleZ
  desc.paths = UgcDeepCopy(src.paths)
  Mini.Action.DealOldData(desc)
end

function SceneDataAction:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
  Mini.Action.DealOldData(desc.value)
  if self.value and self.value.paths then
    desc.value.paths = {}
    for _, path in ipairs(self.value.paths) do
      local itemcfg = {}
      path:SerializeTo(itemcfg, serializetype)
      table.insert(desc.value.paths, itemcfg)
    end
  end
end

function SceneDataAction:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
  if self.value then
    self.value.paths = {}
  end
  if cfg.value and cfg.value.paths then
    for i = 1, #cfg.value.paths do
      local itemcfg = cfg.value.paths[i]
      local item = self:NewPathFromCfg(itemcfg)
      self:AddPathUI(item)
    end
  end
end

function SceneDataAction:InitData(name, cfg)
  ClassList.SceneDataType.InitData(self, name, cfg)
  if cfg.default and cfg.default.paths and cfg.default.paths.list then
    for index = 1, #cfg.default.paths.list do
      local pathCfg = cfg.default.paths.list[index]
      local path = self:NewPathFromCfg(pathCfg)
      self:AddPathUI(path)
    end
  end
end

function SceneDataAction:ToSPType()
  local param = {}
  local members = {}
  CopyMember(self.value, param, SceneTreeDefine.SerializeType.NodeCopy)
  local paths = param.paths or {}
  param.paths = nil
  local action = Mini.Action(param)
  for index, path in ipairs(paths) do
    action.paths:Insert(Mini.PathPoint(path.value))
  end
  return action
end

function SceneDataAction:NewPathFromCfg(itemcfg)
  local property = self:NewPath()
  if property then
    property:InitData(SceneTreeDefine.ArrayPathPoint, itemcfg)
  end
  return property
end

function SceneDataAction:NewPath()
  local datatype = SceneTreeDefine:SPTypeToDataType(SceneTreeDefine.DataType.PathPoint.sptype)
  local property = GetInst("SceneProjectMgr"):NewDataType(datatype)
  return property
end

function SceneDataAction:AddPathUI(path, pathIdx)
  if pathIdx then
    table.insert(self.value.paths, pathIdx, path)
  else
    table.insert(self.value.paths, path)
  end
end

function SceneDataAction:AddPath(actionIdx, path, pathIdx, replaceWhenIndexEqualSize)
  local item = self:GetInstanceAction(actionIdx)
  if not item then
    return false
  end
  if not item.paths then
    return false
  end
  self:AddPathUI(path, pathIdx)
  local arrSize = item.paths:Size()
  if replaceWhenIndexEqualSize and pathIdx and pathIdx <= arrSize then
    item.paths:Replace(pathIdx, path:ToSPType())
  else
    item.paths:Insert(path:ToSPType(), pathIdx)
  end
  return true
end

function SceneDataAction:RemovePath(actionIdx, pathIdx)
  if not pathIdx then
    return false
  end
  if not self.value.paths then
    return false
  end
  local item = self:GetInstanceAction(actionIdx)
  if not item then
    return false
  end
  if not item.paths then
    return false
  end
  table.remove(self.value.paths, pathIdx)
  item.paths:Remove(pathIdx)
  self:ReportDirty()
  return true
end

function SceneDataAction:SetPathValue(actionIdx, pathIdx, value)
  local path = self:GetPathByIndex(pathIdx)
  if not path then
    return false
  end
  path:SetValue(value)
  local item = self:GetInstanceAction(actionIdx)
  if not item then
    return false
  end
  if not item.paths then
    return false
  end
  item.paths[pathIdx] = path:ToSPType()
  return true
end

function SceneDataAction:SetPathMemberValue(actionIdx, pathIdx, key, value)
  value = UgcDeepCopy(value)
  local path = self:GetPathByIndex(pathIdx)
  if not path then
    return false
  end
  path:SetMemberValue(key, value)
  local item = self:GetInstanceAction(actionIdx)
  if not item then
    return false
  end
  if not item.paths then
    return false
  end
  if not item.paths[pathIdx] then
    return false
  end
  item.paths[pathIdx][key] = value
  self:ReportDirty()
  return true
end

function SceneDataAction:CreatePath(actionIdx, pathIdx, replaceWhenIndexEqualSize)
  local path = self:NewPath()
  self:AddPath(actionIdx, path, pathIdx, replaceWhenIndexEqualSize)
  self:ReportDirty()
  return path
end

function SceneDataAction:DeletePath(actionIdx, item)
  if self.value and self.value.paths then
    for i = 1, #self.value.paths do
      if item == self.value.paths[i] then
        self:RemovePath(actionIdx, i)
        return true
      end
    end
  end
  return false
end

function SceneDataAction:DeletePathByIndex(actionIdx, pathIdx)
  if self.value and self.value.paths then
    for i = 1, #self.value.paths do
      if i == pathIdx then
        self:RemovePath(actionIdx, i)
        return true
      end
    end
  end
  return false
end

function SceneDataAction:GetPathByIndex(pathIdx)
  if self.value and self.value.paths then
    for i = 1, #self.value.paths do
      if pathIdx == i then
        return self.value.paths[i]
      end
    end
  end
  return nil
end

function SceneDataAction:GetPaths()
  if self.value then
    return self.value.paths or {}
  end
  return {}
end

function SceneDataAction:GetPathSize()
  local paths = self:GetPaths()
  return #paths
end

function SceneDataAction:GetInstanceAction(index)
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName("ActionGroup")
    if component then
      local property = component:GetProperty("actionArray")
      if property then
        local array = property:GetInstanceComponentArray()
        if array then
          return array[index]
        end
      end
    end
  end
end

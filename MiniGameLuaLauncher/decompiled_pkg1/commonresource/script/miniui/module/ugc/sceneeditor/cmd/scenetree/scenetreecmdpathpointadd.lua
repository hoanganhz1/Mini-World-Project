local SceneTreeCmdPathPoint = ClassEx("SceneTreeCmdPathPoint", ClassList.SceneEditorCmdBase)

function SceneTreeCmdPathPoint:Init(param)
  self._cmdData = param
  self._cmdData.objId = param.objId
  self._cmdData.componentId = param.componentId
  self._cmdData.propertyId = param.propertyId
  self._cmdData.arrayIdx = param.arrayIdx
  self._cmdData.pointIdx = param.pointIdx
  self._cmdData.pointKey = param.pointKey
  self._cmdData.displayName = param.displayName
  self._cmdData.propertys = param.propertys
end

function SceneTreeCmdPathPoint:AddPathPoint()
  if not (self._cmdData.componentId and self._cmdData.propertyId and (self._cmdData.pointIdx or self._cmdData.objId) and self._cmdData.arrayIdx) or not self._cmdData.displayName and not self._cmdData.propertys then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self._cmdData.componentId)
    if component then
      local property = component:GetProperty(self._cmdData.propertyId)
      if property then
        local item = property:GetItemByIndex(self._cmdData.arrayIdx)
        if item then
          local path = item:CreatePath(self._cmdData.arrayIdx, self._cmdData.pointIdx)
          if path then
            if self._cmdData.propertys then
              item:SetPathValue(self._cmdData.arrayIdx, self._cmdData.pointIdx, self._cmdData.propertys)
            else
              item:SetPathMemberValue(self._cmdData.arrayIdx, self._cmdData.pointIdx, "displayName", self._cmdData.displayName)
            end
            if self._cmdData.otherPathIdx and self._cmdData.otherOldPath then
              item:SetPathMemberValue(self._cmdData.arrayIdx, self._cmdData.otherPathIdx, "pos", self._cmdData.otherOldPath)
            end
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_PathPoint_Add, self._cmdData)
          end
        end
      end
    end
  end
end

function SceneTreeCmdPathPoint:RemovePathPoint()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.pointIdx and self._cmdData.objId) or not self._cmdData.arrayIdx then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  local paths = GetInst("SceneTreeInterface"):GetSceneNodeValue(self._cmdData.componentId, self._cmdData.propertyId, self._cmdData.arrayIdx, "paths")
  local waitDeletePointPos
  if self._cmdData.pointIdx < #paths and paths[self._cmdData.pointIdx] and paths[self._cmdData.pointIdx]:GetValue() then
    waitDeletePointPos = paths[self._cmdData.pointIdx]:GetValue().pos
  end
  local nextPointIdx = self._cmdData.pointIdx + 1
  for index, path in ipairs(paths or {}) do
    local pathValue = path:GetValue()
    if pathValue and type(pathValue.pos) == "table" then
      local pos = pathValue.pos
      if index == nextPointIdx then
        self._cmdData.otherOldPath = {
          x = pos.x,
          y = pos.y,
          z = pos.z
        }
        self._cmdData.otherNewPath = {
          x = pos.x + waitDeletePointPos.x,
          y = pos.y + waitDeletePointPos.y,
          z = pos.z + waitDeletePointPos.z
        }
        self._cmdData.otherPathIdx = index
      end
    end
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self._cmdData.componentId)
    if component then
      local property = component:GetProperty(self._cmdData.propertyId)
      if property then
        local item = property:GetItemByIndex(self._cmdData.arrayIdx)
        if item and item:DeletePathByIndex(self._cmdData.arrayIdx, self._cmdData.pointIdx) then
          if self._cmdData.otherPathIdx and self._cmdData.otherNewPath then
            item:SetPathMemberValue(self._cmdData.arrayIdx, self._cmdData.pointIdx, "pos", self._cmdData.otherNewPath)
          end
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_PathPoint_Remove, self._cmdData)
        end
      end
    end
  end
end

function SceneTreeCmdPathPoint:Remove()
  self.super:Remove()
end

local SceneTreeCmdPathPointAdd = ClassEx("SceneTreeCmdPathPointAdd", ClassList.SceneTreeCmdPathPoint)

function SceneTreeCmdPathPointAdd:Init(param)
  self.super:Init(param)
end

function SceneTreeCmdPathPointAdd:Execute()
  self:AddPathPoint()
end

function SceneTreeCmdPathPointAdd:Revoke()
  self:RemovePathPoint()
end

function SceneTreeCmdPathPointAdd:Remove()
  self.super:Remove()
end

local SceneTreeCmdPathPointRemove = ClassEx("SceneTreeCmdPathPointRemove", ClassList.SceneTreeCmdPathPoint)

function SceneTreeCmdPathPointRemove:Init(param)
  self.super:Init(param)
end

function SceneTreeCmdPathPointRemove:Execute()
  self:RemovePathPoint()
end

function SceneTreeCmdPathPointRemove:Revoke()
  self:AddPathPoint()
end

function SceneTreeCmdPathPointRemove:Remove()
  self.super:Remove()
end

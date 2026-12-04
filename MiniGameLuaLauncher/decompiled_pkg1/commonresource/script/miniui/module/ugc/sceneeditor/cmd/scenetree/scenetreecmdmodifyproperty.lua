local SceneTreeCmdModifyProperty = ClassEx("SceneTreeCmdModifyProperty", ClassList.SceneEditorCmdBase)

function SceneTreeCmdModifyProperty:Init(param)
  self._cmdData = param
  self._cmdData.oldData = param.oldData
  self._cmdData.newData = param.newData
  self._cmdData.objId = param.objId
  self._cmdData.propertyType = param.propertyType
  self._cmdData.componentId = param.componentId
  self._cmdData.propertyId = param.propertyId
  self._cmdData.arrayIdx = param.arrayIdx
  self._cmdData.key = param.key
  self._cmdData.pointIdx = param.pointIdx
  self._cmdData.pointKey = param.pointKey
end

function SceneTreeCmdModifyProperty:Execute()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId) or not self._cmdData.propertyType then
    return
  end
  local data = {
    value = self._cmdData.newData,
    key = self._cmdData.key,
    objId = self._cmdData.objId,
    componentId = self._cmdData.componentId,
    propertyId = self._cmdData.propertyId,
    arrayIdx = self._cmdData.arrayIdx,
    propertyType = self._cmdData.propertyType,
    extData = self._cmdData.newExtData,
    pointIdx = self._cmdData.pointIdx,
    pointKey = self._cmdData.pointKey
  }
  if data.value == nil then
    GetInst("ParamsManager"):SetComponentNilValue(data)
  else
    GetInst("ParamsManager"):SetComponentValue(data)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Refresh_PropertyUI, data)
end

function SceneTreeCmdModifyProperty:Revoke()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId) or not self._cmdData.propertyType then
    return
  end
  local data = {
    value = self._cmdData.oldData,
    key = self._cmdData.key,
    objId = self._cmdData.objId,
    componentId = self._cmdData.componentId,
    propertyId = self._cmdData.propertyId,
    arrayIdx = self._cmdData.arrayIdx,
    propertyType = self._cmdData.propertyType,
    extData = self._cmdData.oldExtData,
    pointIdx = self._cmdData.pointIdx,
    pointKey = self._cmdData.pointKey
  }
  if data.value == nil then
    GetInst("ParamsManager"):SetComponentNilValue(data)
  else
    GetInst("ParamsManager"):SetComponentValue(data)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Refresh_PropertyUI, data)
end

function SceneTreeCmdModifyProperty:Remove()
  self.super:Remove()
end

local SceneTreeCmdModifyAnchor = ClassEx("SceneTreeCmdModifyAnchor", ClassList.SceneTreeCmdModifyProperty)

function SceneTreeCmdModifyAnchor:Init(param)
end

function SceneTreeCmdModifyAnchor:Execute()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId and self._cmdData.propertyType) or not self._cmdData.worldPos then
    return
  end
  ClassList.SceneTreeCmdModifyProperty.Execute(self)
  GetInst("SceneTreeInterface"):ShowMoveOperateCoord(self._cmdData.objId, Rainbow.Vector3f(self._cmdData.newData.x, self._cmdData.newData.y, self._cmdData.newData.z))
end

function SceneTreeCmdModifyAnchor:Revoke()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId and self._cmdData.propertyType) or not self._cmdData.worldPos then
    return
  end
  ClassList.SceneTreeCmdModifyProperty.Revoke(self)
  GetInst("SceneTreeInterface"):ShowMoveOperateCoord(self._cmdData.objId, Rainbow.Vector3f(self._cmdData.oldData.x, self._cmdData.oldData.y, self._cmdData.oldData.z))
end

function SceneTreeCmdModifyAnchor:Remove()
  ClassList.SceneTreeCmdModifyProperty.Remove(self)
end

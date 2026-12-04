local SceneTreeCmdTransform = ClassEx("SceneTreeCmdTransform", ClassList.SceneEditorCmdBase)

function SceneTreeCmdTransform:Init(param)
  self._cmdData.oldData = param.oldData
  self._cmdData.newData = param.newData
end

function SceneTreeCmdTransform:Execute()
  if type(self._cmdData.newData) == "table" then
    for i = 1, #self._cmdData.newData do
      local data = self._cmdData.newData[i]
      if data then
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "position",
          funcName = "SetPosition",
          property = data.propertyPos
        })
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "rotation",
          funcName = "SetRotation",
          property = data.propertyRot
        })
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "scale",
          funcName = "SetScale",
          property = data.propertyScale
        })
      end
    end
    if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
      ClientGameMgr:getCurGame():RefreshSelectObj()
    end
  end
end

function SceneTreeCmdTransform:Revoke()
  if type(self._cmdData.oldData) == "table" then
    for i = 1, #self._cmdData.oldData do
      local data = self._cmdData.oldData[i]
      if data then
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "position",
          funcName = "SetPosition",
          property = data.propertyPos
        })
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "rotation",
          funcName = "SetRotation",
          property = data.propertyRot
        })
        self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change, {
          objId = data.objId,
          componentId = "Transform",
          propertyId = "scale",
          funcName = "SetScale",
          property = data.propertyScale
        })
      end
    end
    if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
      ClientGameMgr:getCurGame():RefreshSelectObj()
    end
  end
end

function SceneTreeCmdTransform:Remove()
  self.super:Remove()
end

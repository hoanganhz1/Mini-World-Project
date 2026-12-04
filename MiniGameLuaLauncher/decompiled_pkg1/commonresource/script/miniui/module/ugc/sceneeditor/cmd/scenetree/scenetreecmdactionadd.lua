local SceneTreeCmdAction = ClassEx("SceneTreeCmdAction", ClassList.SceneEditorCmdBase)

function SceneTreeCmdAction:Init(param)
  self._cmdData = param
  self._cmdData.objId = param.objId
  self._cmdData.componentId = param.componentId
  self._cmdData.propertyId = param.propertyId
  self._cmdData.arrayIdx = param.arrayIdx
  self._cmdData.displayName = param.displayName
  self._cmdData.propertys = param.propertys
end

function SceneTreeCmdAction:AddAction()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId and self._cmdData.arrayIdx) or not self._cmdData.displayName then
    return
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self._cmdData.componentId)
    if component then
      local property = component:GetProperty(self._cmdData.propertyId)
      if property then
        local item = property:CreateItem(self._cmdData.arrayIdx)
        if self._cmdData.propertys then
          local item = property:NewItemFromCfg(self._cmdData.propertys)
          property:AddItem(item, self._cmdData.arrayIdx)
        else
          property:SetItemMemberValue(self._cmdData.arrayIdx, "displayName", self._cmdData.displayName)
        end
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Action_Add, self._cmdData)
      end
    end
  end
end

function SceneTreeCmdAction:RemoveAction()
  if not (self._cmdData.componentId and self._cmdData.propertyId and self._cmdData.objId and self._cmdData.arrayIdx) or not self._cmdData.displayName then
    return
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self._cmdData.componentId)
    if component then
      local property = component:GetProperty(self._cmdData.propertyId)
      if property then
        property:DeleteItemByIndex(self._cmdData.arrayIdx)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Action_Remove, self._cmdData)
      end
    end
  end
end

function SceneTreeCmdAction:Remove()
  self.super:Remove()
end

local SceneTreeCmdActionAdd = ClassEx("SceneTreeCmdActionAdd", ClassList.SceneTreeCmdAction)

function SceneTreeCmdActionAdd:Init(param)
  self.super:Init(param)
end

function SceneTreeCmdActionAdd:Execute()
  self:AddAction()
end

function SceneTreeCmdActionAdd:Revoke()
  self:RemoveAction()
end

function SceneTreeCmdActionAdd:Remove()
  self.super:Remove()
end

local SceneTreeCmdActionRemove = ClassEx("SceneTreeCmdActionRemove", ClassList.SceneTreeCmdAction)

function SceneTreeCmdActionRemove:Init(param)
  self.super:Init(param)
end

function SceneTreeCmdActionRemove:Execute()
  self:RemoveAction()
end

function SceneTreeCmdActionRemove:Revoke()
  self:AddAction()
end

function SceneTreeCmdActionRemove:Remove()
  self.super:Remove()
end

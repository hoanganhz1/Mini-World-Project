local SceneNodeInspectorCtrl = ClassEx("SceneNodeInspectorCtrl")

function SceneNodeInspectorCtrl:Create(param)
  return ClassList.SceneNodeInspectorCtrl.new(param)
end

function SceneNodeInspectorCtrl:Init(param)
end

function SceneNodeInspectorCtrl:Start()
  self.widgets = self.view.widgets
  self:RegisterUIEvents()
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
end

function SceneNodeInspectorCtrl:GetEvents()
  local events = {
    [SceneEditorUIDef.common.show_scenenode_inspector] = function(eventName, param)
      self:OnShow(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_inspector] = function(eventName, param)
      self:OnHide()
    end
  }
  return events
end

function SceneNodeInspectorCtrl:RegisterUIEvents()
  self.widgets.btnChangeModel:addClickListener(function(context)
    self:OnBtnChangeModelClicked()
  end)
  self.widgets.btnSetPlatform:addClickListener(function(context)
    self:OnBtnSetPlatformClicked()
  end)
  self.widgets.btnAddComponent:addClickListener(function(context)
    self:OnBtnAddComponentClicked()
  end)
  self.widgets.btnDelComponent:addClickListener(function(context)
    self:OnBtnDelComponentClicked()
  end)
  self.widgets.btnAddChild:addClickListener(function(context)
    self:OnBtnAddChildClicked()
  end)
  self.widgets.btnCancelPlatform:addClickListener(function(context)
    self:OnBtnCancelPlatFormClicked()
  end)
end

function SceneNodeInspectorCtrl:UnRegisterUIEvents()
end

function SceneNodeInspectorCtrl:OnShow(param)
  self.model:UpdateData(param)
  self.view:ShowView()
end

function SceneNodeInspectorCtrl:OnHide()
  self.view:CloseView()
end

function SceneNodeInspectorCtrl:OnBtnChangeModelClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      local modelPath = self.view:GetModelPath()
      if tonumber(modelPath) then
        actor:SetModel(ModelType_Object, "", modelPath)
      else
        actor:SetModel(ModelType_Object, modelPath, 0)
      end
      local phx = actor:getPhysicsComponent()
      if phx then
        phx:AddCollider(PX_SHAPE_MESH, false)
        phx:SetPhysicsType(PX_RB_Static)
        phx:SetPhxMaterial(0.2, 0.2, 0)
      end
    end
  end
end

function SceneNodeInspectorCtrl:OnBtnSetPlatformClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      local phx = actor:getPhysicsComponent()
      if phx then
        phx:SetPlatform()
      end
    end
  end
end

function SceneNodeInspectorCtrl:OnBtnAddComponentClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      local name = self.view:GetComponentName()
      Services.NodeService.CreateScriptNode(name, actor)
    end
  end
end

function SceneNodeInspectorCtrl:OnBtnDelComponentClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      local node = Sandbox.SandboxNode.UGCToNode(actor)
      local name = self.view:GetComponentName()
      local child = node[name]
      if child then
        child:Destroy()
      end
    end
  end
end

function SceneNodeInspectorCtrl:OnBtnAddChildClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      SGFramework:CreateGameObject("gameObject", actor)
    end
  end
end

function SceneNodeInspectorCtrl:OnBtnCancelPlatFormClicked()
  local objId = self.model:GetObjId()
  if 0 < objId then
    local actor = CurWorld:getActorMgr():findActorByWID(objId)
    if actor then
      local phx = actor:getPhysicsComponent()
      if phx then
        phx:SetPlatform(false)
      end
    end
  end
end

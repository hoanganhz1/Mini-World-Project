local SceneTreeInterface = ClassEx("SceneTreeInterface")
local instance
local isOpen = true

function SceneTreeInterface:GetInst()
  if instance == nil then
    instance = ClassList.SceneTreeInterface.instance()
  end
  return instance
end

function SceneTreeInterface:Init()
  self._curSelectNode = nil
  self._isInSceneTreeMode = false
  self._waitAddNode = nil
  self._waitBindNodes = nil
  self._waitCreatePrefab = nil
  self._beforeEnterPrefabChooseActorId = nil
  self._isClickAddEnterPrefabScene = false
end

function SceneTreeInterface:OpenSceneTree(params)
  self:OpenSceneTreeView(params)
end

function SceneTreeInterface:InitData(param)
  GetInst("UgcMsgHandler"):ClearSceneTree()
end

function SceneTreeInterface:OpenSceneTreeView(params)
  self:InitData(params)
  GetInst("UGCCommon"):OpenUI("SceneTreeMain", "miniui/miniworld/ugc_scenetree", "SceneTreeMainAutoGen")
  ClientCurGame:setOperateUI(false)
end

function SceneTreeInterface:CloseSceneTreeView()
  GetInst("MiniUIManager"):CloseUI("SceneTreeMainAutoGen")
end

function SceneTreeInterface:HideSceneTreeView()
end

function SceneTreeInterface:ShowSceneTreeView()
end

function SceneTreeInterface:EnterWorld(uin)
  if isOpen then
    self:OpenSceneTree()
    uin = uin or AccountManager:getUin()
    if self.loginUin ~= uin then
      self.loginUin = uin
      GetInst("SceneProjectMgr"):LogOff()
      GetInst("SceneProjectMgr"):LogOn(self.loginUin)
    end
    self.owid = CurWorld:getOWID()
    GetInst("SceneProjectMgr"):PlugMapDefaultLib(self.owid)
    GetInst("SceneProjectMgr"):OpenMapDefaultProject(self.owid)
    self:RegisterSaveTimer()
  end
end

function SceneTreeInterface:QuitWorld()
  if isOpen then
    self:CloseSceneTreeView()
    GetInst("SceneProjectMgr"):CloseProject()
    GetInst("SceneProjectMgr"):UnPlugMapDefaultLib(self.owid)
    MiniLog("SceneTreeInterface:QuitWorld")
    self:UnRegisterSaveTimer()
  end
end

function SceneTreeInterface:RegisterSaveTimer()
  self:UnRegisterSaveTimer()
  self.timerHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("SceneProjectMgr"):SaveCurProject()
  end, 3, -1, 5, false)
end

function SceneTreeInterface:UnRegisterSaveTimer()
  if self.timerHandle then
    GetInst("MiniUIScheduler"):unreg(self.timerHandle)
  end
  self.timerHandle = nil
end

function SceneTreeInterface:ToEditMode()
  self:RegisterSaveTimer()
end

function SceneTreeInterface:ToRunMode()
  self:UnRegisterSaveTimer()
end

function SceneTreeInterface:WindowLostFocus()
  local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  msgHandler:dispatcher(SceneTreeDefine.common.window_lostfocus)
end

function SceneTreeInterface:GameExit()
end

function SceneTreeInterface:ClearSelectNode()
  self._curSelectNode = nil
end

function SceneTreeInterface:IsInSceneTreeMode()
  return self._isInSceneTreeMode
end

function SceneTreeInterface:EnterSceneTreeMode(params)
  local uuid = params.uuid or 0
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj then
    if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
      local scene = proj:GetScene()
      if scene then
        self._curSelectNode = scene:FindChild(uuid)
      end
    else
      local root = proj:GetRoot()
      if root and root.uuid == uuid then
        self._curSelectNode = root
      end
    end
  end
  self._isInSceneTreeMode = true
  ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTSINGLE)
  ClientGameMgr:getCurGame():ClearAllSelectFilterType()
  local itype = 9
  ClientGameMgr:getCurGame():AddSelectFilterType(itype)
  if UGCModeMgr and UGCModeMgr.EnterSceneTreeMode then
    UGCModeMgr:EnterSceneTreeMode()
  end
end

function SceneTreeInterface:QuitSceneTreeMode()
  self._curSelectNode = nil
  self._isInSceneTreeMode = false
  self._waitAddNode = nil
  if ClientGameMgr:getCurGame().ResetSelectFilterType then
    ClientGameMgr:getCurGame():ResetSelectFilterType()
  end
  if UGCModeMgr and UGCModeMgr.LeaveSceneTreeMode then
    UGCModeMgr:LeaveSceneTreeMode()
  end
end

function SceneTreeInterface:SetWaitAddNode(node)
  self._waitAddNode = node
  if not node then
    GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
    TriggerObjLibMgr:SetCreateMeshType(0)
  end
end

function SceneTreeInterface:GetWaitAddNode()
  return self._waitAddNode
end

function SceneTreeInterface:SetWaitCreatePrefab(resourceid)
  self._waitCreatePrefab = resourceid
end

function SceneTreeInterface:GetWaitCreatePrefab()
  return self._waitCreatePrefab
end

function SceneTreeInterface:SceneTreeCreateNode(x, y, z, meshType)
  if meshType then
    local resourceName, showName, templateid
    if meshType == -1 then
      resourceName = self._waitCreatePrefab
    else
      local def = GetInst("CsvConfig"):GetOneLineById("ResPrefab", meshType)
      resourceName = def.ResourceName
      showName = def.Name
      templateid = def.ID
    end
    if not resourceName then
      return
    end
    if UgcAssetMgr.ReleaseCache then
      UgcAssetMgr:ReleaseCache(resourceName)
    end
    local prefab = GetInst("SceneProjectMgr"):LoadAssetProject(resourceName, UgcAssetType.PREFAB)
    if prefab and prefab:GetRoot() then
      local proj = GetInst("SceneProjectMgr"):GetCurProject()
      if not proj then
        return nil
      end
      
      local function CreateNodeByPrefab()
        local node = prefab:InstantiateNode(self._waitAddNode)
        if meshType == -1 then
          node:SetName(prefab:GetName())
        else
          node:SetName(showName or resourceName)
        end
        local offsetY = prefab:GetOffsetPositionY()
        node:SetInstanceWorldPosition(x, y + offsetY, z)
        local localposition = node:GetInstanceLocalPosition()
        node:SetPosition(localposition.x, localposition.y, localposition.z)
        node:OnAddToScene()
        local actor = node:GetInstanceObj()
        if actor then
          local uuid = actor:GetId()
          NotifyWorldObjCreate(1, 9, uuid, templateid)
        end
        GetInst("SceneProjectMgr"):SaveCurProject()
        local newPos = TriggerObjLibMgr:ResetPlaceObject(node:GetInstanceId())
        if math.approximately(newPos.x, 0) and math.approximately(newPos.x, 0) and math.approximately(newPos.x, 0) then
        else
          node:SetInstanceWorldPosition(newPos.x, newPos.y, newPos.z)
          localposition = node:GetInstanceLocalPosition()
          node:SetPosition(localposition.x, localposition.y, localposition.z)
        end
        local nodesInfo = {}
        local nodecfg = GetInst("SceneProjectMgr"):SerializeObject(node)
        if nodecfg then
          local parent = node:GetParent()
          local data = {
            id = node:GetInstanceId() or 0,
            projectUuid = proj.uuid,
            nodecfg = nodecfg,
            parent = parent and parent:GetInstanceId(),
            index = node:GetSortInParent()
          }
          table.insert(nodesInfo, data)
        end
        local curCmd = ClassList.SceneTreeCmdNodeAdd.new({nodesInfo = nodesInfo})
        GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
      end
      
      if GetInst("SceneTreeInterface"):IsScenePrefab(proj) and prefab:IsReferPrefab(proj:GetUUID()) then
        ShowGameTips(GetS(300577))
        if TriggerObjLibMgr and TriggerObjLibMgr.SetSelectType then
          TriggerObjLibMgr:SetSelectType(0)
        end
        return nil
      end
      if (prefab:HasComponent("ActionGroup") or prefab:HasComponent("Rebound")) and game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType].getValue then
        local value = game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]:getValue()
        if not value then
          self:OpenPhysicsSwitch(CreateNodeByPrefab)
          return nil
        end
      end
      CreateNodeByPrefab()
    end
  end
  GetInst("SceneTreeInterface"):SetWaitAddNode(nil)
end

function SceneTreeInterface:CreateCollisionWireframe(uuid, coordVisible)
  if not uuid or type(coordVisible) ~= "boolean" then
    return
  end
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.CreateCollisionWireframe) ~= "function" then
    return
  end
  curGame:CreateCollisionWireframe(uuid, coordVisible)
end

function SceneTreeInterface:UpdateCollisionWireframe(uuid, compId, propId, value)
  if not uuid or compId ~= "Physics" then
    return
  end
  local colliderShape = GetInst("SceneTreeInterface"):GetSceneNodeValue(compId, "colliderShape")
  local coordVisible = colliderShape ~= 3
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.UpdateCollisionWireframe) ~= "function" then
    return
  end
  curGame:UpdateCollisionWireframe(uuid, coordVisible)
end

function SceneTreeInterface:ExitEntityOperatePreview()
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.ExitEntityOperatePreview) ~= "function" then
    return
  end
  curGame:ExitEntityOperatePreview()
end

function SceneTreeInterface:CreateTransparentActor(uuid, offset, extraData, nameText, isRelationToWorld)
  if not uuid or not offset then
    return
  end
  if type(extraData) ~= "string" then
    extraData = tostring(extraData)
  end
  extraData = extraData or ""
  nameText = nameText or ""
  isRelationToWorld = isRelationToWorld or false
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.CreateTransparentActor) ~= "function" then
    return
  end
  curGame:CreateTransparentActor(uuid, offset, extraData, nameText, isRelationToWorld)
end

function SceneTreeInterface:UpdateTransparentActor(uuid, offset, extraData, nameText, isRelationToWorld)
  if not uuid or not offset then
    return
  end
  if type(extraData) ~= "string" then
    extraData = tostring(extraData)
  end
  extraData = extraData or ""
  nameText = nameText or ""
  isRelationToWorld = isRelationToWorld or false
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.UpdateTransparentActor) ~= "function" then
    return
  end
  curGame:UpdateTransparentActor(uuid, offset, extraData, nameText, isRelationToWorld)
end

function SceneTreeInterface:DestoryPreviewMesh(uuid, extraData)
  if not uuid then
    return
  end
  extraData = extraData or ""
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.DestoryPreviewMesh) ~= "function" then
    return
  end
  curGame:DestoryPreviewMesh(uuid, extraData)
end

function SceneTreeInterface:ShowMoveOperateCoord(uuid, pos)
  if not uuid or not pos then
    return
  end
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.ShowMoveOperateCoord) ~= "function" then
    return
  end
  curGame:ShowMoveOperateCoord(uuid, 2, pos)
end

function SceneTreeInterface:HideMoveOperateCoord()
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.HideMoveOperateCoord) ~= "function" then
    return
  end
  curGame:HideMoveOperateCoord()
end

function SceneTreeInterface:ShowActionIndicator(actorId, actionType, gravityPos, rotation, runtime, isRelationToWorld)
  if not (type(actorId) == "number" and type(actionType) == "number" and gravityPos and rotation) or type(runtime) ~= "number" then
    return
  end
  isRelationToWorld = isRelationToWorld or false
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.ShowActionIndicator) ~= "function" then
    return
  end
  curGame:ShowActionIndicator(actorId, actionType, gravityPos, rotation, runtime, isRelationToWorld)
end

function SceneTreeInterface:HideActionIndicator(actionType)
  if type(actionType) ~= "number" then
    return
  end
  local curGame = ClientGameMgr:getCurGame()
  if not curGame or type(curGame.HideActionIndicator) ~= "function" then
    return
  end
  curGame:HideActionIndicator(actionType)
end

function SceneTreeInterface:IsEnbaleSelectNode(objId)
  if not self._curSelectNode then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    if proj then
      local sceneNode = proj:GetNodeByInstanceId(objId)
      if sceneNode then
        local parent = sceneNode:GetParent()
        if parent and parent.__type__ == SceneTreeDefine.DataType.Scene.type then
          return true
        elseif GetInst("SceneTreeInterface"):IsSceneProject(proj) then
          local scene = proj:GetScene()
          if scene.children and #scene.children == 0 then
            return true
          end
        else
          local root = proj:GetRoot()
          if root and root.children and #root.children == 0 then
            return true
          end
        end
      else
        return true
      end
    end
    return false
  end
  local flag = false
  
  local function Preorder(node)
    if not node then
      return
    end
    if node:GetInstanceId() == objId then
      flag = true
      return true
    end
    for i, v in ipairs(node.children) do
      Preorder(v)
    end
  end
  
  Preorder(self._curSelectNode)
  return flag
end

function SceneTreeInterface:BindToNode(objId)
  if not self._waitBindNodes then
    return
  end
  SceneEditorHideCenterTip()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj then
    local rootNode = proj:GetNodeByInstanceId(objId)
    if rootNode then
      local count = #self._waitBindNodes
      local success = false
      local oldData = {}
      local newData = {}
      for index, node in ipairs(self._waitBindNodes) do
        if rootNode ~= node then
          local parent = node:GetParent()
          table.insert(oldData, {
            objId = node:GetInstanceId(),
            parentid = parent and parent:GetInstanceId(),
            sortIndex = node:GetSortInParent()
          })
        end
      end
      for index, node in ipairs(self._waitBindNodes) do
        if rootNode == node then
          if count == 1 then
            SceneEditorShowCenterTip(GetS(300571), false, nil, true)
          end
        else
          proj:MoveNodeTo(node, rootNode, SceneTreeDefine.NodeMoveMode.AsChild)
          success = true
        end
      end
      for index, node in ipairs(self._waitBindNodes) do
        if rootNode ~= node then
          local parent = node:GetParent()
          table.insert(newData, {
            objId = node:GetInstanceId(),
            parentid = parent and parent:GetInstanceId(),
            sortIndex = node:GetSortInParent()
          })
        end
      end
      if success then
        local curCmd = ClassList.ScenetreeCmdNodeSortOrder.new({oldData = oldData, newData = newData})
        GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
        self:LeaveBindState(success)
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
      if ctrl then
        ctrl:RefreshObjList()
      end
      GetInst("SceneProjectMgr"):SaveCurProject()
    end
  end
  self._waitBindNodes = nil
end

function SceneTreeInterface:CreateGameObjectFromSceneNode(node, objid, inprefab)
  if not node or not node.instanceparam then
    return false
  end
  local objecttype = node.instanceparam.objtype
  local modelComponent = node:GetComponentByName("Model")
  if not modelComponent then
    objecttype = ObjType.Empty
  end
  local gameObject = Services.NodeService.CreateGameObject(objecttype, node.instanceparam.meshtype, objid)
  if not gameObject then
    return false
  end
  if node.components then
    for i = 1, #node.components do
      local comp = node.components[i]
      if comp.properties then
        local default = {}
        default = comp:PropertiesToScriptParam()
        local compextraparam
        if comp.name == "Model" then
          compextraparam = {}
          compextraparam.isLoad = true
        elseif comp.name == "Physics" then
          compextraparam = {}
          compextraparam.isLoad = true
        end
        gameObject:AddComponent(comp.name, default, nil, false, compextraparam)
      end
    end
  end
  if gameObject.actor and inprefab and UGCModeMgr:IsPrefabEditScene() then
    gameObject.actor.m_IsInPrefabScene = inprefab
  end
  if inprefab then
    self:AttachToPrefabScene(gameObject.id)
  end
  return gameObject
end

function SceneTreeInterface:OnEntityInspectorHide()
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.hide_inspector)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.leave_scenetree_mode)
  end
end

function SceneTreeInterface:FilterSelectNodes(listNodes)
  local result = {}
  local tmpList = {}
  for index, value in ipairs(listNodes) do
    tmpList[value:GetInstanceId()] = value
  end
  
  local function isFatherInSelect(node)
    if not node then
      return false
    end
    local father = node:GetParent()
    while father and father.__type__ ~= SceneTreeDefine.DataType.Scene.type and father.__type__ ~= SceneTreeDefine.DataType.AssetPrefab.type do
      if tmpList[father:GetInstanceId()] then
        return true
      end
      father = father:GetParent()
    end
    return false
  end
  
  for key, v in pairs(tmpList) do
    if not isFatherInSelect(v) then
      table.insert(result, v)
    end
  end
  return result
end

function SceneTreeInterface:GetCurSelectNodes()
  local listNodes = {}
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj then
    local arraySelectNode = ClientGameMgr:getCurGame():GetSelectSceneNode()
    local size = arraySelectNode:size()
    for index = 0, size - 1 do
      local value = arraySelectNode[index]
      local id = value.objid or 0
      local node = proj:GetNodeByInstanceId(id)
      if node then
        table.insert(listNodes, node)
      end
    end
  end
  return listNodes
end

function SceneTreeInterface:GetSelectFirstLevelNodes()
  local listNodes = self:GetCurSelectNodes()
  if listNodes and 0 < #listNodes then
    return self:FilterSelectNodes(listNodes)
  end
  return {}
end

function SceneTreeInterface:CloseSelectEffect()
  if ClientGameMgr:getCurGame().CloseSelectEffectTmp then
    ClientGameMgr:getCurGame():CloseSelectEffectTmp()
  end
  GetInst("MiniUIManager"):HideUI("ObjOperateFrameAutoGen")
end

function SceneTreeInterface:OpenSelectEffect()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():RefreshSelectObj()
  end
  GetInst("MiniUIManager"):ShowUI("ObjOperateFrameAutoGen")
end

function SceneTreeInterface:IsSceneData(node)
  if not node then
    return false
  end
  if not node.__type__ then
    return false
  end
  return true
end

function SceneTreeInterface:IsSceneDataBaseType(obj)
  if not obj then
    return false
  end
  if not obj.__type__ then
    return false
  end
  if obj.__type__ == SceneTreeDefine.DataType.Number.type or obj.__type__ == SceneTreeDefine.DataType.Boolean.type or obj.__type__ == SceneTreeDefine.DataType.String.type then
    return true
  end
  return false
end

function SceneTreeInterface:IsSceneNode(node)
  if not self:IsSceneData(node) then
    return false
  end
  return node.__type__ == SceneTreeDefine.DataType.Node.type
end

function SceneTreeInterface:IsScenePrefabRefer(node)
  if not self:IsSceneData(node) then
    return false
  end
  return node.__type__ == SceneTreeDefine.DataType.PrefabRefer.type
end

function SceneTreeInterface:IsSceneProject(node)
  if not self:IsSceneData(node) then
    return false
  end
  return node.__type__ == SceneTreeDefine.DataType.AssetScene.type
end

function SceneTreeInterface:IsScenePrefab(node)
  if not self:IsSceneData(node) then
    return false
  end
  return node.__type__ == SceneTreeDefine.DataType.AssetPrefab.type
end

function SceneTreeInterface:IsSceneComponent(node)
  if not self:IsSceneData(node) then
    return false
  end
  return node.__type__ == SceneTreeDefine.DataType.Component.type
end

function SceneTreeInterface:CreatePrefabEditScene()
  if not UGCModeMgr or type(UGCModeMgr.CreatePrefabEditScene) ~= "function" then
    return
  end
  if not UGCModeMgr:IsUGCMode() or not UGCModeMgr:IsEditing() then
    return
  end
  UGCModeMgr:CreatePrefabEditScene()
  GetInst("SceneEditorCmdManager"):OnEnterPrefabEditScene()
  ClientGameMgr:getCurGame():GameSceneToggle(true)
  GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
  TriggerObjLibMgr:SetCreateMeshType(0)
end

function SceneTreeInterface:AttachToPrefabScene(objID)
  if type(objID) ~= "number" then
    return
  end
  if not UGCModeMgr or type(UGCModeMgr.AttachToPrefabScene) ~= "function" then
    return
  end
  if not UGCModeMgr:IsUGCMode() or not UGCModeMgr:IsEditing() then
    return
  end
  UGCModeMgr:AttachToPrefabScene(objID)
end

function SceneTreeInterface:DestoryPrefabEditScene()
  if not UGCModeMgr or type(UGCModeMgr.DestoryPrefabEditScene) ~= "function" then
    return
  end
  if not UGCModeMgr:IsUGCMode() or not UGCModeMgr:IsEditing() then
    return
  end
  ClientGameMgr:getCurGame():GameSceneToggle(false)
  UGCModeMgr:DestoryPrefabEditScene()
end

function SceneTreeInterface:GetResouceSidebarNodeVisible(nodeName)
  if not nodeName then
    return false
  end
  local sidebar = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if not sidebar then
    return false
  end
  return sidebar:GetNodeVisible(nodeName)
end

function SceneTreeInterface:GetComponentUIVisible()
  local names = {
    "paramFrame",
    "componentSelector",
    "componentSearch",
    "paramSelector"
  }
  for _, name in ipairs(names) do
    if self:GetResouceSidebarNodeVisible(name) then
      return true
    end
  end
  return false
end

function SceneTreeInterface:AttachProjectRootScene(node, index)
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
    local scene = proj:GetScene()
    node:SetParent(scene, index)
  else
    local root = proj:GetRoot()
    if root and root.uuid ~= node.uuid then
      node:SetParent(root, index)
    end
  end
end

function SceneTreeInterface:EnterBindState(nodes)
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  self._waitBindNodes = nodes
  if ClientGameMgr:getCurGame().EnterBindState then
    ClientGameMgr:getCurGame():EnterBindState()
  end
  SceneEditorShowCenterTip(GetS(300570), false, nil, false)
end

function SceneTreeInterface:LeaveBindState(success, clickSelf)
  if self._waitBindNodes then
    if ClientGameMgr:getCurGame().LeaveBindState then
      ClientGameMgr:getCurGame():LeaveBindState()
    end
    SceneEditorHideCenterTip()
    if success then
      SceneEditorShowCenterTip(GetS(307013), false, nil, true)
    else
      SceneEditorShowCenterTip(GetS(307014), false, nil, true)
    end
    self._waitBindNodes = nil
  end
end

function SceneTreeInterface:SetCurSelectNode(id, isMulti)
  local data = {
    menuType = SceneEditorUIDef.OBJTYPE.NODE,
    instanceid = id
  }
  GetInst("WorldObjDataManager"):SetCuritemSelectObj(data, true, isMulti)
end

function SceneTreeInterface:IsSceneTreeRootNode(node)
  if not node then
    return false
  end
  if not self:IsInSceneTreeMode() or not self._curSelectNode then
    return false
  end
  return node == self._curSelectNode
end

function SceneTreeInterface:GetSceneNodeValue(componentId, propertyId, arrayId, key)
  if type(componentId) ~= "string" or type(propertyId) ~= "string" then
    return nil
  end
  local objId = GetInst("ParamsManager"):GetObjId()
  return self:GetSceneNodeValueWithObjId(objId, componentId, propertyId, arrayId, key)
end

function SceneTreeInterface:GetSceneNodeValueWithObjId(objId, componentId, propertyId, arrayId, key)
  if not objId then
    return nil
  end
  local sceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  if not sceneProject then
    return nil
  end
  local sceneNode = sceneProject:GetNodeByInstanceId(objId)
  if not sceneNode then
    return nil
  end
  local component = sceneNode:GetComponentByName(componentId)
  if not component then
    return nil
  end
  local property = component:GetProperty(propertyId)
  if not property then
    return nil
  end
  if type(arrayId) == "number" then
    if not key then
      return nil
    end
    local item = property:GetItemByIndex(arrayId)
    if not item or type(item.value) ~= "table" then
      return nil
    end
    return item.value[key]
  else
    return property:GetValue()
  end
end

function SceneTreeInterface:SetBeforeEnterPrefabChooseActorID(actorID)
  _beforeEnterPrefabChooseActorId = actorID
end

function SceneTreeInterface:GetBeforeEnterPrefabChooseActorID()
  return _beforeEnterPrefabChooseActorId
end

function SceneTreeInterface:SetClickAddEnterPrefabScene(isClickAdd)
  _isClickAddEnterPrefabScene = isClickAdd
end

function SceneTreeInterface:IsClickAddEnterPrefabScene()
  return _isClickAddEnterPrefabScene
end

function SceneTreeInterface:IsOfficialPrefabClassify(secondClassify)
  if 111 <= secondClassify and secondClassify <= 118 then
    return true
  end
  return false
end

function SceneTreeInterface:SnapShotActors(actorId, path)
  if not (type(actorId) == "number" and type(path) == "string" and UgcAssetMgr) or not UgcAssetMgr.SnapShotActors then
    return
  end
  UgcAssetMgr:SnapShotActors(actorId, path)
end

function SceneTreeInterface:OpenPhysicsSwitch(callBack)
  local param = {
    rihtCallback = function()
      if game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerCollision]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerCollision].setValue then
        game_setting[GameBaseSettingUtils.RuleId.PlayerCollision]:setValue(true)
      end
      if game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType].setValue then
        game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]:setValue(true)
      end
      if type(callBack) == "function" then
        callBack()
      end
    end,
    leftCallback = function(data)
    end,
    width = 654,
    fontSize = 24,
    showText = GetS(300629)
  }
  GetInst("ComDiaLogMgr"):ShowDialog(param)
end

_G.SceneTreeInterface = GetInst("SceneTreeInterface")

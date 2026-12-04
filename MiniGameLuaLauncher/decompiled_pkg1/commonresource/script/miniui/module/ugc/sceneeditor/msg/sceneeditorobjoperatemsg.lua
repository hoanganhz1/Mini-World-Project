_G.NewInterfaceEditPlugin = false
local SceneEditorObjOperateMsg = ClassEx("SceneEditorObjOperateMsg")

function SceneEditorObjOperateMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorObjOperateMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorObjOperateMsg:IsEntityType(editType)
  if editType == "emptyNode" or editType == "comboNode" or editType == "multiNode" then
    return true
  end
  return false
end

function SceneEditorObjOperateMsg:GetSelectNodes()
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
      else
        local actor = CurWorld:getActorMgr():findActorByWID(id)
        if actor then
          local actorNode = Sandbox.SandboxNode.UGCToNode(actor)
          actorNode:Destroy()
        end
      end
    end
  end
  return listNodes
end

function SceneEditorObjOperateMsg:TryDeleteNode(listNodes, fromMenu)
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local nodesInfo = {}
  local filterNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(listNodes)
  for _, node in ipairs(filterNodes) do
    local id = node:GetInstanceId()
    if id then
      local nodecfg = GetInst("SceneProjectMgr"):SerializeObject(node)
      if nodecfg then
        local parent = node:GetParent()
        local data = {
          id = id,
          projectUuid = proj.uuid,
          nodecfg = nodecfg,
          parent = parent and parent:GetInstanceId(),
          index = node:GetSortInParent()
        }
        table.insert(nodesInfo, data)
      end
    end
  end
  if nodesInfo and 0 < #nodesInfo then
    table.sort(nodesInfo, function(a, b)
      return a.index < b.index
    end)
  end
  local curCmd = ClassList.SceneTreeCmdNodeDel.new({nodesInfo = nodesInfo})
  GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
  proj:DeleteNodes(listNodes)
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
  local card_id = fromMenu and "OBJECTLIST_CARD" or "OBJECT_BAR"
  GetInst("UGCCommon"):UGCStandReportEvent("5008", card_id, "Delete", "click", {
    standby2 = SceneEditorUIDef.OBJTYPE.NODE
  })
end

function SceneEditorObjOperateMsg:MsgHandlerList()
  local switch = {
    [SceneEditorUIDef.objectOperate.obj_operate_edit] = function(eventName, operateObjInfo)
      if not operateObjInfo or operateObjInfo.type == "none" or operateObjInfo.id == -1 then
        return
      end
      if operateObjInfo.type == "emptyNode" or operateObjInfo.type == "comboNode" then
        if operateObjInfo.isSelect then
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Reset_ComponentList_ShrinkData, {
            objId = operateObjInfo.objId,
            shrink = true
          })
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_scenenode_inspector_2, {
            objId = operateObjInfo.objId,
            needShrink = true
          })
        else
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_scenenode_inspector)
          GetInst("SceneTreeInterface"):OnEntityInspectorHide()
        end
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Edit", "click", {
          standby2 = SceneEditorUIDef.OBJTYPE.NODE
        })
        return
      end
      if operateObjInfo.type == "item" then
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Edit", "click", {
          standby2 = SceneEditorUIDef.OBJTYPE.ITEM
        })
      elseif operateObjInfo.type == "actor" then
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Edit", "click", {
          standby2 = SceneEditorUIDef.OBJTYPE.ACTOR_EGG
        })
      end
      GetInst("VisualCodeInterface"):SetOperateObjParam(operateObjInfo)
      if operateObjInfo.type == "object" then
        GetInst("SceneEditorUIDataCenter"):SetToolTypeBeforeEditorPrefab(GetInst("SceneEditorUIDataCenter"):GetGameType())
        GetInst("SceneEditorUIDataCenter"):SetShowResourceBagAfterEditorPrefab(not operateObjInfo.hideResourceBag)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_resource_pool)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, {gameType = 3, isKeyDown = true})
        local prefab = GetInst("SceneProjectMgr"):OpenPrefabByResourceId(operateObjInfo.id)
        if not prefab then
          return
        end
        GetInst("SceneTreeInterface"):CreatePrefabEditScene()
        prefab:CreateInstances()
        local root = prefab:GetRoot()
        if not root then
          return
        end
        local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
        local data = {
          uuid = root.uuid
        }
        msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
        local params = {
          mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
        }
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenetree_mode, params)
        GetInst("UGCCommon"):SendTeachingCourseMsg(21102)
        local dataParam = {
          uuid = root.uuid,
          instanceid = root.instanceid,
          menuType = 7,
          resourceName = root.name
        }
        GetInst("WorldObjDataManager"):SetCuritemSelectObj(dataParam, true, false)
        GetInst("UGCCommon"):UGCStandReportEvent("5004", "TEMPLATE_PAGE", "EditTemplate", "click", {
          standby2 = SceneEditorUIDef.OBJTYPE.NODE
        })
      elseif not operateObjInfo.uuid then
        local def = ModEditorMgr:GetModDef(operateObjInfo.type, operateObjInfo.id, 1)
        if def then
          GetInst("ModsLibDataManager"):LoadModsData(true, ModMgr:getMapDefaultModUUID())
          NewInterfaceEditPlugin = true
          ModEditorMgr:SetNeedRefresh(true)
          SetMyModsEditorType(operateObjInfo.type)
          if operateObjInfo.fromTrigger then
            SetSingleEditorFrame(operateObjInfo.type, def, false, true, "")
          else
            SetSingleEditorFrame(operateObjInfo.type, def, false, false, "")
          end
          ClientGameMgr:getCurGame():setOperateMode(UGCOPERATETYPE_EDIT)
        end
      else
        local def = ModEditorMgr:GetModDef(operateObjInfo.type, operateObjInfo.id, operateObjInfo.library)
        if def then
          if operateObjInfo.uuid == "" then
            operateObjInfo.uuid = operateObjInfo.library == 1 and ModMgr:getMapDefaultModUUID() or ModMgr:getUserDefaultModUUID()
          end
          if operateObjInfo.library == 1 then
            GetInst("ModsLibDataManager"):LoadModsData(operateObjInfo.library == 1, operateObjInfo.uuid)
          end
          local uuid = operateObjInfo.uuid
          if uuid == ModMgr:getMapDefaultModUUID() then
            uuid = ""
          end
          NewInterfaceEditPlugin = true
          ModEditorMgr:SetNeedRefresh(true)
          SetMyModsEditorType(operateObjInfo.type)
          if operateObjInfo.fromTrigger then
            SetSingleEditorFrame(operateObjInfo.type, def, false, true, uuid)
          else
            SetSingleEditorFrame(operateObjInfo.type, def, false, operateObjInfo.library ~= 1, uuid)
          end
          ClientGameMgr:getCurGame():setOperateMode(UGCOPERATETYPE_EDIT)
        elseif operateObjInfo.type == "modpkg" then
          local modData, modDesc
          if operateObjInfo.library == 2 then
            modData = ModMgr:findModFromLibrary(operateObjInfo.id)
            modDesc = ModMgr:getModDescByUUID(operateObjInfo.id)
          else
            modData = ModMgr:getMapModByUUID(operateObjInfo.id)
            modDesc = ModMgr:getMapModDescByUUID(operateObjInfo.id)
          end
          if modData and modDesc then
            if not modData:getEnableFlag() then
              ShowGameTips(GetS(33210), 3)
              return
            end
            ModEditorMgr:requestEditMod(modDesc, modData)
            local ownerType = 1
            if operateObjInfo.color == 3 then
              ownerType = PluginPackageType.LOCAL
            elseif operateObjInfo.color == 4 then
              ownerType = PluginPackageType.PURCHASE
            else
              ownerType = PluginPackageType.OFFICAL
            end
            local param = {
              pkgData = modData,
              enterType = 3,
              pkgDesc = modDesc,
              isTotal = operateObjInfo.library == 2,
              pkgOwnerType = ownerType,
              pkgState = operateObjInfo.status,
              IsBeyond = false,
              from = "PkgMgr"
            }
            SceneEditorUIInterface:OpenUI("ModsLibPkg", "miniui/miniworld/ugc_modsLib", "ModsLibPkgAutoGen", param)
          end
        elseif operateObjInfo.type == "customui" then
          if operateObjInfo.library == MAP_MODEL_CLASS + 1 then
            local param = {
              callBack = function()
                GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
                  libraryId = MAP_MODEL_CLASS + 1,
                  page = 2,
                  firstClassify = 5,
                  notfresh = true
                })
                GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
                  libraryId = RES_MODEL_CLASS + 1,
                  page = 2,
                  firstClassify = 5
                })
              end,
              uiid = operateObjInfo.id
            }
            UIEditorDef:ui_editor_open_ui_project(param)
          else
            ShowGameTips(GetS(101010))
          end
        end
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_copy] = function(eventName, param)
      ClientGameMgr:getCurGame():setOperateMode(UGCOPERATETYPE_COPY)
      local msgHandler = GetInst("SceneEditorMsgHandler")
      msgHandler:dispatcher(SceneEditorUIDef.common.Close_ColorInput_View)
      msgHandler:dispatcher(SceneEditorUIDef.common.Close_Selector_View)
      local listNodes = self:GetSelectNodes()
      local proj = GetInst("SceneProjectMgr"):GetCurProject()
      if proj and listNodes and 0 < #listNodes then
        listNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(listNodes)
        if listNodes and 0 < #listNodes then
          local FirstNode = listNodes[1]
          local isSceneTreeRootNode = GetInst("SceneTreeInterface"):IsSceneTreeRootNode(FirstNode)
          local ret, newNodes = proj:CopyNodes(listNodes)
          if ret and 0 < #newNodes then
            NotifyWorldObjCreate(2, 9)
            local nodesInfo = {}
            ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
            local filterNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(newNodes)
            for _, node in ipairs(filterNodes) do
              local id = node:GetInstanceId()
              if id then
                if isSceneTreeRootNode then
                  proj:MoveNodeTo(node, FirstNode, SceneTreeDefine.NodeMoveMode.AsChild)
                end
                ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, id, true)
                local nodecfg = GetInst("SceneProjectMgr"):SerializeObject(node)
                if nodecfg then
                  local parent = node:GetParent()
                  local data = {
                    id = id,
                    projectUuid = proj.uuid,
                    nodecfg = nodecfg,
                    parent = parent and parent:GetInstanceId(),
                    index = node:GetSortInParent()
                  }
                  table.insert(nodesInfo, data)
                end
              end
            end
            local curCmd = ClassList.SceneTreeCmdNodeAdd.new({nodesInfo = nodesInfo})
            GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
            GetInst("SceneProjectMgr"):SaveCurProject()
            local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
            msgHandler:dispatcher(SceneTreeDefine.common.create_node, {listNodes = filterNodes})
          end
        end
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_delete] = function(eventName, param)
      ClientGameMgr:getCurGame():setOperateMode(UGCOPERATETYPE_DELETE)
      local listNodes = self:GetSelectNodes()
      local proj = GetInst("SceneProjectMgr"):GetCurProject()
      if proj and listNodes and 0 < #listNodes then
        self:TryDeleteNode(listNodes, param.fromMenu)
      else
        local instanceid = param.objId
        if proj then
          local node = proj:GetNodeByInstanceId(instanceid) or proj:FindNodeByIndex(param.index)
          if node then
            local pos = node:GetLocalPosition()
            local x, y, z = CoordDivBlock(pos.x, pos.y, pos.z)
            local blockpos = WCoord()
            blockpos.x = x
            blockpos.y = y
            blockpos.z = z
            local pchunk = CurWorld:getChunk(blockpos)
            if not pchunk then
              CurWorld:syncLoadChunk(blockpos, 1)
              ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, instanceid)
              listNodes = self:GetSelectNodes()
              if listNodes and 0 < #listNodes then
                self:TryDeleteNode(listNodes, param.fromMenu)
              else
                listNodes = {}
                table.insert(listNodes, node)
                proj:DeleteNodes(listNodes)
              end
            else
              listNodes = {}
              table.insert(listNodes, node)
              proj:DeleteNodes(listNodes)
            end
          end
        end
      end
      GetInst("SceneProjectMgr"):SaveCurProject()
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_combo] = function(eventName, param)
      if param and self:IsEntityType(param.type) then
        local listNodes = self:GetSelectNodes()
        local proj = GetInst("SceneProjectMgr"):GetCurProject()
        if proj and listNodes and 0 < #listNodes then
          local emptyNode = proj:GroupNodes(listNodes)
          if emptyNode then
            NotifyWorldObjCreate(4, 9)
            local id = emptyNode:GetInstanceId()
            if id then
              ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, id)
              local children = {}
              for index, value in ipairs(listNodes) do
                local objid = value:GetInstanceId()
                if objid then
                  table.insert(children, objid)
                end
              end
              local parent = emptyNode:GetParent()
              local curCmd = ClassList.SceneTreeCmdNodeCombo.new({
                emptyNode = emptyNode,
                childNodes = children,
                parent = parent and parent:GetInstanceId(),
                index = emptyNode:GetSortInParent()
              })
              GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
            end
            GetInst("SceneProjectMgr"):SaveCurProject()
          end
        end
        local filterNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(listNodes)
        if filterNodes and 0 < #filterNodes then
          GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Comb", "click", {
            standby1 = #filterNodes
          })
        end
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_uncombo] = function(eventName, param)
      if param and self:IsEntityType(param.type) then
        local listNodes = self:GetSelectNodes()
        local proj = GetInst("SceneProjectMgr"):GetCurProject()
        if proj and listNodes and 0 < #listNodes then
          local emptyNode = listNodes[1]
          local components = emptyNode:GetComponents()
          local showTip = false
          for _, component in ipairs(components) do
            if component.name ~= "Transform" then
              showTip = true
              break
            end
          end
          
          local function ungroup(bRetainParent)
            local parent = emptyNode:GetParent()
            local parentid = parent and parent:GetInstanceId()
            local sortIndex = emptyNode:GetSortInParent()
            local childNodes = proj:UnGroupNode(listNodes, bRetainParent)
            if childNodes then
              ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
              NotifyWorldObjCreate(4, 9)
              if listNodes and listNodes[1] then
                local children = {}
                for index, value in ipairs(childNodes) do
                  local objid = value:GetInstanceId()
                  if objid then
                    table.insert(children, objid)
                    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, objid, true)
                  end
                end
                if bRetainParent then
                  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, emptyNode:GetInstanceId(), true)
                end
                local curCmd = ClassList.SceneTreeCmdNodeUnCombo.new({
                  emptyNode = emptyNode,
                  childNodes = children,
                  parent = parentid,
                  index = sortIndex,
                  bRetainParent = bRetainParent
                })
                GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
              end
              GetInst("SceneProjectMgr"):SaveCurProject()
            end
          end
          
          if showTip then
            ungroup(true)
          else
            ungroup(false)
          end
        end
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Uncomb", "click", {standby1 = 1})
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_bind] = function(eventName, param)
      if param and self:IsEntityType(param.type) then
        local listNodes = self:GetSelectNodes()
        local proj = GetInst("SceneProjectMgr"):GetCurProject()
        if proj and listNodes and 0 < #listNodes then
          GetInst("SceneTreeInterface"):EnterBindState(listNodes)
          local filterNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(listNodes)
          if filterNodes and 0 < #filterNodes then
            GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Bind", "click", {
              standby1 = #filterNodes
            })
          end
        end
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_unbind] = function(eventName, param)
      if param and self:IsEntityType(param.type) then
        local listNodes = self:GetSelectNodes()
        local proj = GetInst("SceneProjectMgr"):GetCurProject()
        if proj and listNodes and 0 < #listNodes then
          if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
            local scene = proj:GetScene()
            if scene then
              local childrenData = {}
              for index, value in ipairs(listNodes) do
                local data = {}
                data.child = value
                data.parent = value:GetParent()
                data.sortIndex = value:GetSortInParent()
                table.insert(childrenData, data)
                value:SetParent(scene)
              end
              local curCmd = ClassList.SceneTreeCmdNodeUnBind.new({sceneNode = scene, childrenData = childrenData})
              GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
              local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
              msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
              GetInst("SceneProjectMgr"):SaveCurProject()
            end
          else
            self:TryDeleteNode(listNodes)
          end
          local filterNodes = GetInst("SceneTreeInterface"):FilterSelectNodes(listNodes)
          if filterNodes and 0 < #filterNodes then
            GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Unbind", "click", {
              standby1 = #filterNodes
            })
          end
        end
      end
    end
  }
  return switch
end

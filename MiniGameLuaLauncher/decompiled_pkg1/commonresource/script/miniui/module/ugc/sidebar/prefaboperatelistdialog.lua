local PrefabOperateListDialog = ClassEx("PrefabOperateListDialog")

function PrefabOperateListDialog:Init(rootNode)
  self.rootNode = rootNode
  self:InitUI()
  self:InitData()
end

function PrefabOperateListDialog:InitUI()
  if tolua.type(self.rootNode) ~= "miniui.GComponent" then
    return
  end
  self.operateListNode = self.rootNode:getChild("prefabOperateList")
  if tolua.type(self.operateListNode) ~= "miniui.GButton" then
    return
  end
  local operateListComponent = self.operateListNode:getChild("templateOperateList")
  if tolua.type(operateListComponent) ~= "miniui.GList" then
    return
  end
  self.templateOperateList = operateListComponent
  self:RegisterEvents()
end

function PrefabOperateListDialog:InitData()
  self.operateListData = nil
  self.selectActorNode = nil
  self.saveToNewPrefabStr = GetS(300439)
  self.applyToInstanceStr = GetS(300440)
  self.revertToPrefabStr = GetS(300441)
  self.editPrefabStr = GetS(300442)
  self.applyToPrefabStr = GetS(300443)
  self.savePkgPrefabStr = "\229\143\166\229\173\152\228\184\186"
end

function PrefabOperateListDialog:Refresh()
end

function PrefabOperateListDialog:Start()
end

function PrefabOperateListDialog:OnRemove()
  self:UnRegisterEvents()
end

function PrefabOperateListDialog:OnShow()
end

function PrefabOperateListDialog:OnHide()
  self:SetOperateListVisible(false)
  local msgHandler = GetInst("SceneEditorMsgHandler")
  if msgHandler then
    msgHandler:dispatcher(SceneEditorUIDef.common.unselected_template_operate_btn)
  end
end

function PrefabOperateListDialog:RegisterEvents()
  self.operateListNodeClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.operateListNode, UIEventType_TouchEnd, function(obj, context)
    self:OnHide()
  end)
  self.templateOperateListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.templateOperateList, UIEventType_ClickItem, function(obj, context)
    self:ListItemClick(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.templateOperateList, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderCallback(comp, idx, obj)
  end)
end

function PrefabOperateListDialog:UnRegisterEvents()
  if self.operateListNodeClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.operateListNode, self.operateListNodeClick)
    self.operateListNodeClick = nil
  end
  if self.templateOperateListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.templateOperateList, self.templateOperateListClick)
    self.templateOperateListClick = nil
  end
end

function PrefabOperateListDialog:GetOperateListVisible()
  if not self.operateListNode or tolua.type(self.operateListNode) ~= "miniui.GButton" then
    return false
  end
  return self.operateListNode:isVisible()
end

function PrefabOperateListDialog:SetOperateListVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.operateListNode or tolua.type(self.operateListNode) ~= "miniui.GButton" then
    return
  end
  self.operateListNode:setVisible(visible)
  if visible then
    self:RefreshTemplateOperateList()
  end
end

function PrefabOperateListDialog:ChangeOperateListHeight(selectIndex)
  if not self.operateListNode or tolua.type(self.operateListNode) ~= "miniui.GButton" then
    return
  end
  if type(selectIndex) ~= "number" then
    return
  end
  local heightControl = self.operateListNode:getController("switch_list_height")
  if not heightControl then
    return
  end
  if selectIndex < 0 or 2 < selectIndex then
    return
  end
  heightControl:setSelectedIndex(selectIndex)
end

function PrefabOperateListDialog:RefreshTemplateOperateList()
  if tolua.type(self.templateOperateList) ~= "miniui.GList" then
    return
  end
  self.selectActorNode = self:GetSelectActorNode()
  if not self.selectActorNode then
    return
  end
  local listData = self:GetOperateListData(self.selectActorNode)
  if type(listData) ~= "table" or #listData == 0 then
    return
  end
  self.operateListData = listData
  if #listData == 1 then
    self:ChangeOperateListHeight(0)
  elseif #listData == 2 then
    self:ChangeOperateListHeight(1)
  else
    self:ChangeOperateListHeight(2)
  end
  self.templateOperateList:setVirtual()
  self.templateOperateList:setNumItems(#listData)
end

function PrefabOperateListDialog:ListItemRenderCallback(comp, idx, obj)
  if not obj or type(idx) ~= "number" then
    return
  end
  local listItem = tolua.cast(obj, "miniui.GComponent")
  if not listItem then
    return
  end
  local titleTxt = listItem:getChild("title")
  local iconLoader = listItem:getChild("icon")
  if not titleTxt or not iconLoader then
    return
  end
  if type(self.operateListData) ~= "table" or idx < 0 or idx >= #self.operateListData then
    return
  end
  local luaIdx = idx + 1
  local itemInfo = self.operateListData[luaIdx]
  if itemInfo.name then
    titleTxt:setText(itemInfo.name)
  end
  if itemInfo.icon and 0 < string.len(itemInfo.icon) then
    iconLoader:setIcon(itemInfo.icon)
  end
  if type(itemInfo.clickable) == "boolean" then
    if itemInfo.clickable then
      titleTxt:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    else
      titleTxt:setColor({
        r = 167,
        g = 167,
        b = 167
      })
    end
  end
end

function PrefabOperateListDialog:ListItemClick(obj, context)
  if not (context and context.getData) or type(self.operateListData) ~= "table" then
    return
  end
  local listItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not listItem then
    return
  end
  local viewIndex = self.templateOperateList:getChildIndex(listItem)
  if viewIndex < 0 or viewIndex >= self.templateOperateList:getNumItems() then
    return
  end
  local clickIndex = self.templateOperateList:childIndexToItemIndex(viewIndex)
  local luaIndex = clickIndex + 1
  if luaIndex > #self.operateListData then
    return
  end
  local itemInfo = self.operateListData[luaIndex]
  if type(itemInfo.clickable) ~= "boolean" or not itemInfo.clickable then
    return
  end
  local clickItemText = itemInfo.name
  if clickItemText == self.revertToPrefabStr then
    self:RevertToPrefab()
    local ParamsManagerInst = GetInst("ParamsManager")
    if ParamsManagerInst and type(ParamsManagerInst.GetObjId) == "function" then
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, ParamsManagerInst:GetObjId(), true)
    end
    SceneEditorShowCenterTip(self.revertToPrefabStr, false, nil, true)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "ResTemplate", "click", {standby1 = 0})
  elseif clickItemText == self.editPrefabStr then
    local sceneEditorInterface = GetInst("SceneTreeInterface")
    if not sceneEditorInterface or type(sceneEditorInterface.CreatePrefabEditScene) ~= "function" then
      return
    end
    if not self.selectActorNode or type(self.selectActorNode.uuid) ~= "string" then
      return
    end
    sceneEditorInterface:CreatePrefabEditScene()
    local rootNode = self:CreateNewPrefabInScene()
    if not rootNode or not rootNode.uuid then
      return
    end
    if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
      GetInst("SceneTreeInterface"):SetBeforeEnterPrefabChooseActorID({
        uuid = self.selectActorNode.uuid,
        intanceid = self.selectActorNode.instanceid
      })
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    local data = {
      uuid = rootNode.uuid
    }
    msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
    local params = {
      mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
    }
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenetree_mode, params)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(0, 0)
    SceneEditorShowCenterTip(self.editPrefabStr, false, nil, true)
    GetInst("UGCCommon"):SendTeachingCourseMsg(21102)
    local dataParam = {
      uuid = rootNode.uuid,
      instanceid = rootNode.instanceid,
      menuType = 7,
      resourceName = rootNode.name
    }
    GetInst("WorldObjDataManager"):SetCuritemSelectObj(dataParam, true, false)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "EditTemplate", "click", {
      standby2 = SceneEditorUIDef.OBJTYPE.NODE
    })
  elseif clickItemText == self.saveToNewPrefabStr then
    self:SaveNodeAsPrefab()
    SceneEditorShowCenterTip(GetS(300573), false, nil, true)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "AddTemplate", "click", {standby1 = 0})
  elseif clickItemText == self.savePkgPrefabStr then
    self:SaveNodeAsPrefab(true)
    SceneEditorShowCenterTip(self.savePkgPrefabStr, false, nil, true)
  elseif clickItemText == self.applyToPrefabStr then
    self:ApplyToPrefab()
    SceneEditorShowCenterTip(self.applyToPrefabStr, false, nil, true)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "ApplyTemplate", "click", {standby1 = 0})
  elseif clickItemText == self.applyToInstanceStr then
    self:ApplyToInstance()
    SceneEditorShowCenterTip(self.applyToInstanceStr, false, nil, true)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "ApplyObject", "click", {standby1 = 0})
  end
end

function PrefabOperateListDialog:CreateNewPrefabInScene()
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.OpenNodeReferPrefab) ~= "function" then
    return nil
  end
  local prefab = SceneProjectMgr:OpenNodeReferPrefab(self.selectActorNode)
  if not prefab or type(prefab.CreateInstances) ~= "function" then
    return nil
  end
  prefab:CreateInstances()
  if type(prefab.GetRoot) ~= "function" then
    return nil
  end
  local rootNode = prefab:GetRoot()
  if not rootNode then
    return nil
  end
  return rootNode
end

function PrefabOperateListDialog:GetSelectActorNode()
  local ParamsManagerInst = GetInst("ParamsManager")
  if not ParamsManagerInst then
    return nil
  end
  local objID = ParamsManagerInst:GetObjId()
  if not objID then
    return nil
  end
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.GetCurProject) ~= "function" then
    return nil
  end
  local SceneProject = SceneProjectMgr:GetCurProject()
  if not SceneProject or type(SceneProject.GetNodeByInstanceId) ~= "function" then
    return nil
  end
  local actorNode = SceneProject:GetNodeByInstanceId(objID)
  if not actorNode then
    return nil
  end
  return actorNode
end

function PrefabOperateListDialog:GetOperateListData(selectActorNode)
  if not selectActorNode then
    return nil
  end
  if not WorldMgr or type(WorldMgr.getPrefabSceneVisible) ~= "function" then
    return nil
  end
  local prefabSceneVisible = WorldMgr:getPrefabSceneVisible()
  local isScenePrefabRefer = selectActorNode:GetPrefabRefer()
  local hasPropertyChanged = selectActorNode:HasPropertyChanged()
  local listData
  if prefabSceneVisible then
    local applyToInstanceEnable = false
    if selectActorNode:IsPrefabRoot() then
      applyToInstanceEnable = true
    end
    hasPropertyChanged = applyToInstanceEnable and hasPropertyChanged or false
    listData = {
      {
        name = self.saveToNewPrefabStr,
        icon = "ui://ugc_resourcesidebar/params/image/icon_save",
        clickable = true
      },
      {
        name = self.applyToInstanceStr,
        icon = "ui://ugc_resourcesidebar/params/image/icon_apply",
        clickable = applyToInstanceEnable
      }
    }
  elseif isScenePrefabRefer then
    if hasPropertyChanged then
      listData = {
        {
          name = self.editPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_edit",
          clickable = true
        },
        {
          name = self.saveToNewPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_save",
          clickable = true
        },
        {
          name = self.revertToPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_revert",
          clickable = true
        },
        {
          name = self.applyToPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_apply",
          clickable = true
        }
      }
    else
      listData = {
        {
          name = self.editPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_edit",
          clickable = true
        },
        {
          name = self.saveToNewPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_save",
          clickable = true
        },
        {
          name = self.revertToPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_revert",
          clickable = true
        },
        {
          name = self.applyToPrefabStr,
          icon = "ui://ugc_resourcesidebar/params/image/icon_apply",
          clickable = true
        }
      }
    end
  else
    listData = {
      {
        name = self.saveToNewPrefabStr,
        icon = "ui://ugc_resourcesidebar/params/image/icon_save",
        clickable = true
      }
    }
  end
  local env_ = GetIWorldConfig():getGameData("game_env") or 0
  if env_ == 1 then
    table.insert(listData, {
      name = self.savePkgPrefabStr,
      icon = "ui://ugc_resourcesidebar/params/image/icon_save",
      clickable = true
    })
  end
  return listData
end

function PrefabOperateListDialog:SaveNodeAsPrefab(unzip)
  if not CurWorld or type(CurWorld.getOWID) ~= "function" then
    return
  end
  if not self.selectActorNode then
    return
  end
  local owID = CurWorld:getOWID()
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.SaveNodeToMapPrefabLib) ~= "function" then
    return
  end
  SceneProjectMgr:SaveNodeToMapPrefabLib(owID, self.selectActorNode, unzip)
  GetInst("ResourceLibDataManager"):SetReloadResourceDataState(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_SceneNode_Template_Update_Icon)
end

function PrefabOperateListDialog:RevertToPrefab()
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.ResetNodeReferFromPrefab) ~= "function" then
    return
  end
  if not self.selectActorNode then
    return
  end
  if type(self.selectActorNode.IsReferPrefabRoot) ~= "function" or not self.selectActorNode:IsReferPrefabRoot() then
    return
  end
  local revertNode = SceneProjectMgr:ResetNodeReferFromPrefab(self.selectActorNode)
  if not revertNode then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Revert_TreeNodeToPrefab, {
    objId = revertNode.instanceid
  })
  local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  if msgHandler and GetInst("SceneTreeInterface") and GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    local data = {
      uuid = revertNode.uuid
    }
    msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
  end
end

function PrefabOperateListDialog:ApplyToPrefab()
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.SyncNodeReferToPrefab) ~= "function" then
    return
  end
  if not self.selectActorNode then
    return
  end
  if type(self.selectActorNode.IsReferPrefabRoot) ~= "function" or not self.selectActorNode:IsReferPrefabRoot() then
    return
  end
  SceneProjectMgr:SyncNodeReferToPrefab(self.selectActorNode)
end

function PrefabOperateListDialog:ApplyToInstance()
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not SceneProjectMgr or type(SceneProjectMgr.GetCurProject) ~= "function" then
    return
  end
  local SceneProject = SceneProjectMgr:GetCurProject()
  if not SceneProject or type(SceneProject.SyncToAllReferNode) ~= "function" then
    return
  end
  SceneProject:SyncToAllReferNode()
end

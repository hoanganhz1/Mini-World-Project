local ObjectComponentList = ClassEx("ObjectComponentList")
local ParamsManager = GetInst("ParamsManager")
local paramLayer = _G.ParamTypeDef.paramLayer

function ObjectComponentList:Init(panel)
  self.root = panel
  self:InitData()
  self:InitUI(self.root)
end

function ObjectComponentList:InitData()
  self.layer1Components = {}
  self.layer2Components = {}
  self.layer2Data = {}
  self.componentShrink = {}
  if not self.prefabOperateListIns then
    self.prefabOperateListIns = ClassList.PrefabOperateListDialog.new(self.root:getParent())
    self.prefabOperateListIns:Init()
  end
end

function ObjectComponentList:Refresh()
  GetInst("UGCCommon"):HotFixMvcClass("ParamBase")
  GetInst("UGCCommon"):HotFixMvcClass("ComponentRoot")
  GetInst("UGCCommon"):HotFixMvcClass("ParamSwitch")
  GetInst("UGCCommon"):HotFixMvcClass("ParamValue")
  GetInst("UGCCommon"):HotFixMvcClass("ParamPosition")
  GetInst("UGCCommon"):HotFixMvcClass("ParamText")
  GetInst("UGCCommon"):HotFixMvcClass("ParamColor")
  GetInst("UGCCommon"):HotFixMvcClass("ParamsManager")
  GetInst("UGCCommon"):HotFixMvcClass("ParamJumpTolayer2")
  GetInst("UGCCommon"):HotFixMvcClass("ResourceSidebarComponentSelector")
  GetInst("UGCCommon"):HotFixMvcClass("ResourceSidebarComponentSearch")
  GetInst("UGCCommon"):HotFixMvcClass("ParamEnumDrapdown")
  GetInst("UGCCommon"):HotFixMvcClass("ParamCheckList")
  GetInst("UGCCommon"):HotFixMvcClass("ParamEnumList")
  GetInst("UGCCommon"):HotFixMvcClass("ParamEnumController")
  GetInst("UGCCommon"):HotFixMvcClass("ParamArea")
  GetInst("UGCCommon"):HotFixMvcClass("ParamBroadcast")
  GetInst("UGCCommon"):HotFixMvcClass("ParamActionArray")
  GetInst("UGCCommon"):HotFixMvcClass("ParamActionItem")
  GetInst("UGCCommon"):HotFixMvcClass("ParamButton")
  GetInst("UGCCommon"):HotFixMvcClass("ParamUIHelper")
  GetInst("UGCCommon"):HotFixMvcClass("VisualCodeScrollText")
  local data = ParamsManager:GenComponentListData(self.objId)
  self.layer1Data = data
  self:ShowLayer1()
  self.prefabOperateListIns:Refresh()
  if self.name and self.objId then
    local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
    if sceneNode then
      self.name:setText(sceneNode:GetName())
    end
    if GetInst("SceneProjectMgr"):GetNodeReferPrefab(sceneNode) then
      self:ChangeIndicatorStyle(1)
    else
      self:ChangeIndicatorStyle(0)
    end
  end
end

function ObjectComponentList:InitUI(panel)
  self.layer1 = panel:getChild("level1")
  self.layer2 = panel:getChild("level2")
  self.layer1Content = self.layer1:getChild("content")
  self.layer2Content = self.layer2:getChild("content")
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.layer1Content)
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.layer2Content)
  self.addComponentBtn = panel:getChildByPath("level1.add")
  self.layer2BackBtn = self.layer2:getChild("backBtn")
  self.layer2Title = self.layer2:getChild("list2Title")
  self.editorBtn = self.layer1:getChild("editorBtn")
  self.templateOperateBtn = self.layer1:getChild("templateOperateBtn")
  self.name = self.layer1:getChild("name")
  self.indicator = self.layer1:getChild("indicator")
  self.revoke = panel:getChildByPath("operation.button_revoke")
  self.recovery = panel:getChildByPath("operation.button_recovery")
  GetInst("UgcMsgHandler"):GetSceneTree():dispatcher(SceneTreeDefine.common.register_undo_redo_btn, {
    undoBtn = self.revoke,
    redoBtn = self.recovery
  })
  self.layer2BackBtn:addEventListener(UIEventType_Click, function()
    self:Layer2Back()
  end)
  self.editorBtn:addEventListener(UIEventType_Click, function()
    if self.name then
      self.name:setFocus(true)
    end
  end)
  if self.name then
    self.name:addEventListener(UIEventType_GainFocus, function()
      self.oldName = self.name:getText()
    end)
    self.name:addEventListener(UIEventType_LostFocus, function()
      local text = self.name:getText()
      text = string.gsub(text or "", "^%s*(.-)%s*$", "%1")
      if not text or text == "" then
        self.name:setText(self.oldName or "")
        return
      end
      local newText = GetInst("UGCCommon"):ClampString(text, 21, 3)
      newText = DefMgr:filterString(newText, false)
      self.name:setText(newText or "")
      local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
      local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
      if sceneNode then
        local oldName = sceneNode:GetName()
        sceneNode:SetName(newText)
        local curCmd = ClassList.SceneTreeCmdNodeRename.new({
          id = self.objId,
          uuid = sceneNode.uuid,
          newName = newText,
          oldName = oldName
        })
        GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
      end
    end)
  end
  self.maskBtn = panel:getChild("maskBtn")
  self:RegisterEvents()
end

function ObjectComponentList:Start()
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self.eventDataSceneTree = self:GetEventsBySceneTree()
  self._msgHandlerSceneTree = GetInst("UgcMsgHandler"):GetSceneTree()
  self._msgHandlerSceneTree:regByEventTab(self.eventDataSceneTree)
  self.gameBaseMsgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
  self.msgTab = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.NUMBER_INPUT_RES, param)
    end
  }
  self.gameBaseMsgHandle:regByEventTab(self.msgTab)
  self.prefabOperateListIns:Start()
  self:SetLayerVisable(paramLayer.one)
  self:SetTemplateOperateBtnVisible(true)
end

function ObjectComponentList:OnRemove()
  self._msgHandler:unregByEventTab(self.eventData)
  self.gameBaseMsgHandle:unregByEventTab(self.msgTab)
  self._msgHandlerSceneTree:unregByEventTab(self.eventDataSceneTree)
  self:UnRegisterEvents()
  if self.numberInput then
    self.numberInput:OnRemove()
  end
  self.prefabOperateListIns:OnRemove()
  GetInst("UGCSelectorInterface"):CloseSelecotor()
  self:ClearLayerNode(paramLayer.two)
  self:ClearLayerNode(paramLayer.one)
end

function ObjectComponentList:GetEvents()
  local events = {
    [SceneEditorUIDef.common.show_scenenode_inspector_2] = function(eventName, param)
      self:OnShow(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_inspector] = function(eventName, param)
      self:OnHide()
    end,
    [SceneEditorUIDef.common.Update_ObjectList_View] = function(eventName, param)
      self:OnUpdate(param)
    end,
    [SceneEditorUIDef.common.update_scenenode_inspector] = function(eventName, param)
      if param.objId ~= GetInst("ParamsManager"):GetObjId() then
        GetInst("SceneTreeInterface"):ExitEntityOperatePreview()
        self:ResetShrinkData(param.objId, true)
        self:OnUpdate(param)
      end
    end,
    [SceneEditorUIDef.common.regularity_scenenode_inspector_layer] = function(eventName, param)
      self:RegularityLayer(param)
    end,
    [SceneEditorUIDef.common.Open_NumberInput_View] = function(eventName, param)
      self:OpenNumberInputView(param)
    end,
    [SceneEditorUIDef.common.Close_NumberInput_View] = function(eventName, param)
      self:CloseNumberInputView(param)
    end,
    [SceneEditorUIDef.common.show_scenenode_params_layer2] = function(eventName, param)
      self:ShowLayer2(param)
    end,
    [SceneEditorUIDef.common.unselected_template_operate_btn] = function(eventName, param)
      if not self.templateOperateBtn then
        return
      end
      self.templateOperateBtn:setSelected(false)
    end,
    [SceneEditorUIDef.common.Open_ColorInput_View] = function(eventName, param)
      self:OpenColorInputView(param)
    end,
    [SceneEditorUIDef.common.Close_ColorInput_View] = function(eventName, param)
      self:CloseColorInputView(param)
    end,
    [SceneEditorUIDef.common.Open_Selector_View] = function(eventName, param)
      self:OpenSelectorView(param)
    end,
    [SceneEditorUIDef.common.Close_Selector_View] = function(eventName, param)
      self:CloseSelectorView()
    end,
    [SceneEditorUIDef.common.Revert_TreeNodeToPrefab] = function(eventName, param)
      if param and type(param.objId) == "number" then
        GetInst("ParamsManager"):SetObjId(param.objId)
      end
    end,
    [SceneEditorUIDef.common.Notify_SceneNode_Attribute_Change] = function(eventName, param)
      if not (param and param.objId and param.componentId) or not param.propertyId then
        return
      end
      local SceneProjectMgr = GetInst("SceneProjectMgr")
      if not SceneProjectMgr or type(SceneProjectMgr.GetCurProject) ~= "function" then
        return
      end
      local SceneProject = SceneProjectMgr:GetCurProject()
      if not SceneProject or type(SceneProject.GetNodeByInstanceId) ~= "function" then
        return
      end
      local sceneNode = SceneProject:GetNodeByInstanceId(param.objId)
      if not sceneNode then
        return
      end
      if param.property and param.property.x and param.property.y and param.property.z then
        if param.funcName == "SetPosition" then
          sceneNode:SetPosition(param.property.x, param.property.y, param.property.z)
        elseif param.funcName == "SetRotation" then
          sceneNode:SetRotation(param.property.x, param.property.y, param.property.z)
        elseif param.funcName == "SetScale" then
          sceneNode:SetScale(param.property.x, param.property.y, param.property.z)
        end
      end
      local objId = GetInst("ParamsManager"):GetObjId()
      if objId ~= param.objId then
        return
      end
      if not self.root:isVisible() then
        return
      end
      local luaNode = GetInst("ParamsManager"):GetParam(param.componentId, param.propertyId)
      if luaNode and luaNode.OnValueChanged and luaNode:GetObjId() == param.objId and param.property.x and param.property.y and param.property.z then
        luaNode:OnValueChanged(param.property)
      end
    end,
    [SceneEditorUIDef.common.Refresh_PropertyModifyIndicator] = function(eventName, param)
      self:SetModifyIndicatorVisible(param.itemRoot, param.indicatorVisible)
    end,
    [SceneEditorUIDef.common.enter_scenenode_params_layer2] = function(eventName, param)
      if type(param) ~= "table" or type(param.componentId) ~= "string" or type(param.propertyId) ~= "string" or not param.objId then
        return
      end
      local componentID = param.componentId
      local propertyID = param.propertyId
      local objID = param.objId
      if componentID == "Physics" and propertyID == "colliderShapeEnter" then
        local colliderShape = GetInst("SceneTreeInterface"):GetSceneNodeValue(param.componentId, "colliderShape")
        local coordVisible = colliderShape ~= 3
        GetInst("SceneTreeInterface"):CreateCollisionWireframe(objID, coordVisible)
      elseif componentID == "ActionGroup" and propertyID == "jump_jump2" then
        local luaNode = GetInst("ParamsManager"):GetParam(componentID, "center")
        if not luaNode or type(luaNode.value) ~= "table" then
          return
        end
        local centerPos = luaNode.value
        local coordPos = Rainbow.Vector3f(centerPos.x, centerPos.y, centerPos.z)
        GetInst("SceneTreeInterface"):ShowMoveOperateCoord(objID, coordPos)
      end
    end,
    [SceneEditorUIDef.common.Notify_Physics_Attribute_Change] = function(eventName, param)
      local luaNode = GetInst("ParamsManager"):GetParam(param.componentId, param.propertyId)
      if not luaNode or type(luaNode.GetObjId) ~= "function" then
        return
      end
      if luaNode:GetObjId() ~= param.objId then
        return
      end
      if type(luaNode.OnValueChanged) == "function" then
        luaNode:OnValueChanged(param.property)
      end
      if type(luaNode.SetComponentValue) == "function" then
        luaNode:SetComponentValue(param.property)
      end
    end,
    [SceneEditorUIDef.common.Notify_SceneNode_ArrayAttribute_Change] = function(eventName, param)
      if not (param and param.extraData and param.extraData.componentId and param.extraData.propertyId and param.extraData.objId) or param.key == nil and param.value == nil and param.list == nil then
        return
      end
      local extraData = param.extraData
      if not extraData.arrayIdx then
        return
      end
      local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
      local sceneNode = SceneProject:GetNodeByInstanceId(extraData.objId)
      if sceneNode then
        local component = sceneNode:GetComponentByName(extraData.componentId)
        if component then
          local property = component:GetProperty(extraData.propertyId)
          if property and extraData.arrayIdx then
            if param.list then
              for key, tb in pairs(param.list) do
                property:SetItemMemberValue(extraData.arrayIdx, tb.key, tb.value)
                local luaNode = GetInst("ParamsManager"):GetArrayParam(extraData.componentId, extraData.propertyId, extraData.arrayIdx, tb.key)
                if luaNode and luaNode.OnValueChanged then
                  luaNode:OnValueChanged(tb.value)
                end
              end
            else
              property:SetItemMemberValue(extraData.arrayIdx, param.key, param.value)
              local luaNode = GetInst("ParamsManager"):GetArrayParam(extraData.componentId, extraData.propertyId, extraData.arrayIdx, param.key)
              if luaNode and luaNode.OnValueChanged then
                luaNode:OnValueChanged(param.value)
              end
            end
          end
        end
      end
    end,
    [SceneEditorUIDef.common.Notify_Refresh_PropertyUI] = function(eventName, param)
      if not (param.componentId and param.propertyId and param.objId) or not param.propertyType then
        return
      end
      local luaNode = GetInst("ParamsManager"):GetPathPointParam(param.componentId, param.propertyId, param.arrayIdx, param.key, param.pointIdx, param.pointKey)
      if luaNode and luaNode.OnValueChanged then
        luaNode:OnValueChanged(param.value, param.extData)
        return
      end
      local luaNode = GetInst("ParamsManager"):GetArrayParam(param.componentId, param.propertyId, param.arrayIdx, param.key)
      if luaNode and luaNode.OnValueChanged then
        luaNode:OnValueChanged(param.value, param.extData)
        return
      end
      local luaNode = GetInst("ParamsManager"):GetParam(param.componentId, param.propertyId)
      if luaNode and luaNode.OnValueChanged then
        luaNode:OnValueChanged(param.value, param.extData)
        return
      end
    end,
    [SceneEditorUIDef.common.Notify_Action_Add] = function(eventName, param)
      if not (param.componentId and param.propertyId and param.objId) or not param.arrayIdx then
        return
      end
      local luaNode = GetInst("ParamsManager"):GetParam(param.componentId, param.propertyId)
      if luaNode and luaNode.OnAddItem then
        luaNode:OnAddItem(param)
      end
    end,
    [SceneEditorUIDef.common.Notify_Action_Remove] = function(eventName, param)
      if not (param.componentId and param.propertyId and param.objId) or not param.arrayIdx then
        return
      end
      local luaNode = GetInst("ParamsManager"):GetParam(param.componentId, param.propertyId)
      if luaNode and luaNode.OnRemoveItem then
        luaNode:OnRemoveItem(param)
      end
    end,
    [SceneEditorUIDef.common.Reset_ComponentList_ShrinkData] = function(eventName, param)
      if not param then
        return
      end
      self:ResetShrinkData(param.objId, param.shrink)
    end,
    [SceneEditorUIDef.common.Set_ComponentList_ShrikData] = function(eventName, param)
      if not param or not param.componentId then
        return
      end
      self:SetShrinData(param.componentId, param.shrink)
    end,
    [SceneEditorUIDef.common.Scroll_ComponentList_ToIndex] = function(eventName, param)
      local scrollPanel = self.layer1Content:getScrollPane()
      if scrollPanel then
        scrollPanel:scrollBottom(false)
      end
    end,
    [SceneEditorUIDef.common.Notify_Layer_2_Back] = function(eventName, param)
      self:Layer2Back()
    end,
    [SceneEditorUIDef.common.Notify_SceneNode_Template_Update_Icon] = function(eventName, param)
      self:RefreshIndicator()
    end
  }
  return events
end

function ObjectComponentList:GetEventsBySceneTree()
  local events = {
    [SceneTreeDefine.common.rename_node] = function(eventName, param)
      local objId = GetInst("ParamsManager"):GetObjId()
      local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
      local sceneNode = SceneProject:GetNodeByInstanceId(objId)
      if sceneNode then
        local name = sceneNode:GetName()
        self.name:setText(name)
      end
    end
  }
  return events
end

function ObjectComponentList:OnShow(param)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  self.root:setVisible(true)
  GetInst("ParamUIHelper"):SetObjectComponentListVisible(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.COMPONENT_LIST)
  if param and param.objId then
    self.objId = param.objId
    GetInst("ParamsManager"):SetObjId(self.objId)
    self:SetLayerVisable(paramLayer.one)
    self:Refresh()
    self:RefreshIndicator()
  end
  self.prefabOperateListIns:OnShow()
end

function ObjectComponentList:OnHide()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  self.root:setVisible(false)
  GetInst("ParamUIHelper"):SetObjectComponentListVisible(false)
  self:CloseNumberInputView()
  self.prefabOperateListIns:OnHide()
  self:CloseColorInputView()
  self:CloseSelectorView()
  GetInst("SceneTreeInterface"):ExitEntityOperatePreview()
end

function ObjectComponentList:OnUpdate(param)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  local updateProperty = false
  if param and param.objId then
    if param.objId ~= GetInst("ParamsManager"):GetObjId() then
      updateProperty = true
    end
    self.objId = param.objId
    GetInst("ParamsManager"):SetObjId(self.objId)
    self:RefreshIndicator()
  end
  if self.root:isVisible() then
    self:CloseNumberInputView()
    self:CloseSelectorView()
    self:CloseColorInputView()
    if updateProperty then
      self:ClearLayerNode(paramLayer.two)
      self:SetLayerVisable(paramLayer.one)
    end
    self:Refresh()
  end
end

function ObjectComponentList:ShowLayer1()
  self:ClearLayerNode(paramLayer.one)
  self:ClearLayerNode(paramLayer.two)
  local height = 0
  for i, componentConfig in ipairs(self.layer1Data) do
    local component = ParamsManager:CreateComponent({
      cfg = componentConfig,
      layerTy = paramLayer.one
    })
    component:AddTo(self.layer1Content)
    component:SetY(height)
    if self:IsShrink(componentConfig.componentId) then
      component:SwitchShrink(true)
    else
      component:SwitchShrink(false)
    end
    height = height + component:GetSize().height
    table.insert(self.layer1Components, component)
  end
  self:DeleteAddComponentBtn()
  self:AppendAddComponentBtn(height + 24)
end

function ObjectComponentList:AppendAddComponentBtn(height)
  local btn = UIPackage:createObject("ugc_resourcesidebar", "addComponent")
  btn:addEventListener(UIEventType_Click, function()
    self:OnAddComponent()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  end)
  self.layer1Content:addChild(btn)
  btn:setPosition(0, height)
  btn:setName("__addComponentBtn__")
end

function ObjectComponentList:DeleteAddComponentBtn()
  local children = self.layer1Content:getChildren()
  for _, child in ipairs(children) do
    if child:getName() == "__addComponentBtn__" then
      child:removeFromParent()
    end
  end
end

function ObjectComponentList:SetAddComponentBtnY(y)
  local children = self.layer1Content:getChildren()
  for _, child in ipairs(children) do
    if child:getName() == "__addComponentBtn__" then
      child:setY(y)
    end
  end
end

function ObjectComponentList:ShowLayer2(param)
  table.remove(self.layer2Data, #self.layer2Data)
  if param then
    table.insert(self.layer2Data, param)
  else
    if #self.layer2Data == 0 then
      self:SetLayerVisable(paramLayer.one)
      return
    end
    param = self.layer2Data[#self.layer2Data]
  end
  self:ClearLayerNode(paramLayer.two)
  local height = 0
  for i, componentConfig in ipairs(param.components) do
    local component = ParamsManager:CreateComponent({
      cfg = componentConfig,
      layerTy = paramLayer.two
    })
    component:AddTo(self.layer2Content)
    component:SetY(height)
    height = height + component:GetSize().height
    table.insert(self.layer2Components, component)
  end
  self:SetLayerVisable(paramLayer.two)
  self.layer2Title:setText(param.displayName or "noSet")
end

function ObjectComponentList:RegularityLayer(param)
  local layer = param.layer
  local components = layer == paramLayer.one and self.layer1Components or self.layer2Components
  local height = 0
  for i, childParam in ipairs(components) do
    if childParam:IsVisiable() then
      childParam:SetY(height)
      height = height + childParam:GetSize().height
    end
  end
  if layer == paramLayer.one then
    self:SetAddComponentBtnY(height + 24)
  end
end

function ObjectComponentList:Layer2Back()
  self:ClearLayerNode(paramLayer.two)
  local topData = self.layer2Data[#self.layer2Data]
  table.remove(self.layer2Data, #self.layer2Data)
  if #self.layer2Data > 0 then
    self:ShowLayer2()
    return
  end
  self:SetLayerVisable(paramLayer.one)
  self.layer2Data = {}
  ClientGameMgr:getCurGame():RefreshSelectObj()
  local data = GetInst("ParamUIHelper"):GetLayer2Data()
  if data then
    GetInst("SceneTreeInterface"):OpenSelectEffect()
    self._msgHandler:dispatcher(SceneEditorUIDef.common.Notify_JumpView_Close_Click, data)
    self:BackBtnClick(data)
    GetInst("ParamUIHelper"):ClearLayer2Data()
  end
  if topData then
    local callBack = topData.callBack
    if callBack then
      callBack()
    end
  end
end

function ObjectComponentList:BackBtnClick(data)
  if not data then
    return
  end
  local componentId = data.componentId
  local propertyId = data.propertyId
  local itemKey = data.itemKey
  local pointKey = data.pointKey
  if componentId == "ActionGroup" and propertyId == "actionArray" and itemKey == "paths" then
  else
    GetInst("SceneTreeInterface"):ExitEntityOperatePreview()
  end
end

function ObjectComponentList:SetLayerVisable(layerNumber)
  self.layer1:setVisible(layerNumber == paramLayer.one)
  self.layer2:setVisible(layerNumber == paramLayer.two)
end

function ObjectComponentList:ClearLayerNode(layerNumebr)
  local components = layerNumebr == paramLayer.one and self.layer1Components or self.layer2Components
  local num = #components
  for i = num, 1, -1 do
    local component = components[i]
    component:ReturnPool()
    table.remove(components, i)
  end
  if layerNumber == paramLayer.one then
    self:DeleteAddComponentBtn()
  end
end

function ObjectComponentList:RegisterEvents()
  self.addComponentBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.addComponentBtn, UIEventType_Click, function(obj, context)
    self:OnAddComponent()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
  end)
  self.maskBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.maskBtn, UIEventType_Click, function(obj, context)
    self:CloseNumberInputView()
    self:CloseColorInputView()
    self:CloseSelectorView()
  end)
  self.editorBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.editorBtn, UIEventType_Click, function(obj, context)
  end)
  self.templateOperateBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.templateOperateBtn, UIEventType_Click, function(obj, context)
    if self.templateOperateBtn:isSelected() then
      self.prefabOperateListIns:SetOperateListVisible(true)
    else
      self.prefabOperateListIns:SetOperateListVisible(false)
    end
  end)
end

function ObjectComponentList:UnRegisterEvents()
  if self.addComponentBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.addComponentBtn, self.addComponentBtnClick)
    self.addComponentBtnClick = nil
  end
  if self.maskBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.maskBtn, self.maskBtnClick)
    self.maskBtnClick = nil
  end
  if self.editorBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.editorBtn, self.editorBtnClick)
    self.editorBtnClick = nil
  end
  if self.templateOperateBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.templateOperateBtn, self.templateOperateBtnClick)
    self.templateOperateBtnClick = nil
  end
end

function ObjectComponentList:OnAddComponent()
  self._msgHandler:dispatcher(SceneEditorUIDef.common.hide_scenenode_inspector)
  self._msgHandler:dispatcher(SceneEditorUIDef.common.show_scenenode_selector, {
    objId = self.objId
  })
end

function ObjectComponentList:OpenNumberInputView(param)
  if not self.numberInput then
    self.numberInput = ClassList.SettingNumberInput.new({
      parent = self.root,
      mask = self.maskBtn
    })
  end
  if param.gpos then
    param.pos = param.gpos
  end
  self.numberInput:OnShow(param)
end

function ObjectComponentList:CloseNumberInputView()
  if self.numberInput then
    self.numberInput:OnHide()
    self._msgHandler:dispatcher(SceneEditorUIDef.common.OnHide_NumberInput_View)
  end
end

function ObjectComponentList:OpenColorInputView(param)
  if not GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    if not self.layer1 then
      return
    end
    local pos = self.layer1:localToGlobal({x = 0, y = 0})
    local color = param.color
    GetInst("MiniUIManager"):OpenUI("ColorBoardMain", "miniui/miniworld/ugc_colorboard", "ColorBoardAutoGen", {
      r = color.r,
      g = color.g,
      b = color.b,
      pos = pos,
      title = GetS(111911),
      FrameStrata = FS_MEDIUM,
      FrameLevel = 1,
      changeCallBack = param.onColorChangeCallback,
      endCallBack = param.onColorEndCallback
    })
  end
end

function ObjectComponentList:CloseColorInputView()
  if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
  end
  self._msgHandler:dispatcher(SceneEditorUIDef.common.OnHide_ColorInput_View)
end

function ObjectComponentList:OpenSelectorView(param)
  if not self.root then
    return
  end
  local pos = self.root:localToGlobal({x = 0, y = 0})
  local width = self.root:getViewWidth()
  local height = self.root:getViewHeight()
  pos.x = pos.x + width
  GetInst("UGCSelectorInterface"):ShowSelecotor({
    parentView = self.root,
    selectCfg = param.selectCfg,
    paramid = param.paramid,
    pos = pos,
    value = param.value,
    size = {width = width, height = height},
    hidePreview = true,
    onSelected = function(data)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.OnSelected_Selector_Item, data)
    end,
    onDeleted = function(data)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.OnDeleted_Selector_Item, data)
    end,
    onClosed = function(data)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.OnHide_Selector_View, data)
    end
  })
end

function ObjectComponentList:CloseSelectorView()
  GetInst("UGCSelectorInterface"):CloseSelecotor()
  self._msgHandler:dispatcher(SceneEditorUIDef.common.OnHide_Selector_View)
end

function ObjectComponentList:SetTemplateOperateBtnVisible(visible)
  if not self.layer1 then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  local switchControl = self.layer1:getController("btn_switch")
  if not switchControl then
    return
  end
  if visible then
    switchControl:setSelectedIndex(0)
  else
    switchControl:setSelectedIndex(1)
  end
end

function ObjectComponentList:ChangeIndicatorStyle(index)
  if not self.layer1 then
    return
  end
  if type(index) ~= "number" then
    return
  end
  if index < 0 or 2 < index then
    return
  end
  local indicatorControl = self.layer1:getController("changeIndicator")
  if not indicatorControl then
    return
  end
  indicatorControl:setSelectedIndex(index)
end

function ObjectComponentList:SetModifyIndicatorVisible(itemNode, visible)
  if tolua.type(itemNode) ~= "miniui.GComponent" or type(visible) ~= "boolean" then
    return
  end
  local indicatorNode = itemNode:getChild("modify_indicator_point")
  if not indicatorNode then
    return
  end
  local visibleControl = indicatorNode:getController("visible")
  if not visibleControl then
    return
  end
  if visible then
    visibleControl:setSelectedIndex(1)
  else
    visibleControl:setSelectedIndex(0)
  end
  indicatorNode:setVisible(visible)
end

function ObjectComponentList:ResetShrinkData(objId, shrink)
  self.componentShrink = {}
  local componentList = ParamsManager:GenComponentListData(objId)
  for _, component in ipairs(componentList or {}) do
    local componentId = component.componentId
    self.componentShrink[componentId] = shrink
  end
end

function ObjectComponentList:SetShrinData(componentId, shrink)
  if not componentId then
    return
  end
  self.componentShrink[componentId] = shrink
end

function ObjectComponentList:IsShrink(componentId)
  return self.componentShrink[componentId]
end

function ObjectComponentList:RefreshIndicator()
  local objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    if sceneNode:IsReferPrefabRoot() then
      self.indicator:setIcon("ui://ugc_resourcesidebar/ObjectIcon")
    else
      self.indicator:setIcon("ui://ugc_resourcesidebar/ObjectIconGray")
    end
  end
end

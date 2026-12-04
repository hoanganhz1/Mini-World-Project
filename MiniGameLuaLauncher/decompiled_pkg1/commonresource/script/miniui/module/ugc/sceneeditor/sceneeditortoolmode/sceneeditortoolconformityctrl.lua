local SceneEditorToolConformityCtrl = Class("SceneEditorToolConformityCtrl", ClassList.UIBaseCtrl)

function SceneEditorToolConformityCtrl:Create(param)
  return ClassList.SceneEditorToolConformityCtrl.new(param)
end

function SceneEditorToolConformityCtrl:Init(param)
  self.super:Init(param)
end

function SceneEditorToolConformityCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local colorTable = self.model:GetColorByConfig(1)
  self.view:UpdateOperateTyeBtnColor(self.view.widgets.fill, colorTable)
  self.view:UpdateOperateTyeBtnColor(self.view.widgets.indicator, colorTable)
  self.view:UpdateBubbleDialogVisible(0)
  self:UpdateOperateModeBtnColor(colorTable)
  self:UpdateModeBaseBgVisible()
  self.model:SetChooseType(0)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_tool_conformity_shrink_sidebar)
end

function SceneEditorToolConformityCtrl:Refresh()
  self.super:Refresh()
  self.view:AdaptView()
  self:SwitchToolModeByOperate(true)
  self:UpdateSidebarDelBtnVisible(false)
  self:UpdateShrinkWithSidebar()
  self.msgCallback = self:EventTab()
  if self.msgCallback then
    GetInst("SceneEditorMsgHandler"):regByEventTab(self.msgCallback)
  end
end

function SceneEditorToolConformityCtrl:UpdateSidebarDelBtnVisible(visible)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if not ctrl then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  if not ctrl.UpdateDeleteBtnVisible then
    return
  end
  ctrl:UpdateDeleteBtnVisible(visible)
end

function SceneEditorToolConformityCtrl:Reset()
  self.super:Reset()
  if self.msgCallback then
    GetInst("SceneEditorMsgHandler"):unregByEventTab(self.msgCallback)
  end
end

function SceneEditorToolConformityCtrl:EventTab()
  local callbackTab = {
    [SceneEditorUIDef.common.mainframe_shrink_toolbtns] = function(eventName, shrinkState)
      self:UpdateShrinkWithSidebar()
    end,
    [SceneEditorUIDef.common.mainframe_bgmask_click] = function(eventName)
      self:UpdateShrinkWithSidebar()
    end,
    [SceneEditorUIDef.common.SCREEN_SIZE_CHANGE] = function()
      self:UpdateAdaptView()
    end,
    [SceneEditorUIDef.common.sidebar_operation_pos_anim_end] = function()
      self:UpdateAdaptView()
    end,
    [SceneEditorUIDef.common.sidebar_resframe_gear_stop] = function()
      self:UpdateShrinkWithSidebar()
      self:UpdateAdaptView()
    end
  }
  return callbackTab
end

function SceneEditorToolConformityCtrl:UpdateShrinkWithSidebar()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if not ctrl then
    return
  end
  local selectedIndex = self:GetRadioControlSeletedIndex()
  if selectedIndex == 3 then
    return
  end
  local shrinkState = ctrl:GetSidebarShrinkState()
  if shrinkState == -1 then
    return
  end
  local index = 1
  if shrinkState then
    index = 0
  end
  self:ShrinkView(index)
end

function SceneEditorToolConformityCtrl:Remove()
  self.super:Reset()
end

function SceneEditorToolConformityCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorToolConformityCtrl:UpdateSurCancelBtnVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  self.view.widgets.brush_cancel:setVisible(visible)
  self.view.widgets.brush_sure:setVisible(visible)
end

function SceneEditorToolConformityCtrl:GetRadioControlSeletedIndex()
  local operateTypeContol = self.view.root:getController("radio")
  if not operateTypeContol then
    return -1
  end
  local selectedIndex = operateTypeContol:getSelectedIndex()
  return selectedIndex
end

function SceneEditorToolConformityCtrl:SetRadioControlSeletedIndex(index)
  if type(index) ~= "number" or index < 0 or 3 < index then
    return
  end
  local operateTypeContol = self.view.root:getController("radio")
  if not operateTypeContol then
    return -1
  end
  operateTypeContol:setSelectedIndex(index)
end

function SceneEditorToolConformityCtrl:GetOperateRadioControlSeletedIndex()
  local operateModeControl = self.view.root:getController("operate_radio")
  if not operateModeControl then
    return -1
  end
  local selectedIndex = operateModeControl:getSelectedIndex()
  return selectedIndex
end

function SceneEditorToolConformityCtrl:IsNeedSwitchToolMode(toolMode)
  local curToolType
  if UGCModeMgr then
    curToolType = UGCModeMgr:GetToolType()
  end
  if toolMode == curToolType then
    return false
  else
    return true
  end
end

function SceneEditorToolConformityCtrl:GetToolModeBySelect()
  local selectedIndex = self:GetRadioControlSeletedIndex()
  if selectedIndex == -1 then
    return
  end
  local modeSelectedIndex = self:GetOperateRadioControlSeletedIndex()
  if modeSelectedIndex == -1 then
    return
  end
  if selectedIndex == 3 then
    return UGCTOOLTYPE_TERRAINAREA
  elseif selectedIndex == 0 and modeSelectedIndex == 0 then
    return UGCTOOLTYPE_PLACEBLOCK
  elseif selectedIndex == 2 and modeSelectedIndex == 0 then
    return UGCTOOLTYPE_REPLACEBLOCK
  elseif selectedIndex == 1 and modeSelectedIndex == 0 then
    return UGCTOOLTYPE_REMOVEBLOCK
  else
    return UGCTOOLTYPE_TERRAINBRUSH
  end
end

function SceneEditorToolConformityCtrl:SwitchToolModeByOperate(isForce)
  local toolMode = self:GetToolModeBySelect()
  local forceSwitch = false
  if type(isForce) == "boolean" then
    forceSwitch = isForce
  end
  if self:IsNeedSwitchToolMode(toolMode) or forceSwitch then
    if toolMode == UGCTOOLTYPE_TERRAINAREA then
      self:UpdateTerrainAreaView()
    elseif toolMode == UGCTOOLTYPE_REMOVEBLOCK then
      self:UpdateBlockRemoveView()
    elseif toolMode == UGCTOOLTYPE_PLACEBLOCK then
      self:UpdateBlockPlaceView()
    elseif toolMode == UGCTOOLTYPE_REPLACEBLOCK then
      self:UpdateBlockRePlaceView()
    elseif toolMode == UGCTOOLTYPE_TERRAINBRUSH then
      self:UpdateTerrainBrushView()
    end
  end
  self.view:UpdateModeIndicatorVisible(toolMode ~= UGCTOOLTYPE_TERRAINAREA)
  self:UpdateBrushModeSidebarVisible()
  self:UpdateBrushOperateMode()
end

function SceneEditorToolConformityCtrl:UpdateTerrainAreaView()
  local newSelectId
  if self.model:IsSelectPackFcmItem() then
    self.model:SavePlaceId()
    newSelectId = 667
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {type = 3, selectId = newSelectId})
  self.view:AdaptView(true)
end

function SceneEditorToolConformityCtrl:UpdateBlockPlaceView()
  local itemid = CurMainPlayer:getCurToolID()
  local firstClassify, secondClassify
  local curToolType = UGCModeMgr:GetToolType()
  if curToolType == UGCTOOLTYPE_TERRAINBRUSH then
    itemid = self:GetSelectBlock()
    if itemid == 0 then
      itemid = self.model:GetDefaultItemId()
    end
  end
  if self.model:GetPlaceId() ~= nil then
    itemid = self.model:GetPlaceId()
    firstClassify = self.model:GetFirstClassify()
    secondClassify = self.model:GetSecondClassify()
    self.model:ResetPlaceId()
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {
    isNew = true,
    selectId = itemid,
    firstClassify = firstClassify,
    secondClassify = secondClassify,
    type = 1,
    delBtnVisible = false,
    isFilterItem = false
  })
  local oldScheduleKey = self.model:GetPlaceBtnClickScheduleKey()
  if oldScheduleKey ~= nil then
    GetInst("MiniUIScheduler"):unreg(oldScheduleKey)
    self.model:SetPlaceBtnClickScheduleKey(nil)
  end
  local scheduleKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.view:AdaptView(false)
  end, 0, 0, 0.01, false)
  self.model:SetPlaceBtnClickScheduleKey(scheduleKey)
end

function SceneEditorToolConformityCtrl:UpdateBlockRePlaceView()
  if self.model:IsSelectPackFcmItem() then
    self.model:SavePlaceId()
  end
  local itemid
  local curToolType = UGCModeMgr:GetToolType()
  if curToolType == UGCTOOLTYPE_TERRAINBRUSH then
    itemid = self:GetSelectBlock()
    if itemid == 0 then
      itemid = self.model:GetDefaultItemId()
    end
  else
    itemid = CurMainPlayer:getCurToolID()
    local firstClassify = self:GetSidebarFirstClassify()
    if firstClassify and (firstClassify.classifyID == 2 or firstClassify.classifyID == 3) then
      itemid = self.model:GetDefaultItemId()
    end
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {
    isNew = true,
    selectId = itemid,
    type = 1,
    delBtnVisible = false,
    isReplace = true,
    isFilterItem = true
  })
  self.view:AdaptView(false)
end

function SceneEditorToolConformityCtrl:UpdateBlockRemoveView()
  local newSelectId
  if self.model:IsSelectPackFcmItem() then
    self.model:SavePlaceId()
    newSelectId = 667
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {type = 4, selectId = newSelectId})
  GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_REMOVEBLOCK)
  GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
  local oldScheduleKey = self.model:GetDelBtnClickScheduleKey()
  if oldScheduleKey ~= nil then
    GetInst("MiniUIScheduler"):unreg(oldScheduleKey)
    self.model:SetDelBtnClickScheduleKey(nil)
  end
  local scheduleKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.view:AdaptView(true)
  end, 0, 0, 0.01, false)
  self.model:SetDelBtnClickScheduleKey(scheduleKey)
end

function SceneEditorToolConformityCtrl:UpdateTerrainBrushView()
  if self.model:IsSelectPackFcmItem() then
    self.model:SavePlaceId()
  end
  GetInst("UGCToolInterface"):SelectToolType(UGCTOOLTYPE_TERRAINBRUSH)
  GetInst("UGCCommon"):SendTeachingCourseMsg(21003)
end

function SceneEditorToolConformityCtrl:UpdateBrushModeSidebarVisible()
  local curToolType = UGCModeMgr:GetToolType()
  if curToolType ~= UGCTOOLTYPE_TERRAINBRUSH then
    return
  end
  local selectedIndex = self:GetRadioControlSeletedIndex()
  if selectedIndex == -1 then
    return
  end
  local operateSelectedIndex = self:GetOperateRadioControlSeletedIndex()
  if operateSelectedIndex == -1 then
    return
  end
  local filterItemEnable = false
  local changeSelectId
  if self.model:IsSelectPackFcmItem() then
    changeSelectId = 667
  end
  if selectedIndex == 1 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {type = 4, selectId = changeSelectId})
    self.view:AdaptView(true)
  elseif selectedIndex ~= 2 and operateSelectedIndex == 3 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {type = 4, selectId = changeSelectId})
    self.view:AdaptView(true)
  else
    if selectedIndex == 2 then
      filterItemEnable = true
    end
    local itemid
    if curToolType == UGCTOOLTYPE_PLACEBLOCK then
      itemid = CurMainPlayer:getCurToolID()
      local firstClassify = self:GetSidebarFirstClassify()
      if firstClassify and (firstClassify.classifyID == 2 or firstClassify.classifyID == 3) then
        itemid = self.model:GetDefaultItemId()
      end
    elseif curToolType == UGCTOOLTYPE_REPLACEBLOCK then
      itemid = CurMainPlayer:getCurToolID()
    else
      itemid = self:GetSelectBlock()
      if itemid == 0 then
        itemid = self.model:GetDefaultItemId()
      end
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_typeid, {
      type = 2,
      isNew = true,
      selectId = itemid,
      delBtnVisible = false,
      isFilterItem = filterItemEnable,
      callback = function(blockId)
        self:SetSelectBlock(blockId)
      end
    })
    self.view:AdaptView(false)
  end
end

function SceneEditorToolConformityCtrl:ShrinkView(specifiedIndex)
  local shrinkContol = self.view.root:getController("shrink")
  if not shrinkContol then
    return
  end
  self.view:UpdateBubbleDialogVisible(0)
  if type(specifiedIndex) == "number" and (specifiedIndex == 0 or specifiedIndex == 1) then
    shrinkContol:setSelectedIndex(specifiedIndex)
    return
  end
  local selectedIndex = shrinkContol:getSelectedIndex()
  if selectedIndex == 0 then
    shrinkContol:setSelectedIndex(1)
  else
    shrinkContol:setSelectedIndex(0)
  end
end

function SceneEditorToolConformityCtrl:UpdateLineBubbleState()
  local lineSelectedIndex = self.model:GetLineSelectedIndex()
  local controller = self.view.widgets.type_line:getController("radio")
  if not controller then
    return
  end
  controller:setSelectedIndex(lineSelectedIndex)
end

function SceneEditorToolConformityCtrl:UpdateCircleBubbleState()
  local circleSelectedIndex = self.model:GetCircleSelectedIndex()
  local controller = self.view.widgets.type_circle:getController("radio")
  if not controller then
    return
  end
  controller:setSelectedIndex(circleSelectedIndex)
end

function SceneEditorToolConformityCtrl:UpdateExtendBubbleState()
  local extendSelectedIndex = self.model:GetExtendSelectedIndex()
  local controller = self.view.widgets.type_extend:getController("radio")
  if not controller then
    return
  end
  controller:setSelectedIndex(extendSelectedIndex)
end

function SceneEditorToolConformityCtrl:UpdateOperateModeBubbleVisible(index)
  if type(index) ~= "number" and (index < 0 or 3 < index) then
    return
  end
  if self.model:GetOperateModeSelectedIndex() ~= index then
    self.view:UpdateBubbleDialogVisible(0)
  else
    self.view:UpdateBubbleDialogVisible(index)
  end
  self.model:SetOperateModeSelectedIndex(index)
end

function SceneEditorToolConformityCtrl:UpdateOperateTypeView(index)
  local colorTable = self.model:GetColorByConfig(index)
  if not colorTable then
    return
  end
  local blendColorNode
  if index == 1 then
    blendColorNode = self.view.widgets.fill
  elseif index == 2 then
    blendColorNode = self.view.widgets.delete
  elseif index == 3 then
    blendColorNode = self.view.widgets.replace
  elseif index == 4 then
    blendColorNode = self.view.widgets.area
  end
  if blendColorNode then
    self.view:UpdateOperateTyeBtnColor(blendColorNode, colorTable)
  end
  self.view:UpdateOperateTyeBtnColor(self.view.widgets.indicator, colorTable)
  self:UpdateOperateModeBtnColor(colorTable)
  self:UpdateModeBaseBgVisible()
  self.view:UpdateBubbleDialogVisible(0)
  self:SwitchToolModeByOperate()
end

function SceneEditorToolConformityCtrl:UpdateOperateModeView(index)
  self:UpdateOperateModeBtnColorByConfig()
  self:UpdateModeBaseBgVisible()
  local isChangeMode = false
  if self.model:GetOperateModeSelectedIndex() ~= index then
    isChangeMode = true
  end
  if type(index) == "number" and 0 <= index and index <= 3 then
    self:UpdateOperateModeBubbleVisible(index)
  end
  if isChangeMode then
    self:SwitchToolModeByOperate()
  end
end

function SceneEditorToolConformityCtrl:UpdateOperateModeBtnColorByConfig()
  local selectedIndex = self:GetRadioControlSeletedIndex()
  if selectedIndex == -1 then
    return
  end
  selectedIndex = selectedIndex + 1
  local colorTable = self.model:GetColorByConfig(selectedIndex)
  self:UpdateOperateModeBtnColor(colorTable)
end

function SceneEditorToolConformityCtrl:UpdateOperateModeBtnColor(colorTable)
  if type(colorTable) ~= "table" or type(colorTable.r) ~= "number" or type(colorTable.g) ~= "number" or type(colorTable.b) ~= "number" then
    return
  end
  local typeSelectedIndex = self:GetRadioControlSeletedIndex()
  if typeSelectedIndex == -1 then
    return
  end
  local modeSelectedIndex = self:GetOperateRadioControlSeletedIndex()
  if modeSelectedIndex == -1 then
    return
  end
  local blendColorSelectedIndex = modeSelectedIndex
  if typeSelectedIndex == 3 then
    blendColorSelectedIndex = 0
  end
  if typeSelectedIndex ~= 3 then
    self.view:UpdateOperateModeLineBtnIcon(self.model:GetLineSelectedIndex())
    self.view:UpdateOperateModeCircleBtnIcon(self.model:GetCircleSelectedIndex())
    self.view:UpdateOperateModeExtendBtnIcon(self.model:GetExtendSelectedIndex())
  end
  self.view:UpdateOperateModeBtnColor(colorTable, blendColorSelectedIndex)
end

function SceneEditorToolConformityCtrl:UpdateModeBaseBgVisible()
  local typeSelectedIndex = self:GetRadioControlSeletedIndex()
  if typeSelectedIndex == -1 then
    return
  end
  local modeSelectedIndex = self:GetOperateRadioControlSeletedIndex()
  if modeSelectedIndex == -1 then
    return
  end
  local bubbleSelectedIndex = -1
  if modeSelectedIndex == 0 then
    bubbleSelectedIndex = 0
  elseif modeSelectedIndex == 1 then
    bubbleSelectedIndex = self.model:GetLineSelectedIndex()
  elseif modeSelectedIndex == 2 then
    bubbleSelectedIndex = self.model:GetCircleSelectedIndex()
  elseif modeSelectedIndex == 3 then
    bubbleSelectedIndex = self.model:GetExtendSelectedIndex()
  end
  self.view:UpdateModeBaseBgVisible(typeSelectedIndex, modeSelectedIndex, bubbleSelectedIndex)
end

function SceneEditorToolConformityCtrl:UpdateBrushOperateMode()
  if not UGCModeMgr then
    return
  end
  if UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_TERRAINBRUSH then
    return
  end
  local handleType = self:GetRadioControlSeletedIndex()
  if handleType == -1 then
    return
  end
  local operateRadioSelectedIndex = self:GetOperateRadioControlSeletedIndex()
  if operateRadioSelectedIndex < 1 or 3 < operateRadioSelectedIndex then
    return
  end
  local id = -1
  local isSolid = false
  local trapezoidId, extendId
  if operateRadioSelectedIndex == 1 then
    if self.model:GetLineSelectedIndex() == 0 then
      id = 4
    else
      id = 6
    end
  elseif operateRadioSelectedIndex == 2 then
    local circleSelectedIndex = self.model:GetCircleSelectedIndex()
    if circleSelectedIndex == 0 then
      id = 1
      isSolid = false
    elseif circleSelectedIndex == 1 then
      id = 1
      isSolid = true
    elseif circleSelectedIndex == 2 then
      id = 3
      isSolid = false
    elseif circleSelectedIndex == 3 then
      id = 3
      isSolid = true
    elseif circleSelectedIndex == 4 then
      id = 2
      isSolid = false
    elseif circleSelectedIndex == 5 then
      id = 2
      isSolid = true
    elseif circleSelectedIndex == 6 then
      id = 7
      isSolid = false
      trapezoidId = 1
    elseif circleSelectedIndex == 7 then
      id = 7
      isSolid = false
      trapezoidId = 2
    elseif circleSelectedIndex == 8 then
      id = 7
      isSolid = false
      trapezoidId = 3
    end
  elseif operateRadioSelectedIndex == 3 then
    if self.model:GetExtendSelectedIndex() == 0 then
      id = 5
      isSolid = false
      extendId = 1
    else
      id = 5
      isSolid = false
      extendId = 2
    end
  end
  if id == -1 then
    return
  end
  self.model:SetBrushEditParam(id, isSolid, handleType + 1, trapezoidId, extendId)
end

function SceneEditorToolConformityCtrl:GetReportStandbyStr()
  local typeIndex = self:GetRadioControlSeletedIndex()
  if typeIndex == -1 then
    return "A1"
  end
  local modeIndex = self:GetOperateRadioControlSeletedIndex()
  if modeIndex == -1 then
    return "A1"
  end
  if typeIndex == 0 and modeIndex == 0 or typeIndex == 1 and modeIndex == 0 or typeIndex == 2 and modeIndex == 0 or typeIndex == 3 then
    return "A1"
  end
  if modeIndex == 1 then
    if self.model:GetLineSelectedIndex() == 0 then
      return "B1"
    else
      return "B2"
    end
  elseif modeIndex == 2 then
    local circleSelectedIndex = self.model:GetCircleSelectedIndex()
    if circleSelectedIndex == 0 then
      return "C1"
    elseif circleSelectedIndex == 1 then
      return "C2"
    elseif circleSelectedIndex == 2 then
      return "C3"
    elseif circleSelectedIndex == 3 then
      return "C4"
    elseif circleSelectedIndex == 4 then
      return "C5"
    elseif circleSelectedIndex == 5 then
      return "C6"
    elseif circleSelectedIndex == 6 then
      return "C7"
    elseif circleSelectedIndex == 7 then
      return "C8"
    elseif circleSelectedIndex == 8 then
      return "C9"
    end
  elseif modeIndex == 3 then
    if self.model:GetExtendSelectedIndex() == 0 then
      return "D1"
    else
      return "D2"
    end
  end
  return "A1"
end

function SceneEditorToolConformityCtrl:UpdateAdaptView()
  local isCenter = false
  local typeIndex = self:GetRadioControlSeletedIndex()
  local modeIndex = self:GetOperateRadioControlSeletedIndex()
  if typeIndex == 0 and modeIndex == 3 then
    isCenter = true
  elseif typeIndex == 1 or typeIndex == 3 then
    isCenter = true
  end
  self.view:AdaptView(isCenter)
end

function SceneEditorToolConformityCtrl:BgClick(obj, context)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:FillClick(obj, context)
  self:UpdateOperateTypeView(1)
  if self.model:GetChooseType() == 3 then
    self:UpdateShrinkWithSidebar()
  end
  self.model:SetChooseType(0)
  SceneEditorShowCenterTip(GetS(300403), false, nil, true)
  if context then
    context:preventDefault()
    context:stopPropagation()
  end
  GetInst("UGCCommon"):SendTeachingCourseMsg(21005)
end

function SceneEditorToolConformityCtrl:DeleteClick(obj, context)
  self:UpdateOperateTypeView(2)
  self.model:SetChooseType(1)
  SceneEditorShowCenterTip(GetS(300404), false, nil, true)
  if context then
    context:preventDefault()
    context:stopPropagation()
  end
  GetInst("UGCCommon"):SendTeachingCourseMsg(21006)
  local standbyStr = self:GetReportStandbyStr()
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "DeleteTool", "click", {standby2 = standbyStr})
end

function SceneEditorToolConformityCtrl:ReplaceClick(obj, context)
  self:UpdateOperateTypeView(3)
  if self.model:GetChooseType() == 3 then
    self:UpdateShrinkWithSidebar()
  end
  self.model:SetChooseType(2)
  SceneEditorShowCenterTip(GetS(300405), false, nil, true)
  if context then
    context:preventDefault()
    context:stopPropagation()
  end
  GetInst("UGCCommon"):SendTeachingCourseMsg(21007)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_BAR", "ReplaceTool", "click", {standby2 = standbyStr})
end

function SceneEditorToolConformityCtrl:AreaClick(obj, context)
  self:UpdateOperateTypeView(4)
  self.model:SetChooseType(3)
  SceneEditorShowCenterTip(GetS(300406), false, nil, true)
  if context then
    context:preventDefault()
    context:stopPropagation()
  end
  GetInst("UGCCommon"):SendTeachingCourseMsg(21004)
end

function SceneEditorToolConformityCtrl:IndicatorClick(obj, context)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:ShrinkClick(obj, context)
  local typeIndex = self:GetRadioControlSeletedIndex()
  local modeIndex = self:GetOperateRadioControlSeletedIndex()
  if typeIndex == 0 and modeIndex == 3 or typeIndex == 1 or typeIndex == 3 then
    self:ShrinkView()
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_tool_conformity_shrink_sidebar)
  end
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:RectClick(obj, context)
  self:UpdateOperateModeView(0)
  SceneEditorShowCenterTip(GetS(300407), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:LineClick(obj, context)
  if self.model:GetOperateModeSelectedIndex() ~= 1 then
    if self.model:GetLineSelectedIndex() == 0 then
      SceneEditorShowCenterTip(GetS(300408), false, nil, true)
    else
      SceneEditorShowCenterTip(GetS(300409), false, nil, true)
    end
  end
  self:UpdateOperateModeView(1)
  self:UpdateBrushOperateMode()
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:CircleClick(obj, context)
  if self.model:GetOperateModeSelectedIndex() ~= 2 then
    local circleSelectedIndex = self.model:GetCircleSelectedIndex()
    if circleSelectedIndex == 0 then
      SceneEditorShowCenterTip(GetS(300412), false, nil, true)
    elseif circleSelectedIndex == 1 then
      SceneEditorShowCenterTip(GetS(300413), false, nil, true)
    elseif circleSelectedIndex == 2 then
      SceneEditorShowCenterTip(GetS(300410), false, nil, true)
    elseif circleSelectedIndex == 3 then
      SceneEditorShowCenterTip(GetS(300411), false, nil, true)
    elseif circleSelectedIndex == 4 then
      SceneEditorShowCenterTip(GetS(300414), false, nil, true)
    elseif circleSelectedIndex == 5 then
      SceneEditorShowCenterTip(GetS(300415), false, nil, true)
    elseif circleSelectedIndex == 6 then
      SceneEditorShowCenterTip(GetS(300416), false, nil, true)
    elseif circleSelectedIndex == 7 then
      SceneEditorShowCenterTip(GetS(300417), false, nil, true)
    elseif circleSelectedIndex == 8 then
      SceneEditorShowCenterTip(GetS(300418), false, nil, true)
    end
  end
  self:UpdateOperateModeView(2)
  self:UpdateBrushOperateMode()
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:ExtendClick(obj, context)
  if self.model:GetOperateModeSelectedIndex() ~= 3 then
    if self.model:GetExtendSelectedIndex() == 0 then
      SceneEditorShowCenterTip(GetS(300419), false, nil, true)
    else
      SceneEditorShowCenterTip(GetS(300420), false, nil, true)
    end
  end
  self:UpdateOperateModeView(3)
  self:UpdateBrushOperateMode()
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:CurveClick(obj, context)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.TOOLPOINT)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetLineSelectedIndex(0)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeLineBtnIcon(0)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300408), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:LinearClick(obj, context)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.TOOLPOINT)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetLineSelectedIndex(1)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeLineBtnIcon(1)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300409), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Rect_solidClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(0)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(0)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300412), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Rect_hollowClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(1)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(1)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300413), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Circle_solidClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(2)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(2)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300410), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Circle_hollowClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(3)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(3)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300411), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Cylinder_solidClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(4)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(4)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300414), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Cylinder_hollowClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(5)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(5)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300415), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Trapezoid_xClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(6)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(6)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300416), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Trapezoid_yClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(7)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(7)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300417), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:Trapezoid_zClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetCircleSelectedIndex(8)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeCircleBtnIcon(8)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300418), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:ColorClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetExtendSelectedIndex(0)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeExtendBtnIcon(0)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300419), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:GeometryClick(obj, context)
  self.view:UpdateBubbleDialogVisible(0)
  self.model:SetExtendSelectedIndex(1)
  self:UpdateBrushOperateMode()
  self.view:UpdateOperateModeExtendBtnIcon(1)
  self:UpdateModeBaseBgVisible()
  self:UpdateOperateModeBtnColorByConfig()
  SceneEditorShowCenterTip(GetS(300420), false, nil, true)
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:BrushCancel(obj, context)
  if MapEditBrushMgr and MapEditBrushMgr.ClearShapePreview then
    MapEditBrushMgr:ClearShapePreview()
  end
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:BrushSure(obj, context)
  if MapEditBrushMgr and MapEditBrushMgr.PlaceShapeBlock then
    MapEditBrushMgr:PlaceShapeBlock()
  end
  self:BrushOperateUnSupportTip()
  context:preventDefault()
  context:stopPropagation()
end

function SceneEditorToolConformityCtrl:BrushShapeOperateDone(shapeType)
  if type(shapeType) ~= "number" then
    return
  end
  if shapeType == 6 or shapeType == 4 then
    self:BrushOperateUnSupportTip()
  end
end

function SceneEditorToolConformityCtrl:BrushOperateUnSupportTip()
  local curToolId = CurMainPlayer:getCurToolID()
  local itemDef = DefMgr:getItemDef(curToolId)
  local isBrush = self:GetToolModeBySelect() == UGCTOOLTYPE_TERRAINBRUSH
  local isDeleteMode = self:GetRadioControlSeletedIndex() == 1
  if isBrush and isDeleteMode then
    return
  end
  local isActorEgg = false
  local isDropItem = false
  local firstClassify = self:GetSidebarFirstClassify()
  if not firstClassify then
    return
  end
  if firstClassify.classifyID == 2 then
    isActorEgg = true
  elseif firstClassify.classifyID == 3 then
    isDropItem = true
  end
  if isActorEgg then
    SceneEditorShowCenterTip(GetS(300400), false, nil, true)
  elseif isDropItem then
    SceneEditorShowCenterTip(GetS(300401), false, nil, true)
  elseif itemDef and itemDef.UseTarget == ITEM_USE_PACKING_FCM_ITEM then
    SceneEditorShowCenterTip(GetS(300421), false, nil, true)
  end
end

function SceneEditorToolConformityCtrl:GetSidebarFirstClassify()
  local sidebarCtrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if not sidebarCtrl or not sidebarCtrl.GetFirstClassify then
    return nil
  end
  local firstClassify = sidebarCtrl:GetFirstClassify()
  if type(firstClassify) ~= "table" or type(firstClassify.classifyID) ~= "number" then
    return nil
  end
  return firstClassify
end

function SceneEditorToolConformityCtrl:SetSelectBlock(id)
  if id <= 0 or 4095 <= id then
    id = 0
  end
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "fillerId", id)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
end

function SceneEditorToolConformityCtrl:GetSelectBlock()
  local editParam = GetInst("UGCToolInterface"):MapEditorGetExtraParams()
  if editParam then
    return editParam.fillerId
  end
  if CurMainPlayer then
    local curToolId = CurMainPlayer:getCurToolID()
    if 0 <= curToolId or 4095 <= curToolId then
      curToolId = 0
    end
    return curToolId
  end
  return nil
end

function SceneEditorToolConformityCtrl:GetSelectArea()
  local id = GetInst("SceneEditorUIDataCenter"):GetSelectAreaFillID()
  return id
end

local MapEditCtrl = Class("MapEditCtrl", ClassList.UIBaseCtrl)

function MapEditCtrl:Create(param)
  return ClassList.MapEditCtrl.new(param)
end

function MapEditCtrl:Init(param)
  self.super:Init(param)
end

function MapEditCtrl:Start()
  MapEditManager:Init()
  local param = MapEditManager:GetCurEditParam()
  self.model:InitMapEditParam(param)
  self:RegisterEvents()
end

function MapEditCtrl:Refresh()
  self.super:Refresh()
  HideAllFrameMiniUI("MapEditAutoGen", true)
  if GetClientInfo():isMobile() then
    getglobal("PlayMainFrameFly"):Show()
  end
  MapEditManager:SetIsStartEdit(true)
  self.model:SetDefaultParam()
  self.curBrushFuncIndex = 1
  self.curAreaFuncIndex = 1
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.brushLeftFrame
  if not self.BrushLeftFrameComponent then
    self.BrushLeftFrameComponent = ClassList.MapEditBrushLeftFrameNode.new(param)
  end
  param.root = self.view.widgets.areaLeftFrame
  if not self.AreaLeftFrameComponent then
    self.AreaLeftFrameComponent = ClassList.MapEditAreaLeftFrameNode.new(param)
  end
  param.root = self.view.widgets.areaMoveFrame
  if not self.AreaMoveFrameComponent then
    self.AreaMoveFrameComponent = ClassList.MapEditAreaMoveFrameNode.new(param)
  end
  param.root = self.view.widgets.rightFuncFrame
  if not self.RightFuncFrameComponent then
    self.RightFuncFrameComponent = ClassList.MapEditRightFuncFrameNode.new(param)
  end
  self:ShowBrushMode()
end

function MapEditCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
  self.curBrushFuncIndex = 1
  self.curAreaFuncIndex = 1
end

function MapEditCtrl:onRemove()
  self:UnRegisterEvents()
  self.model:ResetData()
  if self.BrushLeftFrameComponent then
    self.BrushLeftFrameComponent:OnRemove()
    self.BrushLeftFrameComponent = nil
  end
  if self.AreaLeftFrameComponent then
    self.AreaLeftFrameComponent:OnRemove()
    self.AreaLeftFrameComponent = nil
  end
  if self.AreaMoveFrameComponent then
    self.AreaMoveFrameComponent:OnRemove()
    self.AreaMoveFrameComponent = nil
  end
  if self.RightFuncFrameComponent then
    self.RightFuncFrameComponent:OnRemove()
    self.RightFuncFrameComponent = nil
  end
  MapEditManager:ClearPreview()
  MapEditManager:SetIsStartEdit(false)
end

function MapEditCtrl:RegisterEvents()
  if self.view.widgets.brushFuncList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.brushFuncList, "GList.itemRenderer", function(comp, idx, obj)
      if self.BrushFuncListListCellRenderer then
        self:BrushFuncListListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_brushFuncList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.brushFuncList, UIEventType_ClickItem, function(obj, context)
      if self.BrushFuncListClickItem then
        self:BrushFuncListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.areaFuncList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.areaFuncList, "GList.itemRenderer", function(comp, idx, obj)
      if self.AreaFuncListListCellRenderer then
        self:AreaFuncListListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_areaFuncList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.areaFuncList, UIEventType_ClickItem, function(obj, context)
      if self.AreaFuncListClickItem then
        self:AreaFuncListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.brushExitBtn then
    self.click_brushExitBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.brushExitBtn, UIEventType_Click, function(obj, context)
      self:CloseUI()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.brushSwitchModeBtn then
    self.click_brushSwitchModeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.brushSwitchModeBtn, UIEventType_Click, function(obj, context)
      self:ShowAreaMode()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.areaExitBtn then
    self.click_areaExitBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.areaExitBtn, UIEventType_Click, function(obj, context)
      self:CloseUI()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.areaSwitchModeBtn then
    self.click_areaSwitchModeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.areaSwitchModeBtn, UIEventType_Click, function(obj, context)
      self:ShowBrushMode()
      context:stopPropagation()
    end)
  end
end

function MapEditCtrl:UnRegisterEvents()
  if self.view.widgets.brushFuncList and self.click_brushFuncList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.brushFuncList, self.click_brushFuncList_key)
    self.click_brushFuncList_key = nil
  end
  if self.view.widgets.areaFuncList and self.click_areaFuncList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.areaFuncList, self.click_areaFuncList_key)
    self.click_areaFuncList_key = nil
  end
  if self.view.widgets.brushExitBtn and self.click_brushExitBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.brushExitBtn, self.click_brushExitBtn_key)
    self.click_brushExitBtn_key = nil
  end
  if self.view.widgets.areaExitBtn and self.click_areaExitBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.areaExitBtn, self.click_areaExitBtn_key)
    self.click_areaExitBtn_key = nil
  end
  if self.view.widgets.brushSwitchModeBtn and self.click_brushSwitchModeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.brushSwitchModeBtn, self.click_brushSwitchModeBtn_key)
    self.click_brushSwitchModeBtn_key = nil
  end
  if self.view.widgets.areaSwitchModeBtn and self.click_areaSwitchModeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.areaSwitchModeBtn, self.click_areaSwitchModeBtn_key)
    self.click_areaSwitchModeBtn_key = nil
  end
end

function MapEditCtrl:CloseUI()
  MapEditExitAllState()
  MapEditManager:SetAreaSize()
  MapEditManager:CopyEditParam()
  ShowMainFrame()
  GetInst("MiniUIManager"):CloseUI("MapEditAutoGen")
end

function MapEditCtrl:CloseUIWithCallBack()
  local cancelCallBack = self.model:GetIncomingParam().cancelCallBack
  if cancelCallBack then
    cancelCallBack()
  end
  GetInst("MiniUIManager"):CloseUI("MapEditAutoGen")
end

function MapEditCtrl:SetFrameStrataAndLevel(param)
  self.view:SetFrameStrataAndLevel(param)
end

function MapEditCtrl:SetKeyTextVisible(obj)
  if obj then
    local keyText = obj:getChild("lbl_keyName")
    if keyText then
      if GetClientInfo():isPC() then
        keyText:setVisible(true)
      else
        keyText:setVisible(false)
      end
    end
  end
end

function MapEditCtrl:ShowBrushMode()
  local param = self.model:GetMapEditParam()
  param.editMode = MAP_EDIT_MODE_BRUSH
  self:RefreshBrushFuncList()
  self.view:ShowBrushFrame()
  if self.BrushLeftFrameComponent then
    self.BrushLeftFrameComponent:RefreshBrushPage()
  end
  self:SetKeyTextVisible(self.view.widgets.brushSwitchModeBtn)
  self:SetKeyTextVisible(self.view.widgets.brushExitBtn)
  if self.view.widgets.brushModeName then
    self.view.widgets.brushModeName:setText(GetS(25014) .. GetS(25015))
  end
  ShowGameHUD(GetS(25046))
  MapEditManager:CancelSelectArea()
  self:TryRefreshEditParam(param)
end

function MapEditCtrl:RefreshBrushFuncList()
  local listData = self.model.brushFuncListData
  if self.view.widgets.brushFuncList then
    if self.model.brushFuncListData then
      self.view.widgets.brushFuncList:setNumItems(#self.model.brushFuncListData)
      self.view.widgets.brushFuncList:setSelectedIndex(0)
      self.curBrushFuncIndex = 1
      self:BrushModeFuncBtnClick()
    else
      self.view.widgets.brushFuncList:setNumItems(0)
    end
  end
end

function MapEditCtrl:BrushFuncListListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local cellData = self.model.brushFuncListData[index]
  if cell then
    local icon = cell:getChild("icon")
    if icon then
      icon:setVisible(true)
      if cellData and cellData.icon then
        icon:setURL(cellData.icon)
      else
        icon:setVisible(false)
      end
    end
    local keyText = cell:getChild("lbl_keyName")
    if keyText then
      if GetClientInfo():isPC() then
        keyText:setVisible(true)
        if cellData and cellData.key then
          keyText:setText(cellData.key)
        else
          keyText:setVisible(false)
        end
      else
        keyText:setVisible(false)
      end
    end
    self:CheckItemNeedForbidden(cell, cellData)
  end
end

function MapEditCtrl:BrushFuncListClickItem(obj, context)
  if self.view.widgets.brushFuncList then
    local index = self.view.widgets.brushFuncList:getSelectedIndex() + 1
    self.curBrushFuncIndex = index
    self:BrushModeFuncBtnClick()
  end
end

function MapEditCtrl:BrushModeFuncBtnClick()
  local brushFuncListData = self.model.brushFuncListData
  local brushFuncData = self.model.brushFuncListData[self.curBrushFuncIndex]
  local param = self.model:GetMapEditParam()
  param.handleType = brushFuncData.handleType
  self:TryRefreshEditParam(param)
  ShowGameHUD(GetS(brushFuncData.tipid))
end

function MapEditCtrl:BrushModeFuncAccelKeyClick(index)
  if self.view.widgets.brushFuncList then
    self.view.widgets.brushFuncList:setSelectedIndex(index - 1)
  end
  self.curBrushFuncIndex = index
  self:BrushModeFuncBtnClick()
end

function MapEditCtrl:ShowBrushModeParamView(isShow)
  local param = self.model:GetMapEditParam()
  if param.editMode == MAP_EDIT_MODE_BRUSH then
    if isShow then
      if self.BrushLeftFrameComponent then
        self.BrushLeftFrameComponent:ShowParamPage()
      end
    elseif self.BrushLeftFrameComponent then
      self.BrushLeftFrameComponent:HideParamPage()
    end
  end
end

function MapEditCtrl:ShowAreaMode()
  local param = self.model:GetMapEditParam()
  param.editMode = MAP_EDIT_MODE_AREA
  param.handleType = 0
  self.model:SetMapEditParam(param)
  self:RefreshAreaFuncList()
  self.view:ShowAreaFrame()
  self:SetKeyTextVisible(self.view.widgets.areaSwitchModeBtn)
  self:SetKeyTextVisible(self.view.widgets.areaExitBtn)
  if self.view.widgets.areaModeName then
    self.view.widgets.areaModeName:setText(GetS(25014) .. GetS(25016))
  end
  ShowGameHUD(GetS(25045))
  self:TryRefreshEditParam(param)
end

function MapEditCtrl:RefreshAreaFuncList()
  local listData = self.model.areaFuncListData
  if self.view.widgets.areaFuncList then
    if self.model.areaFuncListData then
      self.view.widgets.areaFuncList:setNumItems(#self.model.areaFuncListData)
    else
      self.view.widgets.areaFuncList:setNumItems(0)
    end
  end
end

function MapEditCtrl:AreaFuncListListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local cellData = self.model.areaFuncListData[index]
  if cell then
    local icon = cell:getChild("icon")
    if icon then
      icon:setVisible(true)
      if cellData and cellData.icon then
        icon:setURL(cellData.icon)
      else
        icon:setVisible(false)
      end
    end
    local keyText = cell:getChild("lbl_keyName")
    if keyText then
      if GetClientInfo():isPC() then
        keyText:setVisible(true)
        if cellData and cellData.key then
          keyText:setText(cellData.key)
        else
          keyText:setVisible(false)
        end
      else
        keyText:setVisible(false)
      end
    end
    self:CheckItemNeedForbidden(cell, cellData)
  end
end

function MapEditCtrl:AreaFuncListClickItem(obj, context)
  if self.view.widgets.areaFuncList then
    local index = self.view.widgets.areaFuncList:getSelectedIndex() + 1
    self.curAreaFuncIndex = index
    if self.curAreaFuncIndex == 1 then
      self:AreaModeFillBtnClick()
    elseif self.curAreaFuncIndex == 2 then
      self:AreaModeCleanBtnClick()
    elseif self.curAreaFuncIndex == 3 then
      self:AreaModeCopyBtnClick()
    elseif self.curAreaFuncIndex == 4 then
      self:AreaModePasteBtnClick()
    elseif self.curAreaFuncIndex == 5 then
      self:AreaModeMoveBtnClick()
    elseif self.curAreaFuncIndex == 6 then
      self:AreaModeReplaceBtnClick()
    elseif self.curAreaFuncIndex == 7 then
      self:AreaModePileBtnClick()
    end
  end
end

function MapEditCtrl:AreaModeFillBtnClick()
  local function callback(ret)
    if self:IsMapEditForbidden() then
      ShowGameTips(GetS(878, GetS(9097)))
      
      return
    end
    if ret.blockID and ret.blockID > 0 then
      local param = self.model:GetMapEditParam()
      param.handleType = MAP_EDIT_HANDLE_TYPE_FILL
      param.extraParam.fillerId = ret.blockID
      if type(ret.isOnlyFillAtmosphere) == "boolean" then
        param.extraParam.isOnlyFillAtmosphere = ret.isOnlyFillAtmosphere
      elseif type(ret.IsFillAtmosphere) == "boolean" then
        param.extraParam.isOnlyFillAtmosphere = ret.IsFillAtmosphere
      end
      self:TryRefreshEditParam(param)
      local isSuceess = MapEditManager:ExcuteCmd()
      if isSuceess then
        ShowGameTips(GetS(25051))
      end
      ShowGameHUD(GetS(25038))
      self:ResetFunctionBtnState()
    end
  end
  
  local param = {}
  param.useLibrary = 1
  param.okCallBack = callback
  param.isReplaceBlock = false
  param.isTick = true
  param.disableOperateUI = false
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_pluginChooseDlg"
  })
  GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", param)
  self:CleanFunctionBtnState()
end

function MapEditCtrl:AreaModeCleanBtnClick()
  if self:IsMapEditForbidden() then
    ShowGameTips(GetS(878, GetS(9097)))
    return
  end
  local param = self.model:GetMapEditParam()
  self:ClearAreaModePasteState()
  param.handleType = MAP_EDIT_HANDLE_TYPE_CLEAR
  self:TryRefreshEditParam(param)
  local isSuceess = MapEditManager:ExcuteCmd()
  if isSuceess then
    ShowGameTips(GetS(25050))
  end
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25039))
end

function MapEditCtrl:AreaModeCopyBtnClick()
  if self:IsMapEditForbidden() then
    ShowGameTips(GetS(878, GetS(9097)))
    return
  end
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_COPY
  self:TryRefreshEditParam(param)
  local isSuceess = MapEditManager:ExcuteCmd()
  if isSuceess then
    ShowGameTips(GetS(25054))
  end
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25040))
end

function MapEditCtrl:AreaModePasteBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_PASTE
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25041))
end

function MapEditCtrl:ClearAreaModePasteState()
  local param = self.model:GetMapEditParam()
  if param.handleType == MAP_EDIT_HANDLE_TYPE_PASTE then
    param.handleType = 0
    self:TryRefreshEditParam(param)
    self:ResetFunctionBtnState()
    threadpool:wait(0.2)
  end
end

function MapEditCtrl:AreaModeMoveBtnClick()
  if self:IsMapEditForbidden() then
    ShowGameTips(GetS(878, GetS(9097)))
    return
  end
  local param = self.model:GetMapEditParam()
  self:ClearAreaModePasteState()
  param.handleType = MAP_EDIT_HANDLE_TYPE_MOVE
  param.extraParam.rotateAngle = 0
  param.extraParam.offsetX = 0
  param.extraParam.offsetY = 0
  param.extraParam.offsetZ = 0
  if self.AreaMoveFrameComponent then
    self.AreaMoveFrameComponent:RefreshAreaMovePage()
  end
  self.view:ShowAreaMoveFrame()
  self:ResetFunctionBtnState()
  self:TryRefreshEditParam(param)
  MapEditManager:ClearBlocks()
  MapEditManager:ExcuteCmd(false)
  ShowGameHUD(GetS(25042))
end

function MapEditCtrl:AreaModeReplaceBtnClick()
  local function callback(ret)
    if self:IsMapEditForbidden() then
      ShowGameTips(GetS(878, GetS(9097)))
      
      return
    end
    if ret.blockID and ret.blockID > 0 and ret.replaceIds and 0 < #ret.replaceIds then
      for i = 1, #ret.replaceIds do
        local param = self.model:GetMapEditParam()
        param.handleType = MAP_EDIT_HANDLE_TYPE_REPLACE
        param.extraParam.fillerId = ret.blockID
        param.extraParam.replaceId = ret.replaceIds[i]
        self:TryRefreshEditParam(param)
        local isSuceess = MapEditManager:ExcuteCmd()
        if isSuceess then
          local curBlockName = BlockDefCsv:get(ret.replaceIds[i]).Name
          local replaceBlockName = BlockDefCsv:get(ret.blockID).Name
          ShowGameTips(GetS(25048, curBlockName, replaceBlockName))
        end
        ShowGameHUD(GetS(25043))
      end
    end
  end
  
  local param = {}
  param.useLibrary = 1
  param.okCallBack = callback
  param.isReplaceBlock = true
  param.disableOperateUI = false
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_pluginChooseDlg"
  })
  GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", param)
  self:ResetFunctionBtnState()
end

function MapEditCtrl:AreaModePileBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_STACK
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25044))
end

function MapEditCtrl:ClockwiseRotateBtnClicked()
  local param = self.model:GetMapEditParam()
  if param.extraParam.rotateAngle + 90 > 270 then
    param.extraParam.rotateAngle = 0
  else
    param.extraParam.rotateAngle = param.extraParam.rotateAngle + 90
  end
  self.model:SetMapEditParam(param)
end

function MapEditCtrl:CounterClockwiseRotateBtnClicked()
  local param = self.model:GetMapEditParam()
  if param.extraParam.rotateAngle - 90 < 0 then
    param.extraParam.rotateAngle = 270
  else
    param.extraParam.rotateAngle = param.extraParam.rotateAngle - 90
  end
  self.model:SetMapEditParam(param)
end

function MapEditCtrl:ConfirmBtnClicked()
  if self:IsMapEditForbidden() then
    ShowGameTips(GetS(878, GetS(9097)))
    return
  end
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_MOVE
  self:TryRefreshEditParam(param)
  local isSuceess = MapEditManager:ExcuteCmd()
  if isSuceess then
    ShowGameTips(GetS(25047))
  end
  self.view:HideAreaMoveFrame()
  self:CleanFunctionBtnState()
  MapEditManager:ClearPreview()
end

function MapEditCtrl:CancelBtnClicked()
  local param = self.model:GetMapEditParam()
  param.extraParam.rotateAngle = 0
  param.extraParam.offsetX = 0
  param.extraParam.offsetY = 0
  param.extraParam.offsetZ = 0
  self:TryRefreshEditParam(param)
  self.view:HideAreaMoveFrame()
  self:CleanFunctionBtnState()
  MapEditManager:ClearPreview()
end

function MapEditCtrl:ResetFunctionBtnState()
  local param = self.model:GetMapEditParam()
  if param then
    if param.editMode == MAP_EDIT_MODE_BRUSH then
      self:RefreshBrushFuncList()
    elseif param.editMode == MAP_EDIT_MODE_AREA then
      self:RefreshAreaFuncList()
    end
  end
  if self.view.isShowAreaMoveFrame and param.handleType ~= MAP_EDIT_HANDLE_TYPE_MOVE then
    self:CancelBtnClicked()
  end
end

function MapEditCtrl:CheckItemNeedForbidden(item, itemData)
  if not item or not itemData then
    return
  end
  local maskIcon = item:getChild("forbidden")
  local param = self.model:GetMapEditParam()
  if param then
    if param.editMode == MAP_EDIT_MODE_BRUSH then
      if (param.shapeType == MAP_EDIT_SHAPE_TYPE_POINTLINE or param.shapeType == MAP_EDIT_SHAPE_TYPE_POINTPLANE) and itemData.handleType == MAP_EDIT_HANDLE_TYPE_SMOOTH then
        if param.handleType == itemData.handleType then
          param.handleType = MAP_EDIT_HANDLE_TYPE_FILL
          self:TryRefreshEditParam(param)
          if self.widgets.brushFuncList then
            self.widgets.brushFuncList:setSelectedIndex(0)
            self.curBrushFuncIndex = 1
          end
        end
        if maskIcon then
          maskIcon:setVisible(true)
        end
        item:setTouchable(false)
      else
        if maskIcon then
          maskIcon:setVisible(false)
        end
        item:setTouchable(true)
      end
    elseif param.editMode == MAP_EDIT_MODE_AREA then
      if itemData.handleType == MAP_EDIT_HANDLE_TYPE_PASTE then
        if MapEditManager:GetIsCopyedArea() then
          if maskIcon then
            maskIcon:setVisible(false)
          end
          item:setTouchable(true)
        else
          if maskIcon then
            maskIcon:setVisible(true)
          end
          item:setTouchable(false)
          if param.handleType == itemData.handleType then
            local checkIcon = item:getChild("check")
            if checkIcon then
              checkIcon:setVisible(false)
            end
          end
        end
      elseif MapEditManager:GetIsSelectArea() then
        if maskIcon then
          maskIcon:setVisible(false)
        end
        item:setTouchable(true)
      else
        if maskIcon then
          maskIcon:setVisible(true)
        end
        item:setTouchable(false)
        if param.handleType == itemData.handleType then
          local checkIcon = item:getChild("check")
          if checkIcon then
            checkIcon:setVisible(false)
          end
        end
      end
    end
  end
end

function MapEditCtrl:CleanFunctionBtnState()
  local param = self.model:GetMapEditParam()
  param.handleType = 0
  self.model:SetMapEditParam(param)
  self:ResetFunctionBtnState()
  if self.view.widgets.areaFuncList then
    self.view.widgets.areaFuncList:setSelectedIndex(-1)
  end
end

function MapEditCtrl:AccelKeyHandle(key)
  print("MapEditCtrl:AccelKeyHandle: ", key)
  if not key then
    return
  end
  local param = self.model:GetMapEditParam()
  if string.find(key, "mousewheel") == nil then
    if GetInst("MiniUIManager"):GetCtrl("PluginChooseOriginalDlg") then
      if key == "escape" then
        GetInst("MiniUIManager"):GetCtrl("PluginChooseOriginalDlg"):CloseUIWithCallBack()
      end
      return
    end
    if key == "r" then
      if param.editMode == MAP_EDIT_MODE_BRUSH and self.BrushLeftFrameComponent then
        self.BrushLeftFrameComponent:OnBlockBtnClick()
      end
    elseif key == "tab" then
      if param.editMode == MAP_EDIT_MODE_BRUSH then
        self:ShowAreaMode()
      elseif param.editMode == MAP_EDIT_MODE_AREA then
        self:ShowBrushMode()
      end
    elseif key == "escape" then
      self:CloseUI()
    else
      local num = tonumber(key)
      if not num then
        return
      end
      if param.editMode == MAP_EDIT_MODE_BRUSH then
        if 1 <= num and num <= 4 then
          self:BrushModeFuncAccelKeyClick(num)
        end
      elseif param.editMode == MAP_EDIT_MODE_AREA then
        if 1 <= num and num <= 7 then
          self.view.widgets.areaFuncList:setSelectedIndex(num - 1)
          self.curAreaFuncIndex = num
        end
        if num == 1 then
          self:AreaModeFillBtnClick()
        elseif num == 2 then
          self:AreaModeCleanBtnClick()
        elseif num == 3 then
          self:AreaModeCopyBtnClick()
        elseif num == 4 then
          self:AreaModePasteBtnClick()
        elseif num == 5 then
          self:AreaModeMoveBtnClick()
        elseif num == 6 then
          self:AreaModeReplaceBtnClick()
        elseif num == 7 then
          self:AreaModePileBtnClick()
        end
      end
    end
  elseif not GetInst("UIManager"):GetCtrl("MapEditBlockLib", "uiCtrlOpenList") then
    if key == "-mousewheel" then
      if self.RightFuncFrameComponent then
        self.RightFuncFrameComponent:WheelSetAdjustmentBar(1)
      end
    elseif self.RightFuncFrameComponent then
      self.RightFuncFrameComponent:WheelSetAdjustmentBar(-1)
    end
  end
end

function MapEditCtrl:RefreshEditParam(editParam)
  self.model:OrganizeEditParam(editParam)
  if editParam and editParam.editMode == MAP_EDIT_MODE_AREA and self.AreaLeftFrameComponent then
    self.AreaLeftFrameComponent:RefreshAreaPage(editParam.extraParam.length, editParam.extraParam.width, editParam.extraParam.height)
  end
  if self.RightFuncFrameComponent then
    self.RightFuncFrameComponent:UpdateUnRevokeBtnState()
  end
end

function MapEditCtrl:GetPreLimit(preLimit)
  preLimit.twoPointConnectionBlockMaxNum = self.model.preLimit.twoPointConnection.blockMaxNum
  preLimit.twoPointConnectionPlaneLength = self.model.preLimit.twoPointConnectionPlane.length
  preLimit.twoPointConnectionPlaneWidth = self.model.preLimit.twoPointConnectionPlane.width
  preLimit.twoPointConnectionPlaneHeight = self.model.preLimit.twoPointConnectionPlane.height
  preLimit.selectAreaLength = self.model.preLimit.selectArea.length
  preLimit.selectAreaWidth = self.model.preLimit.selectArea.width
  preLimit.selectAreaHeight = self.model.preLimit.selectArea.height
  preLimit.stackDistance = self.model.preLimit.stackDistance
end

function MapEditCtrl:TryRefreshEditParam(editParam)
  self.model:SetMapEditParam(editParam)
  self:RefreshEditParam()
  MapEditManager:CopyEditParam()
end

function MapEditCtrl:getDirByIndex(index)
  if index == 1 then
    return MAP_EDIT_DIR_X
  elseif index == 2 then
    return MAP_EDIT_DIR_Y
  else
    return MAP_EDIT_DIR_Z
  end
end

function MapEditCtrl:ClearAllState()
  self.view:HideAreaMoveFrame()
  self.model:ClearExtraParam()
end

function MapEditCtrl:MapEditUseStatistics()
  local param = self.model:GetMapEditParam()
  if param and param.editMode then
    local lastDay = 0
    local curDay = os.date("*t").yday
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    if param.editMode == MAP_EDIT_MODE_BRUSH then
      lastDay = getkv("Mapedit_OnUse_brash_Statistics") or 0
      if 1 <= curDay - lastDay then
        setkv("Mapedit_OnUse_brash_Statistics", curDay)
      end
    elseif param.editMode == MAP_EDIT_MODE_AREA then
      lastDay = getkv("Mapedit_OnUse_area_Statistics") or 0
      if 1 <= curDay - lastDay then
        setkv("Mapedit_OnUse_area_Statistics", curDay)
      end
    end
  end
end

function MapEditCtrl:IsMapEditForbidden()
  local uin = 0
  if AccountManager then
    uin = AccountManager:getUin()
  end
  return PermitsCallModuleScript("getPlayerPermits", uin, CS_PERMIT_DANGER) == 1 and PermitsCallModuleScript("isItemBan", ITEM_MAPEDIT)
end

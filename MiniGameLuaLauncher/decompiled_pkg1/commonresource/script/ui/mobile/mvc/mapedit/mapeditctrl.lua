F12_RELOAD("MapEdit")
local MapEditCtrl = Class("MapEditCtrl", ClassList.UIBaseCtrl)

function MapEditCtrl:Create(param)
  return ClassList.MapEditCtrl.new(param)
end

function MapEditCtrl:Init(param)
  self.define.maxCmdDataSize = 15
  self.define.mode = {brash = 1, area = 2}
  self.define.brushModeSelectConfig = {
    maxNum = 7,
    barMaxNum = 4,
    btnMaxNum = 3,
    blockid = 104,
    type = {
      [1] = "cube",
      [2] = "cylinder",
      [3] = "sphere",
      [4] = "planeQuadrilateral",
      [5] = "planeCircle",
      [6] = "twoPointConnection",
      [7] = "twoPointContinuousPlane"
    },
    icon = {
      {
        name = "icon_brush_1.png",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_5.png",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_2.png",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_7.png",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_6.png",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_3.png",
        width = 45,
        height = 17
      },
      {
        name = "icon_brush_4.png",
        width = 41,
        height = 42
      }
    },
    defaultParam = {
      cube = {
        name = 25022,
        bar1 = {
          nameid = 25001,
          minVal = 1,
          maxVal = 16,
          type = "length"
        },
        bar2 = {
          nameid = 25002,
          minVal = 1,
          maxVal = 16,
          type = "width"
        },
        bar3 = {
          nameid = 25003,
          minVal = 1,
          maxVal = 16,
          type = "height"
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      cylinder = {
        name = 25023,
        bar1 = {
          nameid = 25021,
          minVal = 2,
          maxVal = 16,
          type = "radius"
        },
        bar2 = {
          nameid = 25003,
          minVal = 1,
          maxVal = 16,
          type = "height"
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      sphere = {
        name = 25024,
        bar1 = {
          nameid = 25021,
          minVal = 2,
          maxVal = 16,
          type = "radius"
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      planeQuadrilateral = {
        name = 25025,
        bar1 = {
          nameid = 25001,
          minVal = 1,
          maxVal = 16,
          type = "length"
        },
        bar2 = {
          nameid = 25002,
          minVal = 1,
          maxVal = 16,
          type = "width"
        }
      },
      planeCircle = {
        name = 25026,
        bar1 = {
          nameid = 25021,
          minVal = 2,
          maxVal = 16,
          type = "radius"
        }
      },
      twoPointConnection = {
        name = 25027,
        switch = {nameid = 25032, type = "isContinue"}
      },
      twoPointContinuousPlane = {
        name = 25028,
        switch1 = {
          nameid = 25029,
          type = "pointplaneDir"
        },
        switch2 = {
          nameid = 25030,
          type = "pointplaneDir"
        },
        switch3 = {
          nameid = 25031,
          type = "pointplaneDir"
        }
      }
    }
  }
  self.define.adjustmentBarConfig = {
    distanceMax = 64,
    distanceMin = 5,
    adjustmentBarHeight = 243
  }
  self.define.preLimit = {
    twoPointConnection = {blockMaxNum = 100},
    twoPointConnectionPlane = {
      length = 64,
      width = 64,
      height = 64
    },
    selectArea = {
      length = 64,
      width = 64,
      height = 64
    },
    stackDistance = 100
  }
  self.define.area = {
    moveDefaultParam = {
      barMaxNum = 3,
      bar1 = {
        name = "x",
        minVal = -50,
        maxVal = 50,
        type = "offsetX"
      },
      bar2 = {
        name = "y",
        minVal = -50,
        maxVal = 50,
        type = "offsetY"
      },
      bar3 = {
        name = "z",
        minVal = -50,
        maxVal = 50,
        type = "offsetZ"
      }
    }
  }
  self.define.shortcutKeys = {
    brash = {
      r = "MapEditBrushModeLeftModeBlockBtn",
      num = {
        "MapEditBrushModeFunctionBtnsFillBtn",
        "MapEditBrushModeFunctionBtnsCleanBtn",
        "MapEditBrushModeFunctionBtnsReplaceBtn",
        "MapEditBrushModeFunctionBtnsSmoothBtn"
      }
    },
    area = {
      num = {
        "MapEditConstituencyModeFunctionBtnsFillBtn",
        "MapEditConstituencyModeFunctionBtnsCleanBtn",
        "MapEditConstituencyModeFunctionBtnsCopyBtn",
        "MapEditConstituencyModeFunctionBtnsPasteBtn",
        "MapEditConstituencyModeFunctionBtnsMoveBtn",
        "MapEditConstituencyModeFunctionBtnsSwapBtn",
        "MapEditConstituencyModeFunctionBtnsPileBtn"
      }
    },
    tab = "MapEditSwitchModeBtn",
    escape = "MapEditExitBtn"
  }
end

function MapEditCtrl:Start()
  MapEditManager:Init()
  local param = MapEditManager:GetCurEditParam()
  self.model:InitMapEditParam(param)
  self.view:BrushModeSelectBtnLayout(self.define.brushModeSelectConfig)
end

function MapEditCtrl:Refresh()
  HideAllFrame("MapEdit", true)
  if GetClientInfo():isMobile() then
    getglobal("PlayMainFrameFly"):Show()
  end
  MapEditManager:SetIsStartEdit(true)
  self:RefreshData()
  self:RefreshView()
end

function MapEditCtrl:Reset()
  MapEditManager:ClearPreview()
  MapEditManager:SetIsStartEdit(false)
end

function MapEditCtrl:RefreshView()
  self:SelectShape(1)
  self:BrushModeFiller(self.define.brushModeSelectConfig.blockid, true)
  self.view:SwitchModeUpdateView(self.define.mode.brash)
  self.view:InitAdjustmentBar()
  self:BrushModeFillBtnClick()
  self:ResetFunctionBtnState()
  self.view:InitAreaMoveView()
end

function MapEditCtrl:RefreshData()
  self.model:SetDefaultParam()
end

function MapEditCtrl:BrushModeFiller(blockId, isOnlyFillAtmosphere)
  local param = self.model:GetMapEditParam()
  param.extraParam.fillerId = blockId
  self.model:SetCurFillerId(blockId, MAP_EDIT_MODE_BRUSH)
  self.view:SetBlockBtnIcon(param.extraParam.fillerId)
  self:TryRefreshEditParam(param)
end

function MapEditCtrl:CloseBtnClicked()
  MapEditExitAllState()
  ShowMainFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MapEditCtrl:SwitchModeBtnClicked()
  local param = self.model:GetMapEditParam()
  if param.editMode == self.define.mode.brash then
    param.editMode = self.define.mode.area
    ShowGameHUD(GetS(25045))
    self:CleanFunctionBtnState()
  else
    local blockid = self.model:GetCurFillerId(MAP_EDIT_MODE_BRUSH)
    self:BrushModeFillBtnClick()
    self:SelectShape(1)
    param.editMode = self.define.mode.brash
    param.extraParam.fillerId = blockid
    ShowGameHUD(GetS(25046))
  end
  MapEditManager:CancelSelectArea()
  self:TryRefreshEditParam(param)
  self.view:SwitchModeUpdateView(param.editMode)
  self:ResetFunctionBtnState()
end

function MapEditCtrl:AdjustmentBtnClicked()
  self.view:ShowAdjustmentBarView()
end

function MapEditCtrl:AdjustmentBarValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  if value < minvalue or value > maxvalue then
    return
  end
  local param = self.model:GetMapEditParam()
  param.extraParam.distance = value
  self:TryRefreshEditParam(param)
  self.view:SetAdjustmentBarPro(value)
end

function MapEditCtrl:RevokeClick()
  local isSuceess = MapEditManager:RevokeCmd()
  if isSuceess then
    ShowGameTips(GetS(25056))
  end
  self.view:UpdateUnRevokeBtnState()
end

function MapEditCtrl:RevocationClick()
  local isSuceess = MapEditManager:RecoverCmd()
  if isSuceess then
    ShowGameTips(GetS(25055))
  end
  self.view:UpdateUnRevokeBtnState()
end

function MapEditCtrl:LeftModeSwitchBtnClicked()
  if self.view:BrushModeParamViewIsShow() then
    self.view:ShowBrushModeParamView(false)
  else
    self.view:ShowBrushModeParamView(true)
  end
end

function MapEditCtrl:ShowBrushModeParamView(isShow)
  local param = self.model:GetMapEditParam()
  if param.editMode == self.define.mode.brash then
    if isShow then
      if not self.view:BrushModeParamViewIsShow() then
        self.view:ShowBrushModeParamView(true)
      end
    elseif self.view:BrushModeParamViewIsShow() then
      self.view:ShowBrushModeParamView(false)
    end
  end
end

function MapEditCtrl:LeftModeBlockBtnClicked()
  local function callback(blockId, replaceIds)
    if blockId and 0 < blockId then
      self:BrushModeFiller(blockId)
    end
  end
  
  local param = {}
  param.useLibrary = 1
  param.callback = callback
  param.isReplaceBlock = false
  GetInst("UIManager"):Open("MapEditBlockLib", param)
end

function MapEditCtrl:TemplateSelectBtnClick()
  self:SelectShape(this:GetClientID())
end

function MapEditCtrl:SelectShape(index)
  local param = self.model:GetMapEditParam()
  if param.shapeType == index then
    return
  end
  MapEditManager:CancelSelectArea()
  local curType = self.define.brushModeSelectConfig.type[index]
  local brashPropInfo = self.model:GetBrashPropInfo(curType)
  self.model:PropInfoConversionMapEditParam(brashPropInfo)
  param = self.model:GetMapEditParam()
  param.shapeType = index
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  self.view:UpdateBrusBoxSelectState(index)
  self.view:UpdateParamView(self.define.brushModeSelectConfig.defaultParam[curType], param.shapeType, brashPropInfo)
end

function MapEditCtrl:TemplateParamBarValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  local index = this:GetParentFrame():GetClientID()
  local paramValue = this:GetClientString()
  local param = self.model:GetMapEditParam()
  print("MapEditCtrl:TemplateParamBarValueChanged2", index, value, minvalue, maxvalue)
  if paramValue and param then
    param.extraParam[paramValue] = value
    self:TryRefreshEditParam(param)
  end
  self.view:SetParamBarValue(this, value)
end

function MapEditCtrl:TemplateParamBarLeftBtnClicked()
  local bar = getglobal(this:GetParent() .. "Bar")
  local value = bar:GetValue()
  local minvalue = bar:GetMinValue()
  value = value - 1
  if minvalue > value then
    return
  end
  bar:SetValue(value)
end

function MapEditCtrl:TemplateParamBarRightBtnClicked()
  local bar = getglobal(this:GetParent() .. "Bar")
  local value = bar:GetValue()
  local maxvalue = bar:GetMaxValue()
  value = value + 1
  if maxvalue < value then
    return
  end
  bar:SetValue(value)
end

function MapEditCtrl:BrushModeParamCancelBtnClick()
  self.view:ShowBrushModeParamView(false)
end

function MapEditCtrl:BrushModeParamSwitchBtnClick()
  local param = self.model:GetMapEditParam()
  local curType = param.shapeType
  local CurParamValue = self.model:GetCurParamValue(curType, "switch")
  if CurParamValue then
    if param.extraParam[CurParamValue] then
      param.extraParam[CurParamValue] = false
    else
      param.extraParam[CurParamValue] = true
    end
    self:TryRefreshEditParam(param)
    self.view:SetBrushModeParamSwitchBtnState(this, param.extraParam[CurParamValue])
  end
end

function MapEditCtrl:BrushModeParamTwoPointSwitchBtnClick()
  local param = self.model:GetMapEditParam()
  local index = this:GetClientID()
  local curDir = param.extraParam.pointplaneDir
  
  local function getDirByIndex(index)
    if index == 1 then
      return MAP_EDIT_DIR_X
    elseif index == 2 then
      return MAP_EDIT_DIR_Y
    else
      return MAP_EDIT_DIR_Z
    end
  end
  
  local curSetDir = getDirByIndex(index)
  if curDir == curSetDir then
    return
  end
  param.extraParam.pointplaneDir = curSetDir
  self:TryRefreshEditParam(param)
  self.view:UpdateTwoPointSwitchBtnState(param.extraParam.pointplaneDir)
end

function MapEditCtrl:BrushModeFillBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_FILL
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25034))
end

function MapEditCtrl:BrushModeCleanBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_CLEAR
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25035))
end

function MapEditCtrl:BrushModeReplaceBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_REPLACE
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25036))
end

function MapEditCtrl:BrushModeSmoothBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_SMOOTH
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25037))
end

function MapEditCtrl:AreaModeFillBtnClick()
  local function callback(blockId, replaceIds, isOnlyFillAtmosphere)
    if self:IsMapEditForbidden() then
      ShowGameTips(GetS(878, GetS(9097)))
      
      return
    end
    if blockId and 0 < blockId then
      local param = self.model:GetMapEditParam()
      param.handleType = MAP_EDIT_HANDLE_TYPE_FILL
      param.extraParam.fillerId = blockId
      param.extraParam.isOnlyFillAtmosphere = isOnlyFillAtmosphere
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
  param.callback = callback
  param.isReplaceBlock = false
  param.isTick = true
  GetInst("UIManager"):Open("MapEditBlockLib", param)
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

function MapEditCtrl:AreaModeReplaceBtnClick()
  local function callback(blockId, replaceIds)
    if self:IsMapEditForbidden() then
      ShowGameTips(GetS(878, GetS(9097)))
      
      return
    end
    if blockId and 0 < blockId and replaceIds and 0 < #replaceIds then
      for i = 1, #replaceIds do
        local param = self.model:GetMapEditParam()
        param.handleType = MAP_EDIT_HANDLE_TYPE_REPLACE
        param.extraParam.fillerId = blockId
        param.extraParam.replaceId = replaceIds[i]
        self:TryRefreshEditParam(param)
        local isSuceess = MapEditManager:ExcuteCmd()
        if isSuceess then
          local curBlockName = BlockDefCsv:get(replaceIds[i]).Name
          local replaceBlockName = BlockDefCsv:get(blockId).Name
          ShowGameTips(GetS(25048, curBlockName, replaceBlockName))
        end
        ShowGameHUD(GetS(25043))
      end
    end
  end
  
  local param = {}
  param.useLibrary = 1
  param.callback = callback
  param.isReplaceBlock = true
  GetInst("UIManager"):Open("MapEditBlockLib", param)
  self:ResetFunctionBtnState()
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
  self.view:ShowAreaMoveView(true, param.extraParam)
  self:ResetFunctionBtnState()
  self:TryRefreshEditParam(param)
  MapEditManager:ClearBlocks()
  MapEditManager:ExcuteCmd(false)
  ShowGameHUD(GetS(25042))
end

function MapEditCtrl:AreaModePileBtnClick()
  local param = self.model:GetMapEditParam()
  param.handleType = MAP_EDIT_HANDLE_TYPE_STACK
  self:TryRefreshEditParam(param)
  self:ResetFunctionBtnState()
  ShowGameHUD(GetS(25044))
end

function MapEditCtrl:CancelAreaBtnClicked()
  local isSuceess = MapEditManager:CancelSelectArea()
  if isSuceess then
    ShowGameTips(GetS(25049))
  end
  self:ResetFunctionBtnState()
end

function MapEditCtrl:CancelEndpointBtnClicked()
  MapEditManager:CancelSelectEndPos()
  self:ResetFunctionBtnState()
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
  self.view:ShowAreaMoveView(false)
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
  self.view:ShowAreaMoveView(false)
  self:CleanFunctionBtnState()
  MapEditManager:ClearPreview()
end

function MapEditCtrl:ResetFunctionBtnState()
  local param = self.model:GetMapEditParam()
  if not self.view.functionBtnControl.Checked[param.editMode] then
    return
  end
  for k, v in pairs(self.view.functionBtnControl.Checked[param.editMode]) do
    if v then
      if k == param.handleType then
        v:Show()
      else
        v:Hide()
      end
      local copyBtn = self.view.functionBtnControl.Btn[param.editMode][k]
      local copyBtnForHidden = self.view.functionBtnControl.Forbidden[param.editMode][k]
      if param.editMode == MAP_EDIT_MODE_BRUSH then
        if (param.shapeType == MAP_EDIT_SHAPE_TYPE_POINTLINE or param.shapeType == MAP_EDIT_SHAPE_TYPE_POINTPLANE) and k == MAP_EDIT_HANDLE_TYPE_SMOOTH then
          if v:IsShown() then
            param.handleType = MAP_EDIT_HANDLE_TYPE_FILL
            self:TryRefreshEditParam(param)
          end
          copyBtn:Disable(false)
          copyBtnForHidden:Show()
          v:Hide()
        else
          copyBtn:Enable()
          copyBtnForHidden:Hide()
        end
      elseif param.editMode == MAP_EDIT_MODE_AREA then
        if k == MAP_EDIT_HANDLE_TYPE_PASTE then
          if MapEditManager:GetIsCopyedArea() then
            copyBtn:Enable()
            copyBtnForHidden:Hide()
          else
            copyBtn:Disable(false)
            copyBtnForHidden:Show()
            v:Hide()
          end
        elseif MapEditManager:GetIsSelectArea() then
          copyBtn:Enable()
          copyBtnForHidden:Hide()
        else
          copyBtn:Disable(false)
          copyBtnForHidden:Show()
          v:Hide()
        end
      end
    end
  end
  if self.view:MoveFrameIsShown() and param.handleType ~= MAP_EDIT_HANDLE_TYPE_MOVE then
    self:CancelBtnClicked()
  end
end

function MapEditCtrl:CleanFunctionBtnState()
  local param = self.model:GetMapEditParam()
  param.handleType = 0
  self.model:SetMapEditParam(param)
  self:ResetFunctionBtnState()
end

function MapEditCtrl:AccelKeyHandle(key)
  print("MapEditCtrl:AccelKeyHandle: ", key)
  if not key then
    return
  end
  local param = self.model:GetMapEditParam()
  local btnName = ""
  if string.find(key, "mousewheel") == nil then
    if GetInst("UIManager"):GetCtrl("MapEditBlockLib", "uiCtrlOpenList") then
      if key == "escape" then
        GetInst("UIManager"):GetCtrl("MapEditBlockLib"):CloseBtnClicked()
      end
      return
    end
    if self.define.shortcutKeys[key] then
      btnName = self.define.shortcutKeys[key]
    else
      local shortcutKeysInfo = self.define.shortcutKeys.brash
      if param.editMode == self.define.mode.area then
        shortcutKeysInfo = self.define.shortcutKeys.area
      end
      local num = tonumber(key)
      if num then
        if shortcutKeysInfo.num[num] then
          btnName = shortcutKeysInfo.num[num]
        end
      elseif shortcutKeysInfo[key] then
        btnName = shortcutKeysInfo[key]
      end
    end
    print("btnName = ", btnName)
    if btnName ~= "" then
      press_btn(btnName)
    end
  elseif not GetInst("UIManager"):GetCtrl("MapEditBlockLib", "uiCtrlOpenList") then
    if key == "-mousewheel" then
      self.view:WheelSetAdjustmentBar(1)
    else
      self.view:WheelSetAdjustmentBar(-1)
    end
  end
end

function MapEditCtrl:RefreshEditParam(editParam)
  self.model:OrganizeEditParam(editParam)
  if editParam and editParam.editMode == MAP_EDIT_MODE_AREA then
    self.view:UpdateAreaInfo(editParam.extraParam.length, editParam.extraParam.width, editParam.extraParam.height)
  end
  self.view:UpdateUnRevokeBtnState()
end

function MapEditCtrl:GetMaxCmdDataSize()
  return self.define.maxCmdDataSize
end

function MapEditCtrl:GetPreLimit(preLimit)
  preLimit.twoPointConnectionBlockMaxNum = self.define.preLimit.twoPointConnection.blockMaxNum
  preLimit.twoPointConnectionPlaneLength = self.define.preLimit.twoPointConnectionPlane.length
  preLimit.twoPointConnectionPlaneWidth = self.define.preLimit.twoPointConnectionPlane.width
  preLimit.twoPointConnectionPlaneHeight = self.define.preLimit.twoPointConnectionPlane.height
  preLimit.selectAreaLength = self.define.preLimit.selectArea.length
  preLimit.selectAreaWidth = self.define.preLimit.selectArea.width
  preLimit.selectAreaHeight = self.define.preLimit.selectArea.height
  preLimit.stackDistance = self.define.preLimit.stackDistance
end

function MapEditCtrl:TryRefreshEditParam(editParam)
  self.model:SetMapEditParam(editParam)
  self:RefreshEditParam()
  MapEditManager:CopyEditParam()
end

function MapEditCtrl:ClearAllState()
  self:SelectShape(1)
  self.view:ShowAreaMoveView(false)
  self.model:ClearExtraParam()
end

function MapEditCtrl:MapEditUseStatistics()
  local param = self.model:GetMapEditParam()
  if param and param.editMode then
    local lastDay = 0
    local curDay = os.date("*t").yday
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    if param.editMode == self.define.mode.brash then
      lastDay = getkv("Mapedit_OnUse_brash_Statistics") or 0
      if 1 <= curDay - lastDay then
        setkv("Mapedit_OnUse_brash_Statistics", curDay)
      end
    elseif param.editMode == self.define.mode.area then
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

local MapEditView = Class("MapEditView", ClassList.UIBaseView)

function MapEditView:Create(param)
  return ClassList.MapEditView.new(param)
end

function MapEditView:Init()
  self.brushMode = getglobal("MapEditBrushMode")
  self.brushModeLeftModeSwitchBtn = getglobal("MapEditBrushModeLeftModeSwitchBtn")
  self.brushModeLeftModeSelectBox = getglobal("MapEditBrushModeLeftModeSelectBox")
  self.brushModeLeftParam = getglobal("MapEditBrushModeLeftParam")
  self.brushModeLeftParamTopBkg = getglobal("MapEditBrushModeLeftParamTopBkg")
  self.brushModeLeftParamBottomBkg = getglobal("MapEditBrushModeLeftParamBottomBkg")
  self.brushModeLeftParamSwitchBtn = getglobal("MapEditBrushModeLeftParamSwitchBtn")
  self.brushModeLeftParamSwitchBtn1 = getglobal("MapEditBrushModeLeftParamSwitchBtn1")
  self.brushModeLeftParamSwitchBtn2 = getglobal("MapEditBrushModeLeftParamSwitchBtn2")
  self.brushModeLeftParamSwitchBtn3 = getglobal("MapEditBrushModeLeftParamSwitchBtn3")
  self.brushModeLeftParamSwitchBtnName = getglobal("MapEditBrushModeLeftParamSwitchBtnName")
  self.brushModeLeftParamSwitchBtn1Name = getglobal("MapEditBrushModeLeftParamSwitchBtn1Name")
  self.brushModeLeftParamSwitchBtn2Name = getglobal("MapEditBrushModeLeftParamSwitchBtn2Name")
  self.brushModeLeftParamSwitchBtn3Name = getglobal("MapEditBrushModeLeftParamSwitchBtn3Name")
  self.brushModeLeftParamName = getglobal("MapEditBrushModeLeftParamName")
  self.brushModeBlockBtnIcon = getglobal("MapEditBrushModeLeftModeBlockBtnIcon")
  self.brushModeLeftParamControl = {
    getglobal("MapEditBrushModeLeftParam1"),
    getglobal("MapEditBrushModeLeftParam2"),
    getglobal("MapEditBrushModeLeftParam3"),
    getglobal("MapEditBrushModeLeftParam4")
  }
  self.constituencyMode = getglobal("MapEditConstituencyMode")
  self.areaInfoLongNum = getglobal("MapEditConstituencyModeAreaInfoLongNum")
  self.areaInfoWidthNum = getglobal("MapEditConstituencyModeAreaInfoWidthNum")
  self.areaInfoHeightNum = getglobal("MapEditConstituencyModeAreaInfoHeightNum")
  self.areaMoveFrame = getglobal("MapEditConstituencyModeMoveFrame")
  self.areaMoveFrame1Bar = getglobal("MapEditConstituencyModeMoveFrame1Bar")
  self.areaMoveFrame2Bar = getglobal("MapEditConstituencyModeMoveFrame2Bar")
  self.areaMoveFrame3Bar = getglobal("MapEditConstituencyModeMoveFrame3Bar")
  self.areaMoveFrame1BarName = getglobal("MapEditConstituencyModeMoveFrame1BarName")
  self.areaMoveFrame2BarName = getglobal("MapEditConstituencyModeMoveFrame2BarName")
  self.areaMoveFrame3BarName = getglobal("MapEditConstituencyModeMoveFrame3BarName")
  self.adjustmentBar = getglobal("MapEditRightFunctionFrameAdjustmentBar")
  self.adjustmentBarMapPro = getglobal("MapEditRightFunctionFrameAdjustmentBarPro")
  self.adjustmentBarMapNum = getglobal("MapEditRightFunctionFrameAdjustmentBarNum")
  self.RevokeBtn = getglobal("MapEditRightFunctionFrameRevoke")
  self.RevokeBtnNormal = getglobal("MapEditRightFunctionFrameRevokeNormal")
  self.RevocationBtn = getglobal("MapEditRightFunctionFrameRevocation")
  self.RevocationBtnNormal = getglobal("MapEditRightFunctionFrameRevocationNormal")
  self.switchModeBtn = getglobal("MapEditSwitchModeBtn")
  self.switchModeBtnIcon = getglobal("MapEditSwitchModeBtnIcon")
  self.switchModeBtnSmallIcon = getglobal("MapEditSwitchModeBtnSmallIcon")
  self.editExitBtn = getglobal("MapEditExitBtn")
  self.modeText = getglobal("MapEditModeText")
  self.curBrusBoxSelectIndex = 1
  self.functionBtnControl = {
    Btn = {
      [MAP_EDIT_MODE_BRUSH] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditBrushModeFunctionBtnsFillBtn"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditBrushModeFunctionBtnsCleanBtn"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditBrushModeFunctionBtnsReplaceBtn"),
        [MAP_EDIT_HANDLE_TYPE_SMOOTH] = getglobal("MapEditBrushModeFunctionBtnsSmoothBtn")
      },
      [MAP_EDIT_MODE_AREA] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditConstituencyModeFunctionBtnsFillBtn"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditConstituencyModeFunctionBtnsCleanBtn"),
        [MAP_EDIT_HANDLE_TYPE_COPY] = getglobal("MapEditConstituencyModeFunctionBtnsCopyBtn"),
        [MAP_EDIT_HANDLE_TYPE_PASTE] = getglobal("MapEditConstituencyModeFunctionBtnsPasteBtn"),
        [MAP_EDIT_HANDLE_TYPE_MOVE] = getglobal("MapEditConstituencyModeFunctionBtnsMoveBtn"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditConstituencyModeFunctionBtnsSwapBtn"),
        [MAP_EDIT_HANDLE_TYPE_STACK] = getglobal("MapEditConstituencyModeFunctionBtnsPileBtn")
      }
    },
    Checked = {
      [MAP_EDIT_MODE_BRUSH] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditBrushModeFunctionBtnsFillBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditBrushModeFunctionBtnsCleanBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditBrushModeFunctionBtnsReplaceBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_SMOOTH] = getglobal("MapEditBrushModeFunctionBtnsSmoothBtnChecked")
      },
      [MAP_EDIT_MODE_AREA] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditConstituencyModeFunctionBtnsFillBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditConstituencyModeFunctionBtnsCleanBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_COPY] = getglobal("MapEditConstituencyModeFunctionBtnsCopyBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_PASTE] = getglobal("MapEditConstituencyModeFunctionBtnsPasteBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_MOVE] = getglobal("MapEditConstituencyModeFunctionBtnsMoveBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditConstituencyModeFunctionBtnsSwapBtnChecked"),
        [MAP_EDIT_HANDLE_TYPE_STACK] = getglobal("MapEditConstituencyModeFunctionBtnsPileBtnChecked")
      }
    },
    Forbidden = {
      [MAP_EDIT_MODE_BRUSH] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditBrushModeFunctionBtnsFillBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditBrushModeFunctionBtnsCleanBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditBrushModeFunctionBtnsReplaceBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_SMOOTH] = getglobal("MapEditBrushModeFunctionBtnsSmoothBtnForbidden")
      },
      [MAP_EDIT_MODE_AREA] = {
        [MAP_EDIT_HANDLE_TYPE_FILL] = getglobal("MapEditConstituencyModeFunctionBtnsFillBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_CLEAR] = getglobal("MapEditConstituencyModeFunctionBtnsCleanBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_COPY] = getglobal("MapEditConstituencyModeFunctionBtnsCopyBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_PASTE] = getglobal("MapEditConstituencyModeFunctionBtnsPasteBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_MOVE] = getglobal("MapEditConstituencyModeFunctionBtnsMoveBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_REPLACE] = getglobal("MapEditConstituencyModeFunctionBtnsSwapBtnForbidden"),
        [MAP_EDIT_HANDLE_TYPE_STACK] = getglobal("MapEditConstituencyModeFunctionBtnsPileBtnForbidden")
      }
    }
  }
end

function MapEditView:BrushModeSelectBtnLayout(param)
  if not param then
    return
  end
  for i = 1, param.maxNum / 2 + 1 do
    for j = 1, 2 do
      if i == 4 and j == 2 then
        break
      end
      local btnObj = self:GetChild("Btn" .. 2 * (i - 1) + j, self.brushModeLeftModeSelectBox)
      local btnIcon = self:GetChild("Icon", btnObj)
      btnIcon:SetTextureHuiresXml("ui/mobile/texture0/ingame.xml")
      if j == 1 then
        btnIcon:SetSize(param.icon[2 * (i - 1) + j].width, param.icon[2 * (i - 1) + j].height)
        btnIcon:SetTexUV(param.icon[2 * (i - 1) + j].name)
        btnObj:SetPoint("topleft", "MapEditBrushModeLeftModeSelectBoxPlane", "topleft", 0, (i - 1) * 54 + 9 * (i - 1))
      else
        btnIcon:SetSize(param.icon[2 * (i - 1) + j].width, param.icon[2 * (i - 1) + j].height)
        btnIcon:SetTexUV(param.icon[2 * (i - 1) + j].name)
        btnObj:SetPoint("topright", "MapEditBrushModeLeftModeSelectBoxPlane", "topright", 0, (i - 1) * 54 + 9 * (i - 1))
      end
    end
  end
end

function MapEditView:UpdateBrusBoxSelectState(index)
  local curChecked = self:GetChild("Btn" .. self.curBrusBoxSelectIndex .. "Checked", self.brushModeLeftModeSelectBox)
  if not curChecked:IsShown() and index == self.curBrusBoxSelectIndex then
    curChecked:Show()
    return
  end
  if index ~= self.curBrusBoxSelectIndex then
    curChecked:Hide()
    local checked = self:GetChild("Btn" .. index .. "Checked", self.brushModeLeftModeSelectBox)
    checked:Show()
    self.curBrusBoxSelectIndex = index
    if index == 1 then
      self.brushModeLeftModeSelectBox:setCurOffsetY(0)
    end
  end
end

function MapEditView:SetBlockBtnIcon(blockId)
  SetItemIcon(self.brushModeBlockBtnIcon, blockId)
end

function MapEditView:ShowBrushModeParamView(isShow)
  if isShow then
    self.brushModeLeftModeSwitchBtn:Hide()
    self.brushModeLeftParam:Show()
  else
    self.brushModeLeftModeSwitchBtn:Show()
    self.brushModeLeftParam:Hide()
  end
end

function MapEditView:BrushModeParamViewIsShow()
  return self.brushModeLeftParam:IsShown()
end

function MapEditView:UpdateParamView(param, shapeType, brashPropInfo)
  if not param and not brashPropInfo then
    return
  end
  local topBkgHeight = 208
  local bottomBkgHeight = 132
  local showNum = 0
  local intervalSize = 50
  self.brushModeLeftParamName:SetText(GetS(param.name))
  for i = 1, self.define.brushModeSelectConfig.barMaxNum do
    if param["bar" .. i] then
      local bar = self:GetChild("Bar", self.brushModeLeftParamControl[i])
      local barName = self:GetChild("BarName", self.brushModeLeftParamControl[i])
      local maxVal = param["bar" .. i].maxVal
      local minVal = param["bar" .. i].minVal
      local barType = param["bar" .. i].type
      bar:SetMaxValue(maxVal)
      bar:SetMinValue(minVal)
      bar:SetClientString(barType)
      bar:SetValue(brashPropInfo[barType] or minVal)
      self.brushModeLeftParamControl[i]:Show()
      barName:SetText(GetS(param["bar" .. i].nameid))
      if i ~= 4 then
        self.brushModeLeftParamControl[i]:SetPoint("top", "MapEditBrushModeLeftParam", "top", 0, intervalSize + showNum * 52)
      end
      showNum = showNum + 1
    else
      self.brushModeLeftParamControl[i]:Hide()
      if i == 4 then
        bottomBkgHeight = bottomBkgHeight - intervalSize
      else
        topBkgHeight = topBkgHeight - intervalSize
      end
    end
  end
  if param.switch then
    self:SetBrushModeParamSwitchBtnState(self.brushModeLeftParamSwitchBtn, brashPropInfo[param.switch.type])
    self.brushModeLeftParamSwitchBtn:Show()
    self.brushModeLeftParamSwitchBtnName:SetText(GetS(param.switch.nameid))
  else
    self.brushModeLeftParamSwitchBtn:Hide()
    bottomBkgHeight = bottomBkgHeight - intervalSize
  end
  for i = 1, self.define.brushModeSelectConfig.btnMaxNum do
    if shapeType == MAP_EDIT_SHAPE_TYPE_POINTPLANE then
      self["brushModeLeftParamSwitchBtn" .. i]:Show()
      self["brushModeLeftParamSwitchBtn" .. i .. "Name"]:SetText(GetS(param["switch" .. i].nameid))
      topBkgHeight = topBkgHeight + intervalSize
    else
      self["brushModeLeftParamSwitchBtn" .. i]:Hide()
    end
  end
  if shapeType == MAP_EDIT_SHAPE_TYPE_POINTPLANE then
    self:UpdateTwoPointSwitchBtnState(brashPropInfo.pointplaneDir, true)
  end
  self.brushModeLeftParamTopBkg:SetHeight(topBkgHeight)
  if not param.switch and not param.bar4 then
    self.brushModeLeftParamBottomBkg:Hide()
  else
    self.brushModeLeftParamBottomBkg:Show()
    self.brushModeLeftParamBottomBkg:SetHeight(bottomBkgHeight)
  end
end

function MapEditView:UpdateTwoPointSwitchBtnState(dir)
  local index = 1
  if dir == MAP_EDIT_DIR_X then
    index = 1
  elseif dir == MAP_EDIT_DIR_Y then
    index = 2
  else
    index = 3
  end
  for i = 1, self.define.brushModeSelectConfig.btnMaxNum do
    local curBtnObj = self:GetChild(i, self.brushModeLeftParamSwitchBtn)
    if i == index then
      self:SetBrushModeParamSwitchBtnState(curBtnObj, true)
    else
      self:SetBrushModeParamSwitchBtnState(curBtnObj, false)
    end
  end
end

function MapEditView:SetParamBarValue(barObj, value)
  if not barObj or not value then
    return
  end
  local maxValue = barObj:GetMaxValue()
  local minValue = barObj:GetMinValue()
  if value > maxValue or value < minValue then
    return
  end
  local barNum = self:GetChild("Num", barObj)
  local barPro = self:GetChild("Pro", barObj)
  barNum:SetText(value)
  barObj:SetValue(value)
  local width = math.floor(194 * ((value - minValue) / (maxValue - minValue)))
  width = width == 0 and 1 or width
  barPro:SetWidth(width)
end

function MapEditView:SetBrushModeParamSwitchBtnState(btnObj, isOpen)
  if btnObj then
    local descObj = self:GetChild("Desc", btnObj)
    local pointObj = self:GetChild("Point", btnObj)
    local bkgObj = self:GetChild("Bkg", btnObj)
    local btnName = btnObj:GetName()
    if isOpen then
      bkgObj:SetTexUV("board_switch_open")
      descObj:SetText(GetS(21742))
      pointObj:SetPoint("right", btnName, "right", 0, 2)
    else
      bkgObj:SetTexUV("board_tips_price")
      descObj:SetText(GetS(21743))
      pointObj:SetPoint("left", btnName, "left", 0, 2)
    end
  else
    print("not btnObj")
  end
end

function MapEditView:SwitchModeUpdateView(type)
  if type == self.define.mode.brash then
    self.modeText:SetText(GetS(25014) .. GetS(25015))
    self.constituencyMode:Hide()
    self.brushMode:Show()
    self.switchModeBtnIcon:SetTexUV("icon_brush")
    self.switchModeBtnIcon:SetSize(35, 50)
    self.switchModeBtnSmallIcon:SetTexUV("icon_area_edit")
    self.switchModeBtnSmallIcon:SetSize(20, 22)
    self.switchModeBtn:SetPoint("right", "MapEditBrushModeFunctionBtns", "left", 0, 0)
    self.editExitBtn:SetPoint("left", "MapEditBrushModeFunctionBtns", "right", 0, 0)
  else
    self.modeText:SetText(GetS(25014) .. GetS(25016))
    self.brushMode:Hide()
    self.constituencyMode:Show()
    self.switchModeBtnIcon:SetTexUV("icon_area_edit")
    self.switchModeBtnIcon:SetSize(50, 56)
    self.switchModeBtnSmallIcon:SetTexUV("icon_brush")
    self.switchModeBtnSmallIcon:SetSize(15, 21)
    self.switchModeBtn:SetPoint("right", "MapEditConstituencyModeFunctionBtns", "left", 0, 0)
    self.editExitBtn:SetPoint("left", "MapEditConstituencyModeFunctionBtns", "right", 0, 0)
  end
end

function MapEditView:UpdateAreaInfo(length, width, height)
  if length then
    self.areaInfoLongNum:SetText(length > self.define.preLimit.selectArea.length and self.define.preLimit.selectArea.length or length)
  end
  if width then
    self.areaInfoWidthNum:SetText(width > self.define.preLimit.selectArea.width and self.define.preLimit.selectArea.width or width)
  end
  if height then
    self.areaInfoHeightNum:SetText(height > self.define.preLimit.selectArea.height and self.define.preLimit.selectArea.height or height)
  end
end

function MapEditView:InitAreaMoveView()
  for i = 1, self.define.area.moveDefaultParam.barMaxNum do
    local barInfo = self.define.area.moveDefaultParam["bar" .. i]
    local bar = self["areaMoveFrame" .. i .. "Bar"]
    bar:SetMaxValue(barInfo.maxVal)
    bar:SetMinValue(barInfo.minVal)
    bar:SetClientString(barInfo.type)
    self:SetParamBarValue(bar, barInfo.minVal)
    self["areaMoveFrame" .. i .. "BarName"]:SetText(barInfo.name)
  end
end

function MapEditView:ShowAreaMoveView(isShow, barParam)
  if isShow then
    self.areaMoveFrame:Show()
    if barParam then
      for i = 1, self.define.area.moveDefaultParam.barMaxNum do
        local barType = self.define.area.moveDefaultParam["bar" .. i].type
        local curBar = self["areaMoveFrame" .. i .. "Bar"]
        if barParam[barType] then
          self:SetParamBarValue(curBar, barParam[barType])
        end
      end
    end
  else
    self.areaMoveFrame:Hide()
  end
end

function MapEditView:MoveFrameIsShown()
  return self.areaMoveFrame:IsShown()
end

function MapEditView:ShowAdjustmentBarView()
  if self.adjustmentBar:IsShown() then
    self.adjustmentBar:Hide()
  else
    self.adjustmentBar:Show()
  end
end

function MapEditView:InitAdjustmentBar()
  self.adjustmentBar:SetMaxValue(self.define.adjustmentBarConfig.distanceMax)
  self.adjustmentBar:SetMinValue(self.define.adjustmentBarConfig.distanceMin)
  self:SetAdjustmentBarPro(self.define.adjustmentBarConfig.distanceMin)
end

function MapEditView:SetAdjustmentBarPro(value)
  if not value then
    return
  end
  local maxValue = self.adjustmentBar:GetMaxValue()
  local minValue = self.adjustmentBar:GetMinValue()
  if value > maxValue or value < minValue then
    return
  end
  self.adjustmentBarMapNum:SetText(value)
  self.adjustmentBar:SetValue(value)
  local maxValue = self.adjustmentBar:GetMaxValue()
  local minValue = self.adjustmentBar:GetMinValue()
  local height = math.floor(self.define.adjustmentBarConfig.adjustmentBarHeight * ((value - minValue) / (maxValue - minValue)))
  height = height <= 0 and 1 or height
  self.adjustmentBarMapPro:SetHeight(height)
end

function MapEditView:UpdateUnRevokeBtnState()
  if MapEditManager:CanRevokeCmd() then
    self.RevokeBtnNormal:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
    self.RevokeBtnNormal:SetTexUV("operating_board_s.png")
    self.RevokeBtn:Enable()
  else
    self.RevokeBtnNormal:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    self.RevokeBtnNormal:SetTexUV("img_bd_black50_circle.png")
    self.RevokeBtn:Disable()
  end
  if MapEditManager:CanRecoverCmd() then
    self.RevocationBtnNormal:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
    self.RevocationBtnNormal:SetTexUV("operating_board_s.png")
    self.RevocationBtn:Enable()
  else
    self.RevocationBtnNormal:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    self.RevocationBtnNormal:SetTexUV("img_bd_black50_circle.png")
    self.RevocationBtn:Disable()
  end
end

function MapEditView:WheelSetAdjustmentBar(value)
  if self.adjustmentBar:IsShown() then
    local curValue = self.adjustmentBar:GetValue()
    self:SetAdjustmentBarPro(curValue + value)
  end
end

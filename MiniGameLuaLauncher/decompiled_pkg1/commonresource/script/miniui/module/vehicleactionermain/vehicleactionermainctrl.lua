local vehicleActionerMainCtrl = Class("vehicleActionerMainCtrl", ClassList.UIBaseCtrl)

function vehicleActionerMainCtrl:Create(param)
  return ClassList.vehicleActionerMainCtrl.new(param)
end

function vehicleActionerMainCtrl:Init(param)
  self.super:Init(param)
  self.define.MAX_LINE_NUM = 64
  self.define.DEFAULT_LINE_NUM = 1
  self.define.MAX_COLUMN_NUM = 8
  self.define.BanState = {Active = 0, Baned = 1}
  self.define.scaleSliderCmd = {
    min = 0.2,
    max = 10,
    unit = 0.2
  }
  self.define.ropeSliderCmd = {
    min = 0,
    max = 15,
    unit = 1
  }
  self.define.angleSliderCmd_90 = {
    min = -90,
    max = 90,
    unit = 15
  }
  self.define.angleSliderCmd_360 = {
    min = -360,
    max = 360,
    unit = 15
  }
end

function vehicleActionerMainCtrl:Start()
  self.super:Start()
  self.view.define = self.define
  self.view.model = self.model
end

function vehicleActionerMainCtrl:Refresh()
  self.super:Refresh()
  setCanShowTips_PC(false)
  self.view:InitView()
  self.model:InitData()
  local jsonstr = OpenContainer:getActionerDataStr()
  if jsonstr then
    self.model:UpdateData(jsonstr)
  end
  self.view:InitListViewFrame()
  self.view:Refresh(self.model:GetByKey("DataStruct"), self.model:GetByKey("LoopRunning"), self.model:GetByKey("perRunTime"))
  self:RunTimeOnValueChanged()
end

function vehicleActionerMainCtrl:Reset()
  self.super:Reset()
  CloseCommonHelp()
  setCanShowTips_PC(true)
  ShowMainFrame()
end

function vehicleActionerMainCtrl:FGUIHandleEvent(eventName)
end

function vehicleActionerMainCtrl:CloseBtnClicked()
  self.view:CloseSetFrame_UI()
  GetInst("MiniUIManager"):CloseUI("vehicleActionerMainAutoGen", true)
end

function vehicleActionerMainCtrl:CloseSetAngleFrame()
  self.view:CloseSetFrame_UI()
end

function vehicleActionerMainCtrl:HelpBtnClicked()
  self.view:CloseSetFrame_UI()
  OpenCommonHelp(nil, GenerateUBBStr(GetS(12304)), FS_MEDIUM, 11)
end

function vehicleActionerMainCtrl:RunTimeOnValueChanged()
  local val = self.view.widgets.setScaleSlider:getValue()
  local changeValue = string.format("%.1f", self.define.scaleSliderCmd.unit * val)
  self.model:SetByKey("perRunTime", tonumber(changeValue))
  self.view:RunTimeOnValueChanged_UI(changeValue)
end

function vehicleActionerMainCtrl:RunTimeLeftBtnClicked()
  local bar = self.view.widgets.setScaleSlider
  bar:setValue(math.max(bar:getValue() - 1, self.define.scaleSliderCmd.min / self.define.scaleSliderCmd.unit))
  self:RunTimeOnValueChanged()
end

function vehicleActionerMainCtrl:RunTimeRightBtnClicked()
  local bar = self.view.widgets.setScaleSlider
  bar:setValue(math.min(bar:getValue() + 1, self.define.scaleSliderCmd.max / self.define.scaleSliderCmd.unit))
  self:RunTimeOnValueChanged()
end

function vehicleActionerMainCtrl:ResetBtnClicked()
  self.view:CloseSetFrame_UI()
  self.model:ResetData()
  self.view:InitListViewFrame()
  self.view:Refresh(self.model:GetByKey("DataStruct"), self.model:GetByKey("LoopRunning"), self.model:GetByKey("perRunTime"))
  self:RunTimeOnValueChanged()
end

function vehicleActionerMainCtrl:LoopBtnClicked()
  local oldvalue = self.model:GetByKey("LoopRunning")
  self.model:SetByKey("LoopRunning", not oldvalue)
  self.view:LoopBtnClicked_UI(self.model:GetByKey("LoopRunning"))
end

function vehicleActionerMainCtrl:UnitBtnClicked(obj, index, column, cell)
  local line = index
  local banmap = self.model:GetByKey("BanMap")
  if banmap[line] == nil then
  end
  local isBan = self.define.BanState.Baned == banmap[line] and true or false
  if isBan then
    self:ActiveLineBtnClicked(line, cell)
  end
  local datastruct = self.model:GetByKey("DataStruct")
  local curUnit = {
    x = column,
    y = line,
    id = datastruct[column].id,
    value = datastruct[column].val[line]
  }
  self.model:SetByKey("CurUnitBtn", curUnit)
  local info = curUnit
  if info.id == BLOCK_PRISMATIC_JOINT or info.id == BLOCK_MECHA_SLIDER then
    if info.value == 0 then
      self.model:UpdateUnitBtnInfo(info.x, info.y, 1)
    elseif info.value == 1 then
      self.model:UpdateUnitBtnInfo(info.x, info.y, 0)
    end
    self.view:UpdatePartCellInfo(index, self.model:GetByKey("DataStruct"), cell, self.model:GetByKey("BanMap"))
    self.view:CloseSetFrame_UI()
  else
    self.view:UpdateFrameAfterChooseUnit(obj, info, cell, column)
  end
end

function vehicleActionerMainCtrl:SaveBtnClicked()
  local isLoop = self.model:GetByKey("LoopRunning")
  local runTime = self.model:GetByKey("perRunTime")
  local BanList = self.model:GetByKey("BanList")
  local parts = self.model:GetByKey("DataStruct")
  local bstr = ""
  local divide = ","
  for i = 1, #BanList do
    local idx = BanList[i] - 1
    bstr = bstr .. tostring(idx) .. divide
  end
  local astr = ""
  local istr = ""
  local pstr = ""
  divide = ","
  for i = 1, #parts do
    local partdata = parts[i]
    istr = istr .. tostring(parts[i].id) .. divide
    pstr = pstr .. tostring(parts[i].x) .. divide .. tostring(parts[i].y) .. divide .. tostring(parts[i].z) .. divide
    for j = 1, self.define.MAX_LINE_NUM do
      astr = astr .. tostring(partdata.val[j]) .. divide
    end
  end
  local t = {
    loopstate = isLoop,
    runtime = runTime,
    bantable = bstr,
    actiontable = astr,
    idtable = istr,
    postable = pstr
  }
  local savestr = JSON:encode(t)
  OpenContainer:updateActionerData(savestr)
  self:CloseBtnClicked()
end

function vehicleActionerMainCtrl:AngleBarOnValueChanged()
  local curBtnInfo = self.model:GetByKey("CurUnitBtn")
  local value = self.view.widgets.setAngleSlider:getValue()
  if curBtnInfo.id == BLOCK_MECHA_ROTATE or curBtnInfo.id == BLOCK_REVOLUTE_JOINT then
    value = (value - self.define.angleSliderCmd_360.max / self.define.angleSliderCmd_360.unit) * self.define.angleSliderCmd_360.unit
  elseif curBtnInfo.id == BLOCK_JOINT_T_REVOLUTE then
    value = (value - self.define.angleSliderCmd_90.max / self.define.angleSliderCmd_90.unit) * self.define.angleSliderCmd_90.unit
  end
  self.view:AngleBarOnValueChanged_UI(value, curBtnInfo)
  self.model:UpdateUnitBtnInfo(curBtnInfo.x, curBtnInfo.y, value)
  local datastruct = self.model:GetByKey("DataStruct")
  if datastruct[curBtnInfo.x] then
    datastruct[curBtnInfo.x].val[curBtnInfo.y] = value
  end
  self.model:SetByKey("DataStruct", datastruct)
  local cell = self.view:findCell(curBtnInfo.y)
  if cell then
    self.view:UpdatePartCellInfo(curBtnInfo.y, self.model:GetByKey("DataStruct"), cell, self.model:GetByKey("BanMap"))
  end
end

function vehicleActionerMainCtrl:SetAngleLeftBtnClicked()
  local bar = self.view.widgets.setAngleSlider
  bar:setValue(math.max(bar:getValue() - 1, 0))
  self:AngleBarOnValueChanged()
end

function vehicleActionerMainCtrl:SetAngleRightBtnClicked()
  local curBtnInfo = self.model:GetByKey("CurUnitBtn")
  local bar = self.view.widgets.setAngleSlider
  if curBtnInfo.id == BLOCK_MECHA_ROTATE or curBtnInfo.id == BLOCK_REVOLUTE_JOINT then
    bar:setValue(math.min(bar:getValue() + 1, self.define.angleSliderCmd_360.max / self.define.angleSliderCmd_360.unit * 2))
  elseif curBtnInfo.id == BLOCK_JOINT_T_REVOLUTE then
    bar:setValue(math.min(bar:getValue() + 1, self.define.angleSliderCmd_90.max / self.define.angleSliderCmd_90.unit * 2))
  end
  self:AngleBarOnValueChanged()
end

function vehicleActionerMainCtrl:RopeBarOnValueChanged()
  local curBtnInfo = self.model:GetByKey("CurUnitBtn")
  local value = self.view.widgets.setRopeSlider:getValue()
  self.view:RopeBarOnValeChanged_UI(value, curBtnInfo)
  self.model:UpdateUnitBtnInfo(curBtnInfo.x, curBtnInfo.y, value)
  local datastruct = self.model:GetByKey("DataStruct")
  if datastruct[curBtnInfo.x] then
    datastruct[curBtnInfo.x].val[curBtnInfo.y] = value
  end
  self.model:SetByKey("DataStruct", datastruct)
  local cell = self.view:findCell(curBtnInfo.y)
  if cell then
    self.view:UpdatePartCellInfo(curBtnInfo.y, self.model:GetByKey("DataStruct"), cell, self.model:GetByKey("BanMap"))
  end
end

function vehicleActionerMainCtrl:SetRopeLeftBtnClicked()
  local bar = self.view.widgets.setRopeSlider
  bar:setValue(math.max(bar:getValue() - 1, self.define.ropeSliderCmd.min / self.define.ropeSliderCmd.unit))
  self:RopeBarOnValueChanged()
end

function vehicleActionerMainCtrl:SetRopeRightBtnClicked()
  local bar = self.view.widgets.setRopeSlider
  bar:setValue(math.min(bar:getValue() + 1, self.define.ropeSliderCmd.max / self.define.ropeSliderCmd.unit))
  self:RopeBarOnValueChanged()
end

function vehicleActionerMainCtrl:ActiveLineBtnClicked(index, cell)
  local banmap = self.model:GetByKey("BanMap")
  if banmap[index] == nil then
  end
  local isBan = self.define.BanState.Baned == banmap[index] and true or false
  if isBan then
    self.model:DeleteBanLine(index)
  else
    self.model:AddBanLine(index)
  end
  self.view:UpdatePartCellInfo(index, self.model:GetByKey("DataStruct"), cell, self.model:GetByKey("BanMap"))
end

function vehicleActionerMainCtrl:Btn_emptyClick()
  self.view:CloseSetFrame_UI()
end

return vehicleActionerMainCtrl

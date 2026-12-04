local DeveloperRuntimeInfoCtrl = Class("DeveloperRuntimeInfoCtrl", ClassList.UIBaseCtrl)

function DeveloperRuntimeInfoCtrl:Create(param)
  print("DeveloperRuntimeInfoCtrl:Create:")
  return ClassList.DeveloperRuntimeInfoCtrl.new(param)
end

function DeveloperRuntimeInfoCtrl:CalculateColor(src, desc)
  local setColor = {
    r = 0,
    g = 0,
    b = 0
  }
  for k, v in pairs(src) do
    if k and v then
      local s = src[k]
      local d = desc[k]
      local x = math.ceil(255 * d / s)
      setColor[k] = x
    end
  end
  return setColor
end

function DeveloperRuntimeInfoCtrl:Init(param)
  print("DeveloperRuntimeInfoCtrl:Init:")
  getglobal("DeveloperRuntimeInfo"):setUpdateTime(1)
  self.define.centerItemCount = 200
  self.define.centerItemChildCount = 60
  self.define.centerItemChildParamCount = 7
  self.define.groupTypeHeight = 40
  self.define.groupbtnHeight = 57
  self.define.childItemHeight = 56
  self.define.infoTriggerHeight = 55
  self.define.varItemCount = 100
  self.define.varLineHeight = 24
  self.define.scriptFilterItemCount = 50
  self.define.libraryType = {
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "monster"},
    {configName = "buffdef"},
    {configName = "triggeract"},
    {
      configName = "particledef"
    },
    {configName = "sounddef"},
    {},
    {},
    {},
    {},
    {configName = "coustomUI"},
    {configName = "elementID"},
    {configName = "textureID"},
    {configName = "pageIndex"},
    {configName = "qqMusicId"}
  }
  self.define.textColor = {
    red = "e91515",
    green = "01c210",
    blue = "017cc2",
    black = "373630",
    orange = "e96415"
  }
  self.define.erroriconColor = {
    ok = {
      src = {
        r = 55,
        g = 54,
        b = 49
      },
      desc = {
        r = 1,
        g = 194,
        b = 16
      },
      set = {
        r = 0,
        g = 0,
        b = 0
      }
    },
    error = {
      src = {
        r = 55,
        g = 54,
        b = 49
      },
      desc = {
        r = 233,
        g = 21,
        b = 21
      },
      set = {
        r = 0,
        g = 0,
        b = 0
      }
    }
  }
  self.define.runtimeItemFactor = 1000
  self.varUpdate = {}
  self.varUpdate.Rate = 3
  self.varUpdate.Tick = 0
  scriptprintDataMgr:SetScriptCtrl(self)
end

function DeveloperRuntimeInfoCtrl:Reset()
  self.varUpdate.Tick = 0
  self.view:Reset()
end

function DeveloperRuntimeInfoCtrl:Update()
  self.varUpdate.Tick = self.varUpdate.Tick + 1
  if self.varUpdate.Tick >= self.varUpdate.Rate then
    self.varUpdate.Tick = 0
    self:UpdateVarList()
  end
end

function DeveloperRuntimeInfoCtrl:Refresh()
  print("DeveloperRuntimeInfoCtrl:Refresh:")
  local param = self.model:GetIncomingParam()
  local owid = param and param.owid or 0
  self.view:InitLeftTabView()
  self.model:CheckIsNeededClearState(owid)
  self.model:OrganizeDataList()
  self.model:OrganizeInfoDataList()
  self.model:InitGroupFoldState()
  self.model:GetBlockList()
  self.model:OrganizeBlockDataList()
  self.model:InitBlockGroupFoldState()
  self:UpdateGroupList()
  self.view:InfoListGotoBottom()
  self:UpdateVarList()
  if param.blockedit then
    getglobal("DeveloperRuntimeInfoDebugBtn"):Show()
    self:DebugBtnClick(true)
  else
    getglobal("DeveloperRuntimeInfoDebugBtn"):Hide()
  end
  local ix = 1
  local info = self.model:GetBlockInfo()
  if next(info) then
    ix = 3
  end
  self.model:SetLabelState(ix)
  self:UpdatePage(ix)
end

function DeveloperRuntimeInfoCtrl:LabelBtnClick()
  local id = this:GetClientID()
  self:UpdatePage(id)
end

function DeveloperRuntimeInfoCtrl:UpdatePage(id)
  self.model:SetLabelState(id)
  self.view:UpdateLabelBtnState(id)
  self.view:SwitchPage(id)
  if id == 2 then
    self:UpdateScriptLogFrame()
  else
    self:UpdateGroupList()
  end
end

function DeveloperRuntimeInfoCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperRuntimeInfoCtrl:ClearBtnClicked()
  local curPage = self.model:GetLabelState()
  if 2 == curPage then
    scriptprintDataMgr:ClearLog()
    self:UpdateScriptLogFrame()
  else
    ScriptSupportDebug:clearLog()
    self.model:OrganizeInfoDataList()
    self.model:OrganizeBlockDataList()
    self:UpdateGroupList()
  end
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_TickBtnClicked()
  if self.model:GetLabelState() == 1 then
    self.model:SwitckTickState()
  else
    self.model:SwitckBlockTickState()
  end
  self:UpdateGroupList()
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_GroupBtnClicked()
  local modix = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local groupIndex = this:GetParentFrame():GetClientID() + 1
  if self.model:GetLabelState() == 1 then
    self.model:SwitchGroupFoldState(modix, groupIndex)
  else
    self.model:SwitchBlockGroupFoldState(modix, groupIndex)
  end
  self:UpdateGroupList()
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_GroupTickBtnClicked()
  local modix = this:GetParentFrame():GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local groupIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  if self.model:GetLabelState() == 1 then
    self.model:SwitchGroupTickState(modix, groupIndex)
  else
    self.model:SwitchBlockGroupTickState(modix, groupIndex)
  end
  self:UpdateGroupList()
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_ChildBtnClicked()
  local modix = this:GetParentFrame():GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local groupIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  local childix = this:GetClientID() + 1
  if self.model:GetLabelState() == 1 then
    self.model:SetCurSelectedIndex(modix, groupIndex, childix)
  else
    self.model:SetCurBlockSelectedIndex(modix, groupIndex, childix)
  end
  self:UpdateGroupList()
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_ChildTickBtnClicked()
  local modix = this:GetParentFrame():GetParentFrame():GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local groupIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local childix = this:GetParentFrame():GetClientID() + 1
  if self.model:GetLabelState() == 1 then
    self.model:SwitchGroupTickState(modix, groupIndex, childix)
  else
    self.model:SwitchBlockGroupTickState(modix, groupIndex, childix)
  end
  self:UpdateGroupList()
end

function DeveloperRuntimeInfoCtrl:UpdateGroupList()
  if self.model:GetLabelState() == 1 then
    local foldList, tickList = self.model:GetGroupFoldState()
    local filterTickState = self.model:GetTickState()
    local curSelectedIndex = self.model:GetCurSelectedIndex()
    local infoFoldList = self.model:GetInfoFoldState()
    local allGroupData = self.model:GetGroupData()
    local allInfoData = self.model:GetInfoData()
    self.view:UpdateGroupList(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
    self.view:UpdateInfoList(allGroupData, allInfoData, infoFoldList, tickList, curSelectedIndex)
  elseif self.model:GetLabelState() == 3 then
    local foldList, tickList = self.model:GetBlockGroupFoldState()
    local filterTickState = self.model:GetBlockTickState()
    local curSelectedIndex = self.model:GetCurBlockSelectedIndex()
    local infoFoldList = self.model:GetBlockInfoFoldState()
    local allGroupData = self.model:GetBlockInfo()
    local allInfoData = self.model:GetBlockDataInfo()
    self.view:UpdateBlockInfoList(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
    local groupdata = self.model:GetBlockTriggerInfo()
    self.view:UpdateBlockRundataList(allGroupData, groupdata, allInfoData, infoFoldList, tickList, curSelectedIndex)
  end
end

function DeveloperRuntimeInfoCtrl:UpdateInfoList()
  if self.model:GetLabelState() == 1 then
    local foldList, tickList = self.model:GetGroupFoldState()
    local allGroupData = self.model:GetGroupData()
    local curSelectedIndex = self.model:GetCurSelectedIndex()
    local infoFoldList = self.model:GetInfoFoldState()
    local allInfoData = self.model:GetAllBlockDataInfo()
    self.view:UpdateInfoList(allGroupData, allInfoData, infoFoldList, tickList, curSelectedIndex)
  else
    local foldList, tickList = self.model:GetBlockGroupFoldState()
    local filterTickState = self.model:GetBlockTickState()
    local curSelectedIndex = self.model:GetCurBlockSelectedIndex()
    local infoFoldList = self.model:GetBlockInfoFoldState()
    local allGroupData = self.model:GetBlockInfo()
    local allInfoData = self.model:GetBlockDataInfo()
    self.view:UpdateBlockInfoList(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
    local groupdata = self.model:GetBlockTriggerInfo()
    self.view:UpdateBlockRundataList(allGroupData, groupdata, allInfoData, infoFoldList, tickList, curSelectedIndex)
  end
end

function DeveloperRuntimeInfoCtrl:InfoList_BtnClicked()
  local itemIndex = this:GetParentFrame():GetClientID()
  local UUID = self.view:getUUIDByItemIndex(itemIndex)
  if self.model:GetLabelState() == 1 then
    self.model:SwitchInfoFoldState(UUID)
  else
    self.model:SwitchBlockInfoFoldState(UUID)
  end
  self:UpdateInfoList()
end

function DeveloperRuntimeInfoCtrl:UpdateVarList()
  local allVarData = self.model:GetVarData()
  self.view:UpdateVarList(allVarData)
end

function DeveloperRuntimeInfoCtrl:UpdateScriptLogFrame()
  local curPage = self.model:GetLabelState()
  if 2 == curPage then
    self.model:OrganizeTagList()
    local datastring, line = self.model:GetLogString()
    local tagList = self.model:GetTagList()
    local tagTickList = self.model:GetTagTickList()
    local tickstate = self.model:GetScriptFilterState()
    self.view:UpdateScriptLogFrame(datastring, line, tagList, tagTickList, tickstate)
  end
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_LogTagTickBtnClicked()
  local index = this:GetParentFrame():GetClientID()
  local state = self.model:GetTagTickState(index)
  self.model:SetTagTickState(index, not state)
  self:UpdateScriptLogFrame()
end

function DeveloperRuntimeInfoCtrl:TriggerFilter_ScriptFilterTickBtnClicked()
  local state = self.model:GetScriptFilterState()
  self.model:SetScriptFilterState(not state)
  self:UpdateScriptLogFrame()
end

function DeveloperRuntimeInfoCtrl:DebugBtnClick(brefish)
  local bopen = not ScriptSupportDebug:getDebugOnOff()
  if brefish then
    bopen = ScriptSupportDebug:getDebugOnOff()
  end
  local debugBtn_Point = getglobal("DeveloperRuntimeInfoDebugBtnPoint")
  local debugBtn_BkgOff = getglobal("DeveloperRuntimeInfoDebugBtnBkgOff")
  local debugBtn_Bkg = getglobal("DeveloperRuntimeInfoDebugBtnBkg")
  local debugBtn_desc = getglobal("DeveloperRuntimeInfoDebugBtnDesc")
  if bopen then
    debugBtn_Point:SetPoint("right", "DeveloperRuntimeInfoDebugBtn", "right", 0, 0)
    debugBtn_BkgOff:Hide()
    debugBtn_Bkg:Show()
    debugBtn_desc:SetText(GetS(21742))
  else
    debugBtn_Point:SetPoint("left", "DeveloperRuntimeInfoDebugBtn", "left", 0, 0)
    debugBtn_BkgOff:Show()
    debugBtn_Bkg:Hide()
    debugBtn_desc:SetText(GetS(15450))
  end
  if not brefish then
    ScriptSupportDebug:setDebugOnOff(bopen)
  end
end

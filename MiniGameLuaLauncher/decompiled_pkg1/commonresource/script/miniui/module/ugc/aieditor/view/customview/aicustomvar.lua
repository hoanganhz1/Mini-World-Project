local AICustomVar = ClassEx("AICustomVar")

function AICustomVar:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self.textPadding = 10
  self:LinkUI()
  self:RegisterEvent()
  self.varEdit = ClassList.AIVarEdit.new({
    root = param.editPanel,
    parent = self,
    cloudIcon = self.widgets.cloudIcon
  })
end

function AICustomVar:OnShow(param)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self._msgHandler:regByEventTab(self._EventList)
  self:InitVar(param)
end

function AICustomVar:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self._msgHandler:unregByEventTab(self._EventList)
  if self.varEdit then
    self.varEdit:OnHide()
  end
end

function AICustomVar:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.nameTextBtn = self.mainPanel:getChildByPath("nameTextBtn")
  self.widgets.nameText = self.widgets.nameTextBtn:getChildByPath("title")
  self.widgets.cloudIcon = self.mainPanel:getChildByPath("cloudIcon")
  self.widgets.bgImg = self.mainPanel:getChildByPath("bg")
  self.bgController = self.mainPanel:getController("cBG")
  local curColor = GetInst("VisualCodeInterface"):GetColorShowblockType(VisualCodeDef.ShowBlockType.VARLIB)
  if self.widgets.bgImg then
    self.widgets.bgImg:setColor(curColor)
  end
end

function AICustomVar:InitVar(data)
  self.paramData = data
  self:RefreshBlock("")
  if self.varEdit then
    self.varEdit:OnShow(data)
  end
end

function AICustomVar:OnSave()
  local varData = self.varEdit:GetVarDataForSave()
  if self.paramData.scope == AIDefine.AIVarlibType.BlackBorad then
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      if not self.paramData.isEdit then
        local uuid = project:CreateVariable(varData.paramID, varData.name, varData.defaultValSave)
        varData.varID = uuid
      else
        project:SetVariableInfo(varData.paramID, varData.varID, varData.name, varData.defaultValSave)
      end
    end
  else
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
    if not self.paramData.isEdit then
      if not SSLibVar:NewVar(self.paramData.scope, self.paramData.varType, varData.varID, varData.name, varData.defaultValSave, varData.isCloud) then
        print("VisualCode : NewVar Failed")
        return
      end
    else
      if not SSLibVar:CheckLibvaridValid(self.paramData.scope, self.paramData.varType, varData.varID) then
        print("VisualCode : EditVar Failed")
        return
      end
      if not SSLibVar:SetDataByCategory(varData.varID, varData.name, varData.defaultValSave, varData.isCloud) then
        print("VisualCode : EditVar Failed")
        return
      end
    end
    local wid = CurWorld and CurWorld:getOWID() or 0
    SSLibVar:Save(wid)
  end
  if not self.paramData.isEdit then
    self._msgHandler:dispatcher(VisualCodeDef.msg.CREATE_CUSTOM_VAR, varData)
  else
    self._msgHandler:dispatcher(VisualCodeDef.msg.SAVE_CUSTOM_VAR, varData)
  end
end

function AICustomVar:IsVisible()
  return self.mainPanel:isVisible()
end

function AICustomVar:EventTab()
  local switch = {
    [VisualCodeDef.msg.CUSTOMVIEW_NAMECHANGED] = function(eventName, param)
      self:OnCustomViewNameChanged(param)
    end
  }
  return switch
end

function AICustomVar:RegisterEvent()
  self.mainPanel:addEventListener(UIEventType_Click, function(context)
    self:OnNameClicked()
  end)
end

function AICustomVar:RefreshBlock(newName)
  if newName then
    self.widgets.nameText:setText(newName)
  end
  local textWidth = self.widgets.nameText:getWidth()
  local cloundIconWidth = self.widgets.cloudIcon:getWidth()
  local leftPadding = 24
  local rightPadding = 24
  local tiPadding = 12
  local width
  if self.widgets.cloudIcon:isVisible() then
    local contentWidth = textWidth + tiPadding + cloundIconWidth
    width = leftPadding + contentWidth + rightPadding
    self.mainPanel:setSize(width, 48)
    local centerLeftX = (width - contentWidth) / 2
    self.widgets.nameTextBtn:setX(centerLeftX)
    local iconX = centerLeftX + textWidth + tiPadding
    self.widgets.cloudIcon:setX(iconX)
  else
    width = leftPadding + textWidth + rightPadding
    self.mainPanel:setSize(width, 48)
    local centerLeftX = (width - textWidth) / 2
    self.widgets.nameTextBtn:setX(centerLeftX)
  end
end

function AICustomVar:OnCustomViewNameChanged(name)
  local text = name
  if not self.varEdit:CheckIsSameName(text) then
    self:RefreshBlock(text)
    self.varEdit:ChangeName(text, false)
    return true
  else
    local oriName = self.varEdit.varData.name
    self.widgets.nameText:setText(oriName)
    self:RefreshBlock(oriName)
    self.varEdit:ChangeName(oriName, true)
    return false
  end
  return true
end

function AICustomVar:OnNameClicked()
  local param = {
    maxCharLen = 21,
    emptyTips = GetS(15015)
  }
  param.oldText = self.widgets.nameText:getText()
  if self.type then
    param.maxCharLen = 21
    
    function param.callBack(text)
      if not self.varEdit:CheckIsSameName(text) then
        self:RefreshBlock(text)
        self.varEdit:ChangeName(text, true)
      end
      return true
    end
  end
  GetInst("UGCCommon"):InputTextView(param)
end

function AICustomVar:ChangeBG(isBool)
  if isBool then
    self.bgController:setSelectedIndex(1)
  else
    self.bgController:setSelectedIndex(0)
  end
end

function AICustomVar:SetCloudIconVisibility(visible)
  local isIconVisible = self.widgets.cloudIcon:isVisible()
  if isIconVisible == visible then
    return
  end
  if self.widgets.cloudIcon then
    self.widgets.cloudIcon:setVisible(visible)
    self:RefreshBlock()
  end
end

function AICustomVar:ProcessReportStringVar(varData)
  if not varData then
    return
  end
  if varData.isString then
    local libvarid = varData.varID
    local defstr = varData.defaultValSave
    if libvarid then
      if type(defstr) == "string" then
        if ScriptSupportReport and ScriptSupportReport.SyncLibvarSetString then
          ScriptSupportReport:SyncLibvarSetString(libvarid, defstr)
        end
      elseif type(defstr) == "table" and 0 < #defstr then
        local newStr = defstr[1]
        for i = 2, #defstr do
          if 0 < #defstr[i] then
            newStr = newStr .. ";" .. defstr[i]
          end
        end
        if ScriptSupportReport and ScriptSupportReport.SyncLibvarSetString then
          ScriptSupportReport:SyncLibvarSetString(libvarid, newStr)
        end
      end
    end
  end
end

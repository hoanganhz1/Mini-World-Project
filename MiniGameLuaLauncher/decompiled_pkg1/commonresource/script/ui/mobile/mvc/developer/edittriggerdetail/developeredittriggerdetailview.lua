local DeveloperEditTriggerDetailView = Class("DeveloperEditTriggerDetailView", ClassList.UIBaseView)

function DeveloperEditTriggerDetailView:Create(param)
  return ClassList.DeveloperEditTriggerDetailView.new(param)
end

function DeveloperEditTriggerDetailView:Init()
  self.titleWidget = getglobal("DeveloperEditTriggerDetailTriggerTitle")
  self.optionNameWidget = getglobal("DeveloperEditTriggerDetailOptionName")
  self.optionList = getglobal("DeveloperEditTriggerDetailOptionList")
  self.optionSwitchBtn = getglobal("DeveloperEditTriggerDetailSwitchBtn")
  self.optionPlayBtn = getglobal("DeveloperEditTriggerDetailPlayBtn")
  self.tempID = nil
end

function DeveloperEditTriggerDetailView:setDealMsg(deal)
  self.optionList:setDealMsg(deal)
end

function DeveloperEditTriggerDetailView:SetTitle(title)
  self.titleWidget:SetText(title)
end

function DeveloperEditTriggerDetailView:SetOptionName(optionName)
  self.optionNameWidget:SetText(optionName)
end

function DeveloperEditTriggerDetailView:SetOptionState(isUse)
  if isUse then
    self:GetChild("Check", self.optionSwitchBtn):Show()
  else
    self:GetChild("Check", self.optionSwitchBtn):Hide()
  end
end

function DeveloperEditTriggerDetailView:ClearAllOptionAndTextData()
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local text = self:GetChild("Text" .. i, self.optionList)
    option:SetClientID(i)
    text:SetClientID(i)
    option:SetClientUserData(1, 0)
    option:SetClientUserData(2, 0)
    text:SetClientUserData(1, 0)
    text:SetClientUserData(2, 0)
    option:SetPoint("topleft", "DeveloperEditTriggerDetailOptionListPlane", "topleft", self.define.firstOptionPosX, self.define.firstOptionPosY)
    text:SetPoint("topleft", "DeveloperEditTriggerDetailOptionListPlane", "topleft", self.define.firstOptionPosX, self.define.firstOptionPosY)
  end
  self.tempID = nil
end

function DeveloperEditTriggerDetailView:ClearAllOptionAndTextDataEx()
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local text = self:GetChild("Text" .. i, self.optionList)
    option:SetClientID(i)
    text:SetClientID(i)
    option:SetClientUserData(1, 0)
    option:SetClientUserData(2, 0)
    text:SetClientUserData(1, 0)
    text:SetClientUserData(2, 0)
  end
  self.tempID = nil
end

function DeveloperEditTriggerDetailView:HideAllOptionAndText()
  for i = 1, self.define.optionCount do
    self:GetChild("Option" .. i, self.optionList):Hide()
    self:GetChild("Option" .. i .. "OpenBtn", self.optionList):Show()
    self:GetChild("Option" .. i .. "CloseBtn", self.optionList):Hide()
    self:GetChild("Text" .. i, self.optionList):Hide()
  end
end

function DeveloperEditTriggerDetailView:HideAllChildOptionAndText(baseId)
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local text = self:GetChild("Text" .. i, self.optionList)
    local optionParentID = option:GetClientUserData(1)
    local textParentID = text:GetClientUserData(1)
    if optionParentID and optionParentID == baseId then
      option:Hide()
      local optionID = option:GetClientID()
      self:HideAllChildOptionAndText(optionID)
    end
    if textParentID and textParentID == baseId then
      text:Hide()
    end
  end
end

function DeveloperEditTriggerDetailView:ShowAllChildOptionAndText(baseId, stateList)
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local text = self:GetChild("Text" .. i, self.optionList)
    local optionParentID = option:GetClientUserData(1)
    local textParentID = text:GetClientUserData(1)
    if optionParentID and optionParentID == baseId then
      option:Show()
      local optionID = option:GetClientID()
      if stateList[optionID] then
        self:ShowAllChildOptionAndText(optionID, stateList)
      end
    end
    if textParentID and textParentID == baseId then
      text:Show()
    end
  end
end

function DeveloperEditTriggerDetailView:HideOption(curOptionIndex)
  self:GetChild("Option" .. curOptionIndex, self.optionList):Hide()
end

function DeveloperEditTriggerDetailView:UpdateListSize(isOrigin)
  if isOrigin then
    local TotalWidth = 200
    for idx = 1, self.define.optionCount do
      local option = self:GetChild("Option" .. idx, self.optionList)
      local text = self:GetChild("Text" .. idx, self.optionList)
      if option:IsShown() then
        TotalWidth = TotalWidth + option:GetWidth()
      end
      if text:IsShown() then
        TotalWidth = TotalWidth + text:GetWidth()
      end
    end
    if TotalWidth < self.define.optionList.baseWidth then
      TotalWidth = self.define.optionList.baseWidth
    end
    self:GetChild("Plane", self.optionList):SetSize(TotalWidth, self.define.optionList.baseHeight)
  else
    local curLevel = 0
    local lastWidget
    local lastIndex = 0
    for i = 1, self.define.optionCount do
      local option = self:GetChild("Option" .. i, self.optionList)
      local text = self:GetChild("Text" .. i, self.optionList)
      local optionID = option:GetClientID()
      if option:IsShown() then
        local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(optionID)
        if curLevel < level then
          curLevel = level
        end
        if i > lastIndex then
          i = lastIndex
          lastWidget = option
        end
      end
      if text:IsShown() and lastIndex < i then
        i = lastIndex
        lastWidget = text
      end
    end
    local width = self:GetListWidthByWidget(lastWidget)
    if curLevel * self.define.optionList.baseOffsetY > self.define.optionList.baseHeight then
      self:GetChild("Plane", self.optionList):SetSize(width, curLevel * self.define.optionList.baseOffsetY)
    else
      self:GetChild("Plane", self.optionList):SetSize(width, self.define.optionList.baseHeight)
    end
  end
end

function DeveloperEditTriggerDetailView:GetListWidthByWidget(widget)
  local width = self.define.optionList.baseWidth * 2
  return width
end

function DeveloperEditTriggerDetailView:ShowText(name, nameLen, curTextIndex, parentType, layOnIndex)
  if curTextIndex <= self.define.optionCount and layOnIndex <= self.define.optionCount then
    local curTextWidget = self:GetChild("Text" .. curTextIndex, self.optionList)
    if parentType == self.define.parentType.none then
      if layOnIndex == 0 then
        curTextWidget:SetPoint("topleft", "DeveloperEditTriggerDetailOptionListPlane", "topleft", self.define.firstOptionPosX, self.define.firstOptionPosY)
        curTextWidget:SetClientUserData(1, 0)
        curTextWidget:SetClientString("01")
      else
        curTextWidget:SetPoint("left", "DeveloperEditTriggerDetailOptionListOption" .. layOnIndex, "right", self.define.optionSpacingX, 0)
        local lastParentId = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientUserData(1)
        curTextWidget:SetClientUserData(1, lastParentId)
        local lastId = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientID()
        curTextWidget:SetClientUserData(2, lastId)
        self.tempID = nil
        local __lastTreeIdStr = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientString()
        local __myTreeIdStr = string.format("%s%02d", string.sub(__lastTreeIdStr, 1, -3) or "", tonumber(string.sub(__lastTreeIdStr, -2, -1)) + 1)
        curTextWidget:SetClientString(__myTreeIdStr)
      end
    else
      local lastId = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientID()
      local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(lastId)
      self.tempID = (level + 1) * self.define.optionLevelBase + 1
      curTextWidget:SetPoint("left", "DeveloperEditTriggerDetailOptionListOption" .. layOnIndex, "left", self.define.childOptionSpacingX, self.define.optionSpacingY)
      curTextWidget:SetClientUserData(1, lastId)
      local __lastTreeIdStr = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientString()
      local __myTreeIdStr = __lastTreeIdStr .. "01"
      curTextWidget:SetClientString(__myTreeIdStr)
    end
    self:GetChild("Name", curTextWidget):SetText(name)
    self:GetChild("Name", curTextWidget):SetSize(nameLen, self.define.optionNameHeight)
    curTextWidget:SetSize(nameLen, self.define.optionNameHeight)
    curTextWidget:Show()
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerDetailView:SetOption(name, nameLen, curOptionIndex, canOpen, textColor)
  local curOptionWidget = self:GetChild("Option" .. curOptionIndex, self.optionList)
  local openBtn = self:GetChild("OpenBtn", curOptionWidget)
  local closeBtn = self:GetChild("CloseBtn", curOptionWidget)
  if not canOpen then
    closeBtn:Hide()
    openBtn:Hide()
    curOptionWidget:SetClientUserData(2, 0)
    self:GetChild("Name", curOptionWidget):SetPoint("center", curOptionWidget:GetName(), "center", 0, 0)
  else
    curOptionWidget:SetClientUserData(2, 1)
    self:GetChild("Name", curOptionWidget):SetPoint("center", curOptionWidget:GetName(), "center", self.define.optionNameOffsetX, 0)
  end
  self:GetChild("Name", curOptionWidget):SetText(name)
  if textColor then
    self:GetChild("Name", curOptionWidget):SetTextColor(textColor[1], textColor[2], textColor[3])
  end
  self:GetChild("Name", curOptionWidget):SetSize(nameLen, self.define.optionNameHeight)
  curOptionWidget:SetSize(nameLen + self.define.optionExtraWidth, self.define.optionNameHeight)
end

function DeveloperEditTriggerDetailView:TranslateBtnActive(optionIdex, acitve)
  local curOptionWidget = self:GetChild("Option" .. optionIdex, self.optionList)
  local translate = self:GetChild("TranslateDesc", curOptionWidget)
  if acitve then
    translate:Show()
    if ShowTranslateBtn("trigger_node_lang_desc" .. optionIdex, WorldMgr:getWorldId()) then
      ShowTranslateTextState("trigger_node_lang_desc" .. optionIdex, WorldMgr:getWorldId())
    end
  else
    threadpool:work(function()
      threadpool:wait(0.02)
      translate:Hide()
    end)
  end
end

function DeveloperEditTriggerDetailView:ShowOption(name, nameLen, curOptionIndex, parentType, layOnIndex, useInput, canOpen, textColor, pEditBoxOriValue, langIdx)
  local id, parentId
  if curOptionIndex <= self.define.optionCount and layOnIndex <= self.define.optionCount then
    local curOptionWidget = self:GetChild("Option" .. curOptionIndex, self.optionList)
    local openBtn = self:GetChild("OpenBtn", curOptionWidget)
    local closeBtn = self:GetChild("CloseBtn", curOptionWidget)
    local translate = self:GetChild("TranslateDesc", curOptionWidget)
    if langIdx then
      translate:Show()
      if ShowTranslateBtn("trigger_node_lang_desc" .. curOptionIndex, WorldMgr:getWorldId()) then
        ShowTranslateTextState("trigger_node_lang_desc" .. curOptionIndex, WorldMgr:getWorldId())
      end
    else
      translate:Hide()
    end
    if not canOpen then
      closeBtn:Hide()
      openBtn:Hide()
      curOptionWidget:SetClientUserData(2, 0)
      self:GetChild("Name", curOptionWidget):SetPoint("center", curOptionWidget:GetName(), "center", 0, 0)
    else
      curOptionWidget:SetClientUserData(2, 1)
      self:GetChild("Name", curOptionWidget):SetPoint("center", curOptionWidget:GetName(), "center", self.define.optionNameOffsetX, 0)
    end
    if parentType == self.define.parentType.none then
      if layOnIndex == 0 then
        curOptionWidget:SetPoint("topleft", "DeveloperEditTriggerDetailOptionListPlane", "topleft", self.define.firstOptionPosX, self.define.firstOptionPosY)
        curOptionWidget:SetClientUserData(1, 0)
        parentId = 0
        curOptionWidget:SetClientString("01")
      else
        curOptionWidget:SetPoint("left", "DeveloperEditTriggerDetailOptionListText" .. layOnIndex, "right", self.define.optionSpacingX, 0)
        local lastParentId = self:GetChild("Text" .. layOnIndex, self.optionList):GetClientUserData(1)
        curOptionWidget:SetClientUserData(1, lastParentId)
        parentId = lastParentId
        local __lastTreeIdStr = self:GetChild("Text" .. layOnIndex, self.optionList):GetClientString()
        local __myTreeIdStr = string.format("%s%02d", string.sub(__lastTreeIdStr, 1, -3) or "", tonumber(string.sub(__lastTreeIdStr, -2, -1)) + 1)
        curOptionWidget:SetClientString(__myTreeIdStr)
      end
    else
      local lastId = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientID()
      curOptionWidget:SetPoint("left", "DeveloperEditTriggerDetailOptionListOption" .. layOnIndex, "left", self.define.childOptionSpacingX, self.define.optionSpacingY)
      curOptionWidget:SetClientUserData(1, lastId)
      parentId = lastId
      local __lastTreeIdStr = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientString()
      local __myTreeIdStr = __lastTreeIdStr .. "01"
      curOptionWidget:SetClientString(__myTreeIdStr)
    end
    self:GetChild("Name", curOptionWidget):SetText(name)
    self:GetChild("Name", curOptionWidget):SetTextColor(textColor[1], textColor[2], textColor[3])
    self:GetChild("Name", curOptionWidget):SetSize(nameLen, self.define.optionNameHeight)
    curOptionWidget:SetSize(nameLen + self.define.optionExtraWidth, self.define.optionNameHeight)
    if useInput then
      self:GetChild("NameEditBox", curOptionWidget):Show()
      self:GetChild("NameEditBox", curOptionWidget):SetText(pEditBoxOriValue or "")
      UIFrameMgr:setCurEditBox(self:GetChild("NameEditBox", curOptionWidget))
      self:GetChild("Name", curOptionWidget):Hide()
      curOptionWidget:Disable()
    else
      self:GetChild("NameEditBox", curOptionWidget):Hide()
      self:GetChild("Name", curOptionWidget):Show()
      curOptionWidget:Enable()
    end
    curOptionWidget:Show()
    if self.tempID then
      id = self.tempID + curOptionIndex * self.define.optionIndexBase
      self.tempID = nil
    else
      id = self:GenerateOptionID(curOptionIndex, parentType, layOnIndex)
    end
    curOptionWidget:SetClientID(id)
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
  return id, parentId
end

function DeveloperEditTriggerDetailView:GenerateOptionID(curOptionIndex, parentType, layOnIndex)
  local id = 0
  if curOptionIndex == 1 then
    id = self.define.optionLevelBase + self.define.optionIndexBase + 1
  elseif parentType == self.define.parentType.none then
    local lastId = self:GetChild("Text" .. layOnIndex, self.optionList):GetClientUserData(2)
    local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(lastId)
    id = level * self.define.optionLevelBase + curOptionIndex * self.define.optionIndexBase + paramIndex + 1
  else
    local lastId = self:GetChild("Option" .. layOnIndex, self.optionList):GetClientID()
    local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(lastId)
    id = (level + 1) * self.define.optionLevelBase + curOptionIndex * self.define.optionIndexBase + 1
  end
  return id
end

function DeveloperEditTriggerDetailView:ShowOptionState(option, state, stateList)
  local openBtn = self:GetChild("OpenBtn", option)
  local closeBtn = self:GetChild("CloseBtn", option)
  local baseId = option:GetClientID()
  if state then
    openBtn:Hide()
    closeBtn:Show()
    local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(baseId)
    for i = 1, self.define.optionCount do
      local option = self:GetChild("Option" .. i, self.optionList)
      local optionOpenBtn = self:GetChild("OpenBtn", option)
      local optionCloseBtn = self:GetChild("CloseBtn", option)
      local optionID = option:GetClientID()
      local optionLevel, optionWidgetIndex, optionParamIndex = self:GetOptionLevelAndIndex(optionID)
      if optionLevel == level and optionID ~= baseId and option:IsShown() then
        local canOpen = option:GetClientUserData(2)
        if canOpen == 1 then
          stateList[optionID] = false
          optionOpenBtn:Show()
          optionCloseBtn:Hide()
          self:HideAllChildOptionAndText(optionID)
        end
      end
    end
    self:ShowAllChildOptionAndText(baseId, stateList)
  else
    openBtn:Show()
    closeBtn:Hide()
    self:HideAllChildOptionAndText(baseId)
  end
end

function DeveloperEditTriggerDetailView:GetOptionIndexByID(id, pIsAll)
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local optionID = option:GetClientID()
    if optionID == id and (option:IsShown() or pIsAll) then
      return i
    end
  end
end

function DeveloperEditTriggerDetailView:GetOptionIDByLevel(level)
  local optionIDs = {}
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local optionID = option:GetClientID()
    local optionLevel, optionWidgetIndex, optionParamIndex = self:GetOptionLevelAndIndex(optionID)
    if optionLevel == level then
      table.insert(optionIDs, optionID)
    end
  end
  return optionIDs
end

function DeveloperEditTriggerDetailView:GetOptionLevelAndIndex(id)
  local temp = id
  local level = math.floor(temp / self.define.optionLevelBase)
  temp = temp - level * self.define.optionLevelBase
  local widgetIndex = math.floor(temp / self.define.optionIndexBase)
  temp = temp - widgetIndex * self.define.optionIndexBase
  local paramIndex = temp
  return level, widgetIndex, paramIndex
end

function DeveloperEditTriggerDetailView:GetOptionByIndex(index)
  if index <= self.define.optionCount then
    local option = self:GetChild("Option" .. index, self.optionList)
    return option
  else
    ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
  end
end

function DeveloperEditTriggerDetailView:GetOptionIdByTreeId(pTreeId)
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    if option:GetClientString() == pTreeId then
      return option:GetClientID()
    end
  end
end

function DeveloperEditTriggerDetailView:GetOptionEditBoxString(option)
  local nameEditBox = self:GetChild("NameEditBox", option)
  local nameEditBoxString = nameEditBox:GetText()
  return nameEditBoxString
end

function DeveloperEditTriggerDetailView:GetOptionText(option)
  local nameText = self:GetChild("Name", option)
  local nameTextString = nameText:GetText()
  return nameTextString
end

function DeveloperEditTriggerDetailView:ChangeOptionEditSize(option, editBoxStr, editBoxStrLen)
  local nameEditBox = self:GetChild("NameEditBox", option)
  self:GetChild("Name", option):SetSize(editBoxStrLen, self.define.optionNameHeight)
  option:SetSize(editBoxStrLen + self.define.optionExtraWidth, self.define.optionNameHeight)
end

function DeveloperEditTriggerDetailView:ResetChildOptionAndTextParentID(optionID)
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local text = self:GetChild("Text" .. i, self.optionList)
    local optionParentID = option:GetClientUserData(1)
    local textParentID = text:GetClientUserData(1)
    local optionLevel, optionWidgetIndex, optionParamIndex = self:GetOptionLevelAndIndex(optionID)
    if optionParentID == optionID then
      option:SetClientUserData(1, 0)
    end
    if textParentID == optionID then
      text:SetClientUserData(1, 0)
    end
  end
end

function DeveloperEditTriggerDetailView:HideAllBox()
  for i = 1, self.define.boxCount do
    local box = self:GetChild("Box" .. i, self.optionList)
    box:Hide()
  end
end

function DeveloperEditTriggerDetailView:ShowBox(layOnNode, index, width, height, isShowLine)
  if layOnNode:IsShown() then
    local layOnName = layOnNode:GetName()
    if index <= self.define.boxCount then
      local box = self:GetChild("Box" .. index, self.optionList)
      box:SetSize(width, height)
      box:SetPoint("left", layOnName, "left", -self.define.boxSpacingX / 2, 0)
      box:Show()
      if isShowLine then
        self:GetChild("HLine", box):Show()
        self:GetChild("VLine", box):Show()
      else
        self:GetChild("HLine", box):Hide()
        self:GetChild("VLine", box):Hide()
      end
    else
      ShowGameTips(self.define.countLimitTips, self.define.countLimitTipsTime)
    end
  end
end

function DeveloperEditTriggerDetailView:ShowBoxForSelectedParam(stateList)
  local function showChildBox(option, index)
    local id = option:GetClientID()
    
    local layOnNode
    local isOver = false
    local width = 0
    local height = option:GetHeight() + self.define.boxSpacingX
    for i = 1, self.define.optionCount do
      local option = self:GetChild("Option" .. i, self.optionList)
      local optionParentId = option:GetClientUserData(1)
      local optionId = option:GetClientID()
      if optionParentId == id then
        if not layOnNode then
          layOnNode = option
        elseif optionId == layOnNode:GetClientUserData(2) then
          layOnNode = option
        end
        width = width + option:GetWidth() + self.define.optionSpacingX
        if stateList[optionId] then
          showChildBox(option, index + 1)
        end
      end
      local text = self:GetChild("Text" .. i, self.optionList)
      local textParentId = text:GetClientUserData(1)
      local textLastId = text:GetClientUserData(2)
      if textParentId == id then
        if not isOver then
          if not layOnNode then
            layOnNode = text
          elseif textLastId then
            if textLastId ~= layOnNode:GetClientID() then
              layOnNode = text
            end
          else
            layOnNode = text
          end
          isOver = true
        end
        width = width + text:GetWidth() + self.define.optionSpacingX
      end
    end
    if layOnNode then
      self:ShowBox(layOnNode, index, width, height, true)
    end
  end
  
  for i = 1, self.define.optionCount do
    local option = self:GetChild("Option" .. i, self.optionList)
    local id = option:GetClientID()
    local level, widgetIndex, paramIndex = self:GetOptionLevelAndIndex(id)
    local state = stateList[id]
    if level == 1 and state then
      local layOnName = option:GetName()
      local index = level
      local width = option:GetWidth() + self.define.boxSpacingX
      local height = option:GetHeight() + self.define.boxSpacingX
      self:ShowBox(option, index, width, height, false)
      showChildBox(option, index + 1)
    end
  end
end

function DeveloperEditTriggerDetailView:ShowBoxForValueInput(optionIndex)
  local option = self:GetChild("Option" .. optionIndex, self.optionList)
  if option then
    local layOnName = option:GetName()
    local index = 0
    for i = 1, self.define.boxCount do
      local box = self:GetChild("Box" .. i, self.optionList)
      if not box:IsShown() then
        index = i
        break
      end
    end
    local width = option:GetWidth() + self.define.boxSpacingX
    local height = option:GetHeight() + self.define.boxSpacingX
    self:ShowBox(option, index, width, height, true)
  end
end

function DeveloperEditTriggerDetailView:ClearTempID()
  self.tempID = nil
end

function DeveloperEditTriggerDetailView:TestOption()
end

function DeveloperEditTriggerDetailView:ShowEventDescView(factor, isComplete, isPaUseful)
  local itemDef = ScriptSupportFunc:getTriggerItemDef(factor)
  local descView = getglobal("DeveloperEditTriggerDetailDescView")
  descView:Hide()
  self:GetChild("RedTag1", descView):Hide()
  self:GetChild("RedTag2", descView):Hide()
  self:GetChild("RedTag3", descView):Hide()
  self:GetChild("EventDesc1", descView):Hide()
  self:GetChild("EventDesc2", descView):Hide()
  self:GetChild("EventDesc3", descView):Hide()
  local SighTexts = {}
  if itemDef then
    local paramNames = {}
    local strParams = itemDef.TriggerEventParams
    local paramFactors = StringSplit(strParams, "|")
    if type(paramFactors) == "table" then
      for idx = 1, #paramFactors do
        local paramId = tonumber(paramFactors[idx])
        local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId, true)
        if enumDef then
          paramNames[#paramNames + 1] = enumDef.EnumName
        end
      end
    end
    local contents = ""
    if #paramNames ~= 0 then
      for idx = 1, #paramNames do
        local strParam = string.format("#B%s#n", paramNames[idx])
        contents = contents .. strParam .. ", "
      end
      contents = string.gsub(contents, "(, )$", "")
      contents = GetS(13056) .. ": " .. contents
      SighTexts[#SighTexts + 1] = contents
    end
    if not isComplete or not isPaUseful then
      local paramDesc = GetS(13058) .. ": "
      if not isComplete then
        paramDesc = paramDesc .. GetS(13059)
      end
      if not isPaUseful then
        local flag = isComplete and "" or ", "
        paramDesc = paramDesc .. flag .. GetS(13060)
      end
      SighTexts[#SighTexts + 1] = paramDesc
    end
    local remark = itemDef.Remarks
    if remark and 0 < string.len(remark) then
      remark = GetS(13057) .. ": " .. remark
      if string.find(remark, "#") then
        local conts = utils.split(remark, "#")
        for k, v in pairs(conts) do
          SighTexts[#SighTexts + 1] = v
        end
      else
        SighTexts[#SighTexts + 1] = remark
      end
    end
  end
  for idx = 1, #SighTexts do
    local tag = "RedTag" .. idx
    local desc = "EventDesc" .. idx
    self:GetChild(tag, descView):Show()
    self:GetChild(desc, descView):Show()
    self:GetChild(desc, descView):SetText(SighTexts[idx])
  end
  if 0 < #SighTexts then
    descView:Show()
    local height = 70
    if #SighTexts == 2 then
      height = 111
    end
    if #SighTexts == 3 then
      height = 150
    end
    descView:SetHeight(height)
  end
end

function DeveloperEditTriggerDetailView:SetShownPlayBtn(factor)
  local factors = {
    3140012,
    3140013,
    3140014,
    3140018,
    3140019
  }
  for idx, value in ipairs(factors) do
    if factor == value then
      self.optionPlayBtn:Show()
      self:SetPlayBtnState("Play")
      return
    end
  end
  self.optionPlayBtn:Hide()
end

function DeveloperEditTriggerDetailView:SetPlayBtnState(state)
  local btnText = state == "Play" and GetS(15397) or GetS(15398)
  local btnUV = state == "Play" and "ico_ani_play" or "ico_ani_pause"
  self.optionPlayBtn:SetText(btnText)
  self:GetChild("Icon", self.optionPlayBtn):SetTexUV(btnUV)
end

function DeveloperEditTriggerDetailView:IsDoPlaying()
  local isShown = self.optionPlayBtn:IsShown()
  local btnText = self.optionPlayBtn:GetText()
  if not isShown then
    return false
  end
  if btnText == GetS(15398) then
    return true
  end
  return false
end

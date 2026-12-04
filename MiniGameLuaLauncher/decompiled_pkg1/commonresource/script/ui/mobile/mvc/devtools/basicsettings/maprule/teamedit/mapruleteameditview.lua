local MapRuleTeamEditView = Class("MapRuleTeamEditView", ClassList.UIBaseView)

function MapRuleTeamEditView:Create(param)
  return ClassList.MapRuleTeamEditView.new(param)
end

function MapRuleTeamEditView:SetListItemCheck(id)
  local preName = "MapRuleTeamEditTeamListItem" .. id .. "Check"
  getglobal(preName .. "Tick"):Show()
end

function MapRuleTeamEditView:SetListItemUnCheck(id)
  local preName = "MapRuleTeamEditTeamListItem" .. id .. "Check"
  getglobal(preName .. "Tick"):Hide()
end

function MapRuleTeamEditView:SetAllUnCheck()
  for index = 2, self.define.listMax do
    self:SetListItemUnCheck(index)
  end
  self:SetListItemCheck(1)
end

function MapRuleTeamEditView:SetListItemTeamName(id, name)
  local preName = "MapRuleTeamEditTeamListItem" .. id
  getglobal(preName .. "TeamNameText"):SetText(name)
end

function MapRuleTeamEditView:SetListItemMaxPeople(id, num)
  local preName = "MapRuleTeamEditTeamListItem" .. id
  getglobal(preName .. "MaxNumText"):SetText(num)
end

function MapRuleTeamEditView:SetTotalMaxText(num)
  local color
  if 40 <= num then
    color = "#cff0000"
  else
    color = "#c00ff00"
  end
  getglobal("MapRuleTeamEditListTitleLimit"):SetText(GetS(34150, color .. num .. "#n"))
  self:TeamSet()
end

function MapRuleTeamEditView:SetTeamsMaxText(data)
  for teamId = 1, self.define.listMax do
    getglobal("MapRuleTeamEditTeamListItem" .. teamId .. "MaxNumText"):SetText(data[teamId].maxPeople)
  end
end

function MapRuleTeamEditView:InitList(data)
  if not check_apiid_ver_conditions(ns_version.maprule_teamset) then
    getglobal("MapRuleTeamEditNumSet"):Hide()
    getglobal("MapRuleTeamEditSliderPlane"):SetHeight(1000)
    getglobal("MapRuleTeamEditSliderPlane"):SetWidth(921)
    getglobal("MapRuleTeamEditContainer"):SetPoint("top", "MapRuleTeamEditSliderPlane", "top", 0, 0)
  end
  local preName = "MapRuleTeamEditTeamListItem"
  local height = self.define.listTop
  for index = 1, self.define.listMax do
    getglobal(preName .. index):SetPoint("top", "MapRuleTeamEditContainer", "top", 0, height)
    getglobal(preName .. index .. "TeamTagText"):SetText(self.define.teamTag[index])
    local color = self.define.defaultColor[index]
    getglobal(preName .. index .. "TeamColorBg"):SetColor(color.r, color.g, color.b)
    if data[index] and data[index].check and data[index].check == true then
      self:SetListItemCheck(index)
    else
      self:SetListItemUnCheck(index)
    end
    if data[index] and data[index].name then
      self:SetListItemTeamName(index, data[index].name)
    else
      self:SetListItemTeamName(index, self.define.defaultName[index])
    end
    if data[index] and data[index].maxPeople then
      self:SetListItemMaxPeople(index, data[index].maxPeople)
    else
      self:SetListItemMaxPeople(index, self.define.defaultMax)
    end
    height = height + self.define.listItemHeight
  end
end

function MapRuleTeamEditView:InitText()
  local preName = "MapRuleTeamEditListTitleText"
  for index, value in ipairs(self.define.titleText) do
    getglobal(preName .. index):SetText(value)
  end
  getglobal("MapRuleTeamEditSetingTitleName"):SetText(GetS(34145))
  getglobal("MapRuleTeamEditDistributeTitleName"):SetText(GetS(34158))
  self:UpdateWidget()
  getglobal("MapRuleTeamEditSelectTeamDistributeText"):SetText(GetS(34159))
  getglobal("MapRuleTeamEditSlider"):SetPoint("top", "MapRuleTeamEdit", "top", 0, 0)
  getglobal("MapRuleTeamEditSlider"):Show()
end

function MapRuleTeamEditView:UpdateWidget()
  local distributeMode = {
    GetS(34160),
    GetS(34161),
    GetS(34162),
    GetS(34163)
  }
  local modeId = GetInst("UIManager"):GetCtrl("BasicSetting"):getTeamAssignMode() + 1
  getglobal("MapRuleTeamEditSelectTeamDistributeEditBtText"):SetText(distributeMode[modeId])
end

function MapRuleTeamEditView:Init()
  self:InitText()
  self.TabsNum = 5
  self.TeamSettingFrame = getglobal("MapRuleTeamEditSetting")
  self.Tabs = self:GetChild("LeftTabs", self.TeamSettingFrame)
  self.TeamTitle = self:GetChild("BodyTitleName", self.TeamSettingFrame)
  self:InitEditTabs()
  BasicSetting_InitWidgetsTemplateDynamic(self.define.gallery)
  getglobal("MapRuleTeamEditNumSetTitleName"):SetText("\231\142\169\229\174\182\228\186\186\230\149\176\228\184\138\233\153\144\232\174\190\231\189\174")
  self.TeamNameEditbox = self:GetChild("Page1SlidingTeamNameEditbox", self.TeamSettingFrame)
  self.TeamColorPic = self:GetChild("Page1SlidingTeamColorPic", self.TeamSettingFrame)
  self.TeamNumSlider = self:GetChild("Page1SlidingMaxTNumSliderBar", self.TeamSettingFrame)
  self.TeamModelAddBtn = self:GetChild("Page5SlidingModelAddBtnAddBtn", self.TeamSettingFrame)
  self.TeamSetGroup = {}
  self.TeamSetGroup[1] = getglobal("MapRuleTeamEditNumSetCheck1Tick")
  self.TeamSetGroup[2] = getglobal("MapRuleTeamEditNumSetCheck2Tick")
  self.TeamSetGroup[3] = getglobal("MapRuleTeamEditNumSetCheck3Tick")
  self.TeamSetGroup[1]:Show()
  getglobal("MapRuleTeamEditNumSetRecommend"):SetText(GetS(34259))
  getglobal("MapRuleTeamEditNumSetRecommendExplain"):SetText(GetS(34260))
  getglobal("MapRuleTeamEditNumSetTeamSetExplain"):SetText(GetS(34263))
  getglobal("MapRuleTeamEditNumSetCustom"):SetText(GetS(34264))
  self.MinTeamNum = 2
  self.MaxTeamNum = 20
end

function MapRuleTeamEditView:InitTeamSet(TeamType, Num)
  local bar = getglobal("MapRuleTeamEditNumSetBar")
  local title = getglobal("MapRuleTeamEditNumSetBarRightTxt")
  local BarLeftBtn = getglobal("MapRuleTeamEditNumSetBarLeftBtn")
  local BarRightBtn = getglobal("MapRuleTeamEditNumSetBarRightBtn")
  local TeamSetNum = getglobal("MapRuleTeamEditNumSetTeamSet")
  if TeamType == 1 then
    if TeamSetNum then
      TeamSetNum:SetText(GetS(34261))
    end
    if bar then
      bar:Hide()
    end
    if BarLeftBtn then
      BarLeftBtn:Hide()
    end
    if BarRightBtn then
      BarRightBtn:Hide()
    end
  end
  if TeamType == 2 then
    if TeamSetNum then
      TeamSetNum:SetText(GetS(34261) .. GetS(34262, tostring(Num)))
    end
    if bar then
      bar:Hide()
    end
    if BarLeftBtn then
      BarLeftBtn:Hide()
    end
    if BarRightBtn then
      BarRightBtn:Hide()
    end
  end
  if TeamType == 3 then
    if title then
      title:SetText(GetS(34265, Num))
    end
    if Num == 2 then
      local barwidth = 338
      getglobal("MapRuleTeamEditNumSetBarBkg1"):SetWidth(barwidth * 0.05 + 5)
    end
    if bar then
      bar:Show()
      bar:SetValue(Num)
    end
    if BarLeftBtn then
      BarLeftBtn:Show()
    end
    if BarRightBtn then
      BarRightBtn:Show()
    end
  end
  for index, value in ipairs(self.TeamSetGroup) do
    if value then
      value:Hide()
    end
  end
  local tick = getglobal("MapRuleTeamEditNumSetCheck" .. TeamType .. "Tick")
  if tick then
    tick:Show()
  end
end

function MapRuleTeamEditView:InitEditTabs()
  local tabsName = {
    GetS(34164),
    GetS(34165),
    GetS(34166),
    GetS(34167),
    GetS(34168)
  }
  for i, text in ipairs(tabsName) do
    self:GetChild("Tab" .. i .. "Name", self.Tabs):SetText(text)
  end
end

function MapRuleTeamEditView:UpdateTabs(tabIndex)
  for i = 1, self.TabsNum do
    local tab = self:GetChild("Tab" .. i, self.Tabs)
    if i == tabIndex then
      self:GetChild("Normal", tab):Hide()
      self:GetChild("Checked", tab):Show()
    else
      self:GetChild("Normal", tab):Show()
      self:GetChild("Checked", tab):Hide()
    end
  end
end

function MapRuleTeamEditView:UpdatePages(tabIndex)
  for i = 1, self.TabsNum do
    local page = self:GetChild("Page" .. i, self.TeamSettingFrame)
    self:GetChild("Sliding", page):resetOffsetPos()
    if i == tabIndex then
      page:Show()
      if i == 1 then
        getglobal("MapRuleTeamEditSettingTranslateDesc"):Show()
      else
        getglobal("MapRuleTeamEditSettingTranslateDesc"):Hide()
      end
    else
      page:Hide()
    end
  end
end

function MapRuleTeamEditView:SetWidgets(teamId, tempEditData)
  self.TeamTitle:SetText(self.define.teamTag[teamId + 1])
  self.TeamColorPic:SetColor(self.define.defaultColor[teamId + 1].r, self.define.defaultColor[teamId + 1].g, self.define.defaultColor[teamId + 1].b)
  if self.define.tempEditData.teamName ~= "" then
    self.TeamNameEditbox:SetText(self.define.tempEditData.teamName)
  else
    self.TeamNameEditbox:SetText(self.define.defaultName[teamId + 1])
  end
  for index, widgets in ipairs(self.define.gallery) do
    for i, content in ipairs(widgets) do
      if content.templateType == BasicSettingTemType.templateType.teamSwitch then
        TemplateSwitchBtn_SetState(content.widgetName .. "Switch", tempEditData.switch[content.id], true)
      elseif content.templateType == BasicSettingTemType.templateType.teamSlider then
        local sliderWidget = getglobal(content.widgetName .. "Bar")
        sliderWidget:SetValue(tempEditData.slider[content.id])
      end
    end
  end
  local widgets = self.define.gallery[3]
  for idx, content in ipairs(widgets) do
    if content.ruleId == PATTR_HUNGER then
      local parentName = content.widgetName
      local switchName = parentName .. "PowerSwitchBtn"
      if not HasUIFrame(switchName) then
        local tmplName = "BasicSettingSwitchBtnTemplate"
        local switchBtn = UIFrameMgr:CreateFrameByTemplate("Frame", switchName, tmplName, parentName)
        switchBtn:SetPoint("left", parentName, "left", 625, -1)
      end
      local widget = getglobal(parentName)
      if widget ~= nil then
        local MainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
        local strengthUsed = MainCtrl:getIsStrengthUsed(teamId)
        local titleName = strengthUsed and GetS(1566) or GetS(34178)
        local leftTitle = self:GetChild("BarLeftTitle", widget)
        if leftTitle ~= nil then
          leftTitle:SetText(titleName)
        end
      end
    end
  end
end

function MapRuleTeamEditView:EditHide()
  self.TeamSettingFrame:Hide()
end

function MapRuleTeamEditView:GetSettingFrame()
  return self.TeamSettingFrame
end

function MapRuleTeamEditView:SwitchCustomState(widgetIndex, curValue, contents)
  for i, content in ipairs(contents) do
    if content.id ~= widgetIndex then
      SwitchWidgetState(content, curValue == 1)
    end
  end
end

function SwitchWidgetState(content, state)
  if state then
    getglobal(content.widgetName):Show()
  else
    getglobal(content.widgetName):Hide()
  end
end

function MapRuleTeamEditView:InitCustomState(tempEditData)
  for widgetId = 351, 354 do
    self:SwitchCustomState(widgetId, tempEditData.switch[widgetId], self.define.gallery[widgetId - 349])
  end
end

function MapRuleTeamEditView:getTeamNameEditbox()
  return self.TeamNameEditbox:GetText()
end

function MapRuleTeamEditView:getTeamNumSlider()
  return self.TeamNumSlider
end

function MapRuleTeamEditView:UpdateModelAddIcon(strModelID)
  local icon = self:GetChild("Icon", self.TeamModelAddBtn)
  local addIcon = self:GetChild("AddIcon", self.TeamModelAddBtn)
  local _, _, sType, sId = string.find(strModelID, "(%w+)_(%w+)")
  if strModelID and strModelID ~= "" then
    icon:Show()
    addIcon:Hide()
    if sType == "mob" then
      icon:SetTexture("ui/roleicons/" .. sId .. ".png", true)
    elseif sType == "role" then
      icon:SetTexture("ui/roleicons/" .. sId .. ".png", true)
    elseif sType == "skin" then
      local skinDef = RoleSkinCsv:get(tonumber(sId))
      icon:SetTexture("ui/roleicons/" .. skinDef.Head .. ".png", true)
    elseif sType == "avator" then
      AvatarSetIconByIDEx(sId, icon)
    elseif sType == "custom" then
      SetModelIcon(icon, sId, ACTOR_MODEL)
    elseif sType == "fullycustom" then
      SetModelIcon(icon, sId, FULLY_ACTOR_MODEL)
    elseif sType == "importmodel" then
      SetModelIcon(icon, sId, IMPORT_ACTOR_MODEL)
    end
  else
    icon:Hide()
    addIcon:Show()
  end
end

function MapRuleTeamEditView:CheckSetClick(idx)
  for index, value in ipairs(self.TeamSetGroup) do
    if value then
      value:Hide()
    end
  end
  if GetInst("UIManager"):GetCtrl("MapRuleTeamEdit") then
    local TeamType = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):getTeamType()
    local num = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetNum()
    self:TeamSet()
    local checkbtn = getglobal("MapRuleTeamEditNumSetCheck" .. TeamType .. "Tick")
    if checkbtn then
      checkbtn:Show()
    end
  end
end

function MapRuleTeamEditView:TeamSet()
  if GetInst("UIManager"):GetCtrl("MapRuleTeamEdit") then
    local num = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetTotalLimit()
    local TeamType = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):getTeamType()
    if TeamType == 2 then
      getglobal("MapRuleTeamEditNumSetTeamSet"):SetText(GetS(34261) .. GetS(34262, tostring(num)))
      local bSet = true
      if num < self.MinTeamNum then
        MessageBox(64, GetS(34270), function(btn)
          if btn == "center" then
            GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):setTeamType(1)
            self:CheckSetClick(1)
          end
        end)
        bSet = false
      end
      if num > self.MaxTeamNum then
        local level = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetLevel()
        if level <= 0 then
          MessageBox(63, GetS(34267), function(btn)
            if btn == "left" then
            end
            if btn == "right" then
              OpenDeveloperLink(2)
            end
            GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):setTeamType(1)
            self:CheckSetClick(1)
          end)
          bSet = false
        end
      end
      if bSet then
        GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):SetNum(num)
      end
    else
      getglobal("MapRuleTeamEditNumSetTeamSet"):SetText(GetS(34261))
    end
    if TeamType == 3 then
      local bar = getglobal("MapRuleTeamEditNumSetBar")
      local value = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetCustomNum()
      if value and value >= self.MinTeamNum then
        GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):SetNum(value)
        bar:SetValue(value)
      else
        local defaultNum = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetDefaultNum()
        GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):SetNum(defaultNum)
        bar:SetValue(defaultNum)
      end
      getglobal("MapRuleTeamEditNumSetBar"):Show()
      getglobal("MapRuleTeamEditNumSetBarLeftBtn"):Show()
      getglobal("MapRuleTeamEditNumSetBarRightBtn"):Show()
    else
      getglobal("MapRuleTeamEditNumSetBar"):Hide()
      getglobal("MapRuleTeamEditNumSetBarLeftBtn"):Hide()
      getglobal("MapRuleTeamEditNumSetBarRightBtn"):Hide()
    end
  end
end

function MapRuleTeamEditView:CustomSet(value)
  local title = getglobal("MapRuleTeamEditNumSetBarRightTxt")
  local ratio = (value or 0) / 40
  local barwidth = 338
  local width = math.floor(barwidth * ratio)
  if title then
    local num = math.floor(40 * ratio)
    if num < self.MinTeamNum then
      getglobal("MapRuleTeamEditNumSetBarBkg1"):SetWidth(barwidth * 0.05 + 5)
      getglobal("MapRuleTeamEditNumSetBar"):SetValue(self.MinTeamNum)
      title:SetText(GetS(34265, tostring(self.MinTeamNum)))
    else
      getglobal("MapRuleTeamEditNumSetBarBkg1"):SetWidth(width)
      title:SetText(GetS(34265, tostring(num)))
    end
    if num > self.MaxTeamNum then
      local level = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetLevel()
      if level <= 0 then
        MessageBox(63, GetS(34267), function(btn)
          if btn == "left" then
          end
          if btn == "right" then
            OpenDeveloperLink(2)
          end
          GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):setTeamType(1)
          local defaultNum = GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):GetDefaultNum()
          GetInst("UIManager"):GetCtrl("MapRuleTeamEdit"):SetCustomNum(defaultNum)
          getglobal("MapRuleTeamEditNumSetBar"):SetValue(defaultNum)
          self:CheckSetClick(1)
        end)
      end
    end
  end
end

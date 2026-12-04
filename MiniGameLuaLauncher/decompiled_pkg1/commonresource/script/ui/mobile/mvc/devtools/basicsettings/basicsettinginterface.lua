BasicSettingTemType = {
  templateType = {
    title = 1,
    slider = 2,
    switch = 3,
    optionChoice = 4,
    btnOptionChoice = 5,
    selector = 6,
    editBtn = 7,
    gridButton = 8,
    listview = 9,
    teamTitle = 10,
    teamSwitch = 11,
    teamSlider = 12,
    teamEditBtn = 13,
    setBtn = 14,
    other = 15,
    powerSwitch = 16,
    descText = 17
  },
  Name = {
    "Title",
    "Slider",
    "Switch",
    "OptionChoice",
    "BtnOptionChoice",
    "Selector",
    "EditBtn",
    "GridButton",
    "Listview",
    "TeamTitle",
    "TeamSwitch",
    "TeamSlider",
    "TeamEditBtn",
    "SetBtn",
    "Other",
    "PowerBtn",
    "DescText"
  },
  High = {
    [1] = 50,
    [2] = 75,
    [3] = 60,
    [4] = 110,
    [5] = 30,
    [6] = 45,
    [7] = 50,
    [8] = 78,
    [9] = 366,
    [10] = 41,
    [11] = 66,
    [12] = 65,
    [13] = 70,
    [14] = 60,
    [15] = 74
  },
  WatchList = {
    24,
    25,
    26,
    27,
    28,
    29,
    78,
    88,
    95,
    96
  },
  IconType = {
    {},
    {
      UVPath = "ui/mobile/texture0/backpack.xml",
      IconPath = {
        {
          "icon_hat.Png",
          GetS(33016)
        },
        {
          "icon_cloth.Png",
          GetS(33017)
        },
        {
          "icon_hands.Png",
          GetS(33018)
        },
        {
          "icon_cloak.Png",
          GetS(33019)
        },
        {
          "icon_shoes.Png",
          GetS(33020)
        }
      }
    }
  }
}
g_PlayResetBtnState = true
BasicSettingArchiveState = false
BasicSettingArchivePropState = false
SaveArchiveProp = {
  PLAYER_ATTR_BAGCONF,
  PLAYER_ATTR_SHORTCUT,
  PLAYER_ATTR_EQUIPCUT,
  PLAYER_ATTR_HP,
  PLAYER_ATTR_HUNGER,
  PLAYER_ATTR_MOVESPEED,
  PLAYER_ATTR_ATKANDDEF,
  PLAYER_ATTR_LEVELEXP,
  PLAYER_ATTR_EFFECT,
  PLAYER_ATTR_STARNUM,
  PLAYER_ATTR_STRENGTH
}

function BasicSetting_InitWidgetsTemplate(widgets)
  for index, contents in ipairs(widgets) do
    for _, content in pairs(contents) do
      local aWidget = getglobal(content.widgetName)
      if aWidget then
        if content.templateType == BasicSettingTemType.templateType.title then
          BasicSetting_InitTitleTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.slider then
          BasicSetting_InitSliderTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.switch then
          BasicSetting_InitSwitchTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.optionChoice then
          BasicSetting_InitOptionChoiceTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.btnOptionChoice then
          BasicSetting_InitBtnOptionChoiceTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.gridButton then
          BasicSetting_InitBtnGirdTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.listview then
          BasicSetting_InitBtnListViewTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.editBtn then
          BasicSetting_InitBtnEditBtnTemplate(aWidget, content)
        elseif content.templateType == BasicSettingTemType.templateType.descText then
          BasicSetting_InitDescTextTemplate(aWidget, content)
        end
        if content.id then
          aWidget:SetClientID(content.id)
        end
      end
    end
  end
end

function BasicSetting_InitTitleTemplate(widget, content)
  getglobal(content.widgetName .. "Name"):SetText(content.name)
end

function BasicSetting_InitSliderTemplate(widget, content)
  local leftTitle = getglobal(content.widgetName .. "BarLeftTitle")
  if content.name then
    leftTitle:SetText(content.name)
  end
  local sliderBar = getglobal(content.widgetName .. "Bar")
  if content.minValue and content.maxValue then
    sliderBar:SetMinValue(content.minValue)
    sliderBar:SetMaxValue(content.maxValue)
  end
  local optionId = 0
  local val = 0
  optionId, val = CurWorld:getRuleOptionID(content.ruleId, optionId, val)
  if string.find(sliderBar:GetName(), "GravitySliderBar") then
    val = math.floor(val * 10)
  end
  sliderBar:SetValue(val)
  local valueText = getglobal(content.widgetName .. "BarRightTxt")
  valueText:SetText(val)
end

function BasicSetting_InitSwitchTemplate(widget, content)
  local SwitchTitle = getglobal(content.widgetName .. "SwitchTitle")
  if content.name then
    SwitchTitle:SetText(content.name)
  end
  local state = 0
  local teamId = -1
  if content.OnInit then
    local MainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
    content:OnInit(MainCtrl, teamId)
    local cstate = content.curState
    state = cstate == true and 1 or 0
  else
    local optionId, val = 0, 0
    if not content.ruleId then
      return
    end
    optionId, val = CurWorld:getRuleOptionID(content.ruleId, optionId, val)
    if optionId == 2 then
      state = 0
    elseif optionId == 1 then
      state = 1
    elseif optionId == 33 then
      state = 0
    elseif optionId == 61 then
      state = 0
    elseif optionId == 79 then
      state = 0
    else
      state = 1
    end
  end
  TemplateSwitchBtn_SetState(widget:GetName() .. "Switch", state, true)
  getglobal(content.widgetName .. "SwitchRedTag"):Hide()
  if content.redTag and not AccountManager:getNoviceGuideState(content.redTag) then
    getglobal(content.widgetName .. "SwitchRedTag"):Show()
  end
end

function BasicSetting_InitOptionChoiceTemplate(widget, content)
  if content.name then
    getglobal(content.widgetName .. "LeftTitle"):SetText(content.name)
  end
  local optionId = 0
  local val = 0
  local selectIndex = 1
  optionId, val = CurWorld:getRuleOptionID(content.ruleId, optionId, val)
  local maxOptionNum = 9
  for i = 1, maxOptionNum do
    local btn = getglobal(content.widgetName .. "Btn" .. i)
    local tick = getglobal(content.widgetName .. "Btn" .. i .. "Tick")
    local name = getglobal(content.widgetName .. "Btn" .. i .. "Name")
    local aOptionId = content.optionIds[i]
    if aOptionId then
      btn:Show()
      name:SetText(content.optionNames[i])
      if aOptionId == optionId then
        selectIndex = i
      end
      if i == selectIndex then
        tick:Show()
      else
        tick:Hide()
      end
    else
      btn:Hide()
    end
  end
  itemUI = widget:GetName()
  BasicSetting_SetTickState(itemUI, selectIndex)
end

function BasicSetting_InitBtnOptionChoiceTemplate(widget, content)
  if content.name then
    getglobal(content.widgetName .. "LeftTitle"):SetText(content.name)
  end
end

function BasicSetting_InitBtnGirdTemplate(widget, content)
  if content.name then
    getglobal(content.widgetName .. "LeftTitle"):SetText(content.name)
  end
  local maxItemNum = 8
  for i = 1, maxItemNum do
    local btn = getglobal(content.widgetName .. "Btn" .. i)
    local btnNum = getglobal(btn:GetName() .. "Num")
    local add = getglobal(btn:GetName() .. "AddIcon")
    local icon = getglobal(btn:GetName() .. "Icon")
    add:Hide()
    btnNum:SetText(i)
    if i == 1 then
      add:Show()
      btn:SetPoint("left", widget:GetName() .. "LeftTitle", "right", 39, 0)
    else
      btn:SetPoint("left", widget:GetName() .. "Btn" .. i - 1, "right", 6, 0)
    end
    if content.IconType then
      local iconType = BasicSettingTemType.IconType[content.IconType]
      if i <= #iconType.IconPath then
        btnNum:SetText(iconType.IconPath[i][2])
        icon:SetTextureHuiresXml(iconType.UVPath)
        icon:SetTexUV(iconType.IconPath[i][1])
        icon:Show()
        add:Hide()
      else
        icon:Hide()
        add:Show()
      end
    end
    if i > content.itemNum then
      btn:Hide()
    else
      btn:Show()
    end
  end
end

function BasicSetting_InitBtnListViewTemplate(widget, content)
  if content.name then
    getglobal(content.widgetName .. "LeftTitle"):SetText(content.name)
  end
  local listview = getglobal(content.widgetName .. "List")
  listview:initData(678, 268, 8, 4)
  local maxItemNum = 30
  for i = 1, maxItemNum do
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", listview:GetName() .. "Item" .. i, "GridButtonTempLate", listview:GetName())
    getglobal(content.widgetName .. "Num"):Hide()
    local add = getglobal(cell:GetName() .. "AddIcon")
    local icon = getglobal(cell:GetName() .. "Icon")
    local x = math.modf((i - 1) / 8)
    local y = math.fmod(i - 1, 8)
    cell:SetPoint("topleft", listview:GetName(), "topleft", y * 84, x * 84)
  end
  local bar = getglobal(widget:GetName() .. "SlidingBar")
  bar:SetSize(6, 198)
end

function BasicSetting_InitBtnEditBtnTemplate(widget, content)
  getglobal(content.widgetName .. "BtnName"):SetText(GetS(3529))
  local lefttitle = getglobal(content.widgetName .. "LeftTitle")
  if content.name then
    lefttitle:SetText(content.name)
  end
end

function BasicSetting_InitBtnSetBtnTemplate(widget, content)
  getglobal(content.widgetName .. "BtnName"):SetText(GetS(9008))
  local lefttitle = getglobal(content.widgetName .. "LeftTitleText")
  if content.name then
    lefttitle:SetText("#L" .. content.name)
  end
end

function BasicSetting_InitDescTextTemplate(widget, content)
end

function BasicSetting_SetTickStateGray(itemUI, selectIndex, isGray)
  for i = 1, 6 do
    local tickBtnUI = itemUI .. "Btn" .. i
    local tick = getglobal(tickBtnUI .. "Tick")
    tick:SetGray(false)
    if i == selectIndex and isGray then
      tick:SetGray(true)
    end
  end
end

function BasicSetting_SetTickState(itemUI, selectIndex)
  print("RulesSet_SetTickState:", itemUI, selectIndex)
  for i = 1, 9 do
    local tickBtnUI = itemUI .. "Btn" .. i
    local tick = getglobal(tickBtnUI .. "Tick")
    if i == selectIndex then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function BasicSetting_SetSwitchBtnRedTag(switchName, RedTag)
  local redtagObj = getglobal(switchName .. "RedTag")
  redtagObj:Hide()
  if RedTag and not AccountManager:getNoviceGuideState(RedTag) then
    AccountManager:setNoviceGuideState(RedTag, true)
  end
end

function BasicSetting_ChangeRelativeFrame(page, relativeIds, fn)
  if not relativeIds or #relativeIds <= 0 then
    return
  end
  
  function ChangeFrameState(id)
    local widgetname = BasicSetting_GetFrameName(page[id])
    if not widgetname then
      return
    end
    local frame = getglobal(widgetname)
    if frame then
      fn(frame, page[id])
    end
  end
  
  for index, value in ipairs(relativeIds) do
    local t = type(value)
    if t == "table" then
      local start = value[1]
      local end_ = value[2]
      if start and end_ and start <= end_ then
        for index = start, end_ do
          ChangeFrameState(index)
        end
      end
    elseif t == "number" then
      ChangeFrameState(value)
    end
  end
end

function BasicSetting_CloseRelativeFrame(page, id, left)
  function fn(frame)
    frame:Hide()
  end
  
  BasicSetting_ChangeRelativeFrame(page, id, fn)
end

function BasicSetting_ShowRelativeFrame(page, id, left)
  function fn(frame, content)
    frame:Show()
    
    BasicSetting_InitWidgets(content, frame)
  end
  
  BasicSetting_ChangeRelativeFrame(page, id, fn)
end

function BasicSetting_GetFrameName(content, pname)
  function GetTemName(content)
    if not content.id then
      return
    end
    local tem = content.templateType
    if not tem then
      return
    end
    local templateName = BasicSettingTemType.Name[tem]
    if not templateName then
      return
    end
    local widgetName = (content.pname or pname) .. templateName .. content.id
    return widgetName
  end
  
  if content.widgetName then
    return content.widgetName
  end
  return GetTemName(content)
end

function BasicSetting_InitWidgetsTemplateDynamic(widgets)
  for index, contents in ipairs(widgets) do
    BasicSetting_UpdateFrame(contents, true)
  end
end

function BasicSetting_InitWidgets(widget, fWidget)
  if not fWidget then
    return
  end
  local tmplType = widget.templateType
  if tmplType == BasicSettingTemType.templateType.title or tmplType == BasicSettingTemType.templateType.teamTitle then
    BasicSetting_InitWidgetTitle(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.slider or tmplType == BasicSettingTemType.templateType.teamSlider then
    BasicSetting_InitWidgetSlider(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.switch or tmplType == BasicSettingTemType.templateType.teamSwitch then
    BasicSetting_InitWidgetSwicth(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.optionChoice then
    BasicSetting_InitWidgetOptionChoice(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.gridButton then
    BasicSetting_InitBtnGirdTemplate(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.listview then
    BasicSetting_InitBtnListViewTemplate(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.editBtn or tmplType == BasicSettingTemType.templateType.teamEditBtn then
    BasicSetting_InitBtnEditBtnTemplate(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.setBtn then
    BasicSetting_InitBtnSetBtnTemplate(fWidget, widget)
  elseif tmplType == BasicSettingTemType.templateType.descText then
    BasicSetting_InitWidgetDescText(fWidget, widget)
  end
end

function BasicSetting_UpdateFrame(widgets, needInit)
  local topGap = 20
  local pname = widgets.pname
  local posX = 0
  local posY = topGap
  local tempY = 0
  local lastY = 0
  local fWidget
  local firstWidget = true
  for index, widget in ipairs(widgets) do
    tempY = posY
    posX = widget.posX or 0
    if posX == 0 then
      posY = posY + lastY
    end
    if firstWidget then
      posY = topGap
    end
    fWidget = BasicSetting_GetWidgetFrame(widget, pname, posX, posY, needInit)
    if fWidget and not fWidget:IsShownSelf() then
      posY = tempY
    else
      firstWidget = false
    end
    lastY = BasicSettingTemType.High[widget.templateType]
  end
end

function BasicSetting_GetWidgetFrame(widget, pname, posX, posY, needInit)
  local frameObj
  local tmplType = widget.templateType
  local hasTips = widget.tips or false
  local tmplName = tmplType and BasicSettingTemType.Name[tmplType]
  if hasTips then
    tmplName = tmplName .. "WithTip"
  end
  local ftmplName = tmplName and "BasicSetting" .. tmplName .. "Template"
  local frameName = BasicSetting_GetFrameName(widget, pname)
  if not frameName then
    return
  end
  local parentName = widget.pname
  parentName = parentName or pname
  if widget.pname == "MapRuleTeamEditSettingPage2Sliding" then
    getglobal("MapRuleTeamEditSettingPage2Sliding")
  end
  if not HasUIFrame(frameName) and ftmplName then
    frameObj = UIFrameMgr:CreateFrameByTemplate("Frame", frameName, ftmplName, parentName)
    if frameObj then
      frameObj:Show()
    end
  else
    frameObj = getglobal(frameName)
  end
  if frameObj then
    if needInit == true then
      BasicSetting_InitWidgets(widget, frameObj)
    end
    local relativeName
    if parentName and HasUIFrame(parentName .. "Plane") then
      relativeName = parentName .. "Plane"
    else
      relativeName = parentName or ""
    end
    frameObj:SetPoint("topleft", relativeName, "topleft", posX, posY)
    if widget.id then
      frameObj:SetClientID(widget.id)
    end
  end
  return frameObj
end

function BasicSetting_InitWidgetTitle(wframe, widget)
  local titleFrame = getglobal(wframe:GetName() .. "Name")
  if titleFrame and widget.name then
    titleFrame:SetText(widget.name)
  end
end

function BasicSetting_InitWidgetSwicth(wframe, widget)
  local tips = widget.tips or false
  local titleFrame
  if tips then
    titleFrame = getglobal(wframe:GetName() .. "SwitchTitleText")
    local tipsText = getglobal(wframe:GetName() .. "TipsText")
    if tipsText then
      tipsText:SetText(tips)
      getglobal(wframe:GetName() .. "Tips"):SetFrameLevel(1200)
    end
  else
    titleFrame = getglobal(wframe:GetName() .. "SwitchTitle")
  end
  if widget.name and titleFrame then
    titleFrame:SetText(widget.name)
  end
  local state
  if widget.OnInit then
    local mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
    widget:OnInit(mainCtrl)
    state = widget.curState == true and 1 or 0
  else
    local optionId, val = 0, 0
    if not widget.ruleId then
      return
    end
    optionId, val = CurWorld:getRuleOptionID(widget.ruleId, optionId, val)
    if optionId == 2 then
      state = 0
    elseif optionId == 1 then
      state = 1
    elseif optionId == 33 then
      state = 0
    elseif optionId == 61 then
      state = 0
    elseif optionId == 79 then
      state = 0
    else
      state = 1
    end
  end
  TemplateSwitchBtn_SetState(wframe:GetName() .. "Switch", state, true)
end

function BasicSetting_InitWidgetSlider(wframe, widget)
  local mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  local titleFrame = getglobal(wframe:GetName() .. "BarLeftTitle")
  if widget.name and titleFrame then
    titleFrame:SetText(widget.name)
  end
  if widget.OnInit then
    widget:OnInit(mainCtrl)
  end
  local svalue = widget.curValue or 0
  local sliderBar = getglobal(wframe:GetName() .. "Bar")
  if sliderBar ~= nil then
    if widget.minValue and widget.maxValue then
      sliderBar:SetMinValue(widget.minValue)
      sliderBar:SetMaxValue(widget.maxValue)
    end
    if widget.valueStep then
      sliderBar:SetValueStep(widget.valueStep)
    end
    sliderBar:SetValue(svalue)
  end
  local valueText = getglobal(wframe:GetName() .. "BarRightTxt")
  if valueText then
    if widget.ruleId == 36 then
      valueText:SetText(svalue .. GetS(8005))
    elseif widget.ruleId == 37 then
      valueText:SetText(svalue .. GetS(559))
    else
      valueText:SetText(svalue)
    end
  end
end

function BasicSetting_InitWidgetOptionChoice(wframe, widget)
  local mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  local widgetname = wframe:GetName()
  local titleFrame = getglobal(widgetname .. "LeftTitle")
  if widget.name and titleFrame then
    titleFrame:SetText(widget.name)
  end
  if widget.OnInit then
    widget:OnInit(mainCtrl)
  end
  local selIndex = widget.curIndex or 1
  local curOptNum = #widget.optionNames
  local maxOptNum = 9
  for i = 1, maxOptNum do
    local btnObj = getglobal(widgetname .. "Btn" .. i)
    local tickObj = getglobal(widgetname .. "Btn" .. i .. "Tick")
    local nameObj = getglobal(widgetname .. "Btn" .. i .. "Name")
    local aOptionId
    if widget.optionIds then
      aOptionId = widget.optionIds[i]
    end
    if i <= curOptNum then
      btnObj:Show()
      nameObj:SetText(widget.optionNames[i])
      if i == selIndex then
        tickObj:Show()
      else
        tickObj:Hide()
      end
    else
      btnObj:Hide()
    end
  end
  BasicSetting_SetTickState(widgetname, selIndex)
end

function BasicSetting_InitWidgetDescText(wframe, widget)
end

function CheckPlayerActionState(pType)
  if WorldMgr ~= nil and ClientCurGame ~= nil then
    local player = ClientCurGame:getMainPlayer()
    if player ~= nil and WorldMgr.getPlayerPermit then
      local teamId = player:getTeam()
      return WorldMgr:getPlayerPermit(pType, teamId)
    end
  end
  return true
end

function IsFirstSetPlayResetBtn(val, hasrole)
  if val == 1 then
    setIsFirstEnterWorld(true)
    return true
  end
  if val == 0 and not hasrole then
    setIsFirstEnterWorld(false)
    return true
  end
  local result = getIsFirstEnterWorld()
  if val == 0 and result then
    setIsFirstEnterWorld(false)
    return true
  end
  return false
end

function getIsFirstEnterWorld()
  local worldID = WorldMgr:getWorldId()
  local mapkey = "IsFirstEnter_" .. worldID
  return getkv(mapkey, "FirstEnterMapList")
end

function setIsFirstEnterWorld(isFirst)
  local worldID = WorldMgr:getWorldId()
  local mapkey = "IsFirstEnter_" .. worldID
  setkv(mapkey, isFirst, "FirstEnterMapList")
end

function IsPlayerArchiveEditable()
  local playerArchiveSwitch = ns_version and ns_version.data_communication
  local flag = false
  if playerArchiveSwitch then
    if playerArchiveSwitch.switch == 1 then
      flag = true
    elseif playerArchiveSwitch.switch == 2 then
      local uinList = playerArchiveSwitch.white_list
      if uinList then
        local playerUin = AccountManager:getUin()
        for i = 1, #uinList do
          local aUin = uinList[i]
          if aUin == playerUin then
            flag = true
            break
          end
        end
      end
    elseif playerArchiveSwitch.switch == 3 then
      local level = getCreateLevel()
      if 0 < level then
        flag = true
      end
    end
  end
  return flag
end

function GetCurWorldRuleOptionVal(ruleId)
  if CurWorld ~= nil then
    local _, value = 0, 0
    _, value = CurWorld:getRuleOptionID(ruleId, _, value)
    return value
  end
  return 0
end

function SaveCurWorldArchivePropSetting(force)
  if ClientCurGame and CurWorld then
    local worldDesc = AccountManager:getCurWorldDesc()
    if not worldDesc or worldDesc.realowneruin ~= 0 and worldDesc.realowneruin ~= 1 and worldDesc.owneruin ~= worldDesc.realowneruin then
    else
      local owid = tostring(CurWorld:getOWID())
      if not owid then
        return
      end
      if not CurWorld:isGameMakerMode() then
        return
      end
      local bm = WorldMgr:getBaseSettingManager()
      if not bm then
        return
      end
      local sets = getkv("MapArchiveSetting", "game_map_archive_setting") or {}
      local prop = sets[owid] or {}
      local state = GetCurWorldRuleOptionVal(48) == 1 and 1 or 0
      prop.state = state
      if (BasicSettingArchivePropState or force or not prop.pattr) and state == 1 then
        local str = ""
        for index, value in ipairs(SaveArchiveProp) do
          local s = bm:getPlayerAttrState(value) and "1" or "0"
          str = str .. s
        end
        prop.pattr = str
      end
      local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
      local cloudCount = 0
      if SSLibVar then
        cloudCount = SSLibVar:GetCVarCountByScope(2)
      end
      prop.cloud = cloudCount
      sets[owid] = prop
      setkv("MapArchiveSetting", sets, "game_map_archive_setting")
    end
  end
  BasicSettingArchiveState = false
  BasicSettingArchivePropState = false
end

function GetMapArchiveSetting(owid)
  owid = tostring(owid)
  if not owid then
    return
  end
  local sets = getkv("MapArchiveSetting", "game_map_archive_setting")
  if sets and sets[owid] then
    local prop = sets[owid]
    return prop.state, prop.pattr, prop.cloud
  end
end

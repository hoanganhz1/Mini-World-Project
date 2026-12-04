local DeveloperEditTriggerDetailCtrl = Class("DeveloperEditTriggerDetailCtrl", ClassList.UIBaseCtrl)

function DeveloperEditTriggerDetailCtrl:Create(param)
  return ClassList.DeveloperEditTriggerDetailCtrl.new(param)
end

function DeveloperEditTriggerDetailCtrl:Init(param)
  self.define.optionNameBaseLen = 12
  self.define.textNameBaseLen = 12
  self.define.textNameExtraLen = 50
  self.define.optionNameHeight = 50
  self.define.optionNameEditBoxHeight = 20
  self.define.optionNameOffsetX = 18
  self.define.optionExtraWidth = 40
  self.define.optionIndexBase = 10000
  self.define.optionLevelBase = 1000000
  self.define.firstOptionPosX = 25
  self.define.firstOptionPosY = 10
  self.define.optionSpacingX = 15
  self.define.optionSpacingY = 92
  self.define.childOptionSpacingX = 45
  self.define.optionCount = 100
  self.define.boxCount = 30
  self.define.boxSpacingX = 24
  self.define.boxSpacingY = 24
  self.define.boxExtraWidth = 30
  self.define.chineseStartIndex = 224
  self.define.chineseWidth = 2
  self.define.englishWidth = 1
  self.define.chineseLen = 3
  self.define.englishLen = 1
  self.define.optionType = {
    event = 1,
    condition = 2,
    action = 3
  }
  self.define.parentType = {
    none = 0,
    option = 1,
    text = 2
  }
  self.define.textColor = {
    red = {
      233,
      21,
      20
    },
    green = {
      1,
      192,
      16
    },
    blue = {
      1,
      124,
      194
    },
    orange = {
      232,
      103,
      27
    }
  }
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
    {configName = "itemdef"},
    {},
    {},
    {},
    {configName = "coustomUI"},
    {configName = "elementID"},
    {configName = "textureID"},
    {configName = "pageIndex"},
    {configName = "qqMusicId"},
    {configName = "shoppage"}
  }
  self.define.stringTypeId = 1010
  self.define.rankTypeId = 1084
  self.define.ColorTypeId = 1056
  self.define.UrlTypeId = 1073
  self.define.optionList = {
    baseWidth = 1260,
    baseHeight = 570,
    baseOffsetY = 90
  }
  self.define.countLimitTips = GetS(13055)
  self.define.countLimitTipsTime = 3
  self.define.inputTips = GetS(13020)
  self:AddGameEvent()
  local language = get_game_lang()
  if language == 10 or language == 11 then
    self.define.textNameBaseLen = 8
  end
end

function DeveloperEditTriggerDetailCtrl:Start()
end

function DeveloperEditTriggerDetailCtrl:Refresh()
  self.view:ClearAllOptionAndTextDataEx()
  self.view:HideAllBox()
  local title = self.model:GetIncomingParam().title
  self.view:SetTitle(title)
  local id = self.model:GetIncomingParam().data.factor
  local config = ScriptSupportFunc:GetCsvConfig(id, "TriggerItem")
  if not config then
    return
  end
  local optionName = config.Name
  self.view:SetOptionName(optionName)
  local isUse = self.model:GetIncomingParam().isUse
  self.view:SetOptionState(isUse)
  self.view:HideAllOptionAndText()
  self.model:OrganizeData()
  self:AnalysisAllFormat()
  local optionIDs = self.view:GetOptionIDByLevel(1)
  for i = 1, #optionIDs do
    local id = optionIDs[i]
    self.view:HideAllChildOptionAndText(id)
  end
  self:RefreshDescView()
  self.view:UpdateListSize(true)
  self.view:SetShownPlayBtn(id)
  local autoCloseCallback = self.model:GetIncomingParam().autoCloseCallback
  if autoCloseCallback then
    autoCloseCallback(self)
    self:CloseBtnClicked()
  end
end

function DeveloperEditTriggerDetailCtrl:Reset()
  self.view:ClearAllOptionAndTextData()
  self.view:HideAllBox()
  EditorLang:saveLangFile(WorldMgr:getWorldId())
end

function DeveloperEditTriggerDetailCtrl:CloseBtnClicked()
  local triggerCtrl = self.model:GetIncomingParam().triggerCtrl
  if triggerCtrl then
    triggerCtrl:ItemEditDetailCallback()
    triggerCtrl:ChangeOptionUseState(self.model:GetIncomingParam().isUse)
  end
  GetInst("UIManager"):Close(self.define.uiName)
  CurMainPlayer:stopMusicByTrigger()
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
  end
  GetMusicManager():SetMusicPause(false)
end

function DeveloperEditTriggerDetailCtrl:GroupSpcOperate(param, paramIndex)
  local factor = param and param.factor
  local config
  config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
  if config == nil then
    config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerFunction")
  end
  if config == nil then
    return false
  end
  local groupix = -1
  local valueix = -1
  local groupix2 = -1
  local coustomUI = -1
  local elementID = -1
  for i = 1, 10 do
    local aParam1 = config["Param" .. i]
    local partype = aParam1 ~= "" and StringSplit(aParam1, ",")[1] or nil
    if partype == nil then
      break
    end
    if partype == "1061" and groupix == -1 then
      groupix = i
    elseif partype == "1053" then
      valueix = i
    elseif partype == "1061" and groupix ~= -1 then
      groupix2 = i
    end
    if partype == "1074" and coustomUI == -1 then
      coustomUI = i
    elseif partype == "1079" and elementID == -1 then
      elementID = i
    end
  end
  if groupix ~= -1 and (paramIndex == valueix and valueix ~= -1 or groupix2 == paramIndex and groupix2 ~= -1) then
    if param.param[groupix] == nil or next(param.param[groupix]) == nil then
      ShowGameTips(GetS(13069), 3)
    else
      ShowGameTips(GetS(13075), 3)
    end
    return true
  elseif coustomUI ~= -1 and paramIndex == elementID and elementID ~= -1 and (param.param[coustomUI] == nil or next(param.param[coustomUI]) == nil) then
    ShowGameTips(GetS(13077), 3)
    return true
  end
  return false
end

function DeveloperEditTriggerDetailCtrl:OptionBtnClicked()
  local id = this:GetClientID()
  self.model:SetCurSelectOptionID(id)
  local level, widgetIndex, paramIndex = self.model:GetOptionLevelAndIndex(id)
  paramIndex = self.model:ConvertParamPosToIndex(id, level, paramIndex)
  local firstLevelParam = self.model:GetIncomingParam().data
  local curLevel = 0
  local param = self.model:FindCurParam()
  local configId = param.factor
  local configName = ""
  if level == 1 then
    configName = "TriggerItem"
  else
    configName = "TriggerFunction"
  end
  local config = ScriptSupportFunc:GetCsvConfig(configId, configName)
  local paramString = config and config["Param" .. paramIndex] or ""
  local paramStringTable = StringSplit(paramString, ",")
  if not paramStringTable then
    return
  end
  local paramSetIndex = paramStringTable[1]
  local paramReadOnly = paramStringTable[2]
  local paramDef = DefMgr:getTriggerParamDef(tonumber(paramSetIndex))
  local inputable = 0
  local input = StringSplit(paramDef.UseInput, ",")
  if input then
    inputable = tonumber(input[1])
  end
  if inputable == 2 then
    local scriptData = {}
    if param and param.param and param.param[1] and param.param[1].param then
      scriptData = param.param[1].param
    else
      scriptData[2] = ""
    end
    self:OpenScriptEditFrame(scriptData)
  elseif inputable == 3 then
    self:OpenDevGoodsFrame()
  else
    if self:GroupSpcOperate(param, paramIndex) then
      return
    end
    local UseLibrary = paramDef.UseLibrary
    local tmp = StringSplit(UseLibrary, ",")
    UseLibrary = 1 <= #tmp and tmp[1] or "0"
    local useObject = paramDef.UseObject
    local tmp2 = StringSplit(useObject, ",")
    useObject = 1 <= #tmp2 and tmp2[1] or "0"
    local useEnum = paramDef.UseEnum
    local tmp3 = StringSplit(useEnum, ",")
    useEnum = 1 <= #tmp3 and tmp3[1] or "0"
    if tonumber(paramReadOnly) == 0 then
      if 1 < #input then
        inputable = tonumber(input[2])
      end
      UseLibrary = 2 <= #tmp and tmp[2] or "0"
      useObject = 2 <= #tmp2 and tmp2[2] or "0"
      useEnum = 2 <= #tmp3 and tmp3[2] or "0"
    end
    local layerParam = {}
    layerParam.triggerDetailCtrl = self
    layerParam.configId = configId
    layerParam.id = paramSetIndex
    layerParam.readOnly = paramReadOnly
    layerParam.useInput = inputable
    layerParam.useFunction = tonumber(paramDef.UseFunction)
    layerParam.useEnum = tonumber(useEnum)
    layerParam.useLibrary = tonumber(UseLibrary)
    layerParam.useVariable = tonumber(paramDef.UseVariable)
    layerParam.useObject = tonumber(useObject)
    layerParam.useTrigger = tonumber(paramDef.UseTrigger)
    layerParam.ObjFilter = self:IngoreUseObjSelect(useObject, config.DisplayFilter) or paramDef.ObjFilter
    layerParam.sstype = self.model:GetIncomingParam().sstype
    layerParam.oriParam = param
    layerParam.paramIndex = paramIndex
    local uiName = self.view:GetChild("Name", this)
    layerParam.nameColor = uiName:GetTextColor()
    layerParam.nameText = uiName:GetText()
    if firstLevelParam and firstLevelParam.factor == 3160007 and firstLevelParam.param and firstLevelParam.param[2] then
      local secondParam = firstLevelParam.param[2]
      if secondParam.param and secondParam.paramtype == 1101 then
        layerParam.selectValue = secondParam.param.param
      end
    end
    self.view:setDealMsg(false)
    if config.Type == 3 and config.ChildType == 19 or config.Type == 2 and config.ChildType == 15 or config.Type == 1 and config.ChildType == 12 then
      layerParam.uiid = self:GetUIID(param, paramIndex)
      if layerParam.sstype.name ~= "coustomui" and paramIndex ~= 1 then
        layerParam.useObject = 0
      end
      if configId == 2150001 and paramIndex == 1 then
        layerParam.useLibrary = 0
      end
      if tonumber(paramSetIndex) == 1075 then
        local param3Tab = StringSplit(paramStringTable[3] or "", "|") or {}
        layerParam.uiTypesTab = param3Tab
      end
    end
    GetInst("UIManager"):Open("DeveloperSelect", layerParam)
  end
end

function DeveloperEditTriggerDetailCtrl:IngoreUseObjSelect(param, display)
  if tonumber(param) ~= 52 then
    return
  end
  local tmp2 = StringSplit(display, ",")
  local itemid = tmp2[5]
  if not itemid then
    return
  end
  return itemid
end

function DeveloperEditTriggerDetailCtrl:GetUIID(param, index)
  local uidata = param.param[index - 1]
  if not uidata then
    return
  end
  if type(uidata) == "table" and uidata.paramtype == 1074 then
    if uidata.factor == 999999 then
      local sstype = self.model:GetIncomingParam().sstype
      return sstype.require and sstype.require.coustomuiid
    else
      return uidata.param.param
    end
  end
end

function DeveloperEditTriggerDetailCtrl:OpenScriptEditFrame(dataParam)
  local function callback(scriptData)
    print("DeveloperEditTriggerDetailCtrl:OpenScriptEditFrame:callback:")
    
    print(scriptData)
    local dataParam = {}
    dataParam[1] = scriptData.content
    dataParam[2] = scriptData.title
    self:AddScriptParam(dataParam)
  end
  
  local data = {title = "", content = ""}
  if dataParam then
    data.content = dataParam[1] or ""
    data.title = dataParam[2] or ""
  end
  local param = {}
  param.scriptType = "action"
  param.scriptData = data
  param.callback = callback
  param.curType = self.model:GetIncomingParam().sstype
  GetInst("MiniUIManager"):OpenUI("developerScriptEditor", "miniui/miniworld/ugc_developerScriptEdtior", "DeveloperScriptEditorAutoGen", param)
end

function DeveloperEditTriggerDetailCtrl:OpenDevGoodsFrame()
  local function callback(itemdef)
    print("DeveloperEditTriggerDetailCtrl:OpenDevGoodsFrame:callback:")
    
    if itemdef then
      print(itemdef)
      local dataParam = {}
      dataParam[1] = itemdef.ItemID or 0
      dataParam[2] = itemdef.Name or ""
      self:AddDevGoodsBuyParam(dataParam)
    end
  end
  
  local param = {}
  param.callBack = callback
  param.disableOperateUI = true
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_triggerstore"
  })
  GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
end

function DeveloperEditTriggerDetailCtrl:OptionOpenOrCloseBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  self:RefreshOptionState(id)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AnalysisOptionFormat(id, configName, isChild, data)
  local config = ScriptSupportFunc:GetCsvConfig(id, configName)
  local desc = config and config.Desc or ""
  local stringTable = StringSplit(desc, "|")
  local lastOptionIndex = self.model:GetLastOptionIndex()
  local posIndex = 0
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    local isChild = isChild and i == 1
    if flag == "@" then
      aString = string.gsub(aString, "%s+", "")
      local paramIndex = string.sub(aString, 2, #aString)
      local dataParam = data.param[tonumber(paramIndex)]
      local configParam = config and config["Param" .. paramIndex] or ""
      local configParamStringTable = StringSplit(configParam, ",")
      local configParamSetIndex = configParamStringTable[1]
      local triggerParamDef = DefMgr:getTriggerParamDef(tonumber(configParamSetIndex))
      posIndex = posIndex + 1
      self.model:SavePosAndParamIndex(id, posIndex, tonumber(paramIndex))
      if dataParam ~= nil then
        if type(dataParam) == "table" then
          local id = dataParam.factor
          if id then
            if id == DeveloperEnumTypeID then
              local configName = "TriggerEnum"
              local config = ScriptSupportFunc:GetCsvConfig(dataParam.param, configName)
              local desc = config and config.EnumName or "invalid"
              local useInput = false
              local canOpen = false
              local textColor = self.define.textColor.blue
              local isCanUse = self.model:IsParamCanUse(dataParam.param)
              if not isCanUse then
                textColor = self.define.textColor.orange
              end
              local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
              self:AppendOption(optionParam)
              lastOptionIndex = 0
            elseif id == DeveloperLibraryTypeID then
              self:AppendLibraryOption(dataParam.param, isChild)
              lastOptionIndex = 0
            elseif id == DeveloperVariableTypeID then
              self:AppendVariableOption(dataParam.param, isChild)
              lastOptionIndex = 0
            elseif id == DeveloperObjTypeID then
              self:AppendObjOption(dataParam.param, isChild)
              lastOptionIndex = 0
            elseif id == DeveloperTriggerTypeID then
              self:AppendTriggerOption(dataParam.param, isChild)
              lastOptionIndex = 0
            elseif id == DeveloperScriptTypeID then
              self:AppendScriptOption(dataParam.param)
              lastOptionIndex = 0
            elseif id == DeveloperDevGoodsFactorID then
              self:AppendDevGoodsOption(dataParam.param)
            else
              local configName = "TriggerFunction"
              local config = ScriptSupportFunc:GetCsvConfig(id, configName)
              local desc = config and config.Name or "invalid"
              local useInput = false
              local canOpen = true
              local textColor = self.define.textColor.green
              local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
              self:AppendOption(optionParam)
              lastOptionIndex = self.model:GetCurOptionIndex()
              self.model:SetLastOptionIndex(lastOptionIndex)
              self:AnalysisOptionFormat(id, configName, true, dataParam)
            end
          else
            local desc = triggerParamDef.DefaultValue
            if desc == "" then
              desc = triggerParamDef.Desc
            end
            local useInput = false
            local canOpen = false
            local textColor = self.define.textColor.red
            local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
            self:AppendOption(optionParam)
            lastOptionIndex = 0
          end
        else
          local desc = dataParam
          local useInput = false
          local canOpen = false
          local textColor = self.define.textColor.blue
          local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
          local cfid = self.model:GetIncomingParam().data.factor
          optionParam.langIdx = cfid
          self:AppendOption(optionParam)
          lastOptionIndex = 0
        end
      else
        local desc = triggerParamDef.DefaultValue
        if desc == "" then
          desc = triggerParamDef.Desc
        end
        local useInput = false
        local canOpen = false
        local textColor = self.define.textColor.red
        local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
        self:AppendOption(optionParam)
        lastOptionIndex = 0
      end
    else
      local desc = aString
      local optionIndex = self.model:GetCurOptionIndex()
      if isChild then
        if lastOptionIndex ~= 0 then
          optionIndex = lastOptionIndex
          lastOptionIndex = 0
        end
      elseif lastOptionIndex ~= 0 then
        optionIndex = lastOptionIndex
        lastOptionIndex = 0
        self.model:SetLastOptionIndex(0)
      end
      local textParam = self:OrganizeTextParam(desc, isChild, optionIndex)
      self:AppendText(textParam)
    end
  end
end

function DeveloperEditTriggerDetailCtrl:OrganizeTextParam(desc, isChild, layOnIndex)
  local textParam = {
    name = desc,
    parentType = self.define.parentType.none,
    layOnIndex = layOnIndex
  }
  if isChild then
    textParam.parentType = self.define.parentType.option
    textParam.layOnIndex = self.model:GetCurOptionIndex()
  end
  return textParam
end

function DeveloperEditTriggerDetailCtrl:OrganizeOptionParam(desc, isChild, layOnIndex, useInput, canOpen, textColor)
  local optionParam = {
    name = desc,
    parentType = self.define.parentType.none,
    layOnIndex = self.model:GetCurTextIndex()
  }
  if isChild then
    optionParam.parentType = self.define.parentType.option
    optionParam.layOnIndex = self.model:GetCurOptionIndex()
  end
  if layOnIndex then
    optionParam.layOnIndex = layOnIndex
  end
  optionParam.useInput = useInput
  optionParam.canOpen = canOpen
  optionParam.textColor = textColor
  return optionParam
end

function DeveloperEditTriggerDetailCtrl:AnalysisAllFormat()
  local id = self.model:GetIncomingParam().data.factor
  local configName = "TriggerItem"
  self:AnalysisOptionFormat(id, configName, false, self.model:GetIncomingParam().data)
end

function DeveloperEditTriggerDetailCtrl:AppendText(param)
  self.model:SetCurTextIndex(self.model:GetCurTextIndex() + 1)
  local curTextIndex = self.model:GetCurTextIndex()
  local name = param.name
  local nameLen = self:CalculateStringWidth(name) * self.define.textNameBaseLen
  local parentType = param.parentType
  local layOnIndex = param.layOnIndex
  self.view:ShowText(name, nameLen, curTextIndex, parentType, layOnIndex)
end

function DeveloperEditTriggerDetailCtrl:AppendLibraryOption(param, isChild)
  local childType = param.factor
  local childId = param.param
  if childType == 12 then
    local useInput = false
    local canOpen = false
    local desc = ScriptSupportFunc:GetModelName(childId)
    local textColor = self.define.textColor.red
    if desc and desc ~= "" then
      textColor = self.define.textColor.blue
    else
      desc = "invalid"
    end
    local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
    self:AppendOption(optionParam)
  else
    local configName = self.define.libraryType[childType].configName
    local data
    local isEditModLIb = false
    local CurEditMod = ModEditorMgr:getCurrentEditMod()
    if CurEditMod then
      isEditModLIb = not CurEditMod:isExportMod()
    end
    local sstype = self.model:GetIncomingParam().sstype
    if sstype.modpacketid and sstype.modpacketid ~= "" then
      if configName == "buffdef" or configName == "itemdef" or configName == "monster" then
        local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
        if childType == 1 then
          typename = "block"
        end
        local PluginAllocate = SSMgrResource:GetPluginAllocate()
        if PluginAllocate then
          childId = configName == "buffdef" and ScriptSupportFunc:Buff2Csvid(childId) or childId
          childId = PluginAllocate:TransfomOrigin2Current(sstype.modpacketid, typename, childId, true)
        end
      end
      data = {IsGetModDef = true}
    elseif configName == "buffdef" and isEditModLIb then
      data = {findinall = true}
    end
    local config = ScriptSupportFunc:GetCsvConfig(childId, configName, data)
    local desc = config and config.Name or "invalid"
    local useInput = false
    local canOpen = false
    local textColor = config and self.define.textColor.blue or self.define.textColor.red
    if configName == "sounddef" and childId < 0 then
      local item = GetInst("ResourceDataManager"):GetCustomAudioItemById(childId)
      if item then
        desc = item.name
        textColor = self.define.textColor.blue
      end
    end
    local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
    self:AppendOption(optionParam)
  end
end

function DeveloperEditTriggerDetailCtrl:AppendVariableOption(param, isChild)
  local childId = param
  local desc = ""
  local info = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):GetScopeTypeVar(childId)
  if info then
    desc = info.name
  end
  local useInput = false
  local canOpen = false
  local textColor = self.define.textColor.blue
  local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
  self:AppendOption(optionParam)
end

function DeveloperEditTriggerDetailCtrl:AppendObjOption(param, isChild)
  local childId = param
  local data = TriggerObjLibMgr:getAreaDataByUUID(childId)
  if not data then
    data = TriggerObjLibMgr:getPositionByUUID(childId)
    data = data or LivingToolMgr:getLivingTool(childId)
    data = data or TriggerObjLibMgr:GetDisplayBoardByUUID(childId)
  end
  local desc = data and data.name or childId
  local useInput = false
  local canOpen = false
  local textColor = self.define.textColor.blue
  local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
  self:AppendOption(optionParam)
end

function DeveloperEditTriggerDetailCtrl:AppendTriggerOption(param, isChild)
  local childType = param.factor
  local childIds = param.param
  local desc = ""
  local triggerInfo
  if tonumber(childType) == 1 then
    triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
    if triggerInfo then
      desc = triggerInfo.title
    end
  else
    triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
    if triggerInfo then
      desc = triggerInfo.groupname
    end
  end
  local useInput = false
  local canOpen = false
  local textColor = self.define.textColor.blue
  local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
  self:AppendOption(optionParam)
end

function DeveloperEditTriggerDetailCtrl:AppendScriptOption(param)
  local scriptData = {}
  scriptData.content = param and param[1]
  scriptData.title = param and param[2] or ""
  local desc = scriptData.title
  local useInput = false
  local canOpen = false
  local textColor = self.define.textColor.blue
  local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
  self:AppendOption(optionParam)
end

function DeveloperEditTriggerDetailCtrl:AppendDevGoodsOption(param)
  local scriptData = {}
  scriptData.itemid = param and param[1] or 0
  scriptData.name = param and param[2] or ""
  local desc = scriptData.name
  local useInput = false
  local canOpen = false
  local textColor = self.define.textColor.blue
  local optionParam = self:OrganizeOptionParam(desc, isChild, nil, useInput, canOpen, textColor)
  self:AppendOption(optionParam)
end

function DeveloperEditTriggerDetailCtrl:AppendOption(param, pEditBoxOriValue)
  self.model:SetCurOptionIndex(self.model:GetCurOptionIndex() + 1)
  local curOptionIndex = self.model:GetCurOptionIndex()
  local name = param.name
  if param.langIdx then
    if not self.model:IsShowTranslate() then
      param.langIdx = nil
    else
      local dataIndex = self.model:GetIncomingParam().dataIndex
      local langkey = DeveloperGetLangKey(dataIndex, curOptionIndex)
      self:AddLangDesc(langkey)
      local txt = GetEditorLangShowText(name, langkey)
      name = txt
    end
  end
  local nameLen = self:CalculateStringWidth(name) * self.define.textNameBaseLen
  local parentType = param.parentType
  local layOnIndex = param.layOnIndex
  local useInput = param.useInput
  local canOpen = param.canOpen
  local textColor = param.textColor
  local sid, pid = self.view:ShowOption(name, nameLen, curOptionIndex, parentType, layOnIndex, useInput, canOpen, textColor, pEditBoxOriValue, param.langIdx)
  if sid and pid then
    self.model:SetUIinheritor(sid, pid)
  end
end

function DeveloperEditTriggerDetailCtrl:AddLangDesc(langkey)
  local key = langkey
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  local lang = EditorLang:getLangByKey(wid, fwid, key)
  return self.model:SetLangDesc(key, lang)
end

function DeveloperEditTriggerDetailCtrl:ModifyOption(param)
  local curOptionID = param.optionId or self.model:GetCurSelectOptionID()
  local curOptionIndex = self.view:GetOptionIndexByID(curOptionID)
  local name = param.name
  local nameLen = self:CalculateStringWidth(name) * self.define.textNameBaseLen
  local canOpen = param.canOpen
  local textColor = param.textColor
  self.view:SetOption(name, nameLen, curOptionIndex, canOpen, textColor)
end

function DeveloperEditTriggerDetailCtrl:HideTranslateBtn()
  local curOptionID = self.model:GetCurSelectOptionID()
  local curOptionIndex = self.view:GetOptionIndexByID(curOptionID)
  self.view:TranslateBtnActive(curOptionIndex, false)
end

function DeveloperEditTriggerDetailCtrl:AddValueParam(pOriValue)
  self.model:AddValueParam(pOriValue)
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, true)
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local curOptionIndex = self.view:GetOptionIndexByID(curOptionID)
  local option = self.view:GetOptionByIndex(curOptionIndex)
  if self.model:IsShowTranslate() then
    self.view:TranslateBtnActive(curOptionIndex, true)
  else
    self.view:TranslateBtnActive(curOptionIndex, false)
  end
  if option then
    local dataIndex = self.model:GetIncomingParam().dataIndex
    local langkey = DeveloperGetLangKey(dataIndex, curOptionIndex)
    local langDesc = self:AddLangDesc(langkey)
    if langDesc and langDesc.val then
      langDesc.val = ""
      if ShowTranslateBtn("trigger_node_lang_desc" .. curOptionIndex, WorldMgr:getWorldId()) then
        ShowTranslateTextState("trigger_node_lang_desc" .. curOptionIndex, WorldMgr:getWorldId())
      end
    end
    local textStr = self.define.inputTips
    local parentOptionId = option:GetClientUserData(1)
    local optionParam = {
      name = textStr,
      canOpen = true,
      textColor = self.define.textColor.red,
      optionId = curOptionID
    }
    self:ModifyOption(optionParam)
    local isChild = true
    local curSelectIndex = self.view:GetOptionIndexByID(curOptionID)
    local useInput = true
    local canOpen = false
    local textColor = self.define.textColor.red
    local optionParam = self:OrganizeOptionParam("   ", isChild, curSelectIndex, useInput, canOpen, textColor)
    self:AppendOption(optionParam, pOriValue)
    self:AddBoxForSelectedParam()
    
    local function callback()
      self.view:ShowBoxForValueInput(self.model:GetCurOptionIndex())
    end
    
    threadpool:delay(0.1, callback)
    self:RefreshDescView()
    self.view:UpdateListSize()
  end
end

function DeveloperEditTriggerDetailCtrl:GetCurParam()
  local param, index = self.model:FindCurParam()
  if param and param.param and param.param[index] then
    return param.param[index]
  end
  return nil
end

function DeveloperEditTriggerDetailCtrl:AddFucParam(paramID)
  self.view:ClearTempID()
  local ix, tmid = self.model:AddFucParam(paramID)
  if ix and tmid then
    self:AutoAddFuncParam(ix, tmid)
    return
  end
  local curOptionID = self.model:GetCurSelectOptionID()
  self.model:DelChildOptionData(curOptionID)
  self:RefreshOptionState(curOptionID, true)
  self:DeleteChildOptionAndText(curOptionID)
  local config = ScriptSupportFunc:GetCsvConfig(paramID, "TriggerFunction")
  local desc = config and config.Desc or "invalid"
  local stringTable = StringSplit(desc, "|")
  local optionIndex = 0
  local textIndex = 0
  local name = config and config.Name or "invalid"
  local optionParam = {
    name = name,
    canOpen = true,
    textColor = self.define.textColor.green
  }
  self:ModifyOption(optionParam)
  local param, index = self.model:FindCurParam()
  local data = param.param[index]
  
  local function addOption(desc, color)
    local isChild = false
    if optionIndex == 1 and textIndex == 0 then
      isChild = true
    end
    local curSelectOptionID = self.model:GetCurSelectOptionID()
    local curSelectIndex = self.view:GetOptionIndexByID(curSelectOptionID)
    if not isChild then
      curSelectIndex = nil
    end
    local useInput = false
    local canOpen = false
    local textColor = color or self.define.textColor.red
    local optionParam = self:OrganizeOptionParam(desc, isChild, curSelectIndex, useInput, canOpen, textColor)
    self:AppendOption(optionParam)
  end
  
  local function addText(desc)
    local isChild = false
    if optionIndex == 0 and textIndex == 1 then
      isChild = true
    end
    local curSelectOptionID = self.model:GetCurSelectOptionID()
    local curSelectIndex = self.view:GetOptionIndexByID(curSelectOptionID)
    if not isChild then
      curSelectIndex = self.model:GetCurOptionIndex()
    end
    local textParam = self:OrganizeTextParam(desc, isChild, curSelectIndex)
    textParam.layOnIndex = curSelectIndex
    self:AppendText(textParam)
  end
  
  local function getDefaultDesc(paramIndex)
    local configParam = config and config["Param" .. paramIndex] or ""
    local configParamStringTable = StringSplit(configParam, ",")
    local configParamSetIndex = configParamStringTable[1]
    local triggerParamDef = DefMgr:getTriggerParamDef(tonumber(configParamSetIndex))
    local desc = triggerParamDef.DefaultValue
    if desc == "" then
      desc = triggerParamDef.Desc
    end
    return desc, self.define.textColor.red
  end
  
  local function getEnumDesc(enumId)
    local configName = "TriggerEnum"
    local config = ScriptSupportFunc:GetCsvConfig(enumId, configName)
    local desc = config and config.EnumName or "invalid"
    local textColor = self.define.textColor.blue
    local isCanUse = self.model:IsParamCanUse(enumId)
    if not isCanUse then
      textColor = self.define.textColor.orange
    end
    return desc, textColor
  end
  
  local function getLibraryDesc(libraryParam)
    local childType = libraryParam.factor
    local childId = libraryParam.param
    if childType == 12 then
      local desc = ScriptSupportFunc:GetModelName(childId)
      return desc, self.define.textColor.blue
    else
      local configName = self.define.libraryType[childType].configName
      local config = ScriptSupportFunc:GetCsvConfig(childId, configName)
      local desc = config and config.Name or "invalid"
      return desc, self.define.textColor.blue
    end
  end
  
  local function getVariableDesc(variableParam)
    local desc = ""
    local info = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):GetScopeTypeVar(variableParam)
    if info then
      desc = info.name
    end
    return desc, self.define.textColor.blue
  end
  
  local function getObjDesc(objParam)
    local data = TriggerObjLibMgr:getAreaDataByUUID(objParam)
    if not data then
      data = TriggerObjLibMgr:getPositionByUUID(objParam)
      data = data or LivingToolMgr:getLivingTool(objParam)
    end
    local desc = data and data.name or objParam
    return desc, self.define.textColor.blue
  end
  
  local function getTriggerDesc(triggerParam)
    local childType = triggerParam.factor
    local childIds = triggerParam.param
    local desc = ""
    local triggerInfo
    if tonumber(childType) == 1 then
      triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
      if triggerInfo then
        desc = triggerInfo.title
      end
    else
      triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
      if triggerInfo then
        desc = triggerInfo.groupname
      end
    end
    return desc, self.define.textColor.blue
  end
  
  local function getFucDesc(fucId)
    local configName = "TriggerFunction"
    local config = ScriptSupportFunc:GetCsvConfig(fucId, configName)
    local desc = config and config.Name or "invalid"
    return desc, self.define.textColor.red
  end
  
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    if flag == "@" then
      optionIndex = optionIndex + 1
      aString = string.gsub(aString, "%s+", "")
      local paramIndex = string.sub(aString, 2, #aString)
      local dataParam = data.param[tonumber(paramIndex)]
      if dataParam ~= nil then
        if type(dataParam) == "table" then
          local id = dataParam.factor
          if id then
            if id == DeveloperEnumTypeID then
              local desc, color = getEnumDesc(dataParam.param)
              addOption(desc, color)
            elseif id == DeveloperLibraryTypeID then
              local desc, color = getLibraryDesc(dataParam.param)
              addOption(desc, color)
            elseif id == DeveloperVariableTypeID then
              local desc, color = getVariableDesc(dataParam.param)
              addOption(desc, color)
            elseif id == DeveloperObjTypeID then
              local desc, color = getObjDesc(dataParam.param)
              addOption(desc, color)
            elseif id == DeveloperTriggerTypeID then
              local desc, color = getTriggerDesc(dataParam.param)
              addOption(desc, color)
            else
              local desc, color = getFucDesc(id)
              addOption(desc, color)
            end
          else
            local desc, color = getDefaultDesc(paramIndex)
            addOption(desc, color)
          end
        else
          local desc = dataParam
          local color = self.define.textColor.blue
          addOption(desc, color)
        end
      else
        local desc, color = getDefaultDesc(paramIndex)
        addOption(desc, color)
      end
    else
      textIndex = textIndex + 1
      addText(aString)
    end
  end
  
  local function callback()
    self:AddBoxForSelectedParam()
    self.view:UpdateListSize()
  end
  
  threadpool:delay(0.1, callback)
end

function DeveloperEditTriggerDetailCtrl:AddEnumParam(paramID)
  self.model:AddEnumParam(paramID)
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local configName = "TriggerEnum"
  local config = ScriptSupportFunc:GetCsvConfig(paramID, configName)
  local desc = config and config.EnumName or "invalid"
  local textColor = self.define.textColor.blue
  local isCanUse = self.model:IsParamCanUse(paramID)
  if not isCanUse then
    textColor = self.define.textColor.orange
  end
  local optionParam = {
    name = desc,
    canOpen = false,
    textColor = textColor
  }
  self:ModifyOption(optionParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddLibraryParam(param)
  local childType = param.factor
  local childId = param.param
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local data
  local configName = self.define.libraryType[childType].configName
  local isEditModLIb = false
  local CurEditMod = ModEditorMgr:getCurrentEditMod()
  if CurEditMod then
    isEditModLIb = not CurEditMod:isExportMod()
  end
  local sstype = self.model:GetIncomingParam().sstype
  if sstype.modpacketid and sstype.modpacketid ~= "" then
    if configName == "buffdef" or configName == "itemdef" or configName == "monster" then
      local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
      if childType == 1 then
        typename = "block"
      end
      local PluginAllocate = SSMgrResource:GetPluginAllocate()
      if PluginAllocate then
        childId = configName == "buffdef" and ScriptSupportFunc:Buff2Csvid(childId) or childId
        childId = PluginAllocate:TransfomOrigin2Current(sstype.modpacketid, typename, childId, true)
      end
    end
    data = {IsGetModDef = true}
  elseif configName == "buffdef" and isEditModLIb then
    data = {findinall = true}
  end
  local config = ScriptSupportFunc:GetCsvConfig(childId, configName, data)
  local desc = config and config.Name or "invalid"
  if configName == "sounddef" and childId < 0 then
    local item = GetInst("ResourceDataManager"):GetCustomAudioItemById(childId)
    if item then
      desc = item.name
    end
  end
  local canOpen = false
  local textColor = self.define.textColor.blue
  if desc == "invalid" then
    textColor = self.define.textColor.red
  end
  local curOptionID = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = desc,
    canOpen = canOpen,
    textColor = textColor,
    optionId = curOptionID
  }
  self:ModifyOption(optionParam)
  local libraryParam = {factor = DeveloperLibraryTypeID, param = param}
  self.model:AddLibraryParam(libraryParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddModParam(param)
  local childType = param.factor
  local childId = param.param
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local desc = ScriptSupportFunc:GetModelName(childId)
  local modename = (not desc or desc == "") and "invalid" or desc
  local textColor = (not desc or desc == "") and self.define.textColor.red or self.define.textColor.blue
  local canOpen = false
  local curOptionID = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = modename,
    canOpen = canOpen,
    textColor = textColor,
    optionId = curOptionID
  }
  self:ModifyOption(optionParam)
  local libraryParam = {factor = DeveloperLibraryTypeID, param = param}
  self.model:AddLibraryParam(libraryParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
  if childId and SSMgrShopModel:checkModeLockInEdit(childId) then
    SSMgrShopModel:addModelInEdit(childId)
  end
end

function DeveloperEditTriggerDetailCtrl:AddVariableParam(param)
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local id = param.id
  local name = param.name
  local optionId = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = name,
    canOpen = false,
    textColor = self.define.textColor.blue,
    optionId = optionId
  }
  self:ModifyOption(optionParam)
  self.model:AddVariableParam(id)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddObjParam(param)
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local id = param.id
  local name = param.name
  local optionId = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = name,
    canOpen = false,
    textColor = self.define.textColor.blue,
    optionId = optionId
  }
  self:ModifyOption(optionParam)
  self.model:AddObjParam(id)
  self:AddBoxForSelectedParam()
  self:RefreshDescView()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddTriggerParam(param)
  local childType = param.factor
  local childIds = param.param
  local curOptionID = self.model:GetCurSelectOptionID()
  self:RefreshOptionState(curOptionID, false)
  self:DeleteChildOptionAndText(curOptionID)
  local desc = ""
  local triggerInfo
  if tonumber(childType) == 1 then
    if childIds.title then
      desc = childIds.title
    else
      triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
      desc = triggerInfo.title
    end
  elseif childIds.groupname then
    desc = childIds.groupname
  else
    triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
    desc = triggerInfo.groupname
  end
  local canOpen = false
  local textColor = self.define.textColor.blue
  local curOptionID = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = desc,
    canOpen = canOpen,
    textColor = textColor,
    optionId = curOptionID
  }
  self:ModifyOption(optionParam)
  local triggerParam = {factor = DeveloperTriggerTypeID, param = param}
  self.model:AddTriggerParam(triggerParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddScriptParam(param)
  local desc = param and param[2] or ""
  local canOpen = false
  local textColor = self.define.textColor.blue
  local curOptionID = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = desc,
    canOpen = canOpen,
    textColor = textColor,
    optionId = curOptionID
  }
  self:ModifyOption(optionParam)
  local scriptParam = {factor = DeveloperScriptTypeID, param = param}
  self.model:AddScriptParam(scriptParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:AddDevGoodsBuyParam(param)
  local desc = param[2] or ""
  local canOpen = false
  local textColor = self.define.textColor.blue
  local curOptionID = self.model:GetCurSelectOptionID()
  local optionParam = {
    name = desc,
    canOpen = canOpen,
    textColor = textColor,
    optionId = curOptionID
  }
  self:ModifyOption(optionParam)
  local scriptParam = {factor = DeveloperDevGoodsFactorID, param = param}
  self.model:AddDevGoodsBuyParam(scriptParam)
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
end

function DeveloperEditTriggerDetailCtrl:DeleteChildOptionAndText(optionID)
  self.view:HideAllChildOptionAndText(optionID)
  self.view:ResetChildOptionAndTextParentID(optionID)
end

function DeveloperEditTriggerDetailCtrl:RefreshOptionState(id, curState, pIsAll)
  local curOptionID = id
  local curOptionIndex = self.view:GetOptionIndexByID(curOptionID, pIsAll)
  local option = self.view:GetOptionByIndex(curOptionIndex)
  if option then
    local state
    if curState ~= nil then
      state = curState
    else
      state = not self.model:GetCurOpenState(curOptionID)
    end
    self.model:SetCurOpenState(curOptionID, state)
    local stateList = self.model:GetCurOpenStateList()
    self.view:ShowOptionState(option, state, stateList)
  end
end

function DeveloperEditTriggerDetailCtrl:OptionNameEditBoxTextSet()
  local option = this:GetParentFrame()
  local editBoxStr = self.view:GetOptionEditBoxString(option)
  local editBoxStrLen = self:CalculateStringWidth(editBoxStr) * self.define.textNameBaseLen + self.define.textNameExtraLen
  self.view:ChangeOptionEditSize(option, editBoxStr, editBoxStrLen)
  self:AddBoxForSelectedParam()
  
  local function callback()
    local curOptionID = option:GetClientID()
    local curOptionIndex = self.view:GetOptionIndexByID(curOptionID)
    self.view:ShowBoxForValueInput(curOptionIndex)
  end
  
  threadpool:delay(0.1, callback)
end

local IgnoreChinese = {
  [3210002] = true,
  [3210004] = true,
  [3210006] = true,
  [3210007] = true,
  [3210009] = true,
  [3210010] = true,
  [3210011] = true,
  [3210012] = true
}

function DeveloperEditTriggerDetailCtrl:OptionNameEditBoxFocusLost()
  local option = this:GetParentFrame()
  local editBoxStr = self.view:GetOptionEditBoxString(option)
  if CheckFilterString(editBoxStr) or GetInst("MembersSysMgr") and GetInst("MembersSysMgr"):CheckStringFitVipFaceCode(editBoxStr, true) then
    ShowGameTips(GetS(121), 3)
  else
    local parentOptionId = option:GetClientUserData(1)
    self.model:DelChildOptionData(parentOptionId)
    local level, widgetIndex, paramIndex = self.model:GetOptionLevelAndIndex(parentOptionId)
    paramIndex = self.model:ConvertParamPosToIndex(parentOptionId, level, paramIndex)
    local firstLevelParam = self.model:GetIncomingParam().data
    local curLevel = 0
    local param = self.model:FindCurParam()
    local configId = param.factor
    local configName = ""
    if level == 1 then
      configName = "TriggerItem"
    else
      configName = "TriggerFunction"
    end
    local config = ScriptSupportFunc:GetCsvConfig(configId, configName)
    local paramString = config and config["Param" .. paramIndex] or ""
    local paramStringTable = StringSplit(paramString, ",")
    if not paramStringTable then
      return
    end
    local paramSetIndex = paramStringTable[1]
    local paramReadOnly = paramStringTable[2]
    if tonumber(paramSetIndex) ~= self.define.stringTypeId and tonumber(paramSetIndex) ~= self.define.ColorTypeId and tonumber(paramSetIndex) ~= self.define.UrlTypeId and tonumber(paramSetIndex) ~= self.define.rankTypeId then
      editBoxStr = tonumber(editBoxStr)
      if editBoxStr == nil then
        editBoxStr = 0
      end
    end
    if type(editBoxStr) == "number" then
      editBoxStr = self.model:optimialValue(param.factor, editBoxStr, paramIndex)
    end
    if firstLevelParam and firstLevelParam.factor and IgnoreChinese[firstLevelParam.factor] and type(editBoxStr) == "string" then
      local _, index = self.model:FindCurParam()
      if index == 2 and string.match(editBoxStr, "[^%p%w]") then
        editBoxStr = ""
        ShowGameTips(GetS(13083), 3)
      end
    end
    local optionParam = {
      name = editBoxStr,
      canOpen = false,
      textColor = self.define.textColor.blue,
      optionId = parentOptionId
    }
    self:ModifyOption(optionParam)
    self.model:AddValueParam(editBoxStr)
    option:Hide()
    self:AddBoxForSelectedParam()
  end
end

function DeveloperEditTriggerDetailCtrl:OptionNameEditBoxEnterPressed()
  self:OptionNameEditBoxFocusLost()
end

function DeveloperEditTriggerDetailCtrl:AddBoxForSelectedParam()
  local stateList = self.model:GetCurOpenStateList()
  self.view:HideAllBox()
  self.view:ShowBoxForSelectedParam(stateList)
end

function DeveloperEditTriggerDetailCtrl:SwitchBtnClicked()
  self.model:GetIncomingParam().isUse = not self.model:GetIncomingParam().isUse
  self.view:SetOptionState(self.model:GetIncomingParam().isUse)
end

function DeveloperEditTriggerDetailCtrl:CalculateStringWidth(str)
  local language = get_game_lang()
  if language ~= 3 and language ~= 10 and language ~= 11 then
    local lenInByte = #tostring(str)
    local width = 0
    local i = 1
    local icount = 0
    while lenInByte >= i do
      local curByte = string.byte(str, i)
      local byteCount = 0
      if curByte >= self.define.chineseStartIndex then
        width = width + self.define.chineseWidth
        byteCount = self.define.chineseLen
      else
        if curByte ~= 32 and curByte ~= 46 then
          width = width + self.define.englishWidth
        else
          if icount % 2 == 0 then
            width = width + self.define.englishWidth
          end
          icount = icount + 1
        end
        byteCount = self.define.englishLen
      end
      i = i + byteCount
    end
    return width
  else
    local lenInByte = #tostring(str)
    local width = 0
    local i = 1
    while lenInByte >= i do
      local curByte = string.byte(str, i)
      if curByte <= 127 then
        width = width + 1
      end
      i = i + 1
    end
    local realWidth = math.ceil((lenInByte - width) / 4) + width
    return realWidth
  end
end

function DeveloperEditTriggerDetailCtrl:DescCloseBtnClicked()
  getglobal("DeveloperEditTriggerDetailDescView"):Hide()
end

function DeveloperEditTriggerDetailCtrl:RefreshDescView()
  local isComplete = self.model:GetIsComplete()
  local isPaUseful = self.model:GetIsPaUseful()
  local id = self.model:GetIncomingParam().data.factor
  self.view:ShowEventDescView(id, isComplete, isPaUseful)
  self.view:setDealMsg(true)
end

function DeveloperEditTriggerDetailCtrl:PlayBtnClicked()
  if not CurMainPlayer then
    return
  end
  local isPlaying = self.view:IsDoPlaying()
  if isPlaying then
    GetMusicManager():SetMusicPause(false)
    self.view:SetPlayBtnState("Play")
    CurMainPlayer:stopMusicByTrigger()
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
  else
    if GetClientInfo() then
      GetMusicManager():SetMusicPause(true)
    end
    local defParam = self.model:GetIncomingParam().data.param
    if not defParam or #defParam < 5 then
      return
    end
    local musicId = 0
    if defParam[2].param and type(defParam[2].param.param) == "number" then
      musicId = tonumber(defParam[2].param.param)
    end
    local fullPath
    local defSound = DefMgr:getSoundDef(musicId)
    if defSound and defSound.SoundPath then
      local soundpath = defSound.SoundPath
      soundpath = string.gsub(soundpath, "%.", "/")
      fullPath = "sounds/" .. soundpath .. ".ogg"
    elseif musicId < 0 then
      fullPath = GetInst("ResourceDataManager"):GetCustomAudioPathById(0 - musicId)
    end
    if not fullPath then
      return
    end
    local pitch = 1
    if type(defParam[4]) == "number" then
      pitch = defParam[4]
    elseif type(defParam[4]) == "table" then
      param = defParam[4].param
      factor = defParam[4].factor
      if factor == 10022 and param[1] ~= nil then
        local pitchId = param[1].param
        local pitchStr = TriggerFactorToEnum[pitchId]
        if pitchStr then
          pitch = tonumber(pitchStr)
        end
      end
    end
    local volume = type(defParam[3]) == "number" and defParam[3] * 0.01 or 1
    local isLoop = defParam[5].param == 320001 and true or false
    if musicId < 0 then
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(fullPath, volume, pitch, isLoop)
      end
    else
      CurMainPlayer:playMusicByTrigger(fullPath, volume, pitch, isLoop)
    end
    self.view:SetPlayBtnState("Pause")
  end
end

function DeveloperEditTriggerDetailCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlaySoundFinish, function(context)
    NewEventBridgeOldEvent(GameEventType.PlaySoundFinish, context)
    arg1 = GameEventType.PlaySoundFinish
    self:OnEvent()
  end)
end

function DeveloperEditTriggerDetailCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  if ge and arg1 == "GE_PLAY_SOUND_FINISH" then
    self.view:SetPlayBtnState("Play")
  end
end

function DeveloperEditTriggerDetailCtrl:RefreshOpenNode(datas)
  local __oriTreeIdForOpen = {}
  for k, v in pairs(datas) do
    if v then
      local __optionIndex = self.view:GetOptionIndexByID(k)
      if __optionIndex then
        local __optionHandle = self.view:GetOptionByIndex(__optionIndex)
        if __optionHandle then
          local treeId = __optionHandle:GetClientString()
          table.insert(__oriTreeIdForOpen, treeId)
        end
      end
    end
  end
  self:Refresh()
  local __newOpenState = {}
  for k, v in pairs(__oriTreeIdForOpen) do
    local __clientId = self.view:GetOptionIdByTreeId(v)
    if __clientId and 10000 < __clientId then
      __newOpenState[__clientId] = true
    end
  end
  self.model:SetCurOpenStateList(__newOpenState)
  for k, v in pairs(self.model.data.curOpenStateList) do
    self:RefreshOptionState(k, v, true)
  end
  self:AddBoxForSelectedParam()
  self.view:UpdateListSize()
  
  local function callback()
    self.view:UpdateListSize()
  end
  
  threadpool:delay(0.2, callback)
end

function DeveloperEditTriggerDetailCtrl:SaveAndRefreshForPaster(pParam)
  local ix, tmid = self.model:AddPasterParam(pParam)
  if ix and tmid then
    self:AutoAddFuncParam(ix, tmid)
  end
  self:RefreshOpenNode(self.model.data.curOpenStateList)
end

function DeveloperEditTriggerDetailCtrl:AutoAddFuncParam(ix, paramID)
  local curOptionID = self.model:GetCurSelectOptionID()
  local exit = false
  local datas = copy_table(self.model.data.curOpenStateList)
  for k, v in pairs(datas) do
    if v and curOptionID == k then
      exit = true
      break
    end
  end
  if exit == false then
    datas[curOptionID] = {}
  end
  self:RefreshOpenNode(datas)
end

function DeveloperEditTriggerDetailCtrl:AutoAddEnumOption(optionIdx, paramID)
  local option = getglobal("DeveloperEditTriggerDetailOptionListOption" .. optionIdx)
  if option then
    self.model:SetCurSelectOptionID(option:GetClientID())
    self:AddEnumParam(paramID)
  end
end

function DeveloperEditTriggerDetailCtrl:AutoAddLibraryOption(optionIdx, libraryParam)
  local option = getglobal("DeveloperEditTriggerDetailOptionListOption" .. optionIdx)
  if option then
    self.model:SetCurSelectOptionID(option:GetClientID())
    self:AddLibraryParam(libraryParam)
  end
end

function DeveloperEditTriggerDetailCtrl:ResetParamByLibiaryParam(param)
  if not param or param.factor ~= 13 then
    return
  end
  local paramIndex
  if self.model:GetIncomingParam().data.factor == 2150001 then
    paramIndex = 4
  else
    paramIndex = 3
  end
  local libraryParam = {factor = 14, param = ""}
  self:AutoAddLibraryOption(paramIndex, libraryParam)
end

function DeveloperEditTriggerDetailCtrl:ResetParamByEnum(id)
  if id == 520001 then
    local paramIndex
    if self.model:GetIncomingParam().data.factor == 2150001 then
      paramIndex = 4
    else
      paramIndex = 3
    end
    local libraryParam = {factor = 14, param = ""}
    self:AutoAddLibraryOption(paramIndex, libraryParam)
  end
end

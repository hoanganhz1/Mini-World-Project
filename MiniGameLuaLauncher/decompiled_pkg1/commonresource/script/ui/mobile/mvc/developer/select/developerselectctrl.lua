local DeveloperSelectCtrl = Class("DeveloperSelectCtrl", ClassList.UIBaseCtrl)

function DeveloperSelectCtrl:Create(param)
  return ClassList.DeveloperSelectCtrl.new(param)
end

function DeveloperSelectCtrl:Init(param)
  self.define.optionMaxCount = 10
  self.define.optionChildMaxCount = 201
  self.define.optionType = {
    input = 1,
    fuc = 2,
    enum = 3,
    lib = 4,
    world = 5,
    var = 6,
    trigger = 7
  }
  self.define.option = {
    {
      id = 1,
      name = GetS(13020),
      hasChild = false,
      callback = "SelectInput"
    },
    {
      id = 2,
      name = GetS(13021),
      hasChild = false,
      callback = "SelectFunction"
    },
    {
      id = 3,
      name = GetS(13023),
      hasChild = false,
      callback = "SelectEnum"
    },
    {
      id = 4,
      name = GetS(13022),
      hasChild = false,
      callback = "SelectLibrary"
    },
    {
      id = 5,
      name = GetS(13024),
      hasChild = true,
      callback = "SelectWorld"
    },
    {
      id = 6,
      name = GetS(13025),
      hasChild = true,
      callback = "SelectVariable"
    },
    {
      id = 7,
      name = GetS(13001),
      groupName = GetS(13010),
      hasChild = false,
      callback = "SelectTrigger"
    },
    {
      id = 8,
      name = GetS(6600),
      groupName = GetS(6600),
      hasChild = false,
      callback = "SelectLibrary"
    },
    {
      id = 9,
      name = GetS(903),
      groupName = GetS(903),
      hasChild = false,
      callback = "CopyParam"
    },
    {
      id = 10,
      name = GetS(12631) .. ":",
      groupName = GetS(12631),
      hasChild = false,
      callback = "PasteParam"
    }
  }
  self.define.addTitle = GetS(13015)
  self.define.optionHeight = 60
  self.define.optionChildHeight = 57
  self.define.optionOffsetY = 3
  self.define.itemBaseID = 1000000
  self.define.functionBaseID = 10000
  self.define.functionMaxCount = 100
  self.define.fucConfigCount = 30
  self.define.openAngle = 90
  self.define.closeAngle = 0
  self.define.chooseAreaID = 230001
  self.define.choosePosID = 240003
  self.define.chooseActorID = 300003
  self.define.chooseDisplayBoard = 590001
  self.define.planeBaseWidth = 446
  self.define.planeBaseHeight = 550
  self.define.privateVarId = 1042
end

function DeveloperSelectCtrl:Start()
end

function DeveloperSelectCtrl:Refresh()
  self.model:InitOptionEnableState()
  self.model:InitOptionOpenState()
  self.model:InitFucConfig()
  self.model:InitEnumConfig()
  self.model:InitObjConfig()
  self.model:InitVarConfig()
  local enableState = self.model:GetOptionEnableState()
  local openState = self.model:GetOptionOpenState()
  local objConfig = self.model:GetObjConfig()
  local varConfig = self.model:GetVarConfig()
  local param = self.model:GetIncomingParam()
  local modpacketid = "-1"
  local sstype = self.model:GetIncomingParam().sstype
  if sstype and sstype.modpacketid then
    modpacketid = tostring(sstype.modpacketid)
  end
  local modId = "-1"
  if sstype and sstype.require then
    local key, id = next(sstype.require)
    key = string.gsub(key, "local", "")
    modId = key .. id
  end
  self.m_pasterEvn = {
    owid = CurWorld and CurWorld:getOWID() or 0,
    modPacketId = modpacketid,
    modId = modId,
    isNeedLeftValue = tostring(self.model:GetIncomingParam().readOnly) == "0"
  }
  local pasterName = ""
  local pasterColor = 4278287554
  if DeveloperParamCopy:isHave(param.id, self.m_pasterEvn) then
    local pasterParam = DeveloperParamCopy:getClipboard(param.id, self.m_pasterEvn)
    pasterName = pasterParam.name or ""
    if pasterParam.color then
      pasterColor = pasterParam.color
    end
  else
    pasterName = GetS(58)
  end
  self.m_pasterName = pasterName
  self.m_pasterColor = pasterColor
  local count = self.model:GetAllNewTriggerFuncDefCount()
  self.view:UpdateOption(enableState, openState, objConfig, varConfig, count)
  self.view:UpdatePaster(self.m_pasterName, self.m_pasterColor)
  local useTrigger = self.model:GetIncomingParam().useTrigger
  if useTrigger then
    self.view:UpdateTriggerName(useTrigger, self.define.option[self.define.optionType.trigger])
  end
  local id = self.model:GetIncomingParam().id
  local title = DefMgr:getTriggerParamDef(id).Desc
  self.define.inputDisabled = false
  if id == "1010" then
    self.define.inputDisabled = true
  end
  self.view:SetTitle(title)
end

function DeveloperSelectCtrl:Reset()
end

function DeveloperSelectCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  if triggerDetailCtrl ~= nil then
    triggerDetailCtrl:RefreshDescView()
  end
end

function DeveloperSelectCtrl:OptionBtnClicked()
  local index = this:GetClientID()
  local ttDetail = self.model:GetIncomingParam().triggerDetailCtrl
  local callback = self.define.option[index].callback
  if callback ~= "SelectInput" then
    ttDetail:HideTranslateBtn()
  end
  if callback == "SelectInput" then
    self:SelectInput(self.define.optionType.input)
  elseif callback == "SelectFunction" then
    self:SelectFunction(self.define.optionType.fuc)
  elseif callback == "SelectEnum" then
    self:SelectEnum(self.define.optionType.enum)
  elseif callback == "SelectLibrary" then
    self:SelectLibrary(self.define.optionType.lib)
  elseif callback == "SelectWorld" then
    self:SelectWorld(self.define.optionType.world)
  elseif callback == "SelectVariable" then
    self:SelectVariable(self.define.optionType.var)
  elseif callback == "SelectTrigger" then
    self:SelectTrigger(self.define.optionType.trigger)
  elseif callback == "CopyParam" then
    self:CopyParam()
  elseif callback == "PasteParam" then
    self:PasteParam()
  end
end

function DeveloperSelectCtrl:OptionChildBtnClicked()
  local useVariable = self.model:GetIncomingParam().useVariable
  local index = this:GetParentFrame():GetClientID()
  local childIndex = this:GetClientID()
  if index == self.define.optionType.world then
    local objConfig = self.model:GetObjConfig()
    local id = objConfig[childIndex].ID
    if id == self.define.chooseAreaID then
      self:SelectObjLib(self.define.chooseAreaID)
    elseif id == self.define.choosePosID then
      self:SelectObjLib(self.define.choosePosID)
    elseif id == self.define.chooseActorID then
      self:SelectObjLib(self.define.chooseActorID)
    elseif id == self.define.chooseDisplayBoard then
      self:SelectObjLib(self.define.chooseDisplayBoard)
    else
      local param = self.model:GetIncomingParam()
      local configId = param.configId
      local triggerDetailCtrl = param.triggerDetailCtrl
      if TriggerEventNameWithParamNum[configId] then
        local uiid = param.sstype and param.sstype.require.coustomuiid
        local paramid = tonumber(param.id)
        if paramid == 1075 then
          self:CloseBtnClicked()
        end
      else
        triggerDetailCtrl:AddEnumParam(id)
        self:CloseBtnClicked()
      end
    end
  elseif childIndex == self.define.optionChildMaxCount then
    local type = self.model:GetVarType()
    local useVariable = self.model:GetIncomingParam().useVariable
    
    local function callback()
      local enableState = self.model:GetOptionEnableState()
      local openState = self.model:GetOptionOpenState()
      local objConfig = self.model:GetObjConfig()
      self.model:InitVarConfig()
      local varConfig = self.model:GetVarConfig()
      local count = self.model:GetAllNewTriggerFuncDefCount()
      self.view:UpdateOption(enableState, openState, objConfig, varConfig, count)
      self.view:UpdatePaster(self.m_pasterName, self.m_pasterColor)
    end
    
    GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):OpenCreateNewTypeVarUI(useVariable, type, callback)
  else
    local varConfig = self.model:GetVarConfig()
    local id = varConfig[childIndex].id
    local name = varConfig[childIndex].name
    local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
    triggerDetailCtrl:AddVariableParam({id = id, name = name})
    self:CloseBtnClicked()
  end
end

function DeveloperSelectCtrl:SelectObjLib(useType)
  local UItriggerid
  local paramsss = self.model:GetIncomingParam()
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local param = {}
  param.useType = useType
  if paramsss.sstype and paramsss.sstype.name == "coustomui" then
    UItriggerid = paramsss.sstype.require and paramsss.sstype.require.coustomuiid
  end
  local isGlobalTrigger = false
  if not UItriggerid and GetInst("MiniUIManager"):IsShown("DevToolsAutoGen") then
    isGlobalTrigger = true
  end
  
  function param.callback(uuid)
    print("objlib_callback: uuid = ", uuid)
    if UGCModeMgr and UGCModeMgr:IsEditing() then
      GetInst("MiniUIManager"):ShowMiniUI()
    end
    if uuid == 0 then
      if isGlobalTrigger then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/commonTexture"
        })
        GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
        GetInst("MiniUIManager"):GetCtrl("DevTools"):SelectLeftTabWithUI(2)
      elseif UItriggerid then
        GetInst("MiniUIManager"):ShowUI("DevToolsAutoGen")
        GetInst("UIManager"):Show("DeveloperEditTrigger")
        GetInst("UIManager"):Show("ResourceCenterUIPkgMgr")
        GetInst("UIManager"):Show("ResourceCenter")
      else
        GetInst("UIManager"):Show("DeveloperEditTrigger")
        GetInst("SingleEditorFrameManager"):OpenUI()
        GetInst("MiniUIManager"):ShowUI("ModsLibAutoGen")
        if getglobal("MyModsEditorFrame") then
          getglobal("MyModsEditorFrame"):Show()
        end
      end
      GetInst("UIManager"):Show("DeveloperEditTriggerDetail")
    else
      local data
      if isGlobalTrigger then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/commonTexture"
        })
        GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
        GetInst("MiniUIManager"):GetCtrl("DevTools"):SelectLeftTabWithUI(2)
      elseif UItriggerid then
        GetInst("MiniUIManager"):ShowUI("DevToolsAutoGen")
        GetInst("UIManager"):Show("DeveloperEditTrigger")
        GetInst("UIManager"):Show("ResourceCenterUIPkgMgr")
        GetInst("UIManager"):Show("ResourceCenter")
      else
        GetInst("UIManager"):Show("DeveloperEditTrigger")
        GetInst("SingleEditorFrameManager"):OpenUI()
        GetInst("MiniUIManager"):ShowUI("ModsLibAutoGen")
        if getglobal("MyModsEditorFrame") then
          getglobal("MyModsEditorFrame"):Show()
        end
      end
      GetInst("UIManager"):Show("DeveloperEditTriggerDetail")
      if useType == self.define.chooseAreaID then
        data = TriggerObjLibMgr:getAreaDataByUUID(uuid)
      elseif useType == self.define.choosePosID then
        data = TriggerObjLibMgr:getPositionByUUID(uuid)
      elseif useType == self.define.chooseActorID then
        data = LivingToolMgr:getLivingTool(uuid)
      elseif useType == self.define.chooseDisplayBoard then
        data = TriggerObjLibMgr:GetDisplayBoardByUUID(uuid)
      end
      if data then
        triggerDetailCtrl:AddObjParam({
          id = uuid,
          name = data.name
        })
      end
    end
  end
  
  if isGlobalTrigger then
    local devToolsCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devToolsCtrl then
      devToolsCtrl:CloseBtnClicked()
    end
  elseif UItriggerid then
    GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
    GetInst("MiniUIManager"):HideUI("DevToolsAutoGen")
    GetInst("UIManager"):Hide("DeveloperEditTrigger")
    GetInst("UIManager"):Hide("ResourceCenterUIPkgMgr")
    GetInst("UIManager"):Hide("ResourceCenter")
    ClientCurGame:setOperateUI(false)
    if CurMainPlayer and not CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(true)
    end
  else
    GetInst("UIManager"):Hide("DeveloperEditTrigger")
    GetInst("SingleEditorFrameManager"):CloseUI()
    GetInst("MiniUIManager"):HideUI("ModsLibAutoGen")
    if getglobal("MyModsEditorFrame") then
      getglobal("MyModsEditorFrame"):Hide()
    end
  end
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("MiniUIManager"):HideMiniUI()
  end
  GetInst("UIManager"):Hide("DeveloperEditTriggerDetail")
  GetInst("UIManager"):Close("DeveloperSelect")
  GetInst("UIManager"):Open("ToolObjLib", param)
end

function DeveloperSelectCtrl:SelectInput(index)
  if self.define.inputDisabled and DeveloperToolsInputDisabled("") then
    return
  end
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local param = self.model:GetIncomingParam()
  local oriParam = param.oriParam.param[param.paramIndex]
  local oriValue
  if type(oriParam) == "string" or type(oriParam) == "number" then
    oriValue = oriParam
  end
  triggerDetailCtrl:AddValueParam(oriValue)
  self:CloseBtnClicked()
end

function DeveloperSelectCtrl:SelectFunction(index)
  local param = {}
  param.triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  param.selectCtrl = self
  param.typeConfig = self.model:GetFucConfig()
  param.title = GetS(13015, self.define.option[index].name)
  param.type = UGCENUM.TRIGGER_SEACHTTYPE.FUNCTION
  param.configId = self.model:GetIncomingParam().configId
  GetInst("UIManager"):Open("DeveloperEditTriggerItem", param)
  self:CloseBtnClicked()
end

function DeveloperSelectCtrl:SelectEnum(index)
  local param = {}
  param.triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  param.selectCtrl = self
  param.typeConfig = self.model:GetEnumConfig()
  param.title = GetS(13015, self.define.option[index].name)
  param.useEnum = self.model:GetIncomingParam().useEnum
  param.type = UGCENUM.TRIGGER_SEACHTTYPE.ENUM
  param.configId = self.model:GetIncomingParam().configId
  GetInst("UIManager"):Open("DeveloperEditTriggerItem", param)
  self:CloseBtnClicked()
end

g_textUseLibrary = 0

function DeveloperSelectCtrl:SelectLibrary(index)
  local function callback(ID)
    if not ID then
      return
    end
    local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
    local libraryParam = {
      factor = self.model:GetIncomingParam().useLibrary,
      param = ID
    }
    if libraryParam.factor == 15 or libraryParam.factor == 14 then
      ID = ID.id
      libraryParam.param = ID
    elseif libraryParam.factor == 16 then
      if ID.uiid and ID.stateIndex then
        ID = ID.uiid .. "-" .. ID.stateIndex
        libraryParam.param = ID
      else
        ID = ""
      end
    elseif libraryParam.factor == 17 then
      if ID.musicId and ID.musicName and ID.authName then
        ID = ID.musicId .. "|" .. ID.musicName .. "|" .. ID.authName
        libraryParam.param = ID
      else
        ID = ""
      end
    end
    local id_is_string = {
      [13] = true,
      [14] = true,
      [15] = true,
      [16] = true,
      [17] = true
    }
    if type(ID) == "number" or ID ~= "" and id_is_string[libraryParam.factor] then
      triggerDetailCtrl:AddLibraryParam(libraryParam)
    end
    self:CloseBtnClicked()
  end
  
  local param = {}
  local useLibrary = self.model:GetIncomingParam().useLibrary
  local configId = self.model:GetIncomingParam().configId
  param.useLibrary = useLibrary
  param.configId = configId
  param.callback = callback
  if useLibrary == 7 or useLibrary == 13 then
    GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
  elseif useLibrary == 8 then
    GetInst("MiniUIManager"):OpenUI("SoundLibFrame", "miniui/miniworld/ugc_soundlib", "SoundLibFrameAutoGen", param)
  elseif useLibrary == 5 then
    local modpacketid
    local sstype = self.model:GetIncomingParam().sstype
    if sstype and sstype.modpacketid then
      modpacketid = sstype.modpacketid
    end
    local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(1007, false, nil, nil, modpacketid == nil or modpacketid == "")
    print("strType=" .. tostring(strType) .. ", id=" .. tostring(id))
    if strType == "ok" and 0 < id then
      local buff = id
      if modpacketid then
        local PluginAllocate = SSMgrResource:GetPluginAllocate()
        if PluginAllocate then
          buff = PluginAllocate:TransfomCurrent2Origin(modpacketid, "status", buff, true)
        end
      end
      if DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(buff) then
        buff = buff * 1000 + 1
      end
      callback(buff)
    end
  elseif useLibrary == 11 then
    local useTrigger = self.model:GetIncomingParam().useTrigger
    
    local function callback(data)
      if data == "-1" then
        data = "0x" .. string.upper(ColorTable[math.random(1, #ColorTable)])
      else
        data = "0x" .. string.upper(data)
      end
      local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
      triggerDetailCtrl:AddValueParam(data)
      self:CloseBtnClicked()
    end
    
    local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
    local curColor = "-1"
    if triggerDetailCtrl and triggerDetailCtrl.GetCurParam then
      curColor = triggerDetailCtrl:GetCurParam()
      if not curColor or type(curColor) ~= "string" then
        curColor = "-1"
      elseif curColor and 2 < #curColor then
        curColor = string.sub(curColor, 3)
      end
    end
    SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", {
      selecttype = 1,
      callback = callback,
      curColor = curColor
    })
  elseif useLibrary == 12 then
    local tmparam = {}
    
    local function callback(modStr)
      if modStr == nil then
        return
      end
      local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
      local libraryParam = {
        factor = self.model:GetIncomingParam().useLibrary,
        param = modStr
      }
      if modStr then
        triggerDetailCtrl:AddModParam(libraryParam)
      end
      self:CloseBtnClicked()
    end
    
    tmparam.callback = callback
    GetInst("UIManager"):Open("AllModelSelector", tmparam)
  elseif useLibrary == 14 then
    local inparam = self.model:GetIncomingParam()
    
    local function GetCurUiid()
      local curtype = inparam.sstype
      if curtype and curtype.name == "coustomui" then
        return curtype.require and curtype.require.coustomuiid
      end
    end
    
    inparam.uiid = inparam.uiid or GetCurUiid()
    if inparam.uiid then
      local data = {}
      data.uiid = inparam.uiid
      data.callback = callback
      data.uiTypesTab = inparam.uiTypesTab
      if UIEditorDef and UIEditorDef.ui_editor_choose_component then
        UIEditorDef:ui_editor_choose_component(data)
      end
    end
  elseif useLibrary == 15 then
    if UIEditorDef then
      local param = {}
      param.openType = 2
      
      function param.callbackSelectItem(_type, _url, b_add, resid)
        local data = {}
        data.id = tostring(resid or "")
        callback(data)
      end
      
      UIEditorDef:openUI(1, param)
    end
  elseif useLibrary == 16 then
    local inparam = self.model:GetIncomingParam()
    if inparam.uiid then
      local data = {}
      data.uiid = inparam.uiid
      data.callback = callback
      if UIEditorDef and UIEditorDef.ui_editor_choose_state then
        UIEditorDef:ui_editor_choose_state(data)
      end
    end
  elseif useLibrary == 17 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/QQMusicPlayer"
    })
    GetInst("MiniUIManager"):OpenUI("QQMusicTrigger", "miniui/miniworld/QQMusicPlayer", "QQMusicTriggerAutoGen", {callbackSelectMusic = callback})
  elseif useLibrary == 18 then
    local function ShopPageCallBack(list, max)
      local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
      
      if not list or not max then
        return
      end
      local result = tostring(max) .. "#"
      for i = 1, #list do
        if i == #list then
          result = result .. tostring(list[i])
        else
          result = result .. tostring(list[i]) .. ","
        end
      end
      local libraryParam = {factor = useLibrary, param = result}
      triggerDetailCtrl:AddLibraryParam(libraryParam)
      self:CloseBtnClicked()
    end
    
    local param = {}
    param.callBack = ShopPageCallBack
    param.disableOperateUI = true
    param.isSelectTag = true
    param.selectValue = self.model:GetIncomingParam().selectValue
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_triggerstore"
    })
    GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
  else
    local sstype = self.model:GetIncomingParam().sstype or nil
    param.sstype = {
      modpacketid = sstype.modpacketid or "",
      modlib = sstype.name ~= "game"
    }
    GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
  end
end

function DeveloperSelectCtrl:SelectWorld(index)
  self:OpenOption(index)
end

function DeveloperSelectCtrl:SelectVariable(index)
  self:OpenOption(index)
end

function DeveloperSelectCtrl:SelectTrigger(index)
  local useTrigger = self.model:GetIncomingParam().useTrigger
  
  local function callback(triggerIds)
    if triggerIds and 0 < #triggerIds then
      local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
      local triggerParam = {factor = useTrigger, param = triggerIds}
      triggerDetailCtrl:AddTriggerParam(triggerParam)
      self:CloseBtnClicked()
    end
  end
  
  local triggername = self.model:GetIncomingParam().typenmae
  local param = {
    useTrigger = useTrigger,
    typename = triggername,
    sstype = self.model:GetIncomingParam().sstype or {},
    callback = callback
  }
  GetInst("UIManager"):Open("DeveloperEditTriggerList", param)
end

function DeveloperSelectCtrl:CopyParam()
  print("DeveloperSelectCtrl:CopyParam")
  local param = self.model:GetIncomingParam()
  local _ok = DeveloperParamCopy:setClipboard(param.id, {
    content = param.oriParam.param[param.paramIndex],
    name = param.nameText,
    color = param.nameColor,
    env = self.m_pasterEvn
  })
  if _ok then
    ShowGameTips(GetS(13061))
    self:CloseBtnClicked()
  else
    ShowGameTips(GetS(13063))
  end
end

function DeveloperSelectCtrl:PasteParam()
  print("DeveloperSelectCtrl:PasteParam")
  local param = self.model:GetIncomingParam()
  local _enable, errorStr = DeveloperParamCopy:isEnabled(param.id, self.m_pasterEvn)
  if _enable then
    local _t = DeveloperParamCopy:getClipboard(param.id, self.m_pasterEvn)
    if _t and _t.content then
      local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
      if triggerDetailCtrl then
        triggerDetailCtrl:SaveAndRefreshForPaster(_t.content)
      end
      ShowGameTips(GetS(13062))
      self:CloseBtnClicked()
    else
      ShowGameTips(GetS(13064))
    end
  else
    ShowGameTips(errorStr)
  end
end

function DeveloperSelectCtrl:OpenOption(index)
  local enableState = self.model:GetOptionEnableState()
  local openState = self.model:GetOptionOpenState()[index]
  self.model:SetOptionOpenState(not openState, index)
  openState = self.model:GetOptionOpenState()
  local objConfig = self.model:GetObjConfig()
  local varConfig = self.model:GetVarConfig()
  local count = self.model:GetAllNewTriggerFuncDefCount()
  self.view:UpdateOption(enableState, openState, objConfig, varConfig, count)
  self.view:UpdatePaster(self.m_pasterName, self.m_pasterColor)
end

function DeveloperSelectCtrl:OnDevelopSelectFrameBgMaskClick()
  self:CloseBtnClicked()
end

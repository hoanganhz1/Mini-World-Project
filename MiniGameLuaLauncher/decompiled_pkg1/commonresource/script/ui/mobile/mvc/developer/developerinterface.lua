EnableDeveloper = true
DeveloperEnumTypeID = 999999
DeveloperLibraryTypeID = 999998
DeveloperVariableTypeID = 999997
DeveloperObjTypeID = 999996
DeveloperTriggerTypeID = 999995
DeveloperScriptTypeID = 999994
DeveloperDevGoodsFactorID = 999993
TriggerEventAllParams = {
  250001,
  250002,
  300001,
  300002,
  240001,
  260002,
  270001,
  280001,
  290001,
  310001,
  340001,
  400001,
  430001,
  440001,
  440002,
  450001,
  460001,
  470001,
  480001
}
DeveloperTriggerDefines = {}
DeveloperTriggerDefines.GroupCount = 40
DeveloperTriggerDefines.ChildCount = 100
DeveloperParamMaxCount = 10
LangEnum = {
  MapRuleTeamNamePrefix = "Map_Team_Name",
  MapRuleStartIntroducePrefix = "startIntroduceKey",
  DeveloperEditTriggerLangPrefix = "triggerLangPrefix"
}

function GetEditorLangShowText(oldText, key)
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  local wdesc = AccountManager:findWorldDesc(wid)
  local supportlang = 0
  if wdesc then
    supportlang = wdesc.translate_supportlang
  end
  local other = supportlang - math.pow(2, get_game_lang())
  if supportlang == 0 then
    other = 0
  end
  if not other or other <= 0 then
    return oldText
  end
  if not key then
    return oldText
  end
  local lang = EditorLang:getLangByKey(wid, fwid, key)
  if not lang or lang.val == "" then
    return oldText
  end
  local lang_now = get_game_lang()
  local showText = SignManagerGetInstance():parseTextFromLanguageJson(lang.val, lang_now)
  return showText
end

function DeveloperGetLangKey(dataIndex, optionIndex)
  if not dataIndex or not optionIndex then
    return
  end
  if not dataIndex.triggerid then
    dataIndex.triggerids = ""
  end
  if not dataIndex.itemIndex then
    dataIndex.itemIndex = ""
  end
  if not dataIndex.typeIndex then
    dataIndex.typeIndex = ""
  end
  if not dataIndex.childIndex then
    dataIndex.childIndex = ""
  end
  if not dataIndex.modpacketid then
    dataIndex.modpacketid = ""
  end
  local langkey = LangEnum.DeveloperEditTriggerLangPrefix .. "_" .. dataIndex.triggerid .. "_" .. dataIndex.itemIndex .. "_" .. dataIndex.typeIndex .. "_" .. dataIndex.childIndex .. "_" .. optionIndex .. "_" .. dataIndex.modpacketid
  return langkey
end

function OpenDeveloperTriggerView()
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
    CloseAllDeveloperWindow()
    GetInst("MiniUIManager"):HideUI("DevToolsAutoGen")
    local param = {
      fromId = 1,
      actorType = VisualCodeDef.ActorType.Global,
      callback = function()
        local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
        if devCtrl then
          GetInst("MiniUIManager"):ShowUI("DevToolsAutoGen")
        else
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/commonTexture"
          })
          GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
          devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
        end
        devCtrl:BackOldSelect()
      end
    }
    GetInst("VisualCodeInterface"):OpenVisualCode(param)
  else
    OpenDeveloperEditTriggerWindow()
    CloseDeveloperEditScriptWindow()
    CloseDeveloperQuickEntryWindow()
    if HasUIFrame("DeveloperEditTrigger") and getglobal("DeveloperEditTrigger"):IsShown() then
      local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
      if devCtrl then
        devCtrl:SetVarLibBtnVisible(true)
      end
    end
  end
end

function OpenUIDeveloperTriggerView(uid)
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
    CloseAllDeveloperWindow()
    GetInst("MiniUIManager"):CloseUI("DevToolsAutoGen")
    local name = "UI"
    local mode = GetInst("UIEditorModelManager"):getMapModel(uid)
    if mode then
      name = mode:getName()
    end
    local isShowResource = GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen")
    local isNewActor = false
    local param = {
      fromId = 2,
      actorType = VisualCodeDef.ActorType.UI,
      uiid = uid,
      actorName = name,
      callback = function()
        if uid and UIEditorDef and UIEditorDef.ui_editor_open_ui_project then
          UIEditorDef:ui_editor_open_ui_project({uiid = uid})
        end
        if isShowResource then
          GetInst("MiniUIManager"):ShowUI("SceneEditorResourceMainFrameAutoGen")
        end
      end,
      runCallback = function()
        GetInst("ResourceLibDataManager"):LoadUIProject()
      end
    }
    GetInst("VisualCodeInterface"):OpenVisualCode(param)
  else
    local handleType = ScriptSupportCtrl:makeSSType("coustomui", uid, 2, nil, false)
    local mapId = PluginDeveloperGetMapID()
    local param = {}
    param.curType = handleType
    param.curMapId = mapId
    OpenDeveloperEditTriggerWindow(param)
    CloseDeveloperEditScriptWindow()
    CloseDeveloperQuickEntryWindow()
    if HasUIFrame("DeveloperEditTrigger") and getglobal("DeveloperEditTrigger"):IsShown() then
      local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
      if devCtrl then
        devCtrl:SetVarLibBtnVisible(true)
      end
    end
  end
end

function OpenDeveloperLocalTriggerView(moduuid)
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    GetInst("SingleEditorFrameManager"):CloseUI()
    local showPkgPluginEdit = false
    if GetInst("MiniUIManager"):IsShown("ModsLibPkgAutoGen") then
      GetInst("MiniUIManager"):HideUI("ModsLibPkgAutoGen")
      showPkgPluginEdit = true
    end
    local showModsLib = false
    if ModsLib_IsShown() then
      GetInst("MiniUIManager"):HideUI("ModsLibAutoGen")
      showModsLib = true
    end
    local param = {
      fromId = 3,
      actorClass = CurEditorClass,
      actorDefId = CurrentEditDef.ID,
      actorDefType = CurrentEditDef.Type,
      actorName = CurrentEditDef.Name,
      packageUUID = moduuid or "",
      callback = function(operateObjParam)
        if operateObjParam then
          operateObjParam.fromTrigger = nil
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, operateObjParam)
        end
        local ctrl = GetInst("SingleEditorFrameManager"):GetCtrl()
        if ctrl then
          ctrl:ChangeSingleEditor2Tab(1)
        end
        if showPkgPluginEdit then
          GetInst("MiniUIManager"):ShowUI("ModsLibPkgAutoGen")
        end
        if showModsLib then
          GetInst("MiniUIManager"):ShowUI("ModsLibAutoGen")
        end
      end,
      runCallback = function()
        SingleEditorFrameSaveBtn_OnClick()
        if showPkgPluginEdit then
          GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
        end
        if showModsLib then
          GetInst("MiniUIManager"):CloseUI("ModsLibAutoGen")
        end
      end
    }
    if moduuid and moduuid ~= "" then
      local path = "data/w" .. WorldMgr:getWorldId() .. "/modpkg/user_1_" .. moduuid .. "/visualcode"
      if not GetInst("UgcFileSystem"):IsDirExisted(path) then
        GetInst("Triggers2BlocksMgr"):ConvertImportRes(WorldMgr:getWorldId(), moduuid)
      end
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut)
    GetInst("VisualCodeInterface"):OpenVisualCode(param)
  else
    local handleType = PluginDeveloperGetHandleType(nil, nil, moduuid)
    handleType.name = handleType.name .. "local"
    local mapId = PluginDeveloperGetMapID()
    local param = {}
    param.curType = handleType
    param.curMapId = mapId
    param.Itemtype = CurrentEditDef.Type or -1
    if type(CurrentEditDef.Type) == "string" then
      param.Itemtype = -1
    end
    OpenDeveloperEditTriggerWindow(param)
    CloseDeveloperEditScriptWindow()
    CloseDeveloperQuickEntryWindow()
    if EnableDeveloper then
      GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(true)
    end
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
  end
end

function DeveloperSwitchTab(tabType, tabIndex, moduuid, uiinfo)
  local debugFrameCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  if not debugFrameCtrl then
    GetInst("MiniUIManager"):OpenUI("debugFrame", "miniui/miniworld/ugc_devTools", "DebugFrameAutoGen", {disableOperateUI = true})
    GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
  end
  if tabType == 1 then
    local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devCtrl then
      devCtrl:SetVarLibBtnVisible(false)
    end
    GetInst("MiniUIManager"):ShowUI("DebugFrameAutoGen")
    if tabIndex == 1 then
      GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
      CloseAllDeveloperWindow()
    elseif tabIndex == 2 then
      OpenDeveloperTriggerView()
    elseif tabIndex == 3 then
      OpenDeveloperEditScriptWindow()
      CloseDeveloperEditTriggerWindow()
      CloseDeveloperQuickEntryWindow()
    elseif tabIndex == 4 then
      GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
      CloseDeveloperEditScriptWindow()
      CloseDeveloperEditTriggerWindow()
      OpenDeveloperQuickEntryWindow()
    end
  elseif 1 < tabType and tabType < 10 then
    if tabIndex == 1 then
      CloseAllDeveloperWindow()
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", true)
      GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(false)
    elseif tabIndex == 2 then
      local handleType = PluginDeveloperGetHandleType()
      local mapId = PluginDeveloperGetMapID()
      local param = {}
      param.curType = handleType
      param.curMapId = mapId
      OpenDeveloperEditTriggerWindow(param)
      CloseDeveloperEditScriptWindow()
      CloseDeveloperQuickEntryWindow()
      if EnableDeveloper then
        GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(true)
      end
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
    elseif tabIndex == 3 then
      local handleType = PluginDeveloperGetHandleType()
      local mapId = PluginDeveloperGetMapID()
      local param = {}
      param.curType = handleType
      param.curMapId = mapId
      OpenDeveloperEditScriptWindow(param)
      CloseDeveloperEditTriggerWindow()
      CloseDeveloperQuickEntryWindow()
      GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(false)
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
    end
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameVarLibBtn", false)
    if HasUIFrame("DeveloperEditTrigger") and getglobal("DeveloperEditTrigger"):IsShown() then
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameVarLibBtn", true)
    end
  elseif tabType == 100 then
    if tabIndex == 1 then
      CloseAllDeveloperWindow()
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", true)
      GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(false)
    elseif tabIndex == 2 then
      OpenDeveloperLocalTriggerView(moduuid)
    elseif tabIndex == 3 then
      local handleType = PluginDeveloperGetHandleType(nil, nil, moduuid)
      handleType.name = handleType.name .. "local"
      local mapId = PluginDeveloperGetMapID()
      local param = {}
      param.curType = handleType
      param.curMapId = mapId
      OpenDeveloperEditScriptWindow(param)
      CloseDeveloperEditTriggerWindow()
      CloseDeveloperQuickEntryWindow()
      GetInst("SingleEditorFrameManager"):ResetSingleEditorBtn(false)
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
    end
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameVarLibBtn", false)
    if HasUIFrame("DeveloperEditTrigger") and getglobal("DeveloperEditTrigger"):IsShown() then
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameVarLibBtn", true)
    end
  elseif tabType == 200 then
    local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devCtrl then
      devCtrl:SetVarLibBtnVisible(true)
    end
    GetInst("MiniUIManager"):ShowUI("DebugFrameAutoGen")
    if tabIndex == 1 then
      GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
      CloseAllDeveloperWindow()
    elseif tabIndex == 2 then
      OpenUIDeveloperTriggerView(uiinfo.uid)
    elseif tabIndex == 3 then
      local handleType = ScriptSupportCtrl:makeSSType("coustomui", uiinfo.uid, 1, nil, false)
      local mapId = PluginDeveloperGetMapID()
      local param = {}
      param.curType = handleType
      param.curMapId = mapId
      OpenDeveloperEditScriptWindow(param)
      CloseDeveloperEditTriggerWindow()
      CloseDeveloperQuickEntryWindow()
    end
  end
end

function CloseAllDeveloperWindow()
  CloseDeveloperEditScriptWindow()
  CloseDeveloperEditTriggerWindow()
  CloseDeveloperQuickEntryWindow()
end

function OpenDeveloperEditScriptWindow(param)
  SceneEditorUIInterface:OpenUI("EditScript", "miniui/miniworld/DeveloperEditScript", "EditScriptAutoGen", param)
end

function CloseDeveloperEditScriptWindow()
  GetInst("MiniUIManager"):CloseUI("EditScriptAutoGen")
end

function OpenDeveloperEditTriggerWindow(param)
  GetInst("UIManager"):Open("DeveloperEditTrigger", param)
end

function CloseDeveloperEditTriggerWindow()
  GetInst("UIManager"):Close("DeveloperEditTrigger")
end

function OpenDeveloperQuickEntryWindow()
  local param
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    param = {disableOperateUI = true}
  end
  GetInst("UIManager"):Open("DeveloperQuickEntry", param)
end

function CloseDeveloperQuickEntryWindow()
  local param
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    param = {disableOperateUI = true}
  end
  GetInst("UIManager"):Close("DeveloperQuickEntry", param)
end

function OpenDeveloperWindowByRole(isLeft, objType, objId, defId, teamId)
  local monsterDef
  local atktype = 0
  local atkmode = 0
  local showAttack = true
  for i = 1, ModMgr:getMapModCount() do
    local mod = ModMgr:getMapModByIndex(i - 1)
    monsterDef = mod:getMonsterDef(defId)
    if monsterDef then
      if monsterDef.AttackType == 0 then
        atktype = 0
        if mod:getMonsterAIString(defId, "attack") == "" then
          showAttack = false
        end
      end
      if mod:getMonsterAIString(defId, "target_hurtee") ~= "" then
        atkmode = 0
      elseif mod:getMonsterAIString(defId, "target_nearest") ~= "" then
        atkmode = 1
      end
    else
      monsterDef = MonsterCsv:get(defId)
    end
  end
  if ModMgr:getMapModCount() == 0 then
    monsterDef = MonsterCsv:get(defId)
  end
  atktype = monsterDef.AttackType
  local param = {
    objType = monsterDef.Type,
    objId = objId,
    defId = defId,
    hp = monsterDef.Life,
    teamId = teamId,
    name = monsterDef.Name,
    monsterdef = monsterDef,
    showattack = showAttack,
    attacktype = atktype,
    attackmode = atkmode
  }
  if EnableDeveloper and CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() and not isLeft then
    SceneEditorUIInterface:OpenUI("ObjInfoEdit", "miniui/miniworld/ugc_objInfoEdit", "ObjInfoEditAutoGen", param)
    StatisticsUseDeveloperObjEdit()
  end
end

function OpenBTreeForTest(btreeid)
  GetInst("UIManager"):Open("BTDebug", {disableOperateUI = true, btreeid = btreeid})
end

function OpenDeveloperWindowByBlock(blockDef, posX, posY, posZ)
  local param = {
    objType = -1,
    posX = posX,
    posY = posY,
    posZ = posZ,
    objId = blockDef.ID,
    name = blockDef.Name,
    blockDef = blockDef
  }
  if EnableDeveloper and CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() then
    SceneEditorUIInterface:OpenUI("ObjInfoEdit", "miniui/miniworld/ugc_objInfoEdit", "ObjInfoEditAutoGen", param)
    StatisticsUseDeveloperObjEdit()
  end
end

function StatisticsUseDeveloperObjEdit()
  local staTime = getkv("last_use_developerObjEdit_timeStatistics") or 0
  local nowTime = os.date("%d", AccountManager:getSvrTime())
  if nowTime ~= staTime then
    setkv("last_use_developerObjEdit_timeStatistics", nowTime)
  end
end

function GetGroupsTriggerCompleted(owid, curType)
  local groupList = ScriptSupportCtrl:getScriptList(owid, curType)
  if not groupList or not next(groupList) then
    return true
  end
  local groupCount = #groupList
  for groupIndex = 1, groupCount do
    local groupData = groupList[groupIndex]
    for itemIndex = 1, #groupData do
      local itemData = groupData[itemIndex]
      local itemPrams = GetTriggerItemParams(itemData.event)
      for childIdx = 1, #itemData.event do
        local optionData = itemData.event[childIdx]
        if not GetTriggerCompleted(optionData, curType.modpacketid and curType.modpacketid or "") then
          return false
        end
      end
      for childIdx = 1, #itemData.condition do
        local optionData = itemData.condition[childIdx]
        if not GetTriggerParamCanUse(optionData, itemPrams) then
          return false
        end
        if not GetTriggerCompleted(optionData, curType.modpacketid and curType.modpacketid or "") then
          return false
        end
      end
      for childIdx = 1, #itemData.action do
        local optionData = itemData.action[childIdx]
        if not GetTriggerParamCanUse(optionData, itemPrams) then
          return false
        end
        if not GetTriggerCompleted(optionData, curType.modpacketid and curType.modpacketid or "") then
          return false
        end
      end
    end
  end
  return true
end

function GetTriggerCompleted(data, uuid)
  local isComplete = false
  local modpacketid = uuid and uuid or ""
  
  local function checkParam(param)
    local completeCount = 0
    for i = 1, #param do
      local aParam = param[i]
      if type(aParam) ~= "table" then
        completeCount = completeCount + 1
      elseif aParam.factor == DeveloperEnumTypeID or aParam.factor == DeveloperVariableTypeID or aParam.factor == DeveloperObjTypeID or aParam.factor == DeveloperTriggerTypeID or aParam.factor == DeveloperScriptTypeID or aParam.factor == DeveloperDevGoodsFactorID then
        completeCount = completeCount + 1
      elseif aParam.factor == DeveloperLibraryTypeID then
        local selecttype = aParam.param.factor
        local selectID = aParam.param.param
        if selecttype == 12 then
          if ScriptSupportFunc:IsModelDataComplete(selectID) then
            completeCount = completeCount + 1
          end
        else
          local data
          local configName = ""
          local typename = ""
          if selecttype == 1 then
            configName = "itemdef"
            typename = "block"
          elseif selecttype == 9 or selecttype == 2 then
            configName = "itemdef"
            typename = "item"
          elseif selecttype == 4 then
            configName = "monster"
            typename = "actor"
          elseif selecttype == 5 then
            configName = "buffdef"
            typename = "status"
            selectID = ScriptSupportFunc:Buff2Csvid(selectID) or selectID
          elseif 0 < selectID then
            completeCount = completeCount + 1
          end
          if modpacketid ~= "" then
            local PluginAllocate = SSMgrResource:GetPluginAllocate()
            if PluginAllocate then
              selectID = PluginAllocate:TransfomOrigin2Current(modpacketid, typename, selectID, true)
            end
            data = {IsGetModDef = true}
          end
          local itemdef = ScriptSupportFunc:GetCsvConfig(selectID, configName, data)
          if itemdef then
            completeCount = completeCount + 1
          end
        end
      else
        local childParam = aParam.param
        if childParam and type(childParam) == "table" then
          if 0 < #childParam then
            local childComplete = checkParam(childParam)
            if childComplete then
              completeCount = completeCount + 1
            end
          else
            local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(aParam.factor)
            local hasParam = false
            if triggerFunctionDef then
              for i = 1, DeveloperParamMaxCount do
                if triggerFunctionDef["Param" .. i] ~= nil and triggerFunctionDef["Param" .. i] ~= "" then
                  hasParam = true
                  break
                end
              end
            end
            if not hasParam then
              completeCount = completeCount + 1
            end
          end
        end
      end
    end
    if completeCount == #param then
      return true
    else
      return false
    end
  end
  
  if data and data.factor and data.param then
    if data.param and type(data.param) ~= "table" then
      isComplete = true
    else
      local triggerItemDef = ScriptSupportFunc:getTriggerItemDef(data.factor)
      local paramCount = 0
      if triggerItemDef ~= nil then
        for i = 1, DeveloperParamMaxCount do
          local aParam = triggerItemDef["Param" .. i]
          if aParam and aParam ~= "" then
            paramCount = paramCount + 1
          end
        end
      end
      if paramCount > #data.param then
        isComplete = false
      else
        isComplete = checkParam(data.param)
      end
    end
  end
  return isComplete
end

function GetPluginHandleType(reqType, modUUID, scriptType)
  if not reqType then
    return
  end
  local typeId = reqType.ID
  local typeName = reqType.type
  if not typeId or not typeName then
    return
  end
  scriptType = scriptType or 2
  return ScriptSupportCtrl:makeSSType(typeName, typeId, scriptType, modUUID, true)
end

function GetTriggerParamCanUse(data, itemParams)
  if not data or not data.factor then
    return false
  end
  local params = {}
  local allParams = TriggerEventAllParams
  
  local function getParamId(cParam)
    if type(cParam) ~= "table" then
      return
    end
    if type(cParam.param) ~= "table" then
      for idx = 1, #allParams do
        if cParam.param == allParams[idx] then
          return cParam.param
        end
      end
    else
      for idx = 1, #cParam.param do
        local subParam = cParam.param[idx]
        local paramVal = getParamId(subParam)
        if paramVal then
          params[#params + 1] = paramVal
        end
      end
    end
  end
  
  local paramVal = getParamId(data)
  if paramVal then
    params[#params + 1] = paramVal
  end
  if #params == 0 then
    return true
  end
  if not itemParams or #itemParams == 0 then
    return false
  end
  for idx = 1, #params do
    local isFind = false
    for jdx = 1, #itemParams do
      if params[idx] == itemParams[jdx] then
        isFind = true
      end
    end
    if not isFind then
      return false
    end
  end
  return true
end

function GetTriggerItemParams(itemEvents)
  if type(itemEvents) ~= "table" then
    return {}
  end
  local result = {}
  for idx = 1, #itemEvents do
    local toggle = itemEvents[idx].toggle
    local factor = itemEvents[idx].factor
    if (toggle == nil or toggle == true) and factor then
      local itemDef = ScriptSupportFunc:getTriggerItemDef(factor)
      if itemDef and itemDef.Type == 1 then
        local strParams = itemDef.TriggerEventParams
        local eventParams = StringSplit(strParams, "|")
        if type(eventParams) == "table" then
          for jdx = 1, #eventParams do
            local param = tonumber(eventParams[jdx])
            if param and param ~= 0 then
              table.insert(result, param)
            end
          end
        end
      end
    end
  end
  return result
end

function ToolObjLibBodyList1_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellAtIndex(tableView, index + 1)
end

function ToolObjLibBodyList1_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):numberOfCellsInTableView(tableView)
end

function ToolObjLibBodyList1_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellSizeForIndex(tableView, index + 1)
end

function ToolObjLibBodyList1_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ToolObjLibBodyList1_scrollViewDidScroll(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):scrollViewDidScroll(tableView)
end

function ToolObjLibBodyList2_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellAtIndex(tableView, index + 1)
end

function ToolObjLibBodyList2_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):numberOfCellsInTableView(tableView)
end

function ToolObjLibBodyList2_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellSizeForIndex(tableView, index + 1)
end

function ToolObjLibBodyList2_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ToolObjLibBodyList2_scrollViewDidScroll(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):scrollViewDidScroll(tableView)
end

function ToolObjLibBodyList3_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellAtIndex(tableView, index + 1)
end

function ToolObjLibBodyList3_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):numberOfCellsInTableView(tableView)
end

function ToolObjLibBodyList3_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellSizeForIndex(tableView, index + 1)
end

function ToolObjLibBodyList3_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ToolObjLibBodyList3_scrollViewDidScroll(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):scrollViewDidScroll(tableView)
end

function ToolObjLibBodyList4_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellAtIndex(tableView, index + 1)
end

function ToolObjLibBodyList4_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):numberOfCellsInTableView(tableView)
end

function ToolObjLibBodyList4_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):tableCellSizeForIndex(tableView, index + 1)
end

function ToolObjLibBodyList4_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ToolObjLibBodyList4_scrollViewDidScroll(tableView)
  return GetInst("UIManager"):GetCtrl("ToolObjLib"):scrollViewDidScroll(tableView)
end

DeveloperParamCopy = {
  m_data = {},
  clear = function(self)
    self.m_data = {}
  end,
  setClipboard = function(self, pType, pData)
    if type(pData) ~= "table" then
      return false
    end
    if pData.content == nil then
      return false
    end
    if type(pData.content) == "table" and next(pData.content) == nil then
      return false
    end
    local stringType = tostring(pType)
    self.m_data[stringType] = copy_table(pData)
    return true
  end,
  getClipboard = function(self, pType, pEnv)
    local stringType = tostring(pType)
    if self.m_data[stringType] == nil then
      return nil
    else
      local function emptyTable(pT)
        for k, v in pairs(pT) do
          pT[k] = nil
        end
      end
      
      local function filter_Obj(pParam, pSrcEnv, pDesEnv)
        if pSrcEnv.owid == pDesEnv.owid then
          if pDesEnv.modId == "-1" or pSrcEnv.modId ~= "-1" then
            return
          else
            emptyTable(pParam)
          end
        else
          emptyTable(pParam)
        end
      end
      
      local function filter_function(pParam, pSrcEnv, pDesEnv)
        if pDesEnv.modId == "-1" or pSrcEnv.modId ~= "-1" then
          return false
        end
        local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(pParam.factor, true)
        if not triggerFunctionDef then
          return false
        else
          local returnType = triggerFunctionDef.ReturnType
          local returnTypeTable = StringSplit(returnType, ",")
          local localshow = returnTypeTable[3]
          if localshow and tonumber(localshow) == 0 then
            emptyTable(pParam)
            return true
          else
            return false
          end
        end
      end
      
      local function filter(pParam, pSrcEnv, pDesEnv)
        if type(pParam) == "table" then
          local _factor = pParam.factor
          if _factor == nil then
          elseif _factor == DeveloperEnumTypeID then
          elseif _factor == DeveloperScriptTypeID then
          elseif _factor == DeveloperVariableTypeID then
          elseif _factor == DeveloperObjTypeID then
            filter_Obj(pParam, pSrcEnv, pDesEnv)
          elseif _factor == DeveloperTriggerTypeID then
          elseif _factor == DeveloperLibraryTypeID then
          elseif _factor == DeveloperDevGoodsFactorID then
          elseif filter_function(pParam, pSrcEnv, pDesEnv) then
            return
          else
            for i = 1, #pParam.param do
              filter(pParam.param[i], pSrcEnv, pDesEnv)
            end
          end
        else
          return
        end
      end
      
      local _t = copy_table(self.m_data[stringType])
      filter(_t.content, _t.env, pEnv)
      return _t
    end
  end,
  isHave = function(self, pType)
    local stringType = tostring(pType)
    local _pasterData = self.m_data[stringType]
    if _pasterData then
      return true
    else
      return false
    end
  end,
  isEnabled = function(self, pType, pEnv)
    local stringType = tostring(pType)
    local _pasterData = self.m_data[stringType]
    local _errrorStr = GetS(13064)
    if _pasterData then
      if pEnv.isNeedLeftValue then
        if type(_pasterData.content) ~= "table" then
          return false, _errrorStr
        end
        if type(_pasterData.content) == "table" then
          local _factor = _pasterData.content.factor
          if _factor == DeveloperEnumTypeID then
            return false, _errrorStr
          end
          if _factor == DeveloperEnumTypeID or _factor == DeveloperScriptTypeID or _factor == DeveloperVariableTypeID or _factor == DeveloperObjTypeID or _factor == DeveloperTriggerTypeID or _factor == DeveloperLibraryTypeID or _factor == DeveloperDevGoodsFactorID then
          else
            local triggerFunctionDef = ScriptSupportFunc:getTriggerFunctionDef(_factor, true)
            if not triggerFunctionDef then
            else
              local returnType = triggerFunctionDef.ReturnType
              local returnTypeTable = StringSplit(returnType, ",")
              local returnReadOnly = returnTypeTable[2]
              if tonumber(returnReadOnly) == 1 then
                return false, _errrorStr
              end
            end
          end
        end
      end
      if (stringType == "1038" or stringType == "1039") and (_pasterData.env.owid ~= pEnv.owid or _pasterData.env.modPacketId ~= pEnv.modPacketId or _pasterData.env.modId ~= pEnv.modId) then
        _errrorStr = GetS(13066)
        return false, _errrorStr
      end
      return true
    else
      return false, _errrorStr
    end
  end
}

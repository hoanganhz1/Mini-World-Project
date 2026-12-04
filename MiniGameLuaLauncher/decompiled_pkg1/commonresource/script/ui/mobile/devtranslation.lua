DevTranslation = {}
DevTranslation.define = {
  tabType = {
    none = 0,
    setting = 1,
    block = 2,
    actor = 3,
    item = 4,
    recipe = 5,
    smelting = 6,
    plot = 7,
    status = 8
  }
}

function DevTranslation:GetMapList()
  local list = GetArchiveData()
  return list
end

function DevTranslation:GetMapOwid(mapdata)
  local info = mapdata.info
  if info then
    return info.worldid
  end
  return nil
end

function DevTranslation:GetTriggerItemText(itemData)
  if itemData == nil then
    return nil
  end
  local textTabList
  for childIndex, childData in ipairs(itemData) do
    local textTab
    local factor = childData.factor
    if factor and childData.param then
      local config = ScriptSupportFunc:GetCsvConfig(factor, "TriggerItem")
      for paramIndex, paramData in ipairs(childData.param) do
        local paramString = config and config["Param" .. paramIndex] or ""
        local paramStringTable = StringSplit(paramString, ",")
        if paramStringTable then
          local paramSetIndex = paramStringTable[1]
          local paramReadOnly = paramStringTable[2]
          local paramDef = DefMgr:getTriggerParamDef(tonumber(paramSetIndex))
          local inputable = 0
          local input = StringSplit(paramDef.UseInput, ",")
          if input then
            inputable = tonumber(input[1])
          end
          if inputable == 1 and type(paramData) == "string" then
            if textTab == nil then
              textTab = {}
              textTab.param = {}
              textTab.factor = factor
            end
            textTab.param[paramIndex] = paramData
          end
        end
      end
    end
    if textTab then
      if textTabList == nil then
        textTabList = {}
      end
      table.insert(textTabList, childIndex, textTab)
    end
  end
  return textTabList
end

function DevTranslation:GetMapGlobalTriggerText(groupDataList)
  if groupDataList == nil then
    return nil
  end
  local TextGroupDataList = {}
  for gIdx, groupData in ipairs(groupDataList) do
    local TextGroupData
    for triggerIdx, triggerData in ipairs(groupData) do
      local textEvent = self:GetTriggerItemText(triggerData.event)
      local textCondition = self:GetTriggerItemText(triggerData.condition)
      local textAction = self:GetTriggerItemText(triggerData.action)
      if textEvent or textCondition or textAction then
        local TextTrigger = {
          file = triggerData.file,
          event = textEvent,
          condition = textCondition,
          action = textAction
        }
        if TextGroupData == nil then
          TextGroupData = {}
        end
        table.insert(TextGroupData, triggerIdx, TextTrigger)
      end
    end
    if TextGroupData then
      table.insert(TextGroupDataList, gIdx, TextGroupData)
    end
  end
  return TextGroupDataList
end

function DevTranslation:LoadMapTriggerData(sstype, dirpath)
  local cfgpath = dirpath .. "/config.lua"
  local groups = ScriptSupportSetting:loadConfigFile(cfgpath, false, sstype)
  return groups
end

function DevTranslation:LoadMapTriggerDir(dirname, dirpath, sstype)
  sstype = sstype or ScriptSupportSetting:nameToType(dirname)
  if not sstype or not next(sstype) then
    return
  end
  if sstype.scripttype ~= 2 then
    return
  end
  return {
    sstype = sstype,
    dirpath = dirpath,
    typeName = ScriptSupportSetting:typeToName(sstype),
    groups = self:LoadMapTriggerData(sstype, dirpath)
  }
end

function DevTranslation:LoadTriggerConfigDataList(dirpath, findlist)
  local triggerConfigDataList = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local fullpath = dirpath .. dirname
      local data = self:LoadMapTriggerDir(dirname, fullpath)
      if data then
        table.insert(triggerConfigDataList, data)
      end
    end
  end
  return triggerConfigDataList
end

function DevTranslation:LoadMapTrigger(owid)
  local dirpath = ScriptSupportSetting:getScriptDirPath(owid)
  local findlist = dirpath and ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  return self:LoadTriggerConfigDataList(dirpath, findlist)
end

function DevTranslation:LoadMapTrigger_ModPacket(owid)
  local dirpath = "data/w" .. tostring(owid) .. "/modpkg/"
  local findlist = dirpath and ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  local modPacketConfigList = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local packetConfigList = {}
      local dirname = findinfo.name
      local fullpath = dirpath .. dirname .. "/ss/trigger/"
      local triggerdirlist = ScriptSupportCtrl:findFromDir(fullpath)
      if triggerdirlist then
        packetConfigList.dirname = dirname
        packetConfigList.configList = self:LoadTriggerConfigDataList(fullpath, triggerdirlist)
        table.insert(modPacketConfigList, packetConfigList)
      end
    end
  end
  return modPacketConfigList
end

function DevTranslation:GetMapTriggerTextByOwid(owid)
  local mapConfigList = self:LoadMapTrigger(owid)
  local mapTriggerTextList = {owid = owid}
  if mapConfigList then
    for k, v in ipairs(mapConfigList) do
      local configText = self:GetMapGlobalTriggerText(v.groups)
      if configText then
        mapTriggerTextList[v.typeName] = configText
      end
    end
  end
  local modpacketConfigList = self:LoadMapTrigger_ModPacket(owid)
  if modpacketConfigList then
    for _, modpacket in ipairs(modpacketConfigList) do
      for k, v in ipairs(modpacket) do
        local configText = self:GetMapGlobalTriggerText(v.groups)
        if configText then
          mapTriggerTextList[v.typeName] = configText
        end
      end
    end
  end
  return mapTriggerTextList
end

function DevTranslation:GetTabModsDataByType(tabType)
  local list = {}
  if tabType == self.define.tabType.block then
    list = GetInst("ModsLibDataManager"):GetBlockList(true)
  elseif tabType == self.define.tabType.actor then
    list = GetInst("ModsLibDataManager"):GetActorList()
  elseif tabType == self.define.tabType.item then
    list = GetInst("ModsLibDataManager"):GetItemList()
  elseif tabType == self.define.tabType.recipe then
    list = GetInst("ModsLibDataManager"):GetRepiceList(true)
  elseif tabType == self.define.tabType.smelting then
    list = GetInst("ModsLibDataManager"):GetSmeltingList(true)
  elseif tabType == self.define.tabType.plot then
    list = GetInst("ModsLibDataManager"):GetPlotList()
  elseif tabType == self.define.tabType.status then
    list = GetInst("ModsLibDataManager"):GetStatusList()
  end
  return list
end

function DevTranslation:GetMapModTextByOwid(owid)
  if owid == nil then
    return nil, 1
  end
  ModEditorMgr:onleaveEditCurrentMod()
  if ModEditorMgr:ensureMapHasDefualtMod(owid) then
    if ModMgr:loadWorldMods(owid) then
      local uuid = ModMgr:getMapDefaultModUUID()
      local mod = ModMgr:getMapModByUUID(uuid)
      local moddesc = ModMgr:getMapModDescByUUID(uuid)
      if mod and moddesc then
        ModEditorMgr:requestEditMod(moddesc, mod)
      else
        return nil, 2
      end
      local tabType = self.define.tabType
      local mapText = {
        owid = owid,
        mods = {}
      }
      for tabkey, tabIndex in pairs(tabType) do
        if 1 < tabIndex then
          local datalist = self:GetTabModsDataByType(tabIndex)
          local def, modText
          for index, v in ipairs(datalist) do
            modText = {}
            def = datalist[index]
            if tabIndex == tabType.block then
              def = ModEditorMgr:getBlockDefById(def.ID)
            elseif tabIndex == tabType.recipe then
              def = ModEditorMgr:getCraftingDefById(def.realID)
            elseif tabIndex == tabType.smelting then
              def = ModEditorMgr:getFurnaceDefById(def.realID)
            else
              def = datalist[index]
            end
            if tabIndex == tabType.block or tabIndex == tabType.actor or tabIndex == tabType.item or tabIndex == tabType.status then
              modText.Name = def.Name
              modText.Desc = def.Desc
              if tabIndex == tabType.block then
                local itemDef = ModEditorMgr:getBlockItemDefById(def.ID)
                if itemDef == nil then
                  itemDef = ModEditorMgr:getItemDefById(def.ID)
                end
                if itemDef == nil then
                  itemDef = ItemDefCsv:get(def.ID)
                end
                if itemDef then
                  modText.Name = itemDef.Name
                  modText.Desc = itemDef.Desc
                end
              end
              table.insert(mapText.mods, {
                ID = def.ID,
                Type = tabIndex,
                Text = modText
              })
            elseif tabIndex == tabType.plot then
              local dialogTextList = {}
              local num = def:getDialogueNum()
              for i = 1, num do
                local dialoguesDef = def:getDialogueDef(i - 1)
                if dialoguesDef then
                  local AnswersList = {}
                  for j = 1, 4 do
                    local answerDef = dialoguesDef:getAnswerDef(j - 1)
                    if answerDef then
                      table.insert(AnswersList, ConvertDialogueStr(answerDef.Text))
                    else
                      table.insert(AnswersList, "")
                    end
                  end
                  table.insert(dialogTextList, {
                    ID = dialoguesDef.ID,
                    Text = ConvertDialogueStr(dialoguesDef.Text),
                    Answers = AnswersList
                  })
                end
              end
              local num = def:getCreateTaskIDNum()
              local TaskIDs = {}
              if 0 < num then
                for i = 1, num do
                  local taskid = def:getCreateTaskID(i - 1)
                  TaskIDs[taskid] = true
                end
              end
              ModEditorMgr:ReLoadNpcTaskMod()
              local NpcTask = NpcTask_LoadAllTask()
              local TaskNameList = {}
              if NpcTask then
                for i = 1, #NpcTask do
                  if true == TaskIDs[NpcTask[i].ID] and NpcTask[i].CopyID and 0 < NpcTask[i].CopyID then
                    local tTask = NpcTask[i]
                    local plots = tTask.Plots
                    local taskDialogTextList = {}
                    for pi = 1, #plots do
                      local p = plots[pi]
                      local AnswersList = {}
                      for j = 1, #p.Answers do
                        table.insert(AnswersList, p.Answers[j].Text)
                      end
                      table.insert(taskDialogTextList, {
                        ID = p.ID,
                        Text = p.Text,
                        Answers = AnswersList
                      })
                    end
                    table.insert(TaskNameList, {
                      ID = tTask.ID,
                      Name = tTask.Name,
                      TaskDialogTextList = taskDialogTextList
                    })
                  end
                end
              end
              table.insert(mapText.mods, {
                ID = def.ID,
                Type = tabIndex,
                DialogTextList = dialogTextList,
                TaskTextList = TaskNameList
              })
            end
          end
        end
      end
      ModMgr:unLoadCurMods(owid)
      ModEditorMgr:onleaveEditCurrentMod()
      return mapText
    else
      return nil, 4
    end
  end
  return nil, 3
end

function DevTranslation:GetMapSettingText(owid)
  local settingText = {owid = owid}
  if ArchiveMgr and ArchiveMgr.GetBaseSettingData and WorldBaseSettingTranslateText then
    local text = WorldBaseSettingTranslateText()
    local isOk = ArchiveMgr:GetBaseSettingData(owid, text)
    if isOk then
      local teamName = {}
      for i = 0, text.teamSize - 1 do
        local id = text.teamId[i]
        local tn = text.teamName[i]
        if tn and 0 < string.len(tn) then
          teamName[id] = tn
        end
      end
      settingText.teamName = teamName
      local introTab = {}
      local introSize = text:getIntroSize()
      for i = 0, introSize - 1 do
        local introText = text:getIntroText(i)
        if introText and 0 < string.len(introText) then
          introTab[i] = introText
        end
      end
      settingText.teamName = teamName
      settingText.introTab = introTab
    end
  end
  return settingText
end

function DevTranslation:GetTranslate(type, ...)
  if MultilanguageTranslateMgr and MultilanguageTranslateMgr.GetTranslate then
    return MultilanguageTranslateMgr:GetTranslate(type, ...)
  end
  return nil
end

function DevTranslation:isDoTranslate()
  if MultilanguageTranslateMgr and MultilanguageTranslateMgr.GetTranslate then
    return true
  end
  return false
end

function DevTranslation:translateTriggerItemText(translateItem, infoItem)
  if translateItem == nil or infoItem == nil then
    return
  end
  for childIdx, translateChild in pairs(translateItem) do
    local infoChild = infoItem[childIdx]
    if infoChild and translateChild.factor == infoChild.factor and infoChild.param and translateChild.param then
      for paramIndex, paramData in pairs(translateChild.param) do
        if infoChild.param[paramIndex] then
          infoChild.param[paramIndex] = paramData
        end
      end
    end
  end
end

function DevTranslation:translateTriggerData(sstype, info)
  if sstype == nil or info == nil then
    return
  end
  local mapTriggerTranslateData = self:GetTranslate(9)
  if mapTriggerTranslateData then
    local keyName = ScriptSupportSetting:typeToName(sstype)
    local triggerTranslateData = mapTriggerTranslateData[keyName]
    if triggerTranslateData then
      for _, group in pairs(triggerTranslateData) do
        for _, trigger in pairs(group) do
          if trigger.file == info.file then
            self:translateTriggerItemText(trigger.event, info.event)
            self:translateTriggerItemText(trigger.condition, info.condition)
            self:translateTriggerItemText(trigger.action, info.action)
          end
        end
      end
    end
  end
end

function DevTranslation:translateTeamName(teamid)
  if teamid == nil then
    return
  end
  local data = self:GetTranslate(8)
  if data and data.teamName then
    return data.teamName[teamid]
  end
end

function DevTranslation:translateMapIntro(index)
  if type(index) ~= "number" then
    return
  end
  local data = self:GetTranslate(7)
  if data and data.introTab then
    return data.introTab[index]
  end
end

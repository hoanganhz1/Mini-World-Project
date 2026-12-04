local ModsLibDataManager = Class("ModsLibDataManager")
local instance

function ModsLibDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibDataManager.instance()
  end
  return instance
end

function ModsLibDataManager:Init()
  self.data = {}
  self.define = {}
  self.data.ComponentType = {
    Option = 1,
    Slider = 2,
    Switch = 3,
    Selection = 4,
    Line = 5,
    Modellib = 400001,
    Statuslib = 400002,
    ItemLib = 400003,
    SoundLib = 400004,
    RoleSkinLib = 400005,
    NatureBuffLib = 400006,
    EffectLib = 400007,
    ImageLib = 400008,
    BlockLib = 400009
  }
end

function ModsLibDataManager:InitData()
end

function ModsLibDataManager:LoadModsData(isMapMod, uuid)
  uuid = uuid and uuid or ModMgr:getUserDefaultModUUID()
  local mod, moddesc
  if isMapMod then
    mod = ModMgr:getMapModByUUID(uuid)
    moddesc = ModMgr:getMapModDescByUUID(uuid)
  else
    mod = ModMgr:findModFromLibrary(uuid)
    moddesc = ModMgr:getModDescByUUID(uuid)
  end
  if mod and moddesc then
    ModEditorMgr:requestEditMod(moddesc, mod)
    return true, moddesc
  end
  return false
end

function ModsLibDataManager:GetBlockList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomBlockCount()
  for i = 1, count do
    local def = ModEditorMgr:getBlockDef(i - 1)
    if def then
      if issimple then
        local itemDef = ModEditorMgr:getBlockItemDefById(def.ID)
        local modelType = BLOCK_MODEL
        if def.Type == "fullycustomblock" then
          modelType = FULLY_BLOCK_MODEL
        elseif def.Type == "importmodel" then
          modelType = IMPORT_BLOCK_MODEL
        end
        table.insert(datalist, {
          ID = def.ID,
          Name = itemDef and itemDef.Name or def.Name,
          CopyID = def.CopyID,
          EnglishName = def.EnglishName,
          Texture2 = def.Texture2,
          modeltype = modelType
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetActorList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomMonsterCount()
  for i = 1, count do
    local def = ModEditorMgr:getMonsterDef(i - 1)
    if def then
      if issimple then
        table.insert(datalist, {
          ID = def.ID,
          Name = def.Name,
          CopyID = def.CopyID,
          Model = def.Model,
          ModelType = def.ModelType
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetItemList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomItemCount()
  for i = 1, count do
    local def = ModEditorMgr:getItemDef(i - 1)
    if def and def.Type ~= ITEM_TYPE_BLOCK then
      if issimple then
        table.insert(datalist, {
          ID = def.ID,
          Name = def.Name,
          CopyID = def.CopyID
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetRepiceList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomCraftingCount()
  for i = 1, count do
    local def = ModEditorMgr:getCraftingDef(i - 1)
    if def then
      if issimple then
        local itemDef = ModEditorMgr:getItemDefById(def.ResultID) or ItemDefCsv:get(def.ResultID)
        if itemDef then
          table.insert(datalist, {
            ID = itemDef.ID,
            Name = itemDef.Name,
            CopyID = def.CopyID,
            realID = def.ID,
            EnglishName = def.EnglishName
          })
        end
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetSmeltingList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomFurnaceCount()
  for i = 1, count do
    local def = ModEditorMgr:getFurnaceDef(i - 1)
    if def then
      if issimple then
        local itemDef = ModEditorMgr:getItemDefById(def.MaterialID) or ItemDefCsv:get(def.MaterialID)
        if itemDef then
          table.insert(datalist, {
            ID = itemDef.ID,
            Name = itemDef.Name,
            CopyID = def.CopyID,
            realID = def.ID,
            EnglishName = def.EnglishName
          })
        end
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetPlotList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomNpcPlotCount()
  for i = 1, count do
    local def = ModEditorMgr:getNpcPlotDef(i - 1)
    if def then
      if issimple then
        table.insert(datalist, {
          Icon = def.Icon,
          Name = def.Name,
          CopyID = def.CopyID,
          ID = def.ID
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetStatusList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomStatusCount()
  for i = 1, count do
    local def = ModEditorMgr:getStatusDef(i - 1)
    if def then
      if issimple then
        table.insert(datalist, {
          ID = def.ID,
          Name = def.Name,
          CopyID = def.CopyID,
          Status = def.Status,
          IconName = def.IconName or ""
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:NewGetStatusList(issimple)
  local datalist, count = {}, ModEditorMgr:getCustomStatusCount()
  for i = 1, count do
    local def = ModEditorMgr:getStatusDef(i - 1)
    if def then
      if issimple then
        local defStatus = {}
        if def.Status ~= nil then
          defStatus.IconID = def.Status.IconID
        end
        table.insert(datalist, {
          ID = def.ID,
          Name = def.Name,
          CopyID = def.CopyID,
          Status = defStatus,
          IconName = def.IconName or ""
        })
      else
        table.insert(datalist, def)
      end
    end
  end
  return datalist
end

function ModsLibDataManager:GetBlockConfList(istemp)
  local cflist, num = {}, BlockDefCsv:getNum()
  for i = 1, num do
    local def = BlockDefCsv:get(i - 1, false)
    if def and (not istemp or def.IsTemplate) and def.EnglishName ~= "" then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetActorConfList(istemp)
  local cflist, num = {}, MonsterCsv:getNum()
  for i = 1, num do
    local def = MonsterCsv:getByIndex(i - 1)
    if def and (not istemp or def.IsTemplate) and def.EnglishName ~= "" then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetItemConfList(istemp)
  local cflist, num = {}, ItemDefCsv:getNum()
  for i = 1, num do
    local def = ItemDefCsv:get(i - 1)
    if def and def.Type ~= ITEM_TYPE_BLOCK and (not istemp or def.IsTemplate) and def.EnglishName ~= "" then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetRepiceConfList(istemp)
  local cflist, num = {}, DefMgr:getCraftingDefNum()
  for i = 1, num do
    local def = DefMgr:getCraftingDefByIndex(i - 1)
    if def and (not istemp or def.IsTemplate) and def.EnglishName ~= "" then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetSmeltingConfList(istemp)
  local cflist, num = {}, DefMgr:getFurnaceDefNum()
  for i = 1, num do
    local def = DefMgr:getFurnaceDefByIndex(i - 1)
    if def and (not istemp or def.IsTemplate) and def.EnglishName ~= "" then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetPlotConfList(istemp)
  local cflist, num = {}, DefMgr:getNpcPlotDefNum()
  for i = 1, num do
    local def = DefMgr:getNpcPlotDefByIndex(i - 1)
    if def and def.CopyID <= 0 and (not istemp or def.IsTemplate) then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetStatusConfList(istemp)
  local cflist, num = {}, DefMgr:getStatusNum()
  for i = 1, num do
    local def = DefMgr:getStatusDefByIndex(i - 1)
    if def and def.CopyID <= 0 and 0 < def.AtkEffectTypeSID and (not istemp or def.IsTemplate) then
      def.EditType = 1
      def.EditType = def.AtkEffectTypeSID == 1150 and 2 or def.EditType
      def.EditType = def.AtkEffectTypeSID == 1151 and 3 or def.EditType
      def.EditType = def.AtkEffectTypeSID == 1152 and 4 or def.EditType
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetStatusCustomConfList(istemp, selectall)
  local confList = self:GetStatusConfList(istemp)
  if ModEditorMgr:isModEditing() and selectall == false then
    local statusList = self:GetStatusList(istemp)
    for i = 1, #statusList do
      if statusList[i].CopyID and statusList[i].CopyID > 0 then
        statusList[i].EditType = 5
        table.insert(confList, statusList[i])
      end
    end
  else
    local tmpList = {}
    if selectall then
      local num = ModEditorMgr:getCustomStatusCount()
      for i = 1, num do
        local def = ModEditorMgr:getStatusDef(i - 1)
        if def and def.ID >= 10000000 then
          def.EditType = 5
          table.insert(confList, def)
          tmpList[def.ID] = 1
        end
      end
    end
    local num = ModMgr:getStatusCountEx()
    for i = 1, num do
      local def = ModMgr:tryGetStatusDefByIndexEx(i - 1)
      if def and def.ID >= 10000000 and not tmpList[def.ID] then
        def.EditType = 5
        table.insert(confList, def)
      end
    end
  end
  return confList
end

function ModsLibDataManager:GetModModelConfList(modeltype, class)
  local cflist, num = {}, ModEditorMgr:getModModelDefCount()
  local def
  for i = 1, num do
    def = ModEditorMgr:getModModelDefByIndex(i - 1)
    if def and (not modeltype or def.Type == modeltype) and (not class or def.Class == class) then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetStatusEffectConfList(display)
  local displayType = type(display) == "number" and display or 1
  local cflist, num = {}, DefMgr:getBuffEffectDefNum()
  for i = 1, num do
    local def = DefMgr:getBuffEffectDefByIndex(i - 1)
    if def and (def.Display == 0 or def.Display == displayType) then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetStatusEffectEnumConfList(enumtype)
  local cflist, num = {}, DefMgr:getBuffEffectEnumDefNum()
  for i = 1, num do
    local def = DefMgr:getBuffEffectEnumDefByIndex(i - 1)
    if def and def.Type == enumtype then
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetIconLibConfList(id)
  local cflist, num, tempIndex = {}, DefMgr:getIconLibDefNum(), {}
  local define = GetInst("ModsLibSelectorMgr").define
  local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
  for i = 1, num do
    local def = DefMgr:getIconLibDefByIndex(i - 1)
    if def and def.Editing ~= 0 then
      tempIndex[def.Type] = tempIndex[def.Type] and tempIndex[def.Type] + 1 or 1
      def.EditType = def.Type
      if stateIconCfg.tabbtnnameIDList and stateIconCfg.tabbtnnameIDList[def.Type] then
        def.Name = GetS(stateIconCfg.tabbtnnameIDList[def.Type]) .. tempIndex[def.Type]
      end
      if id and id == def.ID then
        return def
      end
      table.insert(cflist, def)
    end
  end
  return cflist
end

function ModsLibDataManager:GetStatusEffectConf(effid)
  return DefMgr:getBuffEffectDef(effid)
end

function ModsLibDataManager:GetStatusEffectEnumConf(enumid)
  return DefMgr:getBuffEffectEnumDef(enumid)
end

function ModsLibDataManager:GetStatusEffectSliderConf(sliderid)
  return DefMgr:getBuffEffectSliderDef(sliderid)
end

function ModsLibDataManager:GetFeatureUilist(id)
  local def = self:GetStatusEffectConf(id)
  if not def then
    return
  end
  local uilist = {
    {
      Type = 500001,
      Default = 1,
      StringId = 8627
    }
  }
  for i = 1, 5 do
    local uiParam = def.EffectParam[i - 1]
    if uiParam.UIType == 0 then
      break
    end
    local cur = uiParam.Default
    table.insert(uilist, {
      Type = uiParam.UIType,
      CurValue = cur,
      StringId = uiParam.DescStringID
    })
  end
  return uilist
end

function ModsLibDataManager:GetStatusEffectInitParams(curSelectedFeature)
  if not curSelectedFeature then
    return
  end
  local params = {
    uilist = {
      {
        Type = 500001,
        Default = 1,
        StringId = 8627
      }
    }
  }
  local def = self:GetStatusEffectConf(curSelectedFeature.CopyID)
  if not def then
    return
  end
  for i = 1, 5 do
    local uiParam = def.EffectParam[i - 1]
    if uiParam.UIType == 0 then
      break
    end
    local cur = curSelectedFeature.Value[i]
    if cur == nil or cur == -1000000 then
      cur = uiParam.Default
      curSelectedFeature.Value[i] = cur
    end
    table.insert(params.uilist, {
      Type = uiParam.UIType,
      CurValue = cur,
      StringId = uiParam.DescStringID
    })
  end
  for k, v in pairs(curSelectedFeature) do
    params[k] = v
  end
  return params
end

function ModsLibDataManager:GetFeatureUiDescStr(def, uilist, noColor)
  if not (def and def.Desc) or not uilist then
    return
  end
  local BasePercent = 100000
  local ComponentType = self.data.ComponentType
  local descStr = def.Desc
  local index = 1
  local textcolor = "#c01C210"
  for i = 1, #uilist do
    local componentType = math.modf(uilist[i].Type / BasePercent)
    if componentType == ComponentType.Option then
      local enumcf = self:GetStatusEffectEnumConf(uilist[i].CurValue)
      if enumcf then
        if noColor then
          descStr = string.gsub(descStr, "@" .. index, enumcf.EnumName)
        else
          descStr = string.gsub(descStr, "@" .. index, textcolor .. enumcf.EnumName .. "#n")
        end
        index = index + 1
      end
    elseif componentType == ComponentType.Slider then
      local curValue = uilist[i].CurValue
      local slidercf = self:GetStatusEffectSliderConf(uilist[i].Type)
      if slidercf then
        curValue = slidercf.NumericalType == 3 and tonumber(curValue) and tonumber(curValue) * 0.1 or curValue
        if slidercf.Prefix == 1 and tonumber(uilist[i].CurValue) >= 0 then
          curValue = "+" .. curValue
        end
        if slidercf.NumericalType == 1 then
          curValue = curValue .. "%%"
        end
      end
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, curValue)
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. curValue .. "#n")
      end
      index = index + 1
    elseif componentType == ComponentType.Switch then
      local curValue = uilist[i].CurValue
      if tonumber(curValue) and tonumber(curValue) == 1 then
        curValue = GetS(21742)
      else
        curValue = GetS(21743)
      end
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, curValue)
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. curValue .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.Modellib then
      local curValue = uilist[i].CurValue
      local monsterDef
      if curValue and 0 < curValue then
        monsterDef = MonsterCsv:get(curValue)
      end
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, monsterDef and monsterDef.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (monsterDef and monsterDef.Name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.Statuslib then
      local curValue = uilist[i].CurValue
      local buffDef
      if curValue and 0 < curValue then
        buffDef = DefMgr:getStatusDef(curValue)
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (buffDef and buffDef.Name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, buffDef and buffDef.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (buffDef and buffDef.Name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.ItemLib then
      local curValue = uilist[i].CurValue
      local ItemDef
      if curValue and 0 < curValue then
        ItemDef = ItemDefCsv:get(curValue)
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (ItemDef and ItemDef.Name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, ItemDef and ItemDef.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (ItemDef and ItemDef.Name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.RoleSkinLib then
      local curValue = uilist[i].CurValue
      local roleSkinDef
      if curValue and 0 < curValue then
        roleSkinDef = RoleSkinCsv:get(curValue)
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (roleSkinDef and roleSkinDef.Name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, roleSkinDef and roleSkinDef.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (roleSkinDef and roleSkinDef.Name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.NatureBuffLib then
      local curValue = uilist[i].CurValue
      local buffDefVect = DefMgr:GetBuffNatureNameByNature(curValue)
      local natureNameStr = ""
      for m = 1, buffDefVect:size() do
        natureNameStr = natureNameStr .. GetS(buffDefVect[m - 1])
        if m ~= buffDefVect:size() then
          natureNameStr = natureNameStr .. ","
        end
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (natureNameStr or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, natureNameStr or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (natureNameStr or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.EffectLib then
      local curValue = uilist[i].CurValue
      local def
      if curValue and 0 < curValue then
        def = DefMgr:getParticleDef(curValue)
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (def and def.Name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, def and def.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (def and def.Name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.ImageLib then
      local curValue = uilist[i].CurValue
      local name = GetInst("UIEditorPicSelectorMgr"):getNameByInternalId(curValue)
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (name or "") .. "#n")
      end
      index = index + 1
    elseif uilist[i].Type == ComponentType.BlockLib then
      local curValue = uilist[i].CurValue
      local ItemDef
      if curValue and 0 < curValue then
        ItemDef = DefMgr:getBlockDef(curValue)
      end
      descStr = string.gsub(descStr, "@" .. index, textcolor .. (ItemDef and ItemDef.Name or "") .. "#n")
      if noColor then
        descStr = string.gsub(descStr, "@" .. index, ItemDef and ItemDef.Name or "")
      else
        descStr = string.gsub(descStr, "@" .. index, textcolor .. (ItemDef and ItemDef.Name or "") .. "#n")
      end
      index = index + 1
    end
  end
  return descStr
end

function ModsLibDataManager:GetStatusEffectDescStr(effectInfo)
  local descStr = ""
  if effectInfo and effectInfo.CopyID and effectInfo.Value and effectInfo.CopyID > 0 then
    local uilist = {}
    local effectConf = self:GetStatusEffectConf(effectInfo.CopyID)
    if effectConf and effectConf.EffectParam and effectConf.TipsDisplay == 0 then
      for i = 1, 5 do
        local effectParam = effectConf.EffectParam[i - 1]
        table.insert(uilist, {
          Type = effectParam.UIType,
          CurValue = effectInfo.Value[i - 1] > -1000000 and effectInfo.Value[i - 1] or effectParam.Default,
          StringId = effectParam.DescStringID
        })
      end
      descStr = self:GetFeatureUiDescStr(effectConf, uilist)
    end
  end
  return descStr
end

function ModsLibDataManager:GetStatusIconPath(id)
  local path = ""
  if id and tonumber(id) then
    id = tonumber(id)
    local statusDef = DefMgr:getStatusDef(id)
    if statusDef and statusDef.Status and statusDef.Status.IconID then
      path = "ui/bufficons/" .. statusDef.IconName .. ".png"
      local def = DefMgr:getIconLibDef(tonumber(statusDef.Status.IconID))
      if def and def.Type then
        local define = GetInst("ModsLibSelectorMgr").define
        local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
        path = "ui/" .. stateIconCfg.filePath[def.Type] .. "/" .. def.IconName .. ".png"
      end
    end
  end
  return path
end

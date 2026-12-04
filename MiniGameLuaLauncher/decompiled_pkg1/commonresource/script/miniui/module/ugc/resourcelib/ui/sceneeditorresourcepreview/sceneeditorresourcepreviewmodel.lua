local SceneEditorResourcePreviewModel = ClassEx("SceneEditorResourcePreviewModel")

function SceneEditorResourcePreviewModel:Create(param)
  return ClassList.SceneEditorResourcePreviewModel.new(param)
end

function SceneEditorResourcePreviewModel:Init(param)
  print("SceneEditorResourcePreviewModel:init")
  self.ctrlDefine = param.define
  self.incomingParam = param.incomingParam
  self.previewInfoTab = nil
  self.audioDurationCache = {}
  print(self.incomingParam)
end

function SceneEditorResourcePreviewModel:OnShow()
  self.lastPlayActorAnimId = nil
  self.curSelectedAnimIndex = nil
  self.descInfoTab = nil
end

function SceneEditorResourcePreviewModel:OnHide()
  self.lastPlayActorAnimId = nil
  self.curSelectedAnimIndex = nil
  self.descInfoTab = nil
end

function SceneEditorResourcePreviewModel:SetCurPlayActorAnimId(animId)
  self.lastPlayActorAnimId = animId
end

function SceneEditorResourcePreviewModel:GetLastPlayActorAnimId()
  return self.lastPlayActorAnimId
end

function SceneEditorResourcePreviewModel:SetModelScale(modelScale)
  if not modelScale or type(modelScale) ~= "number" then
    return
  end
  self.modelScale = modelScale
end

function SceneEditorResourcePreviewModel:GetModelScale()
  return self.modelScale
end

function SceneEditorResourcePreviewModel:SetDescInfoTab(descInfoTab)
  if descInfoTab == nil or type(descInfoTab) ~= "table" or #descInfoTab == 0 then
    return
  end
  self.descInfoTab = descInfoTab
end

function SceneEditorResourcePreviewModel:GetDescInfoTab()
  if self.descInfoTab == nil or type(self.descInfoTab) ~= "table" or #self.descInfoTab == 0 then
    return nil
  end
  return self.descInfoTab
end

function SceneEditorResourcePreviewModel:GetDescInfoTabItem(index)
  local descInfoTab = self:GetDescInfoTab()
  if not descInfoTab then
    return nil
  end
  local actualIndex = index + 1
  if actualIndex < 1 or actualIndex > #descInfoTab then
    return nil
  end
  return descInfoTab[actualIndex]
end

function SceneEditorResourcePreviewModel:UpdatePreviewInfo(previewInfo)
  if previewInfo == nil then
    return
  end
  local result, previewInfoTable = pcall(JSON.decode, JSON, previewInfo)
  if not result then
    return
  end
  if type(previewInfoTable) ~= "table" or #previewInfoTable == 0 then
    return
  end
  self.previewInfoTab = previewInfoTable
end

function SceneEditorResourcePreviewModel:GetPreviewInfo()
  return self.previewInfoTab
end

function SceneEditorResourcePreviewModel:ConvertEggIdToMonsterId(eggId, uuid)
  if type(eggId) ~= "number" then
    return nil
  end
  if uuid ~= nil then
    return nil
  end
  local monsterId = g_EggToMonster[eggId]
  if monsterId == nil then
    monsterId = eggId - 10000
  end
  if DefMgr:getMonsterDef(monsterId) == nil then
    return nil
  end
  return monsterId
end

function SceneEditorResourcePreviewModel:GetCustomMonsterDef(involvedID, uuid)
  if not involvedID or not uuid then
    return nil
  end
  local curLibType = GetInst("ResourceLibDataManager"):GetLibrary()
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not (typeConfig and typeConfig.MAP) or not typeConfig.RES then
    return nil
  end
  return ModEditorMgr:GetModDef("actor", involvedID, curLibType)
end

function SceneEditorResourcePreviewModel:GetModelType(libType, modelName)
  if libType ~= self.ctrlDefine.LIB_TYPES.MAP_LIB and libType ~= self.ctrlDefine.LIB_TYPES.TOTAL_LIB then
    return nil
  end
  if modelName == nil then
    return nil
  end
  return ResourceCenterGetModelType(libType, modelName)
end

function SceneEditorResourcePreviewModel:GetModelSourceType()
  local curSelectLibType = GetInst("ResourceLibDataManager"):GetLibrary()
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  local modelSourceType
  if curSelectLibType == typeConfig.MAP then
    modelSourceType = self.ctrlDefine.LIB_TYPES.MAP_LIB
  elseif curSelectLibType == typeConfig.RES then
    modelSourceType = self.ctrlDefine.LIB_TYPES.TOTAL_LIB
  end
  return modelSourceType
end

function SceneEditorResourcePreviewModel:HasEmotionMotionModelType(modelType)
end

function SceneEditorResourcePreviewModel:HasMotionModelType(modelType)
  if modelType >= FULLY_BLOCK_MODEL and modelType <= FULLY_ACTOR_MODEL or modelType >= IMPORT_BLOCK_MODEL and modelType <= IMPORT_MODEL_MAX then
    return true
  else
    return false
  end
end

function SceneEditorResourcePreviewModel:GetMotionConfigItemByIndex(index)
  return self.ctrlDefine.MOTION_CONFIG[index]
end

function SceneEditorResourcePreviewModel:GetMotionData(fileName)
  if not fileName then
    return nil
  end
  if not ARMotionCapture or not ARMotionCapture.GetSingleMotionData then
    return nil
  end
  local motionData = ARMotionCapture:GetSingleMotionData(fileName)
  if not motionData then
    return nil
  end
  local isViolations = ARMotionCapture:MotionIsViolations(motionData)
  if isViolations then
    return nil
  end
  return motionData
end

function SceneEditorResourcePreviewModel:GetMotionDataByIndex(fileName, index)
  local motionData = self:GetMotionData(fileName)
  if not motionData then
    return nil
  end
  if not motionData.Motion then
    return nil
  end
  if motionData.DataType == MotionDataType.GROUP then
    if index ~= nil then
      local motionType = self.ctrlDefine.MOTION_CONFIG[index].animationId
      if not motionType then
        return nil
      end
      return motionData.Motion[motionType], motionData.DataType
    else
      index = 0
    end
    for configIndex, configMotionData in pairs(self.ctrlDefine.MOTION_CONFIG) do
      local motionType = configMotionData.animationId
      if motionData.Motion[motionType] then
        return motionData.Motion[motionType], motionData.DataType, configIndex
      end
    end
    return nil
  else
    for _, motion in pairs(motionData.Motion) do
      if motion.MotionID and motion.From then
        return motion, motionData.DataType
      end
    end
    return nil
  end
end

function SceneEditorResourcePreviewModel:GetPreviewInfoByType(curBackpackSelectedItemData, infoType)
  if not curBackpackSelectedItemData then
    return nil
  end
  local firstClassifyID = curBackpackSelectedItemData.firstClassify
  local resourceId = curBackpackSelectedItemData.resourceID
  local fileName = curBackpackSelectedItemData.fileName
  local resourceSize = curBackpackSelectedItemData.resourceSize
  local resourceType = curBackpackSelectedItemData.resourceType
  local resType = curBackpackSelectedItemData.resType
  local resId = curBackpackSelectedItemData.resId
  local uuid = curBackpackSelectedItemData.uuid
  local resourceAuthor = curBackpackSelectedItemData.resourceAuthor
  local isOfficial = curBackpackSelectedItemData.source == 1
  local picSize = curBackpackSelectedItemData.picSize
  local isMapRes = curBackpackSelectedItemData.isMapResData
  local curLibType = GetInst("ResourceLibDataManager"):GetLibrary()
  if infoType < self.ctrlDefine.DESC_TYPE.NAME or infoType > self.ctrlDefine.DESC_TYPE.TIME then
    return nil
  end
  local descConfigInfo = self.ctrlDefine.DESC_CONFIG[infoType]
  if not descConfigInfo then
    return nil
  end
  local descTitle
  if descConfigInfo.nameID == 0 then
    descTitle = descConfigInfo.defaultStr
  else
    descTitle = GetS(descConfigInfo.nameID)
  end
  local fileType
  if isMapRes then
    fileType = curBackpackSelectedItemData.fileType
  end
  local descContent = ""
  if infoType == self.ctrlDefine.DESC_TYPE.NAME then
    descContent = self:GetResourceNameStr(firstClassifyID, resourceId, fileName, isMapRes)
    if descContent == nil then
      descContent = curBackpackSelectedItemData.resourceName
    end
    descContent = DefMgr:filterString(descContent or "")
  elseif infoType == self.ctrlDefine.DESC_TYPE.RES_TYPE then
    descContent = self:GetResTypeStr(firstClassifyID)
  elseif infoType == self.ctrlDefine.DESC_TYPE.DESC then
    descContent = curBackpackSelectedItemData.resourceDesc
    descContent = DefMgr:filterString(descContent or "")
  elseif infoType == self.ctrlDefine.DESC_TYPE.DURATION then
    descContent = self:GetDurationStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.TRIGGER_CONDITION then
    descContent = self:GetTriggerConditionStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.MATERIAL then
    descContent = self:GetMaterialStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.BURN_TIME then
    descContent = self:GetBurnTimeStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.LOW_TEMP_PRODUCT then
    descContent = self:GetLowTempProductStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.MEDIUM_TEMP_PRODUCT then
    descContent = self:GetMediumTempProductStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.HIGH_TEMP_PRODUCT then
    descContent = self:GetHighTempProductStr(firstClassifyID, resourceId, uuid, curLibType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.STATE then
    descContent = self:GetState(firstClassifyID, resId, resourceId, resType, isMapRes)
  elseif infoType == self.ctrlDefine.DESC_TYPE.FILE_SIZE then
    descContent = self:GetFileSizeStr(firstClassifyID, resourceId, fileName, resourceSize)
  elseif infoType == self.ctrlDefine.DESC_TYPE.MODEL_TYPE then
    descContent = self:GetModeTypeStr(firstClassifyID, fileName, fileType)
  elseif infoType == self.ctrlDefine.DESC_TYPE.MINI_NUM then
    descContent = self:GetResourceAuthor(firstClassifyID, resourceId, resourceAuthor, fileName, resType, resId, isOfficial)
  elseif infoType == self.ctrlDefine.DESC_TYPE.MOTION_MASK then
    descContent = self:GetMotionMaskStr(firstClassifyID, resourceId, fileName)
  elseif infoType == self.ctrlDefine.DESC_TYPE.PIC_SIZE then
    descContent = self:GetPicSizeStr(firstClassifyID, resId, picSize)
  elseif infoType == self.ctrlDefine.DESC_TYPE.AUDIO_TYPE then
    descContent = self:GetAudioTypeStr(firstClassifyID, resType, isMapRes, resId)
  elseif infoType == self.ctrlDefine.DESC_TYPE.TIME then
    descContent = self:GetTimeStr(firstClassifyID, resourceId, fileName, resType)
  end
  return {descTitle, descContent}
end

function SceneEditorResourcePreviewModel:GetResourceNameStr(firstClassifyID, resourceId, resourceName, isMapRes)
  if isMapRes then
    return nil
  end
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or not resourceId then
    return nil
  end
  if self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return self:GetModelName(resourceName)
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    local motionData = self:GetMotionData(resourceName)
    if not motionData then
      return ""
    end
    if not motionData.DataType or not motionData.Motion then
      return ""
    end
    local motion = motionData.Motion
    if motionData.DataType == MotionDataType.SINGLE then
      for _, value in pairs(motion) do
        local motionConfig = self.ctrlDefine.MOTION_CONFIG[value.MotionType]
        if motionConfig then
          return DefMgr:filterString(value.Name)
        end
      end
    end
  end
  return nil
end

function SceneEditorResourcePreviewModel:GetResTypeStr(firstClassifyID)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return GetS(3931)
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return GetS(3932)
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return GetS(3933)
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return GetS(3806)
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return GetS(101000)
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
    return GetS(34606)
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return GetS(11006)
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return GetS(1231)
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return GetS(1230)
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return GetS(4058)
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return GetS(16102)
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return GetS(16108)
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return GetS(16105)
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return GetS(16107)
  end
end

function SceneEditorResourcePreviewModel:GetDurationStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
    local buffInfo = self:GetBuffInfoByID(resId, uuid, libType)
    if not buffInfo or not buffInfo.Status then
      return ""
    end
    if buffInfo.Status.LimitTime > 0 then
      return tostring(buffInfo.Status.LimitTime) .. "s"
    else
      return GetS(680)
    end
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetTriggerConditionStr(firstClassifyID, resId, uuid, libType, isOfficial)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    local plotInfo = self:GetPlotInfoById(resId, uuid, libType)
    if not plotInfo then
      return GetS(300043)
    end
    local interactID = plotInfo.InteractID
    if not interactID then
      return GetS(300043)
    end
    local monsterDef = DefMgr:getMonsterDef(interactID)
    if not monsterDef then
      return GetS(300043)
    end
    return monsterDef.Name
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetMaterialStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    local craftInfo = self:GetCraftInfoById(resId, uuid, libType)
    if not craftInfo or not craftInfo.MaterialID then
      return ""
    end
    local materialIds = craftInfo.MaterialID
    local materialCounts = craftInfo.MaterialCount
    local materialStrTab = {}
    for index = 0, 8 do
      local materialId = materialIds[index]
      local materialCount = materialCounts[index]
      local itemDef = DefMgr:getItemDef(materialId)
      if itemDef then
        local materialStr = string.format("%s%d", itemDef.Name .. "x", materialCount)
        table.insert(materialStrTab, materialStr)
      end
    end
    return table.concat(materialStrTab, ",")
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetBurnTimeStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    local furnaceInfo = self:GetFurnaceInfoById(resId, uuid, libType)
    if not furnaceInfo or furnaceInfo.Heat == nil then
      return GetS(300043)
    end
    local burnTime = furnaceInfo.Heat / 20
    if burnTime <= 0 then
      return GetS(300043)
    end
    return tostring(burnTime) .. "s"
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetLowTempProductStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    local furnaceInfo = self:GetFurnaceInfoById(resId, uuid, libType)
    if not furnaceInfo or furnaceInfo.Result == nil then
      return GetS(300043)
    end
    local itemDef = DefMgr:getItemDef(furnaceInfo.Result)
    if not itemDef then
      return GetS(300043)
    end
    return string.format("%sx%d", itemDef.Name, furnaceInfo.ResultNum)
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetMediumTempProductStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    local furnaceInfo = self:GetFurnaceInfoById(resId, uuid, libType)
    if not furnaceInfo or furnaceInfo.Result2 == nil then
      return GetS(300043)
    end
    local itemDef = DefMgr:getItemDef(furnaceInfo.Result2)
    if not itemDef then
      return GetS(300043)
    end
    return string.format("%sx%d", itemDef.Name, furnaceInfo.ResultNum2)
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetHighTempProductStr(firstClassifyID, resId, uuid, libType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or type(resId) ~= "number" then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    local furnaceInfo = self:GetFurnaceInfoById(resId, uuid, libType)
    if not furnaceInfo or furnaceInfo.Result3 == nil then
      return GetS(300043)
    end
    local itemDef = DefMgr:getItemDef(furnaceInfo.Result3)
    if not itemDef then
      return GetS(300043)
    end
    return string.format("%sx%d", itemDef.Name, furnaceInfo.ResultNum3)
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetFileSizeStr(firstClassifyID, resourceId, resourceName, resourceSize)
  if not (firstClassifyID ~= nil and type(firstClassifyID) == "number" and resourceId) or not resourceName then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    local motionData = self:GetMotionData(resourceName)
    if not motionData then
      return ""
    end
    if not motionData.DataType or not motionData.Motion then
      return ""
    end
    local motion = motionData.Motion
    if motionData.DataType == MotionDataType.SINGLE then
      for _, value in pairs(motion) do
        local motionConfig = self.ctrlDefine.MOTION_CONFIG[value.MotionType]
        if motionConfig then
          return GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(value.FileSize)
        end
      end
    elseif motionData.DataType == MotionDataType.GROUP then
      local fileSize = 0
      for _, value in pairs(motion) do
        local motionConfig = self.ctrlDefine.MOTION_CONFIG[value.MotionType]
        if motionConfig then
          fileSize = fileSize + value.FileSize
        end
      end
      return GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(fileSize)
    end
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
  end
  return GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(resourceSize)
end

function SceneEditorResourcePreviewModel:GetModeTypeStr(firstClassifyID, resName, fileType)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resName == nil then
    return ""
  end
  local libType = self:GetModelSourceType()
  if self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    local modelType = self:GetModelType(libType, resName)
    if fileType then
      modelType = fileType
    end
    if modelType == nil then
      return ""
    end
    if modelType == BLOCK_MODEL then
      return GetS(20413)
    elseif modelType > BLOCK_MODEL and modelType < ACTOR_MODEL then
      return GetS(20415)
    elseif modelType == ACTOR_MODEL then
      return GetS(20416)
    elseif modelType >= FULLY_BLOCK_MODEL and modelType < FULLY_PACKING_CUSTOM_MODEL or modelType >= IMPORT_BLOCK_MODEL and modelType <= IMPORT_MODEL_MAX then
      return GetS(20417)
    elseif modelType == FULLY_PACKING_CUSTOM_MODEL then
      return GetS(20414)
    end
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetMotionMaskStr(firstClassifyID, resId, resName)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or resId == nil or not resName then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    local motionData = self:GetMotionData(resName)
    if not motionData then
      return ""
    end
    if not motionData.DataType or not motionData.Motion then
      return ""
    end
    local motion = motionData.Motion
    if motionData.DataType == MotionDataType.SINGLE then
      for _, value in pairs(motion) do
        local motionConfig = self.ctrlDefine.MOTION_CONFIG[value.MotionType]
        if motionConfig then
          return GetS(motionConfig.nameID)
        end
      end
    elseif motionData.DataType == MotionDataType.GROUP then
      return GetS(300048)
    end
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetResourceAuthor(firstClassifyID, resourceId, resourceAuthor, resourceName, resType, resId, isOfficial)
  if not (firstClassifyID ~= nil and type(firstClassifyID) == "number" and resourceId) or not resourceName then
    return ""
  end
  if not resType or not resId then
    return ""
  end
  if isOfficial then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    local ids = string.split(resId, "_")
    if ids[1] == "s" then
      return ids[2]
    end
    local libType = self:GetModelSourceType()
    local authUin = ResourceCenterGetModelAuthUin(libType, resourceName)
    if authUin then
      return authUin
    end
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    local motionData = self:GetMotionData(resourceName)
    if motionData and motionData.AuthUin then
      return motionData.AuthUin
    end
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    local ids = string.split(resId, "_")
    if ids[1] == "s" then
      return ParseUinFromUUID(ids[2])
    elseif ids[1] then
      return ids[1]
    end
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    local ids = string.split(resId, "_")
    if ids[1] == "s" then
      return ParseUinFromUUID(ids[2])
    end
    if resType == CUSTOM_MIDI_TYPE then
      return resourceAuthor
    elseif resType == CUSTOM_SOUND_TYPE then
      return tostring(CurMainPlayer:getUin())
    end
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetPicSizeStr(firstClassifyID, resId, picSize)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or not resId then
    return ""
  end
  if picSize then
    return picSize
  end
  if self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    local picInfo = GetInst("ResourceDataManager"):readDecryptInfo(resId)
    if not (picInfo and picInfo.width) or not picInfo.height then
      return ""
    end
    return picInfo.width .. "x" .. picInfo.height
  end
  return ""
end

function SceneEditorResourcePreviewModel:GetAudioTypeStr(firstClassifyID, resType, isMapRes, resId)
  if firstClassifyID == nil or type(firstClassifyID) ~= "number" or not resType then
    return ""
  end
  if isMapRes then
    local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(resId)
    if info then
      if info:GetAssetType() == UgcAssetType.AUDIO then
        return GetS(120111)
      else
        return GetS(120112)
      end
    end
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    if resType == CUSTOM_MIDI_TYPE then
      return GetS(120112)
    elseif resType == CUSTOM_SOUND_TYPE then
      return GetS(120111)
    end
    return ""
  end
end

function SceneEditorResourcePreviewModel:GetTimeStr(firstClassifyID, resourceId, resourceName, resType)
  if not (firstClassifyID ~= nil and type(firstClassifyID) == "number" and resourceId and resourceName) or not resType then
    return ""
  end
  if self.ctrlDefine.CLASSIFY.BLOCK == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTOR == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PROPS == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLAYMODE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.UI == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.STATE == firstClassifyID then
  elseif self.ctrlDefine.CLASSIFY.PLOT == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FORMULA == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.FURNACE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PLUGIN_PACKAGE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.ACTION_MODEL == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    return ""
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    local duration = self:GetAudioDurationById(resourceId, resType)
    if not duration then
      return ""
    end
    return self:GetTimeString(duration)
  end
end

function SceneEditorResourcePreviewModel:GetTimeString(time)
  time = time or 0
  local hour, min, sec = 0, 0, 0
  if 0 < time then
    hour = math.floor(time / 3600)
  end
  time = time - hour * 3600
  if 0 < time then
    min = math.floor(time / 60)
  end
  time = time - min * 60
  if 0 < time then
    sec = time
  end
  if 0 < hour then
    return string.format("%02d:%02d:%02d", hour, min, sec)
  else
    return string.format("%02d:%02d", min, sec)
  end
end

function SceneEditorResourcePreviewModel:GetBuffInfoByID(bufId, uuid, libType)
  if not bufId or type(bufId) ~= "number" then
    return nil
  end
  if uuid == nil then
    return DefMgr:getStatusDef(bufId)
  end
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not (typeConfig and typeConfig.MAP) or not typeConfig.RES then
    return nil
  end
  local bufDef = ModEditorMgr:GetModDef("status", bufId, libType)
  if bufDef then
    return bufDef
  end
  return DefMgr:getStatusDef(bufId)
end

function SceneEditorResourcePreviewModel:GetFurnaceInfoById(furnaceId, uuid, libType)
  if not furnaceId or type(furnaceId) ~= "number" then
    return nil
  end
  if uuid == nil then
    return DefMgr:getFurnaceDef(furnaceId)
  end
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not (typeConfig and typeConfig.MAP) or not typeConfig.RES then
    return nil
  end
  return ModEditorMgr:GetModDef("furnace", furnaceId, libType)
end

function SceneEditorResourcePreviewModel:GetCraftInfoById(craftId, uuid, libType)
  if not craftId or type(craftId) ~= "number" then
    return nil
  end
  if uuid == nil then
    return DefMgr:getCraftingDef(craftId)
  end
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not (typeConfig and typeConfig.MAP) or not typeConfig.RES then
    return nil
  end
  return ModEditorMgr:GetModDef("craft", craftId, libType)
end

function SceneEditorResourcePreviewModel:GetPlotInfoById(plotId, uuid, libType)
  if not plotId or type(plotId) ~= "number" then
    return nil
  end
  if uuid == nil then
    return DefMgr:getNpcPlotDef(plotId)
  end
  local typeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not (typeConfig and typeConfig.MAP) or not typeConfig.RES then
    return nil
  end
  return ModEditorMgr:GetModDef("plot", plotId, libType)
end

function SceneEditorResourcePreviewModel:GetModelName(fileName)
  if not fileName then
    return nil
  end
  local libType = self:GetModelSourceType()
  local custoModel = CustomModelMgr:getCustomModel(libType, fileName)
  if custoModel then
    return custoModel:getModelName()
  end
  local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(libType, fileName, true)
  if fullyCustomModel then
    return fullyCustomModel:getName()
  end
  local actorModelData = CustomModelMgr:findCustomActorModelData(libType, fileName)
  if actorModelData then
    return actorModelData.modelname
  end
  local importCustomModel = ImportCustomModelMgr:findImportCustomModel(libType, fileName)
  if importCustomModel then
    return importCustomModel:getName()
  end
  return fileName
end

function SceneEditorResourcePreviewModel:GetAudioDurationById(audioId, audioType)
  if not audioId then
    return nil
  end
  if string.find(audioId, "s_") then
    local resourceInfo = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(audioId)
    if not resourceInfo or not resourceInfo:GetDuration() then
      return nil
    end
    return resourceInfo:GetDuration() / 1000
  end
  if audioType ~= CUSTOM_SOUND_TYPE and audioType ~= CUSTOM_MIDI_TYPE then
    return nil
  end
  if audioType == CUSTOM_SOUND_TYPE then
    local audioInfo = GetInst("ResourceDataManager"):GetCustomAudioItemById(audioId)
    if not audioInfo or not audioInfo.id then
      return ""
    end
    local audioPath = GetInst("ResourceDataManager"):GetCustomAudioPathById(audioInfo.id)
    if audioPath then
      if self.audioDurationCache[audioPath] == nil then
        local duration = FmodSoundSystemEX:GetSingletonPtr():getSound2DDurationByPath(audioPath)
        if duration ~= 0 then
          self.audioDurationCache[audioPath] = duration / 1000
        end
      end
      return self.audioDurationCache[audioPath]
    end
  elseif audioType == CUSTOM_MIDI_TYPE then
    if self.audioDurationCache[audioId] == nil then
      local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(audioId)
      if midiAudioInfo and midiAudioInfo.duration and midiAudioInfo.duration ~= 0 then
        self.audioDurationCache[audioId] = midiAudioInfo.duration / 1000
      end
    end
    return self.audioDurationCache[audioId]
  end
end

function SceneEditorResourcePreviewModel:GetState(firstClassifyID, resId, uuid, resType, isMapRes)
  if isMapRes then
    local resourceInfo = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(resId)
    if not resourceInfo or not resourceInfo.GetOpenStatus then
      return nil
    end
    local open_svr = resourceInfo:GetOpenStatus()
    local code, verifyStr = GetInst("ResourceDataManager"):GetServerCheckResult(open_svr)
    if not verifyStr then
      return GetS(16264)
    end
    return verifyStr
  elseif self.ctrlDefine.CLASSIFY.PICTURE == firstClassifyID then
    local customPicData = GetInst("ResourceCenterDataManager"):GetCustomPicDataByResId(resId)
    if not customPicData then
      return GetS(16264)
    end
    local code, stateStr = GetInst("ResourceDataManager"):GetServerCheckResult(customPicData.open_svr, customPicData.open_svr_msg)
    if stateStr then
      return stateStr
    else
      return GetS(16264)
    end
  elseif self.ctrlDefine.CLASSIFY.AUDIO == firstClassifyID then
    if resType == CUSTOM_MIDI_TYPE then
      local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(uuid)
      if not midiAudioInfo then
        return GetS(16264)
      end
      local code, verifyStr = GetInst("ResourceDataManager"):GetServerCheckResult(midiAudioInfo.open_svr, midiAudioInfo.open_svr_msg)
      if not verifyStr then
        return GetS(16264)
      end
      return verifyStr
    elseif resType == CUSTOM_SOUND_TYPE then
      local soundAudioInfo = GetInst("ResourceDataManager"):GetCustomAudioItemById(uuid)
      if not soundAudioInfo then
        return GetS(16264)
      end
      local code, verifyStr = GetInst("ResourceDataManager"):GetServerCheckResult(soundAudioInfo.open_svr, soundAudioInfo.open_svr_msg)
      if not verifyStr then
        return GetS(16264)
      end
      return verifyStr
    end
  end
end

function SceneEditorResourcePreviewModel:OnDestroy()
  print("SceneEditorResourcePreviewModel:OnDestroy")
  self.previewInfoTab = nil
  self.ctrlDefine = nil
end

local BackpackDataManager = Class("BackpackDataManager")
local instance

function BackpackDataManager:GetInst()
  if instance == nil then
    instance = ClassList.BackpackDataManager.instance()
  end
  return instance
end

function BackpackDataManager:Init()
  self.m_data = {}
  self.m_data.createBackpackDeveloperItem = {
    [1138] = true,
    [1142] = true,
    [1150] = true,
    [1151] = true,
    [10500] = true,
    [10501] = true
  }
  self.m_data.createBackpackDef = {}
  self.m_data.createBackpackSubTypeDef = {}
  self.m_data.createBackpackChangeItem = {}
  self.m_data.avatarPluginDef = {}
  self:LoadUserClientNewItemPro()
end

function BackpackDataManager:LoadData()
  self:LoadCreateBackpackDef()
end

function BackpackDataManager:GetData()
  return self.m_data
end

function BackpackDataManager:ClearData()
  self:Init()
end

function BackpackDataManager:LoadCreateBackpackDef()
  local createBackpackDef = {}
  local createBackpackSubTypeDef = {}
  local createBackpackChangeItem = {}
  local avatarPluginDef = {}
  local n = ItemDefCsv:getNum()
  local isSingleGame = gIsSingleGame
  local checkItemCanLoad = check_item_can_load
  for i = 1, n do
    local itemDef = ItemDefCsv:get(i - 1)
    if not (itemDef and itemDef.CreateType >= 0 and checkItemCanLoad(itemDef)) or isSingleGame and 0 < itemDef.UnlockFlag then
    else
      if createBackpackDef[itemDef.CreateType] == nil then
        createBackpackDef[itemDef.CreateType] = {}
      end
      local num = itemDef:getClassificationTypeNum()
      if 0 < num then
        for j = 0, num - 1 do
          if createBackpackSubTypeDef[itemDef.CreateType] == nil then
            createBackpackSubTypeDef[itemDef.CreateType] = {}
          end
          local t_subTypeDef = createBackpackSubTypeDef[itemDef.CreateType]
          if t_subTypeDef[itemDef:getClassificationType(j)] == nil then
            t_subTypeDef[itemDef:getClassificationType(j)] = {}
          end
          table.insert(t_subTypeDef[itemDef:getClassificationType(j)], itemDef)
        end
      end
      local isModifiedPlugin = false
      if itemDef.CreateType ~= 5 then
        local def = ModMgr:tryGetItemDef(itemDef.ID)
        if def and AccountManager:getUin() == tonumber(def.ModDescInfo.author) then
          isModifiedPlugin = true
          createBackpackChangeItem[itemDef.ID] = def
        end
      end
      if 0 < itemDef.CopyID and itemDef.CreateType == 5 then
        isModifiedPlugin = true
        if createBackpackSubTypeDef[itemDef.CreateType] == nil then
          createBackpackSubTypeDef[itemDef.CreateType] = {}
        end
        local t_subTypeDef = createBackpackSubTypeDef[itemDef.CreateType]
        if itemDef.Type == 5 then
          local def = ModMgr:tryGetMonsterDef(itemDef.InvolvedID)
          if def and 0 < def.CopyID then
            avatarPluginDef[itemDef.ID] = def
          end
        end
        if t_subTypeDef[53] == nil then
          t_subTypeDef[53] = {}
        end
        table.insert(t_subTypeDef[53], itemDef)
      end
      table.insert(createBackpackDef[itemDef.CreateType], itemDef)
      if not isModifiedPlugin then
        GetInst("ResourceLibDataManager"):AddData("BackpackDataManager", #createBackpackDef[itemDef.CreateType], itemDef, 1, 1)
      end
      if itemDef.ID and self.m_data.createBackpackDeveloperItem[itemDef.ID] then
        local createType = 5
        if createBackpackSubTypeDef[createType] == nil then
          createBackpackSubTypeDef[createType] = {}
        end
        local t_subTypeDef = createBackpackSubTypeDef[createType]
        if t_subTypeDef[51] == nil then
          t_subTypeDef[51] = {}
        end
        table.insert(t_subTypeDef[51], itemDef)
        table.insert(createBackpackDef[createType], itemDef)
      end
    end
  end
  self.m_data.createBackpackDef = createBackpackDef
  self.m_data.createBackpackSubTypeDef = createBackpackSubTypeDef
  self.m_data.createBackpackChangeItem = createBackpackChangeItem
  self.m_data.avatarPluginDef = avatarPluginDef
  self:LoadCreateBackpackResourceDef()
end

function BackpackDataManager:LoadCreateBackpackResourceDef()
  local resClass = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
  local resType = CUSTOM_MODEL_TYPE
  local resTable = {}
  for _, v in pairs(resClass) do
    local foldersNum = ResourceCenter:getResClassNum(v, resType)
    if self.m_data.createBackpackSubTypeDef[5] == nil then
      self.m_data.createBackpackSubTypeDef[5] = {}
    end
    local t_subTypeDef = self.m_data.createBackpackSubTypeDef[5]
    if t_subTypeDef[52] == nil then
      t_subTypeDef[52] = {}
    end
    for i = 1, foldersNum do
      local data = ResourceCenter:getClassInfo(v, i - 1, resType)
      if data then
        local resNum = data:getModelNum()
        for j = 1, resNum do
          local resID = data:getNetIdentifier(j - 1)
          local fileName = data:getModelName(j - 1)
          if not IsResourceInBanResList(resID) and fileName ~= "" then
            local id = 0
            id = self:GetResourceModelGridClientID(fileName, v, resType, i - 1, false)
            if v == MAP_MODEL_CLASS then
              table.insert(t_subTypeDef[52], {
                ID = id,
                resType = CUSTOM_MODEL_TYPE,
                resClass = v,
                itemName = fileName,
                folderIndex = i - 1,
                modelIndex = j - 1
              })
              table.insert(self.m_data.createBackpackDef[5], {
                ID = id,
                resType = CUSTOM_MODEL_TYPE,
                resClass = v,
                itemName = fileName,
                folderIndex = i - 1,
                modelIndex = j - 1
              })
              resTable[fileName] = true
            elseif not resTable[fileName] then
              table.insert(t_subTypeDef[52], {
                ID = id,
                resType = CUSTOM_MODEL_TYPE,
                resClass = v,
                itemName = fileName,
                folderIndex = i - 1,
                modelIndex = j - 1
              })
              table.insert(self.m_data.createBackpackDef[5], {
                ID = id,
                resType = CUSTOM_MODEL_TYPE,
                resClass = v,
                itemName = fileName,
                folderIndex = i - 1,
                modelIndex = j - 1
              })
            end
          end
        end
      end
    end
  end
end

function BackpackDataManager:GetResourceModelGridClientID(fileName, resClass, resType, folderIndex, isCopy)
  if resClass == RES_MODEL_CLASS and isCopy and fileName ~= "" and ResourceCenter:checkUploadedResLocalStatus(RES_MODEL_CLASS, fileName, resType) and not CustomModelMgr:getCustomItem(fileName) then
    ResourceCenter:moveResToClass(RES_MODEL_CLASS, MAP_MODEL_CLASS, folderIndex, 0, fileName, resType)
  end
  local customModel
  local id = -1
  local customItem = CustomModelMgr:getCustomItem(fileName)
  if customItem then
    if customItem.type >= FULLY_BLOCK_MODEL then
      if customItem.type == FULLY_ACTOR_MODEL then
        id = customItem.involvedid
      else
        id = customItem.itemid
      end
    elseif customItem.type <= IMPORT_MODEL_MAX and customItem.type >= IMPORT_BLOCK_MODEL then
      if customItem.type == IMPORT_ACTOR_MODEL then
        id = customItem.involvedid
      else
        id = customItem.itemid
      end
    elseif customItem.type == ACTOR_MODEL then
      local actorModelData = CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, fileName)
      if IsRoomClient() or actorModelData then
        id = customItem.involvedid
      end
    else
      customModel = CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, fileName)
      if IsRoomClient() then
        id = customItem.itemid
      elseif customModel and 0 < customModel:getItemID() then
        id = customItem.itemid
      end
    end
  end
  return id
end

function BackpackDataManager:GetCreateBackpackResourceDef(createType, index)
  if self.m_data.createBackpackDef[createType] and self.m_data.createBackpackDef[createType][index] then
    return self.m_data.createBackpackDef[createType][index]
  end
  return nil
end

function BackpackDataManager:LoadUserClientNewItemPro()
end

function BackpackDataManager:SaveUserClientNewItemPro()
  setkv("bp_new_item", t_ClickItemVersionTag)
end

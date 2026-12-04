local ModsLibPkgRedPoint = Class("ModsLibPkgRedPoint")
local instance

function ModsLibPkgRedPoint:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibPkgRedPoint.instance()
  end
  return instance
end

function ModsLibPkgRedPoint:Init()
  self.STYPE = {}
  self.STYPE.block = 1
  self.STYPE.monster = 2
  self.STYPE.item = 3
  self.STYPE.recipe = 4
  self.STYPE.smelt = 5
  self.STYPE.plot = 6
  self.STYPE.status = 7
  self.data = {}
  self.data.ModelRedPointList = {}
  self.data.TriggerPluginList = {}
  self.monster_ai_cfg = {
    projectile_attack = {
      id_name = "projectileid",
      sType = self.STYPE.item
    },
    hold_monster = {
      id_name = "monster_id",
      sType = self.STYPE.monster
    },
    love_block = {
      id_name = "block_id",
      sType = self.STYPE.block
    },
    beg = {
      id_name = "id",
      sType = self.STYPE.block
    },
    kick_away = {
      id_name = "monster_id",
      sType = self.STYPE.monster
    },
    make_trouble = {
      id_name = "block_id",
      sType = self.STYPE.block
    },
    target_specific_entity = {
      id_name = "atkeeid",
      sType = self.STYPE.monster
    },
    tempt = {id_name = "id", sType = 0},
    gather = {
      id_name = "block_id",
      sType = self.STYPE.block
    },
    pick = {id_name = "item_id", sType = 0},
    store_item = {id_name = "item_id", sType = 0},
    get_item = {
      id_name = "item_id",
      sType = self.STYPE.item
    },
    compose_item = {
      id_name = "craft_id",
      sType = self.STYPE.recipe
    },
    like_sleep = {
      id_name = "sleep_blockid",
      sType = self.STYPE.block
    },
    eat_food = {id_name = "food_id", sType = 0},
    hungry = {id_name = "food_id", sType = 0}
  }
end

function ModsLibPkgRedPoint:FindReliantList(originalList)
  self.data.reliantList = {}
  self.data.TriggerPluginList = {}
  self:ScanTriggerPluginList(self.data.TriggerPluginList, originalList)
  if originalList then
    self:MergeTriggerPlugin2OriginalPlugin(originalList)
    for i = 1, #originalList do
      self:FindReliantById(originalList, self.data.reliantList, originalList[i])
    end
  end
  self:MergeTriggerPlugin2OriginalPlugin(self.data.reliantList)
  return self.data.reliantList
end

function ModsLibPkgRedPoint:IsInReliantList(node)
  if self.data.reliantList and node then
    local reliantList = self.data.reliantList
    for i = 1, #reliantList do
      if node.id == reliantList[i].id and node.sType == reliantList[i].sType then
        return true
      end
    end
  end
  return false
end

function ModsLibPkgRedPoint:FindReliantById(originalList, reliantList, originalNode)
  local sType = originalNode.sType
  local id = originalNode.id
  local resultList = {}
  if sType and id then
    if sType == self.STYPE.block then
      self:FindReliantById_Block(resultList, id)
    elseif sType == self.STYPE.monster then
      self:FindReliantById_Monster(resultList, id)
    elseif sType == self.STYPE.item then
      self:FindReliantById_Item(resultList, id)
    elseif sType == self.STYPE.recipe then
      self:FindReliantById_Recipe(resultList, id)
    elseif sType == self.STYPE.smelt then
      self:FindReliantById_Smelt(resultList, id)
    elseif sType == self.STYPE.plot then
      self:FindReliantById_Plot(resultList, id)
    elseif sType == self.STYPE.status then
      self:FindReliantById_Status(resultList, id)
    end
    if resultList and 0 < #resultList then
      for i = 1, #resultList do
        local reid = resultList[i].id
        if not self:IsIdInModList(originalList, reid) and not self:IsIdInFindList(reliantList, reid) then
          local isModlib, def = self:GetDefById(resultList[i].sType, reid)
          if def then
            local modinfo = resultList[i]
            modinfo.orginID = originalNode.id
            modinfo.orginType = originalNode.sType
            table.insert(reliantList, modinfo)
            if resultList[i].isModlib then
              self:FindReliantById(originalList, reliantList, resultList[i])
            end
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:IsIdInModList(list, id, orginID)
  if list then
    for i = 1, #list do
      if list[i].id == id or list[i].orginID and orginID and list[i].orginID == orginID then
        return true
      end
    end
  end
  return false
end

function ModsLibPkgRedPoint:IsIdInFindList(list, id)
  if list then
    for i = 1, #list do
      if list[i].id == id then
        return true
      end
    end
  end
  return false
end

function ModsLibPkgRedPoint:GetDefById(sType, id)
  local def
  local inMoblib = true
  if sType == self.STYPE.block then
    def = ModEditorMgr:getBlockDefById(id)
    if not def then
      inMoblib = false
      def = BlockDefCsv:get(id, false)
    end
  elseif sType == self.STYPE.monster then
    def = ModEditorMgr:getMonsterDefById(id)
    if not def then
      inMoblib = false
      def = MonsterCsv:get(id, false)
    end
  elseif sType == self.STYPE.item then
    def = ModEditorMgr:getItemDefById(id)
    if not def then
      inMoblib = false
      def = ItemDefCsv:get(id, false)
    end
  elseif sType == self.STYPE.recipe then
    def = ModEditorMgr:getCraftingDefById(id)
    if not def then
      inMoblib = false
      def = DefMgr:getCraftingDef(id)
    end
  elseif sType == self.STYPE.smelt then
    def = ModEditorMgr:getFurnaceDefById(id)
    if not def then
      inMoblib = false
      def = DefMgr:getFurnaceDef(id)
    end
  elseif sType == self.STYPE.plot then
    def = ModEditorMgr:getNpcPlotDefById(id)
    if not def then
      inMoblib = false
      def = DefMgr:getNpcPlotDef(id)
    end
  elseif sType == self.STYPE.status then
    def = ModEditorMgr:getStatusDefById(id)
    if not def then
      inMoblib = false
      def = ModMgr:tryGetStatusDefEx(id)
    end
  end
  if inMoblib == false then
    if def and def.CopyID and def.CopyID > 0 and def.CopyID ~= 13400 then
      return inMoblib, def
    end
    return inMoblib, nil
  end
  return inMoblib, def
end

function ModsLibPkgRedPoint:FindReliantById_Block(resultList, blockId)
  local blockDef = ModEditorMgr:getBlockDefById(blockId)
  if blockDef then
    local ToolMineDrops = blockDef.ToolMineDrops
    for i = 0, MAX_TOOLMINE_DROP - 1 do
      local dropitemDef = ToolMineDrops[i]
      if dropitemDef then
        local itemId = dropitemDef.item
        if 0 < itemId then
          self:InsertBlockOrItemPlugin(resultList, itemId)
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Monster(resultList, monsterId)
  local monsterDef = ModEditorMgr:getMonsterDefById(monsterId)
  if monsterDef then
    for i = 0, MAX_MONSTER_DROPITEM - 1 do
      local dropItemId = monsterDef.DropItem[i]
      if 0 < dropItemId then
        self:InsertBlockOrItemPlugin(resultList, dropItemId)
      end
    end
    if 0 < monsterDef.BuffId then
      local modblib, def = self:GetDefById(self.STYPE.status, monsterDef.BuffId)
      if def then
        table.insert(resultList, {
          sType = self.STYPE.status,
          id = monsterDef.BuffId,
          isModlib = modblib
        })
      end
    end
    local jsonStr = ModEditorMgr:getMonsterAllAIString(monsterId)
    local aiList = JSON:decode(jsonStr)
    if aiList then
      for i = 1, #aiList do
        local ai_item = aiList[i]
        local ai_name = ai_item.name
        if self.monster_ai_cfg[ai_name] then
          local id_name = self.monster_ai_cfg[ai_name].id_name
          local _sType = self.monster_ai_cfg[ai_name].sType
          local _id = ai_item[id_name]
          if _id and 0 < _id then
            if _sType == 0 then
              self:InsertBlockOrItemPlugin(resultList, _id)
            else
              local modblib, def = self:GetDefById(_sType, _id)
              if def then
                table.insert(resultList, {
                  sType = _sType,
                  id = _id,
                  isModlib = modblib
                })
              end
            end
          end
        end
      end
    end
    local npcShopCount = ModEditorMgr:getCustomNpcShopCount()
    if 0 < npcShopCount then
      for i = 1, npcShopCount do
        local shopDef = ModEditorMgr:getNpcShopDef(i - 1)
        if shopDef and DefMgr:getNpcShopNpcInnerId(shopDef.sInnerKey, shopDef.iShopID / 100, shopDef.iShopID / 100) == monsterId then
          local goodsCount = shopDef:getSkuSize()
          for goodsIndex = 1, goodsCount do
            local goodsDef = shopDef:getNpcShopSkuDefByIdx(goodsIndex - 1)
            if goodsDef then
              local iItemID = goodsDef.iItemID
              if 0 < iItemID then
                self:InsertBlockOrItemPlugin(resultList, iItemID)
              end
              local icost1 = math.floor(goodsDef.iCostItemInfo1 / 1000)
              if 0 < icost1 then
                self:InsertBlockOrItemPlugin(resultList, icost1)
              end
              local icost2 = math.floor(goodsDef.iCostItemInfo2 / 1000)
              if 0 < icost2 then
                self:InsertBlockOrItemPlugin(resultList, icost2)
              end
            end
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Item(resultList, itemId)
  local function CanInsertID(destId)
    if destId and 0 < destId and destId ~= itemId then
      return true
    end
    return false
  end
  
  local itemDef = ModEditorMgr:getItemDefById(itemId)
  if itemDef then
    local toolDef = ModEditorMgr:getToolDefById(itemId)
    if toolDef then
      local RepairId = toolDef.RepairId
      if CanInsertID(RepairId[0]) then
        self:InsertBlockOrItemPlugin(resultList, RepairId[0])
      end
    end
    local toolDef = ModEditorMgr:getToolDefById(itemId)
    if toolDef then
      local ConsumeID = toolDef.ConsumeID
      if CanInsertID(ConsumeID) then
        local modblib, def = self:GetDefById(self.STYPE.item, ConsumeID)
        if def then
          table.insert(resultList, {
            sType = self.STYPE.item,
            id = ConsumeID,
            isModlib = modblib
          })
        end
      end
    end
    local gunDef = ModEditorMgr:getGunDefById(itemId)
    if gunDef then
      local BulletID = gunDef.BulletID
      if CanInsertID(BulletID) then
        local modblib, def = self:GetDefById(self.STYPE.item, BulletID)
        if def then
          table.insert(resultList, {
            sType = self.STYPE.item,
            id = BulletID,
            isModlib = modblib
          })
        end
      end
    end
    local packDef = ModEditorMgr:getPackGiftDefByItemID(itemId)
    if packDef then
      local iCostItemInfo = packDef.iCostItemInfo
      local infoId = math.floor(iCostItemInfo / 1000)
      if CanInsertID(infoId) then
        self:InsertBlockOrItemPlugin(resultList, infoId)
      end
      local count = packDef:getPackItemListSize()
      for i = 1, count do
        local packitemDef = packDef:getPackItemDefByIdx(i - 1)
        if packitemDef then
          local containedItemId = math.floor(packitemDef.iItemInfo / 1000)
          if CanInsertID(containedItemId) then
            self:InsertBlockOrItemPlugin(resultList, containedItemId)
          end
        end
      end
    end
    local jsonStr = ModEditorMgr:getItemAllSkillString(itemId)
    local itemskillList = JSON:decode(jsonStr)
    if itemskillList then
      for i = 1, #itemskillList do
        local feature_item_name = itemskillList[i].name
        local feature_item = itemskillList[i]
        if feature_item.Costs and feature_item.Costs[1] and feature_item.Costs[1].CostType == 2 then
          local CostTargetId = feature_item.Costs[1].CostTarget or 0
          if 0 < CostTargetId and CanInsertID(CostTargetId) then
            self:InsertBlockOrItemPlugin(resultList, CostTargetId)
          end
        end
        if feature_item_name == "feature_block" then
          if feature_item.Functions and feature_item.Functions[1] and 0 < feature_item.Functions[1].ActionType then
            local blockId = feature_item.Functions[1].BlockID or 0
            if 0 < blockId then
              local modblib, def = self:GetDefById(self.STYPE.block, blockId)
              if def then
                table.insert(resultList, {
                  sType = self.STYPE.block,
                  id = blockId,
                  isModlib = modblib
                })
              end
            end
          end
        elseif feature_item_name == "feature_buff" or feature_item_name == "feature_buff_throw" then
          if feature_item.Functions and feature_item.Functions[1] and 0 < feature_item.Functions[1].BuffID then
            local BuffID = feature_item.Functions[1].BuffID or 0
            if 0 < BuffID then
              local modblib, def = self:GetDefById(self.STYPE.status, BuffID)
              if def then
                table.insert(resultList, {
                  sType = self.STYPE.status,
                  id = BuffID,
                  isModlib = modblib
                })
              end
            end
          end
        elseif feature_item_name == "feature_attack" then
        elseif feature_item_name == "feature_call_monster" then
          if feature_item.Functions and feature_item.Functions[1] and 0 < feature_item.Functions[1].MobID then
            local MobID = feature_item.Functions[1].MobID or 0
            if 0 < MobID then
              local modblib, def = self:GetDefById(self.STYPE.monster, MobID)
              if def then
                table.insert(resultList, {
                  sType = self.STYPE.monster,
                  id = MobID,
                  isModlib = modblib
                })
              end
            end
          end
        elseif feature_item_name == "feature_throw" and feature_item.Functions and feature_item.Functions[1] and 0 < feature_item.Functions[1].ProjectileID then
          local ProjectileID = feature_item.Functions[1].ProjectileID or 0
          if 0 < ProjectileID then
            local modblib, def = self:GetDefById(self.STYPE.item, ProjectileID)
            if def then
              table.insert(resultList, {
                sType = self.STYPE.item,
                id = ProjectileID,
                isModlib = modblib
              })
            end
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Recipe(resultList, recipeId)
  local inMoblib, recipeDef = self:GetDefById(self.STYPE.recipe, recipeId)
  if recipeDef then
    if recipeDef.ResultID > 0 then
      self:InsertBlockOrItemPlugin(resultList, recipeDef.ResultID)
    end
    local MaterialIDList = recipeDef.MaterialID
    for i = 1, 9 do
      local MaterialId = MaterialIDList[i - 1]
      if 0 < MaterialId then
        self:InsertBlockOrItemPlugin(resultList, MaterialId)
      end
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Smelt(resultList, smeltId)
  local inMoblib, smeltDef = self:GetDefById(self.STYPE.smelt, smeltId)
  if smeltDef then
    if smeltDef.MaterialID > 0 then
      self:InsertBlockOrItemPlugin(resultList, smeltDef.MaterialID)
    end
    if 0 < smeltDef.Result then
      self:InsertBlockOrItemPlugin(resultList, smeltDef.Result)
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Plot(resultList, plotId)
  local inMoblib, plotDef = self:GetDefById(self.STYPE.plot, plotId)
  if plotDef then
    if plotDef.InteractID > 0 then
      local modblib, def = self:GetDefById(self.STYPE.monster, plotDef.InteractID)
      if def then
        table.insert(resultList, {
          sType = self.STYPE.monster,
          id = plotDef.InteractID,
          isModlib = modblib
        })
      end
    end
    local conditionNum = plotDef:getConditionNum()
    if 0 < conditionNum then
      local condition = plotDef:getConditionDef(0)
      if not condition or condition.Type == 1 then
      elseif condition.Type == 3 and 0 < condition.ItemID then
        local modblib, def = self:GetDefById(self.STYPE.item, condition.ItemID)
        if def then
          table.insert(resultList, {
            sType = self.STYPE.item,
            id = condition.ItemID,
            isModlib = modblib
          })
        end
      end
    end
    local taskNum = plotDef:getCreateTaskIDNum()
    for i = 1, taskNum do
      local taskId = plotDef:getCreateTaskID(i - 1)
      if 0 < taskId then
        local taskDef = ModEditorMgr:getNpcTaskDefById(taskId)
        if taskDef then
          local num = taskDef:getTaskContentDeNum()
          for j = 1, num do
            local contentDef = taskDef:getTaskContentDef(j - 1)
            if contentDef then
              if contentDef.Type == 1 then
                if 0 < contentDef.ID then
                  local modblib, def = self:GetDefById(self.STYPE.monster, contentDef.ID)
                  if def then
                    table.insert(resultList, {
                      sType = self.STYPE.monster,
                      id = contentDef.ID,
                      isModlib = modblib
                    })
                  end
                end
              elseif contentDef.Type == 2 and 0 < contentDef.ID then
                self:InsertBlockOrItemPlugin(resultList, contentDef.ID)
              end
            end
          end
          local num = taskDef:getTaskRewardDeNum()
          for j = 1, num do
            local rewardDef = taskDef:getTaskRewardDef(j - 1)
            if rewardDef and rewardDef.Type == 0 and 0 < rewardDef.ID then
              self:InsertBlockOrItemPlugin(resultList, rewardDef.ID)
            end
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:FindReliantById_Status(resultList, statusId)
end

function ModsLibPkgRedPoint:InsertBlockOrItemPlugin(resultList, _id)
  local isModlib, def = self:GetDefById(self.STYPE.block, _id)
  if def then
    table.insert(resultList, {
      sType = self.STYPE.block,
      id = _id,
      isModlib = isModlib
    })
  else
    isModlib, def = self:GetDefById(self.STYPE.item, _id)
    if nil == def then
      isModlib, def = false, ItemDefCsv:get(_id)
    end
    if def then
      if def.CopyID == 13400 then
        local monsterId = def.InvolvedID
        isModlib, def = self:GetDefById(self.STYPE.monster, monsterId)
        if def then
          table.insert(resultList, {
            sType = self.STYPE.monster,
            id = monsterId,
            isModlib = isModlib
          })
        end
      else
        table.insert(resultList, {
          sType = self.STYPE.item,
          id = _id,
          isModlib = isModlib
        })
      end
    end
  end
end

function ModsLibPkgRedPoint:FindCustomModel(sType, filename)
  if filename then
    if self:isPureNumber(filename) and string.len(filename) > 10 then
      local customModel
      customModel = ImportCustomModelMgr:findImportCustomModel(RES_MODEL_CLASS, filename)
      customModel = customModel or ImportCustomModelMgr:findImportCustomModel(MAP_MODEL_CLASS, filename)
      customModel = customModel or CustomModelMgr:findCustomActorModelData(RES_MODEL_CLASS, filename)
      customModel = customModel or CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, filename)
      customModel = customModel or FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, filename, true)
      customModel = customModel or FullyCustomModelMgr:findFullyCustomModel(MAP_MODEL_CLASS, filename, true)
      customModel = customModel or FullyCustomModelMgr:findFullyCustomModel(EQUIP_MODEL_CLASS, filename, true)
      customModel = customModel or CustomModelMgr:getCustomModel(RES_MODEL_CLASS, filename)
      customModel = customModel or CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, filename)
      if customModel then
        if customModel.isLeaveWorldDel and customModel:isLeaveWorldDel() then
          return false
        end
        return true
      else
        return false
      end
    else
      return true
    end
  end
  return true
end

function ModsLibPkgRedPoint:IsModelExist(originalList)
  for _, tab in ipairs(originalList) do
    if tab and tab.id and tab.sType then
      local sType = tab.sType
      local ismodlib, def = self:GetDefById(sType, tab.id)
      if def then
        if sType == self.STYPE.block then
          if (def.Type == "custombasic" or def.Type == "fullycustomblock" or def.Type == "importmodel") and not self:FindCustomModel(sType, def.Texture2) then
            return false
          end
        elseif sType == self.STYPE.monster then
          if (def.ModelType == MONSTER_CUSTOM_MODEL or def.ModelType == MONSTER_FULLY_CUSTOM_MODEL or def.ModelType == MONSTER_IMPORT_MODEL) and not self:FindCustomModel(sType, def.Model) then
            return false
          end
        elseif sType == self.STYPE.item then
          local equipDef = ModEditorMgr:getItemEquipDefById(tab.id)
          if equipDef then
            for i = 1, MAX_EQUIPMENTPART_COUNT do
              local partDef = equipDef.partDef[i - 1]
              if partDef and partDef.RelevantID == 0 and partDef.Model and partDef.Model ~= "" and not self:FindCustomModel(sType, partDef.Model) then
                return false
              end
            end
          end
          if (def.MeshType == CUSTOM_GEN_MESH or def.MeshType == FULLY_CUSTOM_GEN_MESH or def.MeshType == IMPORT_MODEL_GEN_MESH) and not self:FindCustomModel(sType, def.Model) then
            return false
          end
        end
      end
    end
  end
  return true
end

function ModsLibPkgRedPoint:FindAllBoughtModel(originalList)
  self.data.ModelRedPointList = {}
  if nil == originalList then
    originalList = self:OrganiseOriginalListForModel()
  end
  if originalList then
    for i = 1, #originalList do
      local originalNode = originalList[i]
      local sType = originalNode.sType
      local id = originalNode.id
      if sType and id then
        if sType == self.STYPE.block then
          self:FindBoughtModel_Block(self.data.ModelRedPointList, id)
        elseif sType == self.STYPE.monster then
          self:FindBoughtModel_Monster(self.data.ModelRedPointList, id)
        elseif sType == self.STYPE.item then
          self:FindBoughtModel_Item(self.data.ModelRedPointList, id)
        end
      end
    end
  end
  return self.data.ModelRedPointList
end

function ModsLibPkgRedPoint:CheckModelRedPoint(sType, id, tabIndex)
  if self.data.ModelRedPointList then
    if tabIndex then
      for i = 1, #self.data.ModelRedPointList do
        local node = self.data.ModelRedPointList[i]
        if sType == node.sType and id == node.id and tabIndex == node.tabIndex then
          return true
        end
      end
    elseif id then
      for i = 1, #self.data.ModelRedPointList do
        local node = self.data.ModelRedPointList[i]
        if id == node.id then
          return true, node.equipModelList
        end
      end
    elseif sType then
      for i = 1, #self.data.ModelRedPointList do
        local node = self.data.ModelRedPointList[i]
        if sType == node.sType then
          return true
        end
      end
    end
  end
  return false
end

function ModsLibPkgRedPoint:PluginModelChanged(sType, id)
  if sType and id then
    if sType == self.STYPE.block then
      self:DeleteBoughtModel(self.data.ModelRedPointList, self.STYPE.block, id)
      self:FindBoughtModel_Block(self.data.ModelRedPointList, id)
    elseif sType == self.STYPE.monster then
      self:DeleteBoughtModel(self.data.ModelRedPointList, self.STYPE.monster, id)
      self:FindBoughtModel_Monster(self.data.ModelRedPointList, id)
    elseif sType == self.STYPE.item then
      self:DeleteBoughtModel(self.data.ModelRedPointList, self.STYPE.item, id)
      self:FindBoughtModel_Item(self.data.ModelRedPointList, id)
    end
  end
end

function ModsLibPkgRedPoint:OrganiseOriginalListForModel()
  local originalList = {}
  local modsList = GetInst("ModsLibDataManager"):GetBlockList(true)
  if modsList then
    for i = 1, #modsList do
      table.insert(originalList, {
        sType = self.STYPE.block,
        id = modsList[i].ID
      })
    end
  end
  modsList = GetInst("ModsLibDataManager"):GetActorList(true)
  if modsList then
    for i = 1, #modsList do
      table.insert(originalList, {
        sType = self.STYPE.monster,
        id = modsList[i].ID
      })
    end
  end
  modsList = GetInst("ModsLibDataManager"):GetItemList(true)
  if modsList then
    for i = 1, #modsList do
      table.insert(originalList, {
        sType = self.STYPE.item,
        id = modsList[i].ID
      })
    end
  end
  return originalList
end

function ModsLibPkgRedPoint:IsModelBought(sType, filename)
  if filename then
    if self:isPureNumber(filename) and string.len(filename) > 10 then
      local customModel = FullyCustomModelMgr:findFullyCustomModel(EQUIP_MODEL_CLASS, filename, true)
      if customModel then
        print(filename .. "is official custom model")
        return false
      end
      customModel = CustomModelMgr:getCustomModel(RES_MODEL_CLASS, filename)
      customModel = customModel or CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, filename)
      if customModel then
        if CustomModelMgr:isDownloadCM(filename) then
          return true
        end
        return false
      else
        customModel = CustomModelMgr:findCustomActorModelData(RES_MODEL_CLASS, filename)
        customModel = customModel or CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, filename)
        customModel = customModel or FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, filename, true)
        customModel = customModel or FullyCustomModelMgr:findFullyCustomModel(MAP_MODEL_CLASS, filename, true)
        if customModel then
          local author_uin = customModel:getAuthUin()
          local uin = AccountManager:getUin()
          if author_uin == uin then
            return false
          else
            return true
          end
        else
          return true
        end
      end
    else
      print("\228\184\141\230\152\175\232\135\170\229\174\154\228\185\137\230\168\161\229\158\139id")
      return false
    end
  end
  return false
end

function ModsLibPkgRedPoint:isPureNumber(content)
  local lenInByte = #tostring(content)
  local i = 1
  local numberCount = 0
  while lenInByte >= i do
    local curByte = string.byte(content, i)
    if 48 <= curByte and curByte <= 57 or curByte == 45 or curByte == 95 then
      numberCount = numberCount + 1
    end
    i = i + 1
  end
  if numberCount == lenInByte then
    return true
  else
    return false
  end
end

function ModsLibPkgRedPoint:AddBoughtModel(resultList, sType, id, tabIndex, equipModelList)
  local node = {}
  node.sType = sType
  node.id = id
  node.tabIndex = tabIndex
  if equipModelList then
    node.equipModelList = equipModelList
  end
  if resultList then
    for i = 1, #resultList do
      if resultList[i].sType == sType and resultList[i].id == id then
        resultList[i] = node
        return
      end
    end
  end
  table.insert(resultList, node)
end

function ModsLibPkgRedPoint:DeleteBoughtModel(resultList, sType, id, tabIndex)
  if resultList then
    for i = 1, #resultList do
      if resultList[i].sType == sType and resultList[i].id == id then
        table.remove(resultList, i)
        break
      end
    end
  end
end

function ModsLibPkgRedPoint:FindBoughtModel_Block(resultList, blockId)
  local id = blockId
  local sType = self.STYPE.block
  local tabIndex = 1
  local isModlib, def = self:GetDefById(sType, id)
  if def and (def.Type == "custombasic" or def.Type == "fullycustomblock" or def.Type == "importmodel") and self:IsModelBought(sType, def.Texture2) then
    self:AddBoughtModel(resultList, sType, id, tabIndex)
  end
end

function ModsLibPkgRedPoint:FindBoughtModel_Monster(resultList, monsterId)
  local id = monsterId
  local sType = self.STYPE.monster
  local tabIndex = 1
  local isModlib, def = self:GetDefById(sType, id)
  if def and (def.ModelType == MONSTER_CUSTOM_MODEL or def.ModelType == MONSTER_FULLY_CUSTOM_MODEL or def.ModelType == MONSTER_IMPORT_MODEL) and self:IsModelBought(sType, def.Model) then
    self:AddBoughtModel(resultList, sType, id, tabIndex)
  end
end

function ModsLibPkgRedPoint:FindBoughtModel_Item(resultList, itemId)
  local id = itemId
  local sType = self.STYPE.item
  local tabIndex = 1
  local isModlib, def = self:GetDefById(sType, id)
  if def then
    local isEquipModelBought = false
    local equipModelList = {
      false,
      false,
      false,
      false
    }
    local equipDef = ModEditorMgr:getItemEquipDefById(itemId)
    if equipDef then
      for i = 1, MAX_EQUIPMENTPART_COUNT do
        local partDef = equipDef.partDef[i - 1]
        if partDef and partDef.RelevantID == 0 and partDef.Model and partDef.Model ~= "" and self:IsModelBought(sType, partDef.Model) then
          isEquipModelBought = true
          equipModelList[i + 1] = true
        end
      end
    end
    local isItemModelBought = false
    if (def.MeshType == CUSTOM_GEN_MESH or def.MeshType == FULLY_CUSTOM_GEN_MESH or def.MeshType == IMPORT_MODEL_GEN_MESH) and self:IsModelBought(sType, def.Model) then
      isItemModelBought = true
      equipModelList[1] = true
    end
    if isItemModelBought or isEquipModelBought then
      self:AddBoughtModel(resultList, sType, id, tabIndex, equipModelList)
    end
  end
end

function ModsLibPkgRedPoint:ScanTriggerPluginList(pluginResultList, originalList)
  if originalList and 0 < #originalList then
    local pluginClassName = {
      "block",
      "actor",
      "item",
      "craft",
      "furnace",
      "plot",
      "status"
    }
    for i = 1, #originalList do
      local modID = originalList[i].id
      local sType = originalList[i].sType
      local handleType = {}
      local name = pluginClassName[sType]
      handleType.name = name .. "local"
      handleType.require = {}
      handleType.require[name .. "id"] = modID
      handleType.scripttype = 2
      local owid
      if CurWorld and CurWorld.getOWID then
        owid = CurWorld:getOWID()
      end
      if not IsUGCEditMode() then
        local groupDataList = ScriptSupportCtrl:getScriptList(owid, handleType)
        local resultList = {}
        self:FindPluginListInTrigger(resultList, groupDataList, modID)
        local tempList = {}
        for j = 1, #resultList do
          local id = resultList[j].id
          local orginID = resultList[j].orginID
          if not self:IsIdInModList(originalList, id, orginID) and not self:IsIdInFindList(pluginResultList, id) then
            table.insert(pluginResultList, {
              sType = resultList[j].sType,
              id = resultList[j].id,
              orginID = modID,
              orginType = originalList[i].sType
            })
            if resultList[j].isModlib then
              table.insert(tempList, {
                sType = resultList[j].sType,
                id = resultList[j].id
              })
            end
          end
        end
        if tempList and 0 < #tempList then
          self:ScanTriggerPluginList(pluginResultList, tempList)
        end
      else
        self:FilterPluginInBlock(owid, handleType, originalList[i], pluginResultList, originalList)
      end
    end
  end
end

function ModsLibPkgRedPoint:FindPluginListInTrigger(resultList, groupDataList, modID)
  if groupDataList then
    for i = 1, #groupDataList do
      local group = groupDataList[i]
      for groupIndex = 1, #group do
        local triggerData = group[groupIndex]
        self:AnalyseTriggerData(resultList, triggerData.event, modID)
        self:AnalyseTriggerData(resultList, triggerData.condition, modID)
        self:AnalyseTriggerData(resultList, triggerData.action, modID)
      end
    end
  end
end

function ModsLibPkgRedPoint:AnalyseTriggerData(resultList, data, modID)
  if data then
    for i = 1, #data do
      local factor = data[i].factor
      local paramList = data[i].param
      if paramList then
        for j = 1, #paramList do
          if "table" == type(paramList[j]) then
            local tempResultList = {}
            self:ParseTriggerParam(tempResultList, paramList[j])
            for k = 1, #tempResultList do
              if tempResultList[k].sType > 0 and 0 < tempResultList[k].id then
                if tempResultList[k].sType == self.STYPE.status then
                  tempResultList[k].id = ScriptSupportFunc:Buff2Csvid(tempResultList[k].id)
                end
                local isModlib, def = self:GetDefById(tempResultList[k].sType, tempResultList[k].id)
                if def then
                  table.insert(resultList, {
                    sType = tempResultList[k].sType,
                    id = tempResultList[k].id,
                    orginID = modID,
                    isModlib = isModlib
                  })
                end
              end
            end
          else
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:ParseTriggerParam(tempResultList, paramNode)
  local typeList = {
    [self.STYPE.block] = {1025},
    [self.STYPE.monster] = {1032},
    [self.STYPE.item] = {
      1028,
      1029,
      1030,
      1055
    },
    [self.STYPE.recipe] = {},
    [self.STYPE.smelt] = {},
    [self.STYPE.plot] = {},
    [self.STYPE.status] = {1037}
  }
  if 1042 == paramNode.paramtype then
    local varId = paramNode.param
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    if SSLibVar then
      local info = SSLibVar:GetLibvar(varId)
      if info then
        local _sType = 0
        local pluginId = info.def or 0
        if info.vartype == SSClassVar.VARTYPE.BLOCKTYPE then
          _sType = self.STYPE.block
        elseif info.vartype == SSClassVar.VARTYPE.ITEMTYPE then
          _sType = self.STYPE.item
        elseif info.vartype == SSClassVar.VARTYPE.ACTORID then
          _sType = self.STYPE.monster
        end
        if 0 < _sType then
          table.insert(tempResultList, {sType = _sType, id = pluginId})
        end
      end
    end
    return
  end
  for sType = 1, #typeList do
    if typeList[sType] and 0 < #typeList[sType] then
      for j = 1, #typeList[sType] do
        if typeList[sType][j] == paramNode.paramtype then
          local pluginId = 0
          if paramNode.factor == DeveloperEnumTypeID or paramNode.factor == DeveloperObjTypeID or paramNode.factor == DeveloperTriggerTypeID or paramNode.factor == DeveloperScriptTypeID or paramNode.factor == DeveloperDevGoodsFactorID then
            print("ignore")
          elseif paramNode.factor == DeveloperVariableTypeID then
            local varId = paramNode.param
            local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
            if SSLibVar then
              local info = SSLibVar:GetLibvar(varId)
              pluginId = info and info.def or 0
            end
            if sType == self.STYPE.block or sType == self.STYPE.item then
              self:InsertBlockOrItemPlugin(tempResultList, pluginId)
            else
              table.insert(tempResultList, {sType = sType, id = pluginId})
            end
          elseif paramNode.factor == DeveloperLibraryTypeID then
            pluginId = paramNode.param.param
            if sType == self.STYPE.block or sType == self.STYPE.item then
              self:InsertBlockOrItemPlugin(tempResultList, pluginId)
            else
              table.insert(tempResultList, {sType = sType, id = pluginId})
            end
          elseif paramNode.param then
            for k = 1, #paramNode.param do
              self:ParseTriggerParam(tempResultList, paramNode.param[k])
            end
          end
        end
      end
    end
  end
end

function ModsLibPkgRedPoint:MergeTriggerPlugin2OriginalPlugin(originalList)
  if self.data.TriggerPluginList then
    for i = 1, #self.data.TriggerPluginList do
      local _sType = self.data.TriggerPluginList[i].sType
      local _id = self.data.TriggerPluginList[i].id
      local Modid = self.data.TriggerPluginList[i].orginID or 0
      local orgtype = self.data.TriggerPluginList[i].orginType or 0
      local bNeedAdd = true
      for j = 1, #originalList do
        if originalList[j].sType == _sType and originalList[j].id == _id and originalList[j].orginID == Modid then
          bNeedAdd = false
          break
        end
      end
      if _sType == 3 then
        local isModlib, def = self:GetDefById(_sType, _id)
        if def and 0 < def.InvolvedID then
          local isModlib, monsterdef = self:GetDefById(2, def.InvolvedID)
          if monsterdef then
            bNeedAdd = false
          end
        end
      end
      if bNeedAdd then
        table.insert(originalList, {
          sType = _sType,
          id = _id,
          orginID = Modid,
          orginType = orgtype
        })
      end
    end
  end
end

local GModkeyType = {
  [2] = "block",
  [3] = "actor",
  [4] = "item",
  [5] = "craft",
  [6] = "furnace",
  [7] = "plot",
  [8] = "status"
}

function ModsLibPkgRedPoint:GetIsShowRedSign(modtype, defId)
  if not modtype then
    return false
  end
  local smodtype = GModkeyType[modtype] or modtype
  if not smodtype or type(smodtype) ~= "string" then
    return false
  end
  local signInfo = GetInst("ModsLibPkgManager"):LoadPkgRedSignInfo()
  if not signInfo then
    return false
  end
  if not defId then
    for key, val in pairs(signInfo) do
      if string.find(key, smodtype) ~= nil then
        return true
      end
    end
  else
    local newkey = smodtype .. "-" .. defId
    for key, val in pairs(signInfo) do
      if key == newkey then
        return true
      end
    end
  end
  return false
end

function ModsLibPkgRedPoint:SetIsShowRedSign(curType, doshow)
  local name = curType.name or ""
  if string.find(name, "local") == nil then
    return
  end
  local modtype = string.gsub(name, "local", "")
  local defId = curType.require[modtype .. "id"]
  if not defId then
    return
  end
  if not modtype then
    return false
  end
  local smodtype = GModkeyType[modtype] or modtype
  if not smodtype then
    return false
  end
  local signInfo = GetInst("ModsLibPkgManager"):LoadPkgRedSignInfo()
  signInfo = signInfo or {}
  local newkey = smodtype .. "-" .. defId
  if not doshow then
    signInfo[newkey] = nil
  else
    signInfo[newkey] = AcceSignType_RedPoint
  end
  GetInst("ModsLibPkgManager"):SavePkgRedSignInfo(signInfo)
end

function ModsLibPkgRedPoint:GetModRedSignCheck(uuid, modtype, uitype, defId)
  if not uuid or not modtype then
    return false
  end
  local currMod
  if ModMgr.getModPkgByID then
    currMod = ModMgr:getModPkgByID(uuid)
  else
    currMod = ModMgr:getMapModByUUID(uuid)
  end
  if not currMod then
    return false
  end
  local checkRedPt = false
  if uitype == "tab" then
    checkRedPt = currMod:getShowTabsAcceSign(AcceSignType_RedPoint, modtype)
  else
    local PluginAllocate = SSMgrResource:GetPluginAllocate()
    local orginID = PluginAllocate:TransfomCurrent2Origin(uuid, modtype, defId, true)
    if not orginID then
      return false
    end
    checkRedPt = currMod:getShowCellAcceSign(AcceSignType_RedPoint, modtype, orginID)
  end
  return checkRedPt
end

function ModsLibPkgRedPoint:SetModRedSignCheck(curType, isShow)
  local packetID = curType and curType.modpacketid
  if not packetID then
    self:SetIsShowRedSign(curType, isShow)
    return
  end
  local name = curType.name
  if string.find(name, "local") == nil then
    return
  end
  local modtype = string.gsub(name, "local", "")
  local defId = curType.require[modtype .. "id"]
  if not defId then
    return
  end
  local currMod
  if ModMgr.getModPkgByID then
    currMod = ModMgr:getModPkgByID(packetID)
  else
    currMod = ModMgr:getMapModByUUID(packetID)
  end
  if not currMod then
    return
  end
  currMod:setShowCellAcceSign(AcceSignType_RedPoint, modtype, defId, isShow)
end

function ModsLibPkgRedPoint:FilterPluginInBlock(ownid, sstype, orgin, pluginResultList, originalList)
  local itype, modID
  if sstype and sstype.require then
    itype, modID = next(sstype.require)
  end
  if not modID then
    return {}
  end
  local tmcfg = {
    [self.STYPE.block] = {
      sType = self.STYPE.block,
      paramid = 1025
    },
    [self.STYPE.monster] = {
      sType = self.STYPE.monster,
      paramid = 1032
    },
    [self.STYPE.item] = {
      sType = self.STYPE.item,
      paramid = 1028
    },
    [self.STYPE.status] = {
      sType = self.STYPE.status,
      paramid = 1037
    }
  }
  local rootpath = LuaInterface:getStdioRoot() .. "data/w" .. ownid .. "/visualcode/actor/"
  local dirname = ScriptSupportSetting:typeToName(sstype)
  dirname = rootpath .. dirname
  local ajson = GetInst("VCBlockMgr"):ReadFile(dirname .. "/actor.db")
  local ainfo = GetInst("UgcFileSystem"):Json2Table(ajson)
  if ainfo and ainfo.workspaceBriefList then
    for _, space in pairs(ainfo.workspaceBriefList) do
      local wjson = GetInst("VCBlockMgr"):ReadFile(dirname .. "/workspace/" .. space.id .. "/workspace.db")
      local winfo = GetInst("UgcFileSystem"):Json2Table(wjson)
      if winfo then
        for _, v in pairs(tmcfg) do
          local ret = GetInst("Triggers2BlocksMgr"):WalkString(winfo, v.paramid, 2)
          if ret and next(ret) then
            for i = 1, #ret do
              if not self:IsIdInFindList(pluginResultList, ret[i]) and not self:IsIdInModList(originalList, ret[i], orgin.orginID) then
                local isModlib, def = self:GetDefById(v.sType, ret[i])
                if def then
                  table.insert(pluginResultList, {
                    sType = v.sType,
                    id = ret[i],
                    orginID = modID,
                    orginType = orgin.sType
                  })
                end
              end
            end
          end
        end
      end
    end
  end
end

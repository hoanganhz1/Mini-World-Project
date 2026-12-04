local ModsLibPkgModel = ClassEx("ModsLibPkgModel", ClassList.UIBaseModel)

function ModsLibPkgModel:Create(param)
  return ClassList.ModsLibPkgModel.new(param)
end

function ModsLibPkgModel:Init(param)
  self.super:Init(param)
  self.data.enterType = self.define.enterType.none
  self.data.selectTabType = 0
  self.data.tabPluginInfo = {}
  self.data.selectTabPluginInfo = {}
  self.data.handleType = self.define.handleType.none
  self.data.selectTabPluginIndexs = {}
  self.data.isManaging = false
  self.data.isTotal = false
  self.data.ownerType = 0
  self.data.state = 0
  self.data.pkgData = nil
  self.data.pkgDesc = nil
  self.data.tabPluginEnableStates = {}
  self.data.itemId2enableStates = {}
  self.data.selectPluginNum = 0
  self.data.modEditData = {}
end

function ModsLibPkgModel:Refresh()
end

function ModsLibPkgModel:GetEnterType()
  return self.data.enterType
end

function ModsLibPkgModel:SetEnterType(enterType)
  self.data.enterType = enterType
end

function ModsLibPkgModel:GetSelectTabType()
  return self.data.selectTabType
end

function ModsLibPkgModel:SetSelectTabType(selectTabType)
  self.data.selectTabType = selectTabType
end

function ModsLibPkgModel:GetHandleType()
  return self.data.handleType
end

function ModsLibPkgModel:SetHandleType(handleType)
  self.data.handleType = handleType
end

function ModsLibPkgModel:InitTabPluginInfo()
  local selectTabPluginInfo = GetInst("ModsLibPkgManager"):LoadTmpPkgPluginInfo()
  
  local function getIndex(pluginType, pluginInfo)
    local pluginInfos = self.data.tabPluginInfo[pluginType]
    for i = 1, #pluginInfos do
      local aPluginInfo = pluginInfos[i]
      if aPluginInfo and aPluginInfo.ID == pluginInfo.ID then
        return i
      end
    end
    return nil
  end
  
  if self.data.enterType ~= self.define.enterType.editAfterCreate then
    self.data.tabPluginInfo = {}
    self.data.tabPluginInfo[2] = GetInst("ModsLibDataManager"):GetBlockList(true)
    self.data.tabPluginInfo[3] = GetInst("ModsLibDataManager"):GetActorList(true)
    self.data.tabPluginInfo[4] = GetInst("ModsLibDataManager"):GetItemList(true)
    self.data.tabPluginInfo[5] = GetInst("ModsLibDataManager"):GetRepiceList(true)
    self.data.tabPluginInfo[6] = GetInst("ModsLibDataManager"):GetSmeltingList(true)
    self.data.tabPluginInfo[7] = GetInst("ModsLibDataManager"):GetPlotList(true)
    self.data.tabPluginInfo[8] = GetInst("ModsLibDataManager"):NewGetStatusList(true)
    if selectTabPluginInfo then
      self.data.selectTabPluginIndexs = {}
      local tmpSelectTabPluginInfo = {}
      for k, v in pairs(selectTabPluginInfo) do
        tmpSelectTabPluginInfo[k] = {}
        for k2, v2 in pairs(v) do
          local index = getIndex(k, v2)
          if index then
            table.insert(tmpSelectTabPluginInfo[k], v2)
            self:SetSelectTabPluginIndexs(index, k)
          end
        end
      end
      GetInst("ModsLibPkgManager"):SaveTmpPkgPluginInfo(tmpSelectTabPluginInfo)
    end
    if self.data.enterType == self.define.enterType.editBeforeCreate then
      selectTabPluginInfo = GetInst("ModsLibPkgManager"):LoadTmpPkgPluginInfo()
      self.data.tabPluginInfo = {}
      if selectTabPluginInfo then
        for k, v in pairs(selectTabPluginInfo) do
          for k2, v2 in pairs(v) do
            if not self.data.tabPluginInfo[k] then
              self.data.tabPluginInfo[k] = {}
            end
            table.insert(self.data.tabPluginInfo[k], v2)
          end
        end
      end
    end
  else
    self.data.tabPluginInfo = {}
    self.data.tabPluginInfo[2] = GetInst("ModsLibDataManager"):GetBlockList(true)
    self.data.tabPluginInfo[3] = GetInst("ModsLibDataManager"):GetActorList(true)
    self.data.tabPluginInfo[4] = GetInst("ModsLibDataManager"):GetItemList(true)
    self.data.tabPluginInfo[5] = GetInst("ModsLibDataManager"):GetRepiceList(true)
    self.data.tabPluginInfo[6] = GetInst("ModsLibDataManager"):GetSmeltingList(true)
    self.data.tabPluginInfo[7] = GetInst("ModsLibDataManager"):GetPlotList(true)
    self.data.tabPluginInfo[8] = GetInst("ModsLibDataManager"):NewGetStatusList(true)
  end
end

function ModsLibPkgModel:GetTabPluginInfo(selectTabType)
  return self.data.tabPluginInfo[selectTabType]
end

function ModsLibPkgModel:GetCompletePluginInfo(selectTabType, pluginIndex)
  local simplePluginInfo = self.data.tabPluginInfo[selectTabType][pluginIndex]
  if selectTabType == self.define.tabType.block then
    return ModEditorMgr:getBlockDefById(simplePluginInfo.ID)
  elseif selectTabType == self.define.tabType.actor then
    return ModEditorMgr:getMonsterDefById(simplePluginInfo.ID)
  elseif selectTabType == self.define.tabType.item then
    return ModEditorMgr:getItemDefById(simplePluginInfo.ID)
  elseif selectTabType == self.define.tabType.recipe then
    return ModEditorMgr:getCraftingDefById(simplePluginInfo.realID)
  elseif selectTabType == self.define.tabType.smelting then
    return ModEditorMgr:getFurnaceDefById(simplePluginInfo.realID)
  elseif selectTabType == self.define.tabType.plot then
    return ModEditorMgr:getNpcPlotDefById(simplePluginInfo.ID)
  elseif selectTabType == self.define.tabType.status then
    return ModEditorMgr:getStatusDefById(simplePluginInfo.ID)
  end
end

function ModsLibPkgModel:SetSelectTabPluginIndexs(index, tabType)
  local tabType = tabType or self.data.selectTabType
  if not self.data.selectTabPluginIndexs[tabType] then
    self.data.selectTabPluginIndexs[tabType] = {}
  end
  self.data.selectTabPluginIndexs[tabType][index] = not self.data.selectTabPluginIndexs[tabType][index]
  if self.data.selectTabPluginIndexs[tabType][index] then
    self.data.selectPluginNum = self.data.selectPluginNum + 1
    if self.data.selectPluginNum > self.define.maxSelectPlugin then
      self.data.selectPluginNum = self.define.maxSelectPlugin
      self.data.selectTabPluginIndexs[tabType][index] = false
      self.define.isOverMaxSelectNum = true
    end
  else
    self.define.isOverMaxSelectNum = false
    self.data.selectPluginNum = self.data.selectPluginNum - 1
    if self.data.selectPluginNum < 0 then
      self.data.selectPluginNum = 0
    end
  end
end

function ModsLibPkgModel:GetSelectTabPluginIndexs()
  return self.data.selectTabPluginIndexs[self.data.selectTabType]
end

function ModsLibPkgModel:GetAllSelectTabPluginIndexs()
  return self.data.selectTabPluginIndexs
end

function ModsLibPkgModel:GetSelectTabPluginInfo()
  self.data.selectTabPluginInfo = {}
  for k, v in pairs(self.data.tabPluginInfo) do
    self.data.selectTabPluginInfo[k] = {}
    if self.data.selectTabPluginIndexs[k] then
      for k2, v2 in pairs(v) do
        if self.data.selectTabPluginIndexs[k][k2] then
          table.insert(self.data.selectTabPluginInfo[k], v2)
        end
      end
    end
  end
  return self.data.selectTabPluginInfo
end

function ModsLibPkgModel:FormatInfo2RedPointParam(pluginInfo)
  local formatParam = {}
  if pluginInfo then
    for sType, List in pairs(pluginInfo) do
      if sType and List then
        for i = 1, #List do
          local node = {}
          node.sType = sType - 1
          if sType == self.define.tabType.recipe or sType == self.define.tabType.smelting then
            node.id = List[i].realID
          else
            node.id = List[i].ID
          end
          table.insert(formatParam, node)
        end
      end
    end
  end
  return formatParam
end

function ModsLibPkgModel:AddReliantList2SelectedList(relyInfos)
  if relyInfos then
    local bhasdissable = false
    for i = 1, #relyInfos do
      local tabType = relyInfos[i].sType + 1
      local id = relyInfos[i].id
      local PluginList = self.data.tabPluginInfo[tabType]
      if PluginList then
        for index = 1, #PluginList do
          if id == PluginList[index].ID then
            if not self.data.selectTabPluginIndexs[tabType] then
              self.data.selectTabPluginIndexs[tabType] = {}
            end
            if not self.define.disableSelectMod[tabType] or not self.define.disableSelectMod[tabType][index] then
              self.data.selectTabPluginIndexs[tabType][index] = false
              self:SetSelectTabPluginIndexs(index, tabType)
              break
            end
            if bhasdissable == false then
              bhasdissable = true
            end
            break
          end
        end
      end
    end
    if self.define.isOverMaxSelectNum then
      ShowGameTips(GetS(33194))
    end
    if bhasdissable then
      ShowGameTips(GetS(33225), 3)
    end
  end
end

function ModsLibPkgModel:SaveSelectTabPluginInfo(isAddFinished)
  GetInst("ModsLibPkgManager"):SaveTmpPkgPluginInfo(self.data.selectTabPluginInfo)
  GetInst("ModsLibPkgManager"):SaveTmpIsAddPluginFinished(isAddFinished)
  self:SaveSelPluginSignInfo(self.data.selectTabPluginInfo)
end

function ModsLibPkgModel:SaveSelPluginSignInfo(plugins)
  local redSigns = {}
  for keyType, arrData in pairs(self.data.selectTabPluginInfo) do
    for idx, data in pairs(arrData) do
      local realID = data.ID
      if data.sType == 4 or data.sType == 5 then
        realID = data.realID
      end
      local reqType = {
        type = self.define.keyType[keyType],
        ID = realID
      }
      local handleType = GetPluginHandleType(reqType, nil, 2)
      local triggerCompl = GetGroupsTriggerCompleted(CurWorld:getOWID(), handleType)
      if not triggerCompl then
        local mapkey = string.format("%s-%d", reqType.type, reqType.ID)
        redSigns[mapkey] = AcceSignType_RedPoint
      end
    end
  end
  GetInst("ModsLibPkgManager"):SavePkgRedSignInfo(redSigns)
end

function ModsLibPkgModel:SetIsManaging(isManaging)
  self.data.isManaging = isManaging
end

function ModsLibPkgModel:GetIsManaging()
  return self.data.isManaging
end

function ModsLibPkgModel:SetIsTotal(isTotal)
  self.data.isTotal = isTotal
  GetInst("ModsLibPkgManager"):SetIsEditPluginInMapModPkg(not self.data.isTotal)
end

function ModsLibPkgModel:GetIsTotal()
  return self.data.isTotal
end

function ModsLibPkgModel:SetOwnerType(ownerType)
  self.data.ownerType = ownerType
end

function ModsLibPkgModel:GetOwnerType()
  return self.data.ownerType
end

function ModsLibPkgModel:SetState(state)
  self.data.state = state
end

function ModsLibPkgModel:GetState()
  return self.data.state
end

function ModsLibPkgModel:SetPkgData(pkgData, pkgDesc)
  self.data.pkgData = pkgData
  self.data.pkgDesc = pkgDesc
end

function ModsLibPkgModel:GetIsReadOnly()
  local isReadOnly = true
  if self.data.enterType == self.define.enterType.sel then
    isReadOnly = true
  elseif self.data.enterType == self.define.enterType.editBeforeCreate then
    isReadOnly = false
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    if self.data.ownerType == PluginPackageType.LOCAL then
      if self.data.isTotal then
        if self.data.state == PluginPackageFlag.LOCAL then
          isReadOnly = false
        elseif self.data.state == PluginPackageFlag.UPLOADED then
          isReadOnly = false
        elseif self.data.state == PluginPackageFlag.PUBLISHED then
          isReadOnly = false
        end
      elseif self.define.isModleMap then
        isReadOnly = self.data.pkgDesc and not self.data.pkgDesc.openedit or false
        if self.data.pkgDesc and self.data.pkgDesc.authorUin == AccountManager:getUin() then
          isReadOnly = false
        end
      else
        isReadOnly = false
      end
    elseif self.data.ownerType == PluginPackageType.PURCHASE then
      if self.data.pkgDesc and self.data.pkgDesc.openedit then
        isReadOnly = false
      else
        isReadOnly = true
      end
    elseif self.data.ownerType == PluginPackageType.OFFICAL then
      isReadOnly = true
    end
  end
  return isReadOnly
end

function ModsLibPkgModel:GetPkgDesc()
  return self.data.pkgDesc
end

function ModsLibPkgModel:SetTabPluginEnableState(index, tabType, state)
  local tabType = tabType or self.data.selectTabType
  if not self.data.tabPluginEnableStates[tabType] then
    self.data.tabPluginEnableStates[tabType] = {}
  end
  self.data.tabPluginEnableStates[tabType][index] = state
end

function ModsLibPkgModel:GetTabPluginEnableStates(tabType)
  return self.data.tabPluginEnableStates
end

function ModsLibPkgModel:GetDisablePluginIds()
  local disablePluginIds = {}
  for k, v in pairs(self.data.tabPluginEnableStates) do
    for k2, v2 in pairs(v) do
      if not v2 then
        if not disablePluginIds[k] then
          disablePluginIds[k] = {}
        end
        local id = self.data.tabPluginInfo[k][k2].ID
        table.insert(disablePluginIds[k], id)
      end
    end
  end
  return disablePluginIds
end

function ModsLibPkgModel:InitEnableStates()
  if self.data.enterType == self.define.enterType.editAfterCreate then
    local pkgData = self:GetIncomingParam().pkgData
    self.data.tabPluginEnableStates = {}
    for k, v in pairs(self.data.tabPluginInfo) do
      self.data.tabPluginEnableStates[k] = {}
      for i = 1, #v do
        local strId = tostring(v[i].ID)
        if pkgData:getIsDefDiscard(k, v[i].ID, DefDisCardType_Static) then
          self.data.tabPluginEnableStates[k][i] = false
          if self.define.tabType.item == k or self.define.tabType.block == k then
            self.data.itemId2enableStates[strId] = false
          end
        elseif self.define.tabType.item == k or self.define.tabType.block == k then
          self.data.itemId2enableStates[strId] = true
        end
      end
    end
  end
end

function ModsLibPkgModel:isEnable(pItemID)
  local enabled = self.data.itemId2enableStates[tostring(pItemID)]
  if enabled == nil then
    return true
  end
  return enabled
end

function ModsLibPkgModel:GetSelectPluginNum()
  return self.data.selectPluginNum
end

function ModsLibPkgModel:SetSelectPluginNum(selectNum)
  self.data.selectPluginNum = selectNum
end

function ModsLibPkgModel:SetTabDataByType(selectTabType, pluginIndex)
  local def = self:GetCompletePluginInfo(selectTabType, pluginIndex)
  local pluginInfo = {}
  if def then
    if selectTabType == self.define.tabType.block then
      local itemDef = ModEditorMgr:getBlockItemDefById(def.ID)
      pluginInfo = {
        ID = def.ID,
        Name = itemDef and itemDef.Name or def.Name,
        CopyID = def.CopyID,
        EnglishName = def.EnglishName
      }
    elseif selectTabType == self.define.tabType.actor then
      pluginInfo = {
        ID = def.ID,
        Name = def.Name,
        CopyID = def.CopyID,
        Model = def.Model,
        ModelType = def.ModelType
      }
    elseif selectTabType == self.define.tabType.item then
      if def.Type ~= ITEM_TYPE_BLOCK then
        pluginInfo = {
          ID = def.ID,
          Name = def.Name,
          CopyID = def.CopyID
        }
      end
    elseif selectTabType == self.define.tabType.recipe then
      local itemDef = ModEditorMgr:getItemDefById(def.ResultID) or ItemDefCsv:get(def.ResultID)
      pluginInfo = {
        ID = itemDef.ID,
        Name = itemDef.Name,
        CopyID = def.CopyID,
        realID = def.ID,
        EnglishName = def.EnglishName
      }
    elseif selectTabType == self.define.tabType.smelting then
      local itemDef = ModEditorMgr:getItemDefById(def.MaterialID) or ItemDefCsv:get(def.MaterialID)
      pluginInfo = {
        ID = itemDef.ID,
        Name = itemDef.Name,
        CopyID = def.CopyID,
        realID = def.ID,
        EnglishName = def.EnglishName
      }
    elseif selectTabType == self.define.tabType.plot then
      pluginInfo = {
        Icon = def.Icon,
        Name = def.Name,
        CopyID = def.CopyID,
        ID = def.ID
      }
    elseif selectTabType == self.define.tabType.status then
      pluginInfo = {
        ID = def.ID,
        Name = def.Name,
        CopyID = def.CopyID,
        Status = def.Status,
        IconName = def.IconName or ""
      }
    end
  end
  self.data.tabPluginInfo[selectTabType][pluginIndex] = pluginInfo
  GetInst("ModsLibPkgManager"):SaveTmpPkgPluginInfo(self.data.tabPluginInfo)
end

function ModsLibPkgModel:DisReliantList2SelectedList(disInfos)
  if disInfos then
    for i = 1, #disInfos do
      local tabType = disInfos[i].orginType + 1
      local id = disInfos[i].orginID or 0
      local PluginList = self.data.tabPluginInfo[tabType]
      if PluginList then
        for index = 1, #PluginList do
          if id == PluginList[index].ID or (tabType == self.define.tabType.recipe or tabType == self.define.tabType.smelting) and id == PluginList[index].realID then
            if not self.data.selectTabPluginIndexs[tabType] then
              self.data.selectTabPluginIndexs[tabType] = {}
            end
            self.data.selectTabPluginIndexs[tabType][index] = true
            self:SetSelectTabPluginIndexs(index, tabType)
            if not self.define.disableSelectMod[tabType] then
              self.define.disableSelectMod[tabType] = {}
            end
            self.define.disableSelectMod[tabType][index] = true
            break
          end
        end
      end
    end
  end
end

function ModsLibPkgModel:resetModinfo(modlist)
  self.data.tabPluginInfo = modlist
end

function ModsLibPkgModel:IsFromMgr()
  return self:GetIncomingParam().from == "PkgMgr"
end

function ModsLibPkgModel:InitCreatPkgInfo()
  self.data.modEditData.creat = {
    nowVersion = GetClientInfo():GetClientVersion(),
    author = "",
    name = "",
    description = "",
    snapshotPath = "ui/mobile/texture0/bigtex/cjk_tydt02.png",
    openedit = true
  }
  if WorldMgr and WorldMgr.getPlayerByUin then
    local player = WorldMgr:getPlayerByUin(self.define.uin)
    if player then
      self.data.modEditData.creat.author = player:getNickname()
    end
  else
    self.data.modEditData.creat.author = ""
  end
  return self.data.modEditData.creat
end

function ModsLibPkgModel:GetModEditData()
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    return self.data.modEditData.creat
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    return self.data.modEditData.edit
  end
end

function ModsLibPkgModel:SetModEditData(pkgDesc)
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    self.data.modEditData.creat = pkgDesc
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    self.data.modEditData.edit = pkgDesc
  end
end

function ModsLibPkgModel:GetModEditData()
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    return self.data.modEditData.creat
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    return self.data.modEditData.edit
  end
end

function ModsLibPkgModel:GetModEditOpenEdit()
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    return self.data.modEditData.creat.openedit
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    return self.data.modEditData.edit.openedit
  end
end

function ModsLibPkgModel:SetModEditOpenEdit(openedit)
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    self.data.modEditData.creat.openedit = openedit
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    self.data.modEditData.edit.openedit = openedit
  end
end

function ModsLibPkgModel:GetCommentList()
  return self.data.modEditData.commentList
end

function ModsLibPkgModel:SetCommentList(commentList)
  self.data.modEditData.commentList = commentList
end

function ModsLibPkgModel:GetPicPath()
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    return self.data.modEditData.creat.snapshotPath
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    return self.data.modEditData.edit.rootDir
  end
end

function ModsLibPkgModel:SetName(text)
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    self.data.modEditData.creat.name = text
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    self.data.modEditData.edit.name = text
  end
end

function ModsLibPkgModel:SetDesc(text)
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    self.data.modEditData.creat.description = text
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    self.data.modEditData.edit.description = text
  end
end

function ModsLibPkgModel:SetPicMd5(picMd5)
  if self.data.enterType == self.define.enterType.editBeforeCreate then
    self.data.modEditData.creat.picMd5 = picMd5
  elseif self.data.enterType == self.define.enterType.editAfterCreate then
    self.data.modEditData.edit.picMd5 = picMd5
  end
end

function ModsLibPkgModel:SetSnapshotPath(snapshotPath)
  self.data.modEditData.creat.snapshotPath = snapshotPath
end

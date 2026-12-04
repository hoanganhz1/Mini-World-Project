local ModsLibModel = ClassEx("ModsLibModel", ClassList.UIBaseModel)

function ModsLibModel:Create(param)
  return ClassList.ModsLibModel.new(param)
end

function ModsLibModel:Init()
  self.data.tabIndex = 1
  self.data.enterType = 1
  self.data.selectStatus = 1
  self.data.modslibMap = {}
  self.data.selectData = {}
  self.data.modEditData = {}
  SetMyModsEditorType(self.define.modelType[self.data.tabIndex])
end

function ModsLibModel:GetTabIndex()
  return self.data.tabIndex
end

function ModsLibModel:SetTabIndex(selectIndex)
  self.data.tabIndex = selectIndex
  SetMyModsEditorType(self.define.modelType[self.data.tabIndex])
end

function ModsLibModel:SetEnterType(entertype)
  self.data.enterType = entertype
end

function ModsLibModel:GetEnterType()
  return self.data.enterType
end

function ModsLibModel:SetSelectStatus(status)
  self.data.selectStatus = status
end

function ModsLibModel:GetSelectStatus()
  return self.data.selectStatus
end

function ModsLibModel:SetModEditData(openedit, standalone)
  self.data.modEditData.openedit = openedit
  self.data.modEditData.standalone = standalone
end

function ModsLibModel:GetModEditData()
  return self.data.modEditData
end

function ModsLibModel:GetCurTabData()
  return self:GetTabDataByType(self.data.tabIndex)
end

function ModsLibModel:GetTabDataByType(tabType, force)
  if not tabType then
    return {}
  end
  local datalist = self.data.modslibMap[tabType]
  if datalist and not force then
    return datalist or {}
  end
  if tabType == self.define.tabType.block then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetBlockList(true)
  elseif tabType == self.define.tabType.actor then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetActorList()
  elseif tabType == self.define.tabType.item then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetItemList()
  elseif tabType == self.define.tabType.recipe then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetRepiceList(true)
  elseif tabType == self.define.tabType.smelting then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetSmeltingList(true)
  elseif tabType == self.define.tabType.plot then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetPlotList()
  elseif tabType == self.define.tabType.status then
    self.data.modslibMap[tabType] = GetInst("ModsLibDataManager"):GetStatusList()
  end
  return self.data.modslibMap[tabType] or {}
end

function ModsLibModel:ClearTabData()
  self.data.modslibMap = {}
end

function ModsLibModel:GetDefById(tabType, id)
  local def
  if tabType == self.define.tabType.block then
    def = BlockDefCsv:get(id, false)
  elseif tabType == self.define.tabType.actor then
    def = MonsterCsv:get(id)
  elseif tabType == self.define.tabType.item then
    def = ItemDefCsv:get(id)
  elseif tabType == self.define.tabType.recipe then
    def = DefMgr:getCraftingDef(id)
  elseif tabType == self.define.tabType.smelting then
    def = DefMgr:getFurnaceDef(id)
  elseif tabType == self.define.tabType.plot then
    def = ModEditorMgr:getNpcPlotDefById(id)
    if not def then
      def = DefMgr:getNpcPlotDef(id)
    end
  elseif tabType == self.define.tabType.status then
    def = DefMgr:getStatusDef(id)
  end
  return def
end

function ModsLibModel:GetNewModTemplateID(tabType, itemType)
  local tempoate_id = 0
  if tabType == self.define.tabType.block then
    tempoate_id = 4094
  elseif tabType == self.define.tabType.actor then
    tempoate_id = 4000
  elseif tabType == self.define.tabType.item then
  elseif tabType == self.define.tabType.recipe then
    tempoate_id = 1000
  elseif tabType == self.define.tabType.smelting then
    tempoate_id = 100
  elseif tabType == self.define.tabType.plot then
    tempoate_id = 4000
  elseif tabType == self.define.tabType.status then
    tempoate_id = 1001000
  end
  return tempoate_id
end

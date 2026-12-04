local PlayerModelSelectorModel = Class("PlayerModelSelectorModel", ClassList.UIBaseModel)

function PlayerModelSelectorModel:Create(param)
  return ClassList.PlayerModelSelectorModel.new(param)
end

function PlayerModelSelectorModel:Init()
  self.data.curTabIndex = 1
  self.data.curCellIndex = 1
  self.data.lastCellIndex = 0
  self.data.curScale = 1
  self.data.isDeleting = false
  self.data.selectList = {}
  self.data.TabList = {}
end

function PlayerModelSelectorModel:OrganizeTabList()
  self.data.TabList = {
    {
      tabName = GetS(4709),
      DefList = {}
    },
    {
      tabName = GetS(31004),
      DefList = {}
    },
    {
      tabName = GetS(3126),
      DefList = {}
    },
    {
      tabName = GetS(9246),
      DefList = {}
    },
    {
      tabName = GetS(3627),
      DefList = {}
    },
    {
      tabName = GetS(16100),
      DefList = {}
    }
  }
  local num = ModEditorMgr:getModModelDefCount()
  local def
  for i = 1, num do
    def = ModEditorMgr:getModModelDefByIndex(i - 1)
    if def and def.Type == 2 and CanShowActorModel(def) then
      local class = def.Class
      table.insert(self.data.TabList[class].DefList, def)
    end
  end
  local num = RoleSkinCsv:getNum()
  for i = 1, num do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
      table.insert(self.data.TabList[3].DefList, skinDef)
    end
  end
  local incomingParam = self:GetIncomingParam()
  if incomingParam.changemgr and incomingParam.changemgr == 1 then
    local icount = ChangeModelManager and ChangeModelManager:getAvatorCount()
    for i = 1, icount do
      local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1)
      if json ~= "" then
        local data = json2table(json)
        table.insert(self.data.TabList[4].DefList, data)
        self.data.selectList[i] = false
      end
    end
    local avatorPlugins = AvatarGetPlugins()
    if avatorPlugins then
      for i = 1, #avatorPlugins do
        print(avatorPlugins[i])
      end
    end
  else
    local avatorPlugins = AvatarGetPlugins()
    if avatorPlugins then
      for i = 1, #avatorPlugins do
        table.insert(self.data.TabList[4].DefList, avatorPlugins[i])
        self.data.selectList[i] = false
      end
    end
  end
  local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    table.insert(self.data.TabList[5].DefList, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      id = model.id
    })
  end
  _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
  for index, model in ipairs(_tab) do
    table.insert(self.data.TabList[6].DefList, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      id = model.id
    })
  end
  _tab = LoadResourceLibModel_UGC()
  for index, model in ipairs(_tab) do
    table.insert(self.data.TabList[6].DefList, {
      modeltype = model.modeltype,
      modelfilename = model.modelfilename,
      id = model.id
    })
  end
end

function PlayerModelSelectorModel:GetTabList()
  return self.data.TabList
end

function PlayerModelSelectorModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function PlayerModelSelectorModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function PlayerModelSelectorModel:SetCurCellIndex(index)
  self.data.lastCellIndex = self.data.curCellIndex
  self.data.curCellIndex = index
end

function PlayerModelSelectorModel:GetCurCellIndex()
  return self.data.curCellIndex
end

function PlayerModelSelectorModel:GetLastCellIndex()
  return self.data.lastCellIndex
end

function PlayerModelSelectorModel:SetScale(curScale)
  self.data.curScale = curScale
end

function PlayerModelSelectorModel:GetScale()
  return self.data.curScale
end

function PlayerModelSelectorModel:GetCurModelID()
  local def = self.data.TabList[self.data.curTabIndex].DefList[self.data.curCellIndex]
  local id = ""
  if def then
    if self.data.curTabIndex == 1 then
      id = def.RelevantID
      id = "mob_" .. def.RelevantID
    elseif self.data.curTabIndex == 2 then
      id = "role_" .. def.RelevantID
    elseif self.data.curTabIndex == 3 then
      id = "skin_" .. def.ID
    elseif self.data.curTabIndex == 4 then
      id = "avator_" .. def.id
    elseif self.data.curTabIndex == 5 then
      id = def.id
    elseif self.data.curTabIndex == 6 then
      id = def.id
    end
  end
  return id
end

function PlayerModelGetAvatorSkinCfg(avatorPluginsId, strLen)
  avatorPluginsId = tonumber(avatorPluginsId)
  local avatorskinCfg = {}
  local avatorPlugins = AvatarGetPlugins()
  if avatorPlugins then
    local skinList = {}
    for i = 1, #avatorPlugins do
      if avatorPluginsId == avatorPlugins[i].id then
        avatorskinCfg = avatorPlugins[i]
        break
      end
    end
    if avatorskinCfg and avatorskinCfg.skin then
      for k, v in pairs(avatorskinCfg.skin) do
        if k and v then
          table.insert(skinList, v)
        end
      end
    end
    avatorskinCfg.skin = {}
    avatorskinCfg.skin = skinList
    local strAvatorCfg = JSON:encode(avatorskinCfg)
    local cfgLen = strAvatorCfg and strAvatorCfg:len()
    if cfgLen >= strLen - 1 then
      return ""
    end
    return strAvatorCfg
  else
    return "{}"
  end
end

function PlayerModelSelectorModel:GetCurSelectedTabList()
  if self.data.incomingParam and self.data.incomingParam.tablist and self.data.incomingParam.tablist[self.data.curTabIndex] then
    return self.data.incomingParam.tablist[self.data.curTabIndex]
  end
  return {}
end

function PlayerModelSelectorModel:SetAvatorDelBtnState(isDeleting)
  self.data.isDeleting = isDeleting
  for i = 1, #self.data.selectList do
    self.data.selectList[i] = false
  end
end

function PlayerModelSelectorModel:GetAvatorDelBtnState()
  return self.data.isDeleting
end

function PlayerModelSelectorModel:SetAvatorSelectState(index, bState)
  self.data.selectList[index] = bState
end

function PlayerModelSelectorModel:GetAvatorSelectState(index)
  return self.data.selectList[index]
end

function PlayerModelSelectorModel:GetAvatorSelectList()
  return self.data.selectList
end

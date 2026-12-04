local MapRuleStartSettingModel = Class("MapRuleStartSettingModel", ClassList.UIBaseModel)

function MapRuleStartSettingModel:Create(param)
  return ClassList.MapRuleStartSettingModel.new(param)
end

function MapRuleStartSettingModel:Init()
  self.itemData = {}
  self.curId = 0
  self.itemOrder = {}
  self.orderMap = {}
  self.itemHaveUse = {}
  self.itemUnuse = {}
  self.state = self.define.state.normal
  self.itemNum = 0
  self.oldOrder = {}
  self.oldOrderMap = {}
  self.originOrder = {}
  self.originMap = {}
  self.deleteItems = {}
  self.deleteMap = {}
  self.moveState = self.define.fail
  self.hasMove = false
  self:InitItemData()
  self.startIntroduceLangDesc = nil
end

function MapRuleStartSettingModel:GetItemData()
  return self.itemData
end

function MapRuleStartSettingModel:GetStartIntroduceLangDesc()
  return self.startIntroduceLangDesc
end

function MapRuleStartSettingModel:GetItemDataViaId(id)
  return self.itemData[id] or {imageState = false, textState = false}
end

function MapRuleStartSettingModel:SetCurId(id)
  self.curId = id
  self.realIndex = self.orderMap[self.curId] ~= nil and self.orderMap[self.curId] or #self.itemOrder + 1
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  self.startIntroduceLangDesc = EditorLang:getLangByKey(wid, fwid, LangEnum.MapRuleStartIntroducePrefix .. self.realIndex)
end

function MapRuleStartSettingModel:GetCurRealId()
  return self.realIndex
end

function MapRuleStartSettingModel:CurEditId()
  return self.curId
end

function MapRuleStartSettingModel:AppendData(data)
  self.itemHaveUse[self.curId] = 1
  self.itemNum = self.itemNum + 1
  table.insert(self.itemOrder, self.curId)
  self.orderMap[self.curId] = self.itemNum
  table.remove(self.itemUnuse, 1)
  self.itemData[self.curId] = self:doSetIntroData(data, -1)
end

function MapRuleStartSettingModel:SetCurData(data)
  if self.itemHaveUse[self.curId] ~= 1 then
    return
  end
  self.itemData[self.curId] = self:doSetIntroData(data, self.curId - 1)
end

function MapRuleStartSettingModel:doSetIntroData(data, index)
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  if GameMakerMgr ~= nil then
    local page = self:GetItemPage(self.curId)
    GameMakerMgr:setMapIntro(data.imageIndex, data.imageState, data.textContent, data.textState, index == -1 and -1 or page - 1)
    local hashmd5 = SnapshotForGame:getSnapshotMd5(data.imageIndex)
    if hashmd5 ~= 0 then
      GameMakerMgr:setMapIntroMd5(page - 1, hashmd5)
    end
    return self:CloneUserData(page)
  end
end

function MapRuleStartSettingModel:GetCurData()
  if self.itemHaveUse[self.curId] ~= 1 then
    return
  end
  return self.itemData[self.curId]
end

function MapRuleStartSettingModel:CurItemIsNil()
  return self.itemHaveUse[self.curId] == 0 or self.itemHaveUse[self.curId] == nil
end

function MapRuleStartSettingModel:GetUnUseItemId()
  return self.itemUnuse[1]
end

function MapRuleStartSettingModel:GetItemNum()
  return self.itemNum
end

function MapRuleStartSettingModel:InitItemData()
  for index = 1, self.define.MaxItem do
    self.itemHaveUse[index] = 0
    self.itemUnuse[index] = index
  end
end

function MapRuleStartSettingModel:ToggleStateToMove()
  self.state = self.define.state.move
end

function MapRuleStartSettingModel:ToggleStateToDelete()
  self.state = self.define.state.delete
end

function MapRuleStartSettingModel:ToggleStateToNormal()
  self.state = self.define.state.normal
end

function MapRuleStartSettingModel:GetItemPage(id)
  return self.orderMap[id] or self.itemNum + 1
end

function MapRuleStartSettingModel:GetState()
  return self.state
end

function MapRuleStartSettingModel:GetUseItem()
  return self.itemOrder
end

function MapRuleStartSettingModel:SaveOrigin()
  self.originOrder = table.clone(self.itemOrder)
  self.originOrderMap = table.clone(self.orderMap)
end

function MapRuleStartSettingModel:BeginMove()
  self.lastOffset = 0
  self.oldOrder = table.clone(self.itemOrder)
  self.oldOrderMap = table.clone(self.orderMap)
  self.moveState = self.define.itemDown
  self.hasMove = true
end

function MapRuleStartSettingModel:GetMoveState()
  return self.moveState
end

function MapRuleStartSettingModel:SetMoveState(state)
  self.moveState = state
end

function MapRuleStartSettingModel:GetPreItemId(id)
  local pos = self.orderMap[id]
  if pos - 1 <= 0 then
    return -1
  end
  return self.itemOrder[pos - 1]
end

function MapRuleStartSettingModel:GetNextItemId(id)
  local pos = self.orderMap[id]
  if pos + 1 > self.itemNum then
    return -1
  end
  return self.itemOrder[pos + 1]
end

function MapRuleStartSettingModel:ItemTransposition(id1, id2)
  local pos1 = self.orderMap[id1]
  local pos2 = self.orderMap[id2]
  self.itemOrder[pos1] = id2
  self.itemOrder[pos2] = id1
  self.orderMap[id2] = pos1
  self.orderMap[id1] = pos2
end

function MapRuleStartSettingModel:SetLastOffset(offset)
  self.lastOffset = offset
end

function MapRuleStartSettingModel:GetLastOffset()
  return self.lastOffset
end

function MapRuleStartSettingModel:GetItemOldPage(id)
  return self.oldOrderMap[id]
end

function MapRuleStartSettingModel:GetOriginPage(id)
  return self.originOrderMap[id]
end

function MapRuleStartSettingModel:SaveOrder()
  self.oldOrder = table.clone(self.itemOrder)
  self.oldOrderMap = table.clone(self.orderMap)
end

function MapRuleStartSettingModel:Resume()
  self.itemOrder = table.clone(self.originOrder)
  self.orderMap = table.clone(self.originOrderMap)
end

function MapRuleStartSettingModel:GetItemOrder()
  return self.itemOrder
end

function MapRuleStartSettingModel:AddDeleteItem(id)
  local pos = self.orderMap[id]
  if pos == nil then
    return
  end
  table.insert(self.deleteItems, id)
end

function MapRuleStartSettingModel:DeleteCheckedItem()
  if #self.deleteItems <= 0 then
    return
  end
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  for index, id in ipairs(self.deleteItems) do
    local pos = self.orderMap[id]
    GameMakerMgr:removeMapIntro(pos - 1)
    self.itemHaveUse[id] = 0
    table.insert(self.itemUnuse, id)
    table.remove(self.itemOrder, pos)
    self.orderMap[id] = nil
    local langDesc = EditorLang:getLangByKey(wid, fwid, LangEnum.MapRuleStartIntroducePrefix .. pos)
    if langDesc then
      langDesc.val = ""
    end
    self.itemNum = self.itemNum - 1
    local data = self.itemData[id]
    if data.image then
      gFunc_deleteStdioFile(data.image)
    end
    self:RefreshMap()
    self.itemData[id] = nil
  end
  EditorLang:saveLangFile(wid)
end

function MapRuleStartSettingModel:RefreshMap()
  local cachLang = {}
  for index, value in ipairs(self.itemOrder) do
    self.orderMap[value] = index
    local data = self.itemData[value]
    self:CopyLang(data.id, index, cachLang)
    self.itemData[value] = self:CloneUserData(index)
  end
end

function MapRuleStartSettingModel:CopyLang(from, to, cachLang)
  if from == to then
    return
  end
  local wid = WorldMgr:getWorldId()
  local fwid = WorldMgr:getFromWorldID()
  local fromDesc = EditorLang:getLangByKey(wid, fwid, LangEnum.MapRuleStartIntroducePrefix .. from)
  local toDesc = EditorLang:getLangByKey(wid, fwid, LangEnum.MapRuleStartIntroducePrefix .. to)
  cachLang[to] = toDesc.val
  if cachLang[from] then
    toDesc.val = cachLang[from]
  else
    toDesc.val = fromDesc.val
  end
  fromDesc.val = ""
end

function MapRuleStartSettingModel:GetCheckDeleteItem()
  return self.deleteItems
end

function MapRuleStartSettingModel:AddDelete(id)
  table.insert(self.deleteItems, id)
  self.deleteMap[id] = #self.deleteItems
end

function MapRuleStartSettingModel:CancelDelete(id)
  local pos = self.deleteMap[id]
  table.remove(self.deleteItems, pos)
end

function MapRuleStartSettingModel:ClearDelete()
  self.deleteItems = {}
  self.deleteMap = {}
end

function MapRuleStartSettingModel:GetAllUnUseItem()
  return self.itemUnuse
end

function MapRuleStartSettingModel:UpdateToC()
  if self.hasMove == false then
    return
  end
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  local str = ""
  for index, value in ipairs(self.itemOrder) do
    if index == 1 then
      str = str .. self:GetOriginPage(value) - 1
    else
      str = str .. "-" .. self:GetOriginPage(value) - 1
    end
  end
  GameMakerMgr:resetMapIntro(str)
  for index, value in ipairs(self.itemOrder) do
    self.itemData[value] = self:CloneUserData(index)
  end
  self.hasMove = false
end

function MapRuleStartSettingModel:ResetData()
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  self.itemData = {}
  self.itemOrder = {}
  self.itemUnuse = {}
  self.itemHaveUse = {}
  self.orderMap = {}
  local size = GameMakerMgr:getMapIntroSize()
  self.itemNum = size
  for index = 1, size do
    self.itemData[index] = self:CloneUserData(index)
    self.itemOrder[index] = index
    self.orderMap[index] = index
    self.itemHaveUse[index] = 1
  end
  for index = size + 1, self.define.MaxItem do
    table.insert(self.itemUnuse, index)
    self.itemHaveUse[index] = 0
  end
end

function MapRuleStartSettingModel:CloneUserData(id)
  local data = {id = id}
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  setmetatable(data, {
    __index = function(index, key)
      local userda = GameMakerMgr:getMapIntro(id - 1)
      if userda then
        return userda[key]
      end
    end
  })
  return data
end

function MapRuleStartSettingModel:GetFitItemIndex()
  local path
  if self:CurItemIsNil() == false then
    local data = self:GetCurData() or {}
    if data.imageIndex == nil or data.imageIndex < 1 or data.imageIndex > self.define.MaxItem then
    else
      local index = data.imageIndex or 1
      return SnapshotForGame:getSnapshotPath(index), index
    end
  end
  local use = {
    false,
    false,
    false,
    false
  }
  for index = 1, self.define.MaxItem do
    local item = self.itemData[index] or {}
    if item.imageIndex ~= nil and item.imageIndex >= 1 and item.imageIndex <= self.define.MaxItem then
      use[item.imageIndex] = true
    end
  end
  for index = 1, self.define.MaxItem do
    if use[index] == false then
      path = SnapshotForGame:getSnapshotPath(index)
      return path, index
    end
  end
end

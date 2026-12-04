local HomeProducerModel = Class("HomeProducerModel", ClassList.UIBaseModel)

function HomeProducerModel:Create(param)
  return ClassList.HomeProducerModel.new(param)
end

function HomeProducerModel:Init()
end

function HomeProducerModel:Refresh()
  self.data = {}
  self.data.listData = {}
  self.data.listSortData = {}
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
  self.data.sortType = 1
  self.data.curSelectTabIndex = 1
  self.data.curSelectSubIndex = 1
  self.data.dataLockCache = {}
  self.data.producerNum = 1
  self.data.curChooseItemID = 0
  self.data.dataCacheItemLableID = {}
  self.data.curProducerNum = 0
end

function HomeProducerModel:OrganizeData(data)
  local d = {}
  for i = 1, #data do
    table.insert(d, data[i])
    if i % 5 == 0 then
      table.insert(self.data.listSortData, d)
      d = {}
    end
  end
  if 0 < #d then
    table.insert(self.data.listSortData, d)
  end
end

function HomeProducerModel:SetListData(data)
  self.data.listData = data
  self.data.listSortData = {}
  
  local function pairsByKeys(t)
    local d = {}
    for n in pairs(t) do
      d[#d + 1] = n
    end
    table.sort(d, function(a, b)
      return b < a
    end)
    local i = 0
    return function()
      i = i + 1
      return d[i], t[d[i]]
    end
  end
  
  if self.data.sortType == 1 then
    self:OrganizeData(data)
  elseif self.data.sortType == 2 then
    local infos = {}
    for k, v in pairs(data) do
      local def = DefMgr:getHomeItemDef(v.ItemID)
      if def then
        if not infos[def.Quality] then
          infos[def.Quality] = {}
        end
        table.insert(infos[def.Quality], v)
      end
    end
    for k, v in pairsByKeys(infos) do
      if 0 < #v then
        local c = GetInst("HomeLandConfig"):GetQualityName(k)
        table.insert(self.data.listSortData, "" .. c)
        self:OrganizeData(v)
      end
    end
  elseif self.data.sortType == 3 then
    local infos = {}
    for k, v in pairs(data) do
      local def = DefMgr:getHomeItemDef(v.ItemID)
      if def then
        if not infos[def.Series] then
          infos[def.Series] = {}
        end
        table.insert(infos[def.Series], v)
      end
    end
    for k, v in pairsByKeys(infos) do
      if 0 < #v then
        table.insert(self.data.listSortData, "" .. GetS(k))
        self:OrganizeData(v)
      end
    end
  end
end

function HomeProducerModel:GetModelViewData()
  return self.data.modelViewData
end

function HomeProducerModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end

function HomeProducerModel:GetBaseListData()
  return self.data.listData
end

function HomeProducerModel:GetListData()
  return self.data.listSortData
end

function HomeProducerModel:SetSortType(t)
  self.data.sortType = t
end

function HomeProducerModel:GetSortType()
  return self.data.sortType
end

function HomeProducerModel:SetSelectTabIndex(index)
  self.data.curSelectTabIndex = index
end

function HomeProducerModel:GetSelectTabIndex()
  return self.data.curSelectTabIndex
end

function HomeProducerModel:SetSelectSubIndex(index)
  self.data.curSelectSubIndex = index
end

function HomeProducerModel:GetSelectSubIndex()
  return self.data.curSelectSubIndex
end

function HomeProducerModel:SetLockDataCache(subIndex, data)
  self.data.dataLockCache[subIndex] = data or {}
end

function HomeProducerModel:GetLockDataCache(subIndex)
  return self.data.dataLockCache[subIndex] or nil
end

function HomeProducerModel:GetProducerNum()
  return self.data.producerNum
end

function HomeProducerModel:SetProducerNum(num)
  self.data.producerNum = num
end

function HomeProducerModel:GetCurItemID()
  return self.data.curChooseItemID
end

function HomeProducerModel:SetCurItemID(id)
  self.data.curChooseItemID = id
end

function HomeProducerModel:GetItemByLableID(id)
  return self.data.dataCacheItemLableID[id] or 0
end

function HomeProducerModel:SetItemByLableID(id, subIndex)
  self.data.dataCacheItemLableID[id] = subIndex
end

function HomeProducerModel:SetCurItemProducerNum(num)
  self.data.curProducerNum = num
end

function HomeProducerModel:GetCurItemProducerNum()
  return self.data.curProducerNum
end

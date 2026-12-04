local MiniWorksDetailsModel = Class("MiniWorksDetailsModel", ClassList.UIBaseModel)

function MiniWorksDetailsModel:Create(param)
  return ClassList.MiniWorksDetailsModel.new(param)
end

function MiniWorksDetailsModel:Init(param)
  self.data = {}
  self.ONCE_LOAD_NUM = 20
  self.mapTypes = {}
  self.mapOwids = {}
  self.mapData = {}
  self.configs = {}
  self.fromIndex = 1
  self.mapDescInfo = {}
end

function MiniWorksDetailsModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:FormatParam(param)
  self:RefreshMapDescInfo()
end

function MiniWorksDetailsModel:GetIncomingParam()
  return self.data.incomingParam
end

function MiniWorksDetailsModel:FormatParam(param)
  local config = param.config
  local pageIdx = 1
  for index, value in ipairs(config) do
    if value.type == 0 and value.have_second_page == 1 then
      self.configs[pageIdx] = {}
      self.configs[pageIdx].name = value.name
      self.configs[pageIdx].item_id = "Page2_" .. value.item_id
      self.configs[pageIdx].item_title_id = "Page2Title_" .. value.item_id
      self.configs[pageIdx].pageInfo = value.secondPage
      if index == param.fromeIdx then
        self.fromIndex = pageIdx
      end
      pageIdx = pageIdx + 1
    end
  end
end

function MiniWorksDetailsModel:RefreshMapDescInfo()
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    local fromOwid = worldInfo.fromowid
    if 0 <= fromOwid then
      self.mapDescInfo[fromOwid] = worldInfo
    end
  end
end

function MiniWorksDetailsModel:GetMapDescInfo(owid)
  local lowid = owid
  if owid then
    if type(owid) == "string" then
      lowid = tonumber(owid)
    end
    return self.mapDescInfo[lowid]
  else
    return nil
  end
end

function MiniWorksDetailsModel:GetOnceLoadNum()
  return self.ONCE_LOAD_NUM
end

function MiniWorksDetailsModel:GetMapConfig(pageIdx)
  return self.configs[pageIdx]
end

function MiniWorksDetailsModel:GetMapConfigs()
  return self.configs
end

function MiniWorksDetailsModel:GetFromIndex()
  return self.fromIndex
end

function MiniWorksDetailsModel:MergeMapTypes(pageIdx, types)
  if not self.mapTypes[pageIdx] then
    self.mapTypes[pageIdx] = {}
  end
  table.merge(self.mapTypes[pageIdx], types)
end

function MiniWorksDetailsModel:GetMapType(pageIdx, owid)
  if not self.mapTypes[pageIdx] then
    return nil
  end
  return self.mapTypes[pageIdx][owid] or 0
end

function MiniWorksDetailsModel:SetMapOwids(pageIdx, owids)
  self.mapOwids[pageIdx] = owids
end

function MiniWorksDetailsModel:AppendMapOwids(pageIdx, owids)
  for index, value in ipairs(owids) do
    table.insert(self.mapOwids[pageIdx], value)
  end
end

function MiniWorksDetailsModel:GetMapOwids(pageIdx)
  return self.mapOwids[pageIdx]
end

function MiniWorksDetailsModel:GetMapOwidByIdx(pageIdx, idx)
  return self.mapOwids[pageIdx][idx]
end

function MiniWorksDetailsModel:SetMapData(data)
  self.mapData = data
end

function MiniWorksDetailsModel:GetMapData(owid)
  local lowid = owid
  if owid then
    if type(owid) == "string" then
      lowid = tonumber(owid)
    end
    return self.mapData[lowid]
  else
    return nil
  end
end

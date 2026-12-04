local NewMiniWorksDetailsModel = Class("NewMiniWorksDetailsModel", ClassList.UIBaseModel)

function NewMiniWorksDetailsModel:Create(param)
  return ClassList.NewMiniWorksDetailsModel.new(param)
end

function NewMiniWorksDetailsModel:Init(param)
  self.data = {}
  self.ONCE_LOAD_NUM = 20
  self.mapTypes = {}
  self.mapOwids = {}
  self.mapData = {}
  self.configs = {}
  self.fromIndex = 1
  self.mapDescInfo = {}
end

function NewMiniWorksDetailsModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:FormatParam(param)
  self:RefreshMapDescInfo()
end

function NewMiniWorksDetailsModel:GetIncomingParam()
  return self.data.incomingParam
end

function NewMiniWorksDetailsModel:FormatParam(param)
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

function NewMiniWorksDetailsModel:RefreshMapDescInfo()
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    local fromOwid = worldInfo.fromowid
    if 0 <= fromOwid then
      self.mapDescInfo[fromOwid] = worldInfo
    end
  end
end

function NewMiniWorksDetailsModel:GetMapDescInfo(owid)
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

function NewMiniWorksDetailsModel:GetOnceLoadNum()
  return self.ONCE_LOAD_NUM
end

function NewMiniWorksDetailsModel:GetMapConfig(pageIdx)
  return self.configs[pageIdx]
end

function NewMiniWorksDetailsModel:GetMapConfigs()
  return self.configs
end

function NewMiniWorksDetailsModel:GetFromIndex()
  return self.fromIndex
end

function NewMiniWorksDetailsModel:MergeMapTypes(pageIdx, types)
  if not types then
    return
  end
  if not self.mapTypes[pageIdx] then
    self.mapTypes[pageIdx] = {}
  end
  table.merge(self.mapTypes[pageIdx], types)
end

function NewMiniWorksDetailsModel:GetMapType(pageIdx, owid)
  if not self.mapTypes[pageIdx] then
    return nil
  end
  return self.mapTypes[pageIdx][owid] or 0
end

function NewMiniWorksDetailsModel:SetMapOwids(pageIdx, owids)
  self.mapOwids[pageIdx] = owids
end

function NewMiniWorksDetailsModel:AppendMapOwids(pageIdx, owids)
  for index, value in ipairs(owids) do
    table.insert(self.mapOwids[pageIdx], value)
  end
end

function NewMiniWorksDetailsModel:GetMapOwids(pageIdx)
  return self.mapOwids[pageIdx]
end

function NewMiniWorksDetailsModel:GetMapOwidByIdx(pageIdx, idx)
  return self.mapOwids[pageIdx][idx]
end

function NewMiniWorksDetailsModel:SetMapData(data)
  self.mapData = data
end

function NewMiniWorksDetailsModel:GetMapData(owid)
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

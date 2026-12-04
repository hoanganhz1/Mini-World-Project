local MiniWorksTopicsModel = Class("MiniWorksTopicsModel", ClassList.UIBaseModel)

function MiniWorksTopicsModel:Create(param)
  return ClassList.MiniWorksTopicsModel.new(param)
end

function MiniWorksTopicsModel:Init(param)
  self.data = {}
  self.pageConfig = {}
  self.mapOwids = {}
  self.mapData = {}
  self.mapDescInfo = {}
end

function MiniWorksTopicsModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:FormatParam(param)
  self:RefreshMapDescInfo()
end

function MiniWorksTopicsModel:GetIncomingParam()
  return self.data.incomingParam
end

function MiniWorksTopicsModel:FormatParam(param)
  local config = param.config
  if config then
    if config.isOldData then
      self.pageConfig.item_id = config.item_id
    else
      self.pageConfig.item_id = "Page2_" .. param.item_id
    end
    self.pageConfig.id = config.id
    self.pageConfig.title = config.title
    self.pageConfig.txt1 = config.txt1
    self.pageConfig.pic1 = config.pic1
    self.mapOwids = config.map_list
  end
end

function MiniWorksTopicsModel:RefreshMapDescInfo()
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    local fromOwid = worldInfo.fromowid
    if 0 <= fromOwid then
      self.mapDescInfo[fromOwid] = worldInfo
    end
  end
end

function MiniWorksTopicsModel:GetPageConfig()
  return self.pageConfig
end

function MiniWorksTopicsModel:GetMapOwids()
  return self.mapOwids
end

function MiniWorksTopicsModel:SetMapOwids(owids)
  self.mapOwids = owids
end

function MiniWorksTopicsModel:GetMapOwidByIdx(idx)
  return self.mapOwids[idx]
end

function MiniWorksTopicsModel:SetMapData(data)
  self.mapData = data
end

function MiniWorksTopicsModel:GetMapDescInfo(owid)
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

function MiniWorksTopicsModel:GetMapData(owid)
  local mapId = owid
  if owid then
    if type(owid) == "string" then
      mapId = tonumber(owid)
    end
    return self.mapData[mapId]
  else
    return nil
  end
end

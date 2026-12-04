local NewMiniWorksTopicsModel = Class("NewMiniWorksTopicsModel", ClassList.UIBaseModel)

function NewMiniWorksTopicsModel:Create(param)
  return ClassList.NewMiniWorksTopicsModel.new(param)
end

function NewMiniWorksTopicsModel:Init(param)
  self.data = {}
  self.pageConfig = {}
  self.mapOwids = {}
  self.mapData = {}
  self.mapDescInfo = {}
end

function NewMiniWorksTopicsModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:FormatParam(param)
  self:RefreshMapDescInfo()
end

function NewMiniWorksTopicsModel:GetIncomingParam()
  return self.data.incomingParam
end

function NewMiniWorksTopicsModel:FormatParam(param)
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

function NewMiniWorksTopicsModel:RefreshMapDescInfo()
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    local fromOwid = worldInfo.fromowid
    if 0 <= fromOwid then
      self.mapDescInfo[fromOwid] = worldInfo
    end
  end
end

function NewMiniWorksTopicsModel:GetPageConfig()
  return self.pageConfig
end

function NewMiniWorksTopicsModel:GetMapOwids()
  return self.mapOwids
end

function NewMiniWorksTopicsModel:SetMapOwids(owids)
  self.mapOwids = owids
end

function NewMiniWorksTopicsModel:GetMapOwidByIdx(idx)
  return self.mapOwids[idx]
end

function NewMiniWorksTopicsModel:SetMapData(data)
  self.mapData = data
end

function NewMiniWorksTopicsModel:GetMapDescInfo(owid)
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

function NewMiniWorksTopicsModel:GetMapData(owid)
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

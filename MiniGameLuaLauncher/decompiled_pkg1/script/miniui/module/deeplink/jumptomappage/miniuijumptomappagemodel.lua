local MiniUIJumpToMapPageModel = Class("MiniUIJumpToMapPageModel")

function MiniUIJumpToMapPageModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIJumpToMapPageModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIJumpToMapPageModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIJumpToMapPageModel:GetMapInfoByMap(mapId, callback, callback_failed)
  if not mapId then
    print("WARN:MiniUIJumpToMapPageModel:GetMapInfoByMap mapId is nil")
    return
  end
  mapId = tonumber(mapId)
  ReqMapInfo({mapId}, function(infos)
    if infos and 0 < #infos then
      self.loadMapData = infos[1]
      callback(infos[1])
    elseif callback_failed then
      callback_failed(mapId)
    end
  end)
end

function MiniUIJumpToMapPageModel:setLoadMapData(mapInfo)
  self.loadMapData = mapInfo
end

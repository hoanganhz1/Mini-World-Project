local DeepLinkMapModel = Class("DeepLinkMapModel", ClassList.UIBaseModel)

function DeepLinkMapModel:Create(param)
  return ClassList.DeepLinkMapModel.new(param)
end

function DeepLinkMapModel:Init()
  self.loadMapData = nil
  self.recommendMapData = nil
  self.mapTypeIcon = {
    {
      idx = 1,
      picName = "icon_label_hot"
    },
    {
      idx = 2,
      picName = "icon_label_new"
    },
    {
      idx = 3,
      picName = "icon_label_parkour"
    },
    {
      idx = 4,
      picName = "icon_label_fight"
    },
    {
      idx = 5,
      picName = "icon_label_puzzle02"
    },
    {
      idx = 6,
      picName = "icon_label_puzzle01"
    },
    {
      idx = 7,
      picName = "icon_label_travel01"
    },
    {
      idx = 8,
      picName = "icon_label_travel02"
    },
    {
      idx = 9,
      picName = "icon_label_playing"
    },
    {
      idx = 10,
      picName = "icon_label_friendsplaying"
    },
    {
      idx = 11,
      picName = "icon_label_social"
    },
    {
      idx = 12,
      picName = "icon_label_circuit"
    },
    {
      idx = 13,
      picName = "icon_label_other"
    }
  }
end

function DeepLinkMapModel:GetMapInfoByMap(mapId, callback, callback_failed)
  if not mapId then
    print("WARN:DeepLinkMapModel:GetMapInfoByMap mapId is nil")
    return
  end
  ReqMapInfo({mapId}, function(infos)
    if infos and 0 < #infos then
      self.loadMapData = infos[1]
      callback(infos[1])
    elseif callback_failed then
      callback_failed(mapId)
    end
  end)
end

function DeepLinkMapModel:findMapByRecommend(mapId, callback)
  if not mapId and callback then
    callback({})
  end
  GetRecommendsInfo(true, function(maps)
    print("findMapByRecommend:maps=", maps)
    for k, v in pairs(maps) do
      if v.maps then
        for m, n in pairs(v.maps) do
          local wid = n.WID or n.wid
          if wid == mapId and callback then
            self.recommendMapData = v
            callback(n)
            return
          end
        end
      end
    end
  end)
end

function DeepLinkMapModel:GetTypeIconNameByModeIcon(id)
  if not id then
    return
  end
  if type(id) == "string" then
    id = tonumber(id)
  end
  for k, icons in pairs(self.mapTypeIcon) do
    if id == icons.idx then
      return icons.picName
    end
  end
end

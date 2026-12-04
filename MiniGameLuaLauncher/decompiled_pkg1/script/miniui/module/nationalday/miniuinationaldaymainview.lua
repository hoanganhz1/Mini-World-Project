local MiniUINationalDayMainView = Class("MiniUINationalDayMainView")

function MiniUINationalDayMainView:onLoad()
  local obj = self.rootNode:getChild("btn_close")
  self.closeBtn = obj
  self.mapBtn = {}
  self.mapPic = {}
  self.maptitle = {}
  self.moreBtn = self.rootNode:getChild("more")
  for i = 1, 3 do
    table.insert(self.mapBtn, self.rootNode:getChild("map" .. i))
    table.insert(self.mapPic, tolua.cast(self.mapBtn[i]:getChild("pic"), "miniui.GLoader"))
    table.insert(self.maptitle, self.mapBtn[i]:getChild("title"))
  end
  self.missionitemList = self.rootNode:getChildByPath("n94.n40")
  self.exchangeitemList = self.rootNode:getChildByPath("n94.n11")
  self.couponsNum = self.rootNode:getChildByPath("n94.m1_itemnum")
  self.headIcon = self.rootNode:getChild("n62")
  self.lines = {}
  for i = 1, 7 do
    local startIndex = 45
    local v = tolua.cast(self.rootNode:getChild("n" .. startIndex + i), "miniui.GLoader")
    table.insert(self.lines, v)
  end
  self.dots = {}
  for i = 1, 8 do
    local startIndex = 52
    local v = tolua.cast(self.rootNode:getChild("n" .. startIndex + i), "miniui.GLoader")
    table.insert(self.dots, v)
  end
  self.composeHead = self.rootNode:getChild("n68")
  self.couponsIcon = self.rootNode:getChildByPath("n94.n76.icon")
  self.couponsBtn = self.rootNode:getChild("n76")
  self.shopTips = self.rootNode:getChildByPath("n94.n105")
  self.missionTips = self.rootNode:getChildByPath("n94.n79")
  self.shopTips:setVisible(false)
  self.missionTips:setVisible(false)
  self.missionTab = self.rootNode:getChildByPath("n94.nationTabMission")
  self.shopTab = self.rootNode:getChildByPath("n94.nationTabShop")
  self.maskBtn = self.rootNode:getChildByPath("n94.n100")
  self.maskBtn:setVisible(false)
  self.missionRedDot = self.rootNode:getChildByPath("n94.n99")
  self.shopRedDot = self.rootNode:getChildByPath("n94.n111")
  self.activityText = self.rootNode:getChild("n103")
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.bg = self.rootNode:getChild("loader_bg")
  self.island = self.rootNode:getChild("loader_island")
  self.bg:setURL("ui/mobile/texture0/bigtex/bg_cs.png")
  self.island:setURL("ui/mobile/texture0/bigtex/bg_island_cs.png")
  self.rootNode:getChildByPath("n94.nationTabShop.title"):setText("\232\138\130\230\151\165\229\149\134\229\159\142")
end

function MiniUINationalDayMainView:refreshAllMap(maps)
  for i = 1, #maps do
    if 3 < i then
      return
    end
    local map = maps[i]
    local mapName = map.name
    local len = Utf8StringLen(map.name)
    if 9 < len then
      mapName = Utf8StringSub(map.name, 8) .. "..."
    end
    self.maptitle[i]:setText(mapName)
    local url_list = {}
    for i = 1, #mapservice.thumbnailServers do
      local server_url = mapservice.thumbnailServers[i]
      local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
      table.insert(url_list, url)
    end
    local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
    local check_md5 = map.download_thumb_md5
    DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
      self.mapPic[i]:setIcon(file_path)
    end)
  end
end

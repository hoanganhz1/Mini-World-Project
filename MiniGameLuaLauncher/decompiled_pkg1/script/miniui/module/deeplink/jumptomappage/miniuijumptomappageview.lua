local MiniUIJumpToMapPageView = Class("MiniUIJumpToMapPageView")

function MiniUIJumpToMapPageView:onLoad()
  if not self.rootNode then
    return
  end
  self.titleWord = self.rootNode:getChild("titleWord")
  self.mapInfoSmall = self.rootNode:getChild("mapInfoSmall")
  self.mapInfoBig = self.rootNode:getChild("mapInfoBig")
  self.loader_MapImage = tolua.cast(self.rootNode:getChild("mapImage"), "miniui.GLoader")
  self.ButtonOk = self.rootNode:getChild("ButtonOk")
  self.ButtonOk:setGrayed(true)
  self.ButtonOk:setTouchable(false)
  self.ButtonClose = self.rootNode:getChild("ButtonClose")
  self.ButtonClose:setVisible(false)
  self.titleWord:setText(GetS(1000018))
  local bg = self.rootNode:getChildByPath("n10")
  if bg then
    if GetClientInfo():isAndroid() then
      bg:setAlpha(0.7)
    else
      bg:setAlpha(1)
    end
  end
end

function MiniUIJumpToMapPageView:init()
end

function MiniUIJumpToMapPageView:onRemove()
  if self.cmdMgr_Download then
    self.cmdMgr_Download:stop()
  end
end

function MiniUIJumpToMapPageView:showParam()
  local incomingParam = self.owner.model:getIncomingParam()
  if incomingParam then
    local function setUIText(ui, str)
      if ui and str then
        ui:setText(tostring(str))
      end
    end
    
    setUIText(self.titleWord, incomingParam.title)
    setUIText(self.mapInfoSmall, incomingParam.map_name)
    setUIText(self.mapInfoBig, GenerateUBBStr(incomingParam.desc))
    self.ButtonClose:setVisible(incomingParam.can_close)
  end
end

function MiniUIJumpToMapPageView:ShowMap(mapInfo, params)
  self.ButtonOk:setGrayed(false)
  self.ButtonOk:setTouchable(true)
  if not mapInfo then
    self:showParam()
    return
  end
  local mapName = mapInfo.name and mapInfo.name or ""
  self.mapInfoSmall:setText(mapName)
  local worldDesc = CreateWorldDescFromMap(mapInfo)
  worldDesc = ReplaceFilterString(worldDesc and worldDesc.memo or "")
  self.mapInfoBig:setText(GenerateUBBStr(worldDesc))
  self:showParam()
  if params and params.cover_url then
    if params.coverLoaded then
      self:ShowMapCover(params.doneImgPath)
    else
      self:ShowMapCover("ui://deeplink/image/default_guide_deeplink")
    end
    return
  end
  self.loader_MapImage:setIcon("ui/snap_empty.png")
  threadpool:work(function()
    local lastTime = os.time() + 30
    repeat
      threadpool:wait(0.25)
    until self.owner.isOver or #mapservice.thumbnailServers > 0 or lastTime <= os.time()
    if #mapservice.thumbnailServers > 0 and not self.owner.isOver then
      self.cmdMgr_Download = ClassList.cmdMgr:new()
      for i = 1, #mapservice.thumbnailServers do
        local server_url = mapservice.thumbnailServers[i]
        local url = ServerUrlReplaceNode(server_url, mapInfo.download_node) .. tostring(mapInfo.download_node) .. "/" .. mapInfo.download_dir .. "/" .. mapInfo.download_thumb_md5 .. ".png"
        local cmd = ClassList.cmdMapForDownloadMapPng.new({
          node = self.loader_MapImage,
          url = url
        })
        self.cmdMgr_Download:pushCmd(cmd)
      end
      self.cmdMgr_Download:run()
    end
  end)
end

function MiniUIJumpToMapPageView:ShowMapCover(url)
  if not self.loader_MapImage then
    self.loader_MapImage = tolua.cast(self.rootNode:getChild("mapImage"), "miniui.GLoader")
  end
  self.loader_MapImage:setIcon(url)
end

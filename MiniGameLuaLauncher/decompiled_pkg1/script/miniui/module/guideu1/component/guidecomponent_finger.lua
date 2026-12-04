local GuideComponent_Finger = Class("GuideComponent_Finger")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Finger", ...)
end

function GuideComponent_Finger:InitComponent(container, componentNode, content)
  self.isClose = false
  self.component = nil
  if not componentNode then
    _DebugGuideLog("componentNode\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = container:GetRoot()
  self.component:setWidth(121)
  self.component:setHeight(121)
  self.component:setClickPass(true)
  self.component:setTouchable(false)
  self:ResetLocation()
end

function GuideComponent_Finger:ResetLocation(nodeInfo)
  local function ResetComponent(nodeInfo)
    if not (not self.isClose and self.rootNode) or not self.component then
      return
    end
    local rect = getNodeRect(nodeInfo)
    local clientWidth, clientHeight = GetClientInfo():getClientWindowSize(0, 0)
    local size = self.rootNode:getSize()
    local width = rect:getWidth()
    local height = rect:getHeight()
    local edge = 0
    local wpos = {
      x = rect.getLeft() + width * nodeInfo.dir.x + edge,
      y = rect.getTop() + height * nodeInfo.dir.y
    }
    local lpos = self.rootNode:globalToLocal(wpos)
    lpos.y = lpos.y / clientHeight * size.height
    lpos.x = lpos.x / clientWidth * size.width
    self.component:setPosition(lpos.x, lpos.y)
    if GUIDE_OPEN_COMPONENT_LOG then
      _DebugGuideLog("\231\187\132\228\187\182\228\189\141\231\189\174-\230\137\139\230\140\135 wpos.x=", wpos.x, ",wpos.y=", wpos.y, ",width=", width, ",height=", height)
    end
  end
  
  local nodeInfo = self:GuideRefNodeInfo(self.content.rect)
  if nodeInfo.node then
    self.component:setVisible(false)
    local rect = getNodeRect(nodeInfo)
    threadpool:work(function()
      threadpool:wait(0)
      if not self.isClose then
        self.component:setVisible(true)
        ResetComponent(nodeInfo)
      end
    end)
    self.targetNode = nodeInfo.node
    if nodeInfo.isFGUI and not nodeInfo.isRealtime then
      ResetComponent(nodeInfo)
      self.listenerList = {}
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.targetNode, UIEventType_SizeChange, function(obj, context)
        ResetComponent(nodeInfo)
      end)
      table.insert(self.listenerList, {
        key = key,
        obj = self.targetNode
      })
      local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.targetNode, UIEventType_PositionChange, function(obj, context)
        ResetComponent(nodeInfo)
      end)
      table.insert(self.listenerList, {
        key = key2,
        obj = self.targetNode
      })
    else
      threadpool:work(function()
        while not self.isClose do
          ResetComponent(nodeInfo)
          threadpool:wait(2)
        end
      end)
    end
  end
end

function GuideComponent_Finger:GuideRefNodeInfo(rect)
  local node
  local dir = {x = 0, y = 0}
  local subNodeList
  local sceneId, guideId = self.stepData.SceneId, self.stepData.GuideId
  local isFGUI = false
  if sceneId == EGuideScene.Single or sceneId == EGuideScene.SingleCreateWorld then
    if guideId == EGuideId.Archive_Focus_CreateMap then
      node = getglobal("lobbyMapArchiveListArchiveFrameCreateMapEnterBtn")
      dir.x = 0.792
      dir.y = 0
    elseif guideId == EGuideId.Archive_Focus_MyMap_Exit_V2 then
    elseif guideId == EGuideId.Archive_Focus_CreateMap_Exit_V2 then
    elseif guideId == EGuideId.Archive_Focus_CreateMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.882
      dir.y = 0
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_DownloadMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0
      dir.y = 0
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateType_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.8
      dir.y = 0.865
      isFGUI = false
    elseif guideId == EGuideId.Archive_Focus_StartGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.791
      dir.y = 0
      isFGUI = false
    end
  elseif sceneId == EGuideScene.Lobby then
    if guideId == EGuideId.Lobby_Focus_Archive then
      node = getglobal("MiniLobbyFrameCenterLocalMap")
      dir.x = 0.63
      dir.y = 0.83
      subNodeList = {}
    elseif guideId == EGuideId.Lobby_Focus_Multi then
      node = getglobal("MiniLobbyFrameCenterMultiplayer")
      dir.x = 0.63
      dir.y = 0.83
    elseif guideId == EGuideId.Lobby_Focus_Archive_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.Survival)
      isFGUI = true
      dir.x = 0.696
      dir.y = 0.6719999999999999
    elseif guideId == EGuideId.Lobby_Focus_Multi_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MultiPlayer)
      isFGUI = true
      dir.x = 0.625
      dir.y = 0.621
    elseif guideId == EGuideId.Lobby_Focus_Moregame_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MoreGame)
      dir.x = 0.72
      dir.y = 0.553
      isFGUI = true
    end
  elseif sceneId == EGuideScene.MultiLobby then
    if guideId == EGuideId.Multi_ForceFocus_QuickJoin or guideId == EGuideId.Multi_Focus_QuickJoin then
      node = getglobal("RoomFrameBottomFastEnterBtn")
      dir.x = 0.6799999999999999
      dir.y = -0.18
    elseif guideId == EGuideId.Multi_Focus_MapCard then
      node = GetTopLeftMapCardCell()
      dir.x = 0.8719
      dir.y = 0.5660000000000001
    elseif guideId == EGuideId.Multi_Focus_MapCard_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.9364999999999999
        dir.y = 0.7398
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_SmallGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.8791999999999999
        dir.y = 0.7398
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_CreateRoom_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.845
        dir.y = 0.604
        isFGUI = true
      end
    elseif guideId == EGuideId.Multi_Focus_Recent_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.687
        dir.y = 0
        isFGUI = true
      end
    end
  end
  if not node then
    _DebugGuideLog("\232\142\183\229\143\150\229\143\130\232\128\131\232\138\130\231\130\185 node is invalid guideId=", guideId)
  end
  if rect then
    dir.x = rect.x or dir.x
    dir.y = rect.y or dir.y
    dir.w = rect.w or dir.w
    dir.h = rect.h or dir.h
  end
  return {
    node = node,
    dir = dir,
    subNodeList = subNodeList,
    isFGUI = isFGUI,
    isRealtime = isRealtime
  }
end

function GuideComponent_Finger:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end

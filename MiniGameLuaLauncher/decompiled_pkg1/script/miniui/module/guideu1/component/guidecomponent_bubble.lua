local GuideComponent_Bubble = Class("GuideComponent_Bubble")

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Bubble", ...)
end

function GuideComponent_Bubble:InitComponent(container, componentNode, content)
  self.isClose = false
  self.component = nil
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = container:GetRoot()
  local title_content = self.component:getChild("title_content")
  local text = "\230\178\161\230\156\137\233\133\141\231\189\174\230\150\135\230\161\136"
  local textId = self.content.textId
  if textId then
    _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\172ID=", textId)
    text = GetS(textId)
  else
    local textStr = self.stepData.param.text
    textId = self.stepData.param.textId
    if textId then
      _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\172ID2=", textId)
      text = GetS(textId)
    elseif textStr then
      text = textStr
    end
  end
  if not text or text == "" then
    _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\172\233\133\141\231\189\174\230\156\170\231\169\186")
    text = "invalid bubble config"
  end
  _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\1721=", text)
  title_content:setText(text)
  if self.content.fadeoutStatus == 1 then
    local animation = self.component:getTransition("t0")
    GetInst("MiniUIComponents"):run(animation, "Transition.play", handler(self, self.OnShowAnimationCallBack))
  end
  self:ResetLocation()
end

function GuideComponent_Bubble:ResetLocation()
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
      x = rect:getLeft() + width * nodeInfo.dir.x + edge,
      y = rect.getTop() + height * nodeInfo.dir.y
    }
    if GUIDE_OPEN_COMPONENT_LOG then
      _DebugGuideLog("\231\187\132\228\187\182\228\189\141\231\189\174-\230\176\148\230\179\161 wpos.x=", wpos.x, ",wpos.y=", wpos.y, ",width=", width, ",height=", height)
    end
    local lpos = self.rootNode:globalToLocal(wpos)
    lpos.y = lpos.y / clientHeight * size.height
    lpos.x = lpos.x / clientWidth * size.width
    self.component:setPosition(lpos.x, lpos.y)
  end
  
  local nodeInfo = self:GuideRefNodeInfo(self.content.rect)
  if nodeInfo.arrowDir then
    local control = self.component:getController("arrow_dir")
    if control then
      local title
      if nodeInfo.arrowDir == 1 then
        control:setSelectedIndex(1)
      end
    end
  end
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
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_SizeChange, function(obj, context)
        ResetComponent(nodeInfo)
      end)
      table.insert(self.listenerList, {
        key = key,
        obj = self.targetNode
      })
      local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_PositionChange, function(obj, context)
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

function GuideComponent_Bubble:GuideRefNodeInfo(rect)
  local node
  local dir = {x = 0, y = 0}
  local arrowDir = 0
  local sceneId, guideId = self.stepData.SceneId, self.stepData.GuideId
  local isFGUI = false
  local isRealtime = false
  _DebugGuideLog("[GuideRefNodeInfo]sceneId=", sceneId, ",guideId=", guideId)
  if sceneId == EGuideScene.Single or sceneId == EGuideScene.SingleCreateWorld then
    if guideId == EGuideId.Archive_Bubble_MyMap then
      node = getglobal("lobbyMapArchiveListArchiveFrame")
      dir.x = -0.5188
      dir.y = 0.175
    elseif guideId == EGuideId.Archive_Bubble_CreateMap then
      node = getglobal("lobbyMapArchiveListArchiveFrameCreateMapEnterBtn")
      dir.x = 0.1
      dir.y = -1.377
      local title_content = self.component:getChild("title_content")
      local height = math.floor(title_content:getSize().height / 25)
      dir.y = dir.y - (height - 1) * 25 / 85
      arrowDir = 1
    elseif guideId == EGuideId.Archive_Bubble_Close then
      node = getglobal("lobbyMapArchiveListArchiveFrameCloseBtn")
      dir.x = -11.2
      dir.y = -0.75
    elseif guideId == EGuideId.Archive_Focus_MyMap_Exit_V2 or guideId == EGuideId.Archive_Focus_MyMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 1.42
      dir.y = 0.136
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateMap_Exit_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.316
      dir.y = -3.7
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.316
      dir.y = -3.7
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_DownloadMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 1.42
      dir.y = 0.136
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateType_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 1.5
      dir.y = 0.404
      isFGUI = false
    elseif guideId == EGuideId.Archive_Focus_StartGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.1813
      dir.y = -3.016
      isFGUI = false
    end
  elseif sceneId == EGuideScene.Lobby then
    if guideId == EGuideId.Lobby_Focus_Archive or guideId == EGuideId.Lobby_Bubble_Archive then
      node = getglobal("MiniLobbyFrameCenterLocalMap")
      dir.x = 0.81
      dir.y = 0.15
    elseif guideId == EGuideId.Lobby_Focus_Multi or guideId == EGuideId.Lobby_Bubble_Multi then
      node = getglobal("MiniLobbyFrameCenterMultiplayer")
      dir.x = 0.81
      dir.y = 0.15
    elseif guideId == EGuideId.Lobby_Focus_Archive_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.Survival)
      dir.x = -1.28
      dir.y = 0.12
      isFGUI = true
    elseif guideId == EGuideId.Lobby_Focus_Multi_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MultiPlayer)
      local lobbyType = MainLobbyMgr:GetLobbyType()
      if lobbyType == G_V2LobbyConstants.LobbyType.LobbyV3 then
        dir.x = -1
        dir.y = 0
      else
        dir.x = -1.4
        dir.y = 0
      end
      isFGUI = true
    elseif guideId == EGuideId.Lobby_Focus_Moregame_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MoreGame)
      dir.x = -1.4
      dir.y = 0
      isFGUI = true
    end
  elseif sceneId == EGuideScene.MultiLobby then
    if guideId == EGuideId.Multi_Focus_MapCard_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 1.292
        dir.y = 0
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_SmallGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 1.292
        dir.y = 0
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_CreateRoom_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = -1.899
        dir.y = 1.071
        isFGUI = true
      end
    elseif guideId == EGuideId.Multi_Focus_Recent_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 1.95
        dir.y = -3.365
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
    arrowDir = arrowDir,
    isFGUI = isFGUI,
    isRealtime = isRealtime
  }
end

function GuideComponent_Bubble:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_Bubble:OnShowAnimationCallBack()
  if self.isClose then
    return
  end
  _DebugGuideLog("\230\176\148\230\179\161\231\187\132\228\187\182\229\138\168\231\148\187\229\155\158\232\176\131")
  if (not self.content.autoFinish or self.content.autoFinish == 1) and self.owner then
    self.owner:Finish()
  end
  if self.content.finishEvt then
    _DebugGuideLog("\230\176\148\230\179\161\229\188\149\229\175\188\230\137\167\232\161\140\229\155\158\232\176\131\230\150\185\230\179\149")
    pcall(function()
      local f = loadstring(self.content.finishEvt)
      f()
    end)
  end
end

function GuideComponent_Bubble:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end

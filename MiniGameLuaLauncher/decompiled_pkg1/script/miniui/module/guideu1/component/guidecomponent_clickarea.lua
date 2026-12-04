local GuideComponent_ClickArea = Class("GuideComponent_ClickArea")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_ClickArea", ...)
end

function GuideComponent_ClickArea:IsAllowClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 1 then
    return false
  end
  self.clickTime = current
  return true
end

function GuideComponent_ClickArea:InitComponent(container, componentNode, content)
  self.clickTime = nil
  if not componentNode then
    _DebugGuideLog("rootNode\228\184\186\231\169\186")
    return
  end
  _DebugGuideLog("InitComponent=", content)
  self.isClose = false
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.component:setVisible(false)
  self.content = content
  self.rootNode = container:GetRoot()
  self.listenerList = {}
  local btn_clickArea = self.component
  if btn_clickArea then
    if self.content.clickPassStatus == 1 then
      _DebugGuideLog("\230\137\147\229\188\128\232\167\166\230\145\184\231\169\191\233\128\143")
      btn_clickArea:setTouchable(false)
      btn_clickArea:setClickPass(true)
    else
      _DebugGuideLog("\231\155\145\229\144\172\231\130\185\229\135\187\233\171\152\228\186\174\229\140\186\229\159\159")
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_clickArea, UIEventType_Click, function(obj, context)
        _DebugGuideLog("\231\130\185\229\135\187\230\140\137\233\146\174\229\140\186\229\159\159")
        if not self:IsAllowClick() then
          _DebugGuideLog("\229\128\146\232\174\161\230\151\182\229\134\133\231\166\129\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187")
          return
        end
        if self.owner then
          local tb = {}
          tb.standby1 = self.stepData.meta.type
          local guideReport = GetInst("GuideReport")
          tb.standby2 = self.stepData.stepIndex
          guideReport:ReportData("Next", "click", tb)
          if self.content.clickEvent then
            _DebugGuideLog("\230\137\167\232\161\140\230\140\137\233\146\174\231\130\185\229\135\187\228\186\139\228\187\182 clickEvent=", self.content.clickEvent)
            CallGuideStateEventFunc(self.content.clickEvent, self.stepData)
          else
            _DebugGuideLog("\230\137\167\232\161\140\230\140\137\233\146\174\231\130\185\229\135\187\228\186\139\228\187\182 \231\155\180\230\142\165\229\174\140\230\136\144")
            self.owner:Finish()
          end
        end
      end)
      table.insert(self.listenerList, {
        key = key,
        obj = self.component
      })
    end
  else
    _DebugGuideLog("btn_click_area \230\137\190\228\184\141\229\136\176", componentNode)
  end
  for i = 1, 4 do
    local btn_mask = self.rootNode:getChildByPath("btn_mask" .. i)
    if btn_mask then
      btn_mask:setTouchable(true)
      if self.content.forceStatus == 1 then
        btn_mask:setClickPass(false)
      else
        _DebugGuideLog("\231\155\145\229\144\172\231\130\185\229\135\187\233\129\174\231\189\169\229\140\186\229\159\159")
        local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_mask, UIEventType_Click, function(obj, context)
          _DebugGuideLog("\231\130\185\229\135\187\233\129\174\231\189\169\229\140\186\229\159\159")
          if not self:IsAllowClick() then
            _DebugGuideLog("\229\128\146\232\174\161\230\151\182\229\134\133\231\166\129\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187")
            return
          end
          local tb = {}
          tb.standby1 = self.stepData.meta.type
          tb.standby3 = 2
          local guideReport = GetInst("GuideReport")
          tb.standby2 = self.stepData.stepIndex
          guideReport:ReportData("Skip", "click", tb)
          if self.owner then
            _DebugGuideLog("\230\137\167\232\161\140\233\129\174\231\189\169\229\140\186\229\159\159\231\130\185\229\135\187\228\186\139\228\187\182 \231\155\180\230\142\165\229\174\140\230\136\144")
            self.owner:Finish()
          end
        end)
        table.insert(self.listenerList, {key = key, obj = btn_mask})
      end
    end
  end
  self.hasReferenceNode = true
  self:ResetLocation()
end

function GuideComponent_ClickArea:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_ClickArea:ResetLocation()
  local function ResetComponent(nodeInfo)
    if not (not self.isClose and self.rootNode) or not self.component then
      return
    end
    if not self.component.setSize then
      _DebugGuideLog("ERROR self.component.setSize is nil")
      return
    end
    local rect = getNodeRect(nodeInfo)
    local clientWidth, clientHeight = GetClientInfo():getClientWindowSize(0, 0)
    local size = {
      width = self.rootNode:getSize().width,
      height = self.rootNode:getSize().height
    }
    local width = rect:getWidth()
    local height = rect:getHeight()
    local edge = 0
    local wpos = {
      x = rect:getLeft() + width * nodeInfo.dir.x + edge,
      y = rect:getTop() + height * nodeInfo.dir.y
    }
    local new_width = width / clientWidth * size.width * nodeInfo.dir.w
    local new_height = height / clientHeight * size.height * nodeInfo.dir.h
    self.component:setSize(new_width, new_height)
    local lpos = self.rootNode:globalToLocal(wpos)
    local new_lposX = lpos.x / clientWidth * size.width
    local new_lposY = lpos.y / clientHeight * size.height
    self.component:setPosition(new_lposX, new_lposY)
    if GUIDE_OPEN_COMPONENT_LOG then
      _DebugGuideLog("\231\187\132\228\187\182\228\189\141\231\189\174-\231\130\185\229\135\187\230\161\134 wpos.x=", wpos.x, ",wpos.y=", wpos.y, ",width=", width, ",height=", height)
    end
  end
  
  local nodeInfo = self:GuideRefNodeInfo(self.content.rect)
  if nodeInfo and nodeInfo.node then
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

function GuideComponent_ClickArea:GuideRefNodeInfo(rect)
  local node
  local dir = {
    x = 0,
    y = 0,
    w = 1,
    h = 1
  }
  local subNodeList
  local sceneId, guideId = self.stepData.SceneId, self.stepData.GuideId
  local isFGUI = false
  local isRealtime = false
  local absX, absY
  if sceneId == EGuideScene.Single or sceneId == EGuideScene.SingleCreateWorld then
    if guideId == EGuideId.Archive_Focus_CreateMap then
      node = getglobal("lobbyMapArchiveListArchiveFrameCreateMapEnterBtn")
      dir.x = 0
      dir.y = 0
    elseif guideId == EGuideId.Archive_Focus_MyMap_Exit_V2 or guideId == EGuideId.Archive_Focus_MyMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.016
      dir.y = 0.03496503496503497
      dir.h = 0.92
      dir.w = 0.967
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateMap_Exit_V2 then
      dir.y = -0.017857142857142856
      dir.x = 0.005420054200542005
      dir.w = 0.99
      dir.h = 0.967
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_CreateMap_V2 then
      dir.x = 0.008130081300813009
      dir.w = 0.991869918699187
      dir.h = 0.9642857142857143
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      isFGUI = true
    elseif guideId == EGuideId.Archive_Focus_DownloadMap_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      isFGUI = true
      dir.x = 0.021739130434782608
      dir.y = 0.03759398496240601
      dir.w = 0.9565217391304348
      dir.h = 0.9022556390977443
    elseif guideId == EGuideId.Archive_Focus_CreateType_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.011764705882352941
      dir.w = 0.9882352941176471
      dir.h = 0.9978260869565218
      isFGUI = false
    elseif guideId == EGuideId.Archive_Focus_StartGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      node = ui:getGuideTarget(guideId)
      dir.x = 0.02197802197802198
      dir.y = -0.01639344262295082
      dir.h = 0.9672131147540983
      dir.w = 0.978021978021978
      isFGUI = false
    end
  elseif sceneId == EGuideScene.Lobby then
    if guideId == EGuideId.Lobby_Focus_Archive then
      node = getglobal("MiniLobbyFrameCenterLocalMap")
      dir.x = 0.0107
      dir.y = 0
      dir.h = 0.94
      dir.w = 0.9853
    elseif guideId == EGuideId.Lobby_Focus_Multi then
      node = getglobal("MiniLobbyFrameCenterMultiplayer")
      dir.x = 0.014
      dir.y = 0
      dir.h = 0.93
      dir.w = 0.98
    elseif guideId == EGuideId.Lobby_Focus_Archive_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.Survival)
      isFGUI = true
    end
  elseif sceneId == EGuideScene.MultiLobby then
    if guideId == EGuideId.Multi_ForceFocus_QuickJoin or guideId == EGuideId.Multi_Focus_QuickJoin then
      node = getglobal("RoomFrameBottomFastEnterBtn")
      dir.x = 0.0274
      dir.y = 0
      dir.w = 0.9726
      dir.h = 0.91804
    elseif guideId == EGuideId.Multi_Focus_MapCard then
      node = GetTopLeftMapCardCell()
      dir.x = 0.0096
      dir.y = 0
      dir.w = 0.9904
    elseif guideId == EGuideId.Multi_Focus_MapCard_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.024714828897338403
        dir.w = 0.9600760456273765
        dir.y = 0.03896103896103896
        dir.h = 0.8766233766233766
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_SmallGame_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.036328871892925434
        dir.y = 0.025974025974025976
        dir.w = 0.9372623574144486
        dir.h = 0.9155844155844156
        isFGUI = true
        isRealtime = true
      end
    elseif guideId == EGuideId.Multi_Focus_CreateRoom_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0.025157232704402517
        dir.w = 0.9748427672955975
        dir.y = -0.017857142857142856
        dir.h = 0.9821428571428571
        isFGUI = true
      end
    elseif guideId == EGuideId.Multi_Focus_Recent_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0
        dir.y = 0
        isFGUI = true
      end
    end
  end
  if not node then
    _DebugGuideLog("\232\142\183\229\143\150\229\143\130\232\128\131\232\138\130\231\130\185 node is invalid guideId=", guideId)
    if guideId == EGuideId.Multi_Focus_MapCard_V2 or guideId == EGuideId.Multi_Focus_SmallGame_V2 then
      self.hasReferenceNode = false
    end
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

function GuideComponent_ClickArea:IsInvalidGuideTargetNode()
  return self.hasReferenceNode
end

function GuideComponent_ClickArea:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end

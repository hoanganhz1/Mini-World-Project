local SimpleGuide_GuideTips = Class("SimpleGuide_GuideTips")

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local function _DebugGuideLog(...)
  MiniLog("SimpleGuide_GuideTips", ...)
end

local instance

function SimpleGuide_GuideTips:GetInst()
  if instance == nil then
    instance = ClassList.SimpleGuide_GuideTips.instance()
  end
  return instance
end

function SimpleGuide_GuideTips:Init()
  self.targetNodeName = "MiniLobbyFrameTopActivityRoomBoxHomelandBtn"
  self.tipsTextID = 55575
  self.recordKvKey = "lobbyenterguide_homeland"
  self.isNewUserKvKey = "lobbyenterguide_isnewuser"
  self.keepTimeUntilTouchHide = 3
end

function SimpleGuide_GuideTips:AddToNode(targetNode, targetName)
  if self.isShow then
    _DebugGuideLog("is showing, cannot add again")
    GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {pageName = "GuideTips"})
    return
  end
  if not self:CheckIsCanShow() then
    GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {pageName = "GuideTips"})
    return
  end
  self.targetNodeName = targetName
  self.pkgName = "miniui/miniworld/guideu2"
  GetInst("MiniUIManager"):AddPackage({
    self.pkgName
  })
  local compenentNode = UIPackage:createObject("guideu2", "guideu2_GuiderTips")
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  root:addChild(compenentNode)
  self:InitComponent(targetNode, compenentNode)
  self:ShowTouchMask()
  self.showTime = AccountManager:getSvrTime() or os.time()
  self:RecordShowOnce()
  self:SetAutoRemove_2()
end

function SimpleGuide_GuideTips:InitComponent(rootNode, componentNode, content)
  self.isShow = true
  self.component = nil
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.component = componentNode
  self.rootNode = rootNode
  local title_content = self.component:getChild("context")
  local text = "\230\178\161\230\156\137\233\133\141\231\189\174\230\150\135\230\161\136"
  local textId = self.tipsTextID
  if textId then
    _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\172ID=", textId)
    text = GetS(textId)
  end
  if not text or text == "" then
    _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\172\233\133\141\231\189\174\230\156\170\231\169\186")
    text = "invalid bubble config"
  end
  _DebugGuideLog("\230\176\148\230\179\161\230\150\135\230\156\1721=", text)
  title_content:setText(text)
  self:ResetLocation()
end

function SimpleGuide_GuideTips:ResetLocation()
  local function ResetComponent(nodeInfo)
    if not (self.isShow and self.rootNode) or not self.component then
      return
    end
    local rect = getNodeRect(nodeInfo)
    local clientWidth, clientHeight = GetClientInfo():getClientWindowSize(0, 0)
    local width = rect:getWidth()
    local height = rect:getHeight()
    local edge = 0
    local wpos = {
      x = rect:getRealLeft() + (width * nodeInfo.dir.x + edge) / UIFrameMgr:GetScreenScaleX(),
      y = rect.getRealTop() + height * nodeInfo.dir.y / UIFrameMgr:GetScreenScaleY()
    }
    self.component:setPosition(wpos.x, wpos.y)
  end
  
  local nodeInfo = self:GuideRefNodeInfo(nil)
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
      if self.isShow then
        self.component:setVisible(true)
        ResetComponent(nodeInfo)
      end
    end)
    self.targetNode = nodeInfo.node
    self.listenerList = {}
    if nodeInfo.isFGUI and not nodeInfo.isRealtime then
      ResetComponent(nodeInfo)
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(self.component, UIEventType_SizeChange, function(obj, context)
        ResetComponent(nodeInfo)
      end)
      table.insert(self.listenerList, {
        key = key,
        obj = self.targetNode
      })
      local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.component, UIEventType_PositionChange, function(obj, context)
        ResetComponent(nodeInfo)
      end)
      table.insert(self.listenerList, {
        key = key2,
        obj = self.targetNode
      })
    else
      threadpool:work(function()
        while self.isShow do
          ResetComponent(nodeInfo)
          threadpool:wait(2)
        end
      end)
    end
  end
end

function SimpleGuide_GuideTips:GuideRefNodeInfo(rect)
  local node
  local dir = {x = 0, y = 0}
  local arrowDir = 0
  local sceneId, guideId = EGuideScene.Lobby, EGuideId.Lobby_LouBubble_Homeland
  local isFGUI = false
  local isRealtime = false
  _DebugGuideLog("[GuideRefNodeInfo]sceneId=", sceneId, ",guideId=", guideId)
  if sceneId == EGuideScene.Single or sceneId == EGuideScene.SingleCreateWorld then
  elseif sceneId == EGuideScene.Lobby then
    if guideId == EGuideId.Lobby_Focus_Archive or guideId == EGuideId.Lobby_LouBubble_Homeland then
      node = getglobal(self.targetNodeName)
      dir.x = 0.5
      dir.y = 0.5
    elseif guideId == EGuideId.Lobby_Focus_Archive or guideId == EGuideId.Lobby_Bubble_Archive then
    end
  elseif sceneId == EGuideScene.MultiLobby then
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

function SimpleGuide_GuideTips:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function SimpleGuide_GuideTips:SetAutoRemove(time)
  time = time or 10
  local Timer = GetInst("MiniUIScheduler"):regPrivate(self.component, function(dt)
    self:RemoveTips(true)
  end, 0, 0, time, false)
end

function SimpleGuide_GuideTips:SetAutoRemove_2()
  local Timer = GetInst("MiniUIScheduler"):regPrivate(self.component, function(dt)
    if self.rootNode and not tolua.isnull(self.rootNode) and not self.rootNode:IsShown() then
      _DebugGuideLog("SimpleGuide_GuideTips:SetAutoRemove_2 rootNode is hide, auto remove self:")
      self:RemoveTips(true)
    end
  end, 0.1, 99999, 1, false)
end

function SimpleGuide_GuideTips:OnExitGuide()
  self.isShow = false
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
  GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {pageName = "GuideTips"})
end

function SimpleGuide_GuideTips:RemoveTips(force)
  local now = AccountManager:getSvrTime() or os.time()
  local passTime = now - self.showTime
  if force or passTime > self.keepTimeUntilTouchHide then
    self.component:removeFromParent()
    if self.pkgName and self.pkgName ~= "" then
      UIPackage:removePackage(self.pkgName)
    end
    self:RemoveTouchMask()
    self:OnExitGuide()
    self.isShow = false
  else
    _DebugGuideLog("SimpleGuide_GuideTips:RemoveTips time not pass enough, passed:", passTime)
  end
end

function SimpleGuide_GuideTips:CheckIsCanShow()
  local isNewUser = false
  local since_create = AccountManager:get_time_since_create() or 0
  local createHour = math.floor(since_create / 3600)
  if createHour < 1 then
    local newUserRecord = getkv(self.isNewUserKvKey)
    if not newUserRecord then
      isNewUser = true
    end
  end
  if isNewUser then
    _DebugGuideLog("SimpleGuide_GuideTips:CheckIsCanShow isNewUser")
    setkv(self.isNewUserKvKey, 1)
  else
    local RecordNum = getkv(self.recordKvKey)
    if not RecordNum then
      return true
    else
      _DebugGuideLog("SimpleGuide_GuideTips:CheckIsCanShow got login record", RecordNum)
    end
  end
  return false
end

function SimpleGuide_GuideTips:RecordShowOnce()
  local RecordNum = tonumber(getkv(self.recordKvKey))
  if RecordNum then
    RecordNum = RecordNum + 1
  else
    RecordNum = 1
  end
  setkv(self.recordKvKey, RecordNum)
  _DebugGuideLog("SimpleGuide_GuideTips:RecordShowOnce", RecordNum)
end

function SimpleGuide_GuideTips:ShowTouchMask()
  if self.fullscreenmask then
    _DebugGuideLog("SimpleGuide_GuideTips:ShowTouchMask self.fullscreenmask exist, return")
    return
  end
  self.fullscreenmask = UIPackage:createObject("guideu2", "fullscreenmask")
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.fullscreenmask:makeFullScreen()
  self.fullscreenmask:addRelation(root, Size_RelationType)
  root:addChild(self.fullscreenmask)
  self.fullscreenmask:setTouchable(true)
  self.fullscreenmask:setClickPass(true)
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local key2 = MiniUIEventDispatcher:addEventListener(self.fullscreenmask, UIEventType_Click, function()
    _DebugGuideLog("SimpleGuide_GuideTips:UIEventType_Click fullscreenmask")
    self:RemoveTips(true)
  end)
  table.insert(self.listenerList, {
    key = key2,
    obj = self.fullscreenmask
  })
  _DebugGuideLog("SimpleGuide_GuideTips:ShowTouchMask OK")
end

function SimpleGuide_GuideTips:RemoveTouchMask()
  if self.fullscreenmask then
    self.fullscreenmask:removeFromParent()
    self.fullscreenmask = nil
  end
end

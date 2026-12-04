local GuideComponent_Unlock = Class("GuideComponent_Unlock")
F12_RELOAD("GuideComponent_Unlock")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Unlock", ...)
end

function GuideComponent_Unlock:InitComponent(container, componentNode, content)
  self.isClose = false
  self.component = nil
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.component:setVisible(true)
  self.content = content
  self.rootNode = componentNode
  self.unlock_content = self.rootNode:getChildByPath("content")
  self.unlock_anim = self.rootNode:getController("unlock")
  local text = "\230\178\161\230\156\137\233\133\141\231\189\174\230\150\135\230\161\136"
  if self.content.textId then
    text = GetS(self.stepData.param.textId)
  elseif self.stepData.param.textId then
    text = GetS(self.stepData.param.textId)
  elseif self.stepData.param.text then
    text = self.stepData.param.text
  end
  self.unlock_content:setText(text)
  local curStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
  local animationObj
  if curStepData.GuideId == EGuideId.Lobby_Unlock_Archive_V2 then
    animationObj = UIPackage:createObject("mainv2minilobby", "UnlockSurvival")
  elseif curStepData.GuideId == EGuideId.Lobby_Unlock_Multi_V2 then
    animationObj = UIPackage:createObject("mainv2minilobby", "UnlockMultiplayer")
  elseif curStepData.GuideId == EGuideId.Lobby_Unlock_Moregame_V2 then
    animationObj = UIPackage:createObject("mainv2minilobby", "UnlockMoregame")
  elseif curStepData.GuideId == EGuideId.Multi_Unlock_Recent_V2 then
    animationObj = UIPackage:createObject("mainv2minilobby", "UnlockRecent")
  end
  if animationObj then
    container:GetRoot():addChild(animationObj)
    animationObj:setSortingOrder(3000)
    self:ResetLocation(animationObj)
  else
    _DebugGuideLog("animationObj \230\152\175\231\169\186\231\154\132 GuideId=", curStepData.GuideId)
  end
  
  local function funishCurGuide()
    _DebugGuideLog("\229\174\140\230\136\144\229\189\147\229\137\141\229\188\149\229\175\188")
    self.isClose = true
    if self.owner then
      self.owner:Finish()
    end
  end
  
  local function callbackfunc()
    if animationObj then
      local animation = animationObj:getTransition("jiesuo1")
      _DebugGuideLog("\230\146\173\230\148\190\232\167\163\233\148\129\229\138\168\231\148\187 animation=", animation)
      GetInst("MiniUIComponents"):run(animation, "Transition.play", function()
        funishCurGuide()
      end)
    else
      funishCurGuide()
    end
  end
  
  threadpool:work(function()
    threadpool:wait(0)
    threadpool:wait(0.5)
    _DebugGuideLog("\230\146\173\230\148\190\229\189\169\229\184\166\229\138\168\231\148\187")
    local animation = self.component:getTransition("jiesuo")
    GetInst("MiniUIComponents"):run(animation, "Transition.play", callbackfunc)
  end)
end

function GuideComponent_Unlock:onShow()
  local data = self.content
  self:SetContent(data)
  self:SetAnimState(1)
  self.event = GetInst("MiniUIScheduler"):regGloabel(function()
    GetInst("MiniUIManager"):HideUI("GuideComponent_Unlock")
  end, 2, 1, 0, false)
end

function GuideComponent_Unlock:onRemove()
  self.isClose = true
  GetInst("MiniUIScheduler"):unreg(self.event)
end

function GuideComponent_Unlock:ResetLocation(target)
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
      x = rect.getLeft() + rect:getWidth() * nodeInfo.dir.x + edge,
      y = rect.getTop() + rect:getHeight() * nodeInfo.dir.y
    }
    local lpos = self.rootNode:globalToLocal(wpos)
    lpos.y = lpos.y / clientHeight * size.height
    lpos.x = lpos.x / clientWidth * size.width
    target:setPosition(lpos.x, lpos.y)
    if GUIDE_OPEN_COMPONENT_LOG then
      _DebugGuideLog("\231\187\132\228\187\182\228\189\141\231\189\174-\232\167\163\233\148\129\231\137\185\230\149\136 wpos.x=", wpos.x, ",wpos.y=", wpos.y, ",width=", rect:getWidth(), ",height=", rect:getHeight())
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
    if nodeInfo.isFGUI then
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
          threadpool:wait(1)
        end
      end)
    end
  end
end

function GuideComponent_Unlock:GuideRefNodeInfo(rect)
  local node
  local dir = {x = 0, y = 0}
  local subNodeList
  local sceneId, guideId = self.stepData.SceneId, self.stepData.GuideId
  local isFGUI = false
  if sceneId == EGuideScene.Single or sceneId == EGuideScene.SingleCreateWorld then
    if guideId == EGuideId.Archive_Focus_CreateMap then
    end
  elseif sceneId == EGuideScene.Lobby then
    if guideId == EGuideId.Lobby_Unlock_Archive_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.Survival)
      isFGUI = true
      dir.x = 0
      dir.y = 0
    elseif guideId == EGuideId.Lobby_Unlock_Multi_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MultiPlayer)
      isFGUI = true
      dir.x = 0
      dir.y = 0
    elseif guideId == EGuideId.Lobby_Unlock_Moregame_V2 then
      node = GetMainV2LobbyCtrl():getView():getBtn(G_V2LobbyConstants.EUIType.MoreGame)
      isFGUI = true
      dir.x = 0.058
      dir.y = 0.0258
    end
  elseif sceneId == EGuideScene.MultiLobby then
    if guideId == EGuideId.Multi_Unlock_Recent_V2 then
      local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
      if ui then
        node = ui:getGuideTarget(guideId)
        dir.x = 0
        dir.y = 0
        isFGUI = true
      end
    end
  elseif sceneid == EGuideScene.MoreGame then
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
    isFGUI = isFGUI
  }
end

function GuideComponent_Unlock:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end

local GuideComponent_Talk = Class("GuideComponent_Talk")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Talk", ...)
end

local EGuideTalkJumpType = {
  Adventure = 0,
  DanJi = 1,
  LianJi = 2,
  BianJi = 3,
  ChuangZao = 4,
  KaiFaZhe = 5,
  PeiZhiYinDao = 6
}

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function GuideComponent_Talk:IsAllowClick(coldtime)
  coldtime = coldtime or 1
  local current = os.time()
  if socket and socket.gettime then
    current = socket.gettime()
  end
  if self.clickTime and current <= self.clickTime + coldtime or self.isSelecting then
    return false
  end
  self.clickTime = current
  return true
end

function GuideComponent_Talk:InitComponent(container, componentNode, content)
  self.clickTime = nil
  if not componentNode then
    _DebugGuideLog("rootNode\228\184\186\231\169\186")
    return
  end
  self.content = content
  self.rootNode = container:GetRoot()
  self.hasReloadKey = false
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.rightTalk = self.component:getChild("title_52")
  self.answerList = self.component:getChild("n58")
  self.answerCellDict = {}
  self.guideQACache = {}
  self.talkDataDict = {}
  self.talkDataDict[self.stepData.param.question[1].question_id] = self.stepData.param.question[1]
  self.curQuectionId = 100
  for i, v in ipairs(self.stepData.param.question) do
    self.talkDataDict[v.question_id] = v
  end
  self.rightTalk:setText(self.talkDataDict[self.curQuectionId].text)
  for i, v in ipairs(self.talkDataDict[self.curQuectionId].answer) do
    self:addAnswer(self.curQuectionId, i, v)
  end
  self:RecordGuideEvent("view", self.curQuectionId, "")
  _DebugGuideLog("\230\137\167\232\161\140\229\136\155\232\167\146\233\151\174\233\162\152\229\175\185\232\175\157\229\188\149\229\175\188")
  self.isSelecting = false
end

function GuideComponent_Talk:addAnswer(questionId, answerId, data)
  local cell = self.answerList:addItemFromPool("ui://guideu1/component/GuideTalk_Answer")
  local id = questionId .. "_" .. answerId
  _DebugGuideLog("\229\136\155\229\187\186\233\151\174\233\162\152 id=", id)
  cell:setName("cell_" .. id)
  cell.id = id
  cell.data = data
  cell.answerId = answerId
  cell.questionId = questionId
  local title = cell:getChild("title")
  title:setText(cell.data.text)
  self.isFinish = true
  self.listenerList = {}
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(cell, UIEventType_Click, function(obj, context)
    if not self:IsAllowClick(0.5) then
      _DebugGuideLog("\233\152\178\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187\233\128\137\233\161\185")
      ShowGameTips(GetS(37), 3)
      return
    end
    local optionCfg = cell.data
    optionCfg.questionId = cell.questionId
    optionCfg.answerId = cell.answerId
    _DebugGuideLog("\231\130\185\229\135\187\233\128\137\233\161\185 optionCfg.questionId=", optionCfg.questionId, ",answerId=", answerId)
    self:RecordGuideEvent("click", optionCfg.questionId, optionCfg.answerId)
    local mapId
    if optionCfg.map_list and type(optionCfg.map_list) == "table" then
      local idx = math.random(#optionCfg.map_list)
      mapId = optionCfg.map_list[idx]
    end
    if tostring(optionCfg.jump) == "0" then
      _DebugGuideLog("\230\150\176\229\187\186\229\134\146\233\153\169\230\168\161\229\188\143")
      optionCfg.entrance = EEntrance.CreateRole_to_SingleAdvGame
      optionCfg.type = 1
      GetInst("OverseaGuideMgr"):CheckGuideState()
      self:GuideDownloadAndEnterMap(0, GuideEnterAdvMap, optionCfg)
    elseif tostring(optionCfg.jump) == "1" then
      _DebugGuideLog("\229\141\149\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174 mapId=", mapId)
      self:GuideDownloadAndEnterMap(mapId, GuideEnterSingleMap, optionCfg, false)
    elseif tostring(optionCfg.jump) == "2" then
      _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174")
      if optionCfg.map_pool == 0 then
        _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174 map_pool==0\230\168\161\229\188\143, mapId=", mapId)
        optionCfg.entrance = EEntrance.CreateRole_to_MultiGame
        self:GuideDownloadAndEnterMap(mapId, GuideQuickCreateMultiRoom, optionCfg)
        newlobby_SaveMapHistory(mapId)
      elseif optionCfg.map_pool == 1 then
        _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174 map_pool==1\230\168\161\229\188\143")
        optionCfg.entrance = EEntrance.CreateRole_to_MultiGame
        self:GuideDownloadAndEnterMap(mapId, GuideQuickCreateMultiRoom, optionCfg)
        newlobby_SaveMapHistory(mapId)
      elseif optionCfg.map_pool == 2 then
        _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174 map_pool==2\230\168\161\229\188\143")
        optionCfg.entrance = EEntrance.CreateRole_to_MultiGame
        self:GuideDownloadAndEnterMap(0, GuideQuickJoinMultiRoom, optionCfg)
      end
    elseif tostring(optionCfg.jump) == "3" then
      _DebugGuideLog("\229\141\149\230\156\186\229\136\155\233\128\160\231\188\150\232\190\145\230\168\161\229\188\143\233\133\141\231\189\174")
      self:GuideDownloadAndEnterMap(mapId, GuideEnterSingleMap, optionCfg, true)
    elseif tostring(optionCfg.jump) == "4" then
      _DebugGuideLog("\230\150\176\229\187\186\229\136\155\233\128\160\230\168\161\229\188\143\229\156\176\229\155\190")
      optionCfg.entrance = EEntrance.CreateRole_to_SingleCreateGame
      optionCfg.type = 2
      self:GuideDownloadAndEnterMap(0, GuideEnterAdvMap, optionCfg)
    elseif tostring(optionCfg.jump) == "5" then
      _DebugGuideLog("\230\150\176\229\187\186\229\188\128\229\143\145\232\128\133\229\156\176\229\155\190")
      self:GuideDownloadAndEnterMap(0, GuideEnterDeveloperMap, optionCfg)
    elseif tostring(optionCfg.jump) == "6" then
      _DebugGuideLog("optionCfg.jump==6")
      self:FinishCurGuide(optionCfg, true)
    elseif tostring(optionCfg.jump) == "7" then
      if not optionCfg.next_question_id then
        _DebugGuideLog("optionCfg.jump==7 \230\156\128\229\144\142\228\184\128\228\184\170\233\151\174\233\162\152")
        return
      end
      self.curQuectionId = optionCfg.next_question_id
      for k, v in pairs(self.answerCellDict) do
        if self.listenerList then
          for k2, v2 in ipairs(self.listenerList) do
            GetInst("MiniUIEventDispatcher"):removeEventListener(v2.obj, v2.key)
            self.listenerList[k2] = nil
          end
        end
        self.answerList:removeChild(v)
      end
      self.rightTalk:setText(self.talkDataDict[self.curQuectionId].text)
      for i, v in ipairs(self.talkDataDict[self.curQuectionId].answer) do
        self:addAnswer(self.curQuectionId, i, v)
      end
      if not self.talkDataDict[self.curQuectionId].next_question_id then
        self:RecordGuideEvent("view", self.curQuectionId, "")
      end
    end
    if tostring(optionCfg.jump) ~= "6" and tostring(optionCfg.jump) ~= "7" and self.isFinish then
      if self.owner then
        self.owner:Finish()
      end
      self:CloseCreatRole()
    end
  end)
  self.answerCellDict[cell.id] = cell
  table.insert(self.listenerList, {key = key1, obj = cell})
  return cell
end

function GuideComponent_Talk:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_Talk:CloseCreatRole()
  if GetInst("MiniUIManager"):IsShown("CreateRoleWithSkinMain") then
    GetInst("MiniUIManager"):CloseUI("CreateRoleWithSkinMain")
  end
end

function GuideComponent_Talk:FinishCurGuide(optionCfg, isShowLobby, isUseDefault)
  if isUseDefault then
    threadpool:work(function()
      _DebugGuideLog("\229\174\140\230\136\144\229\175\185\232\175\157\230\161\134\229\188\149\229\175\188[FinishCurGuide] isUseDefault")
      CloseRoomFrame()
      OldPlayerBtn_OnClick()
      if self.owner then
        self.owner:Finish()
      end
      GetInst("MiniUIGuideMgr"):ReloadGuide(5)
      self.hasReloadKey = true
      threadpool:wait(1)
      self:CloseCreatRole()
    end)
    return
  end
  
  local function doFinishAndReload()
    _DebugGuideLog("\229\174\140\230\136\144\229\175\185\232\175\157\230\161\134\229\188\149\229\175\188[FinishCurGuide]doFinishAndReload optionCfg.process_guide=", optionCfg.process_guide)
    if self.owner then
      self.owner:Finish()
    end
    if optionCfg.process_guide then
      self.owner:ReloadGuide(tonumber(optionCfg.process_guide))
      self.hasReloadKey = true
    end
  end
  
  _DebugGuideLog("\229\174\140\230\136\144\229\175\185\232\175\157\230\161\134\229\188\149\229\175\188[FinishCurGuide] isShowLobby=", isShowLobby)
  if isShowLobby then
    threadpool:work(function()
      doFinishAndReload()
    end)
  else
    _DebugGuideLog("\229\136\164\230\150\173\230\152\175\229\144\166\229\138\160\232\189\189\230\142\168\232\141\144\229\156\176\229\155\190 isCreateMap=", optionCfg.isCreateMap)
    if not optionCfg.isCreateMap then
      threadpool:work(function()
        if CoroutineLoadRecommend then
          CoroutineLoadRecommend()
        end
      end)
    else
      _DebugGuideLog("\232\191\155\229\141\149\228\186\186\229\156\176\229\155\190-\228\184\141\232\175\183\230\177\130\230\142\168\232\141\144\229\156\176\229\155\190")
    end
    if self.owner and self.owner.GetGuideUI then
      ui = self.owner:GetGuideUI()
      if ui then
        ui:CheckOpenLobby(true)
      else
        _DebugGuideLog("\229\183\178\233\148\128\230\175\129 CreateRole ui")
      end
    end
    doFinishAndReload()
  end
end

function GuideComponent_Talk:GuideDownloadAndEnterMap(mapId, callback, optionCfg, isEditorMap)
  _DebugGuideLog("[GuideDownloadAndEnterMap]\231\130\185\229\135\187\232\191\155\229\133\165\229\156\176\229\155\190 mapId=", mapId)
  ShowLoadLoopFrame2(true, "GuideDownloadAndEnterMap")
  if not ifNetworkStateOK() then
    _DebugGuideLog("[GuideDownloadAndEnterMap]\231\189\145\231\187\156\233\148\153\232\175\175")
    ShowGameTips(GetS(37), 3)
    ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
    return
  end
  GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  
  function optionCfg.OnFinish(isOK, useDefault)
    if isOK then
      _DebugGuideLog("\229\136\155\232\167\146\232\191\155\229\133\165\230\184\184\230\136\143\230\160\135\232\174\176 SetEnterFromCreateRole=true")
      if tostring(mapId) ~= "0" then
        GetInst("MiniUIGuideMgr"):SetEnterFromCreateRole(true)
      end
      self:FinishCurGuide(optionCfg, false, useDefault)
    elseif getglobal("LoadingFrame") then
      gb_HideLoadingFrame()
    end
  end
  
  self.isFinish = false
  local mapInfo
  if mapId == 0 then
    ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
    GetInst("MiniUIGuideMgr"):SetEnterFromCreateRole(true)
    optionCfg.isCreateMap = true
    if callback then
      callback(optionCfg)
    end
    return
  else
    self.isSelecting = true
    mapInfo = GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
    if mapInfo then
      ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
      if callback then
        callback(mapInfo, optionCfg, isEditorMap)
      end
      return
    end
  end
  threadpool:work(function()
    local code = GetInst("MiniUIGuideMgr"):ReqConfigMapInfo(mapId, true)
    if not code or code ~= 0 then
      self.isSelecting = false
      ShowGameTips(GetS(37), 3)
      ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
      return
    end
    mapInfo = GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
    if not mapInfo then
      self.isSelecting = false
      ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
      return
    end
    if tostring(optionCfg.jump) == "2" then
      OpenRoomFrame(nil, true)
    end
    if callback then
      callback(mapInfo, optionCfg, isEditorMap)
    end
    ShowLoadLoopFrame2(false, "GuideDownloadAndEnterMap")
  end)
end

function GuideComponent_Talk:OnSkip()
  if not self.hasReloadKey then
    _DebugGuideLog("\229\155\160\231\189\145\231\187\156\233\151\174\233\162\152\228\184\173\230\150\173\232\191\155\229\133\165\229\156\176\229\155\190\239\188\140\232\128\140\232\183\179\232\191\135\229\188\149\229\175\188")
    GetInst("MiniUIGuideMgr"):ReloadGuide(5)
    CloseRoomFrame()
  end
  self:CloseCreatRole()
  _DebugGuideLog("\232\183\179\232\191\135\229\188\149\229\175\188")
end

function GuideComponent_Talk:OnFinish()
  _DebugGuideLog("\229\174\140\230\136\144\229\188\149\229\175\188")
end

function GuideComponent_Talk:RecordGuideEvent(eventType, questionId, answerId)
  local standby4
  if eventType == "click" then
    standby4 = GetCloudServerZone()
  end
  standReportEvent(3910, "NEW_GUIDE_ROLE_PAGE", "GuideQuestion", eventType, {
    standby1 = tostring(questionId),
    standby2 = tostring(answerId),
    standby4 = standby4
  })
  _DebugGuideLog("[RecordGuideEvent]\229\159\139\231\130\185 eventType=", eventType, ",questionId=", questionId, ",answerId=", answerId)
end

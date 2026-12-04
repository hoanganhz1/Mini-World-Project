local MiniUIBattlePassCtrl = Class("MiniUIBattlePassCtrl", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIBattlePassCtrl")

function MiniUIBattlePassCtrl:onLoad()
  if not self.rootNode then
    return
  end
  self.hasReqConfig = false
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIBattlePassModel:new()
  self.view = ClassList.MiniUIBattlePassView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.model:onLoad(_param)
  self.view:onLoad(_param)
  self.view:SetTabBtn(self.model.TabDefine)
  self:registerUIEvent()
  self:AddEventListener()
  GetInst("NewBattlePassPay"):AddGameEvent()
  GetInst("NewBattlePassPay"):ReqBPCardPurchaseState()
  self:InitData()
  local bpDataMgr = GetInst("NewBattlePassDataManager")
  local conf = bpDataMgr:GetBPConfBySeasonId()
  local curLevel = bpDataMgr:GetBPPlayerCurLevel()
  local bHasCard = bpDataMgr:IsBPPlayerHaveCard()
  local seasonTime = bpDataMgr:GetCurSeasonTime()
  local exp = bpDataMgr:GetBPPlayerExp() or 0
  standReportEvent(55, "NEW_BP_TOP", "-", "view", {
    standby1 = bHasCard and 1 or 0,
    standby2 = curLevel,
    standby3 = seasonTime
  })
  standReportEvent(55, "NEW_BP_REWARD", "-", "view", {standby1 = curLevel, standby2 = exp})
  self:InitRewardList()
  self:ShowSeasonInfo()
  self.updateKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:Update()
  end, 1)
  self:SetSeasonTime()
  self.view:ShowDesc(conf.RewardText)
  GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
  self:addRedDotListeners()
  NewBPAdvertMgr:CreateAdvertUI()
  self.enableEscapeClose = true
end

function MiniUIBattlePassCtrl:init(param)
  self.model:init(param)
  self.view:init(param)
  if GetInst("BPMissionCfg"):IsNewLoginAccount() then
    GetInst("BPMissionCfg"):RebuildData()
  end
  local cfg = GetInst("BPMissionCfg")
  if cfg then
    if cfg:GetPullMissionDataCurStep() ~= cfg.define.missionStep.pulling then
      ReqBattlePassMissionStatusInfos(function(data)
        self:UpdateTaskRedTag()
        if GetInst("BPMissionCfg"):IsNewLoginAccount() then
          CheckNewBPHoldTask()
          GetInst("BPMissionCfg"):SetNewLoginAccount(false)
        end
        BatchReportNewBP()
      end, nil, true)
    else
      BatchReportNewBP()
    end
  end
  print("[BP\231\138\182\230\128\129]MiniUIBattlePassCtrl.init")
end

function MiniUIBattlePassCtrl:InitRewardList()
  local bpDataMgr = GetInst("NewBattlePassDataManager")
  local curLevel = bpDataMgr:GetBPPlayerCurLevel()
  local totalLevel = bpDataMgr:GetBPPlayerMaxLevel()
  local bHasCard = bpDataMgr:IsBPPlayerHaveCard()
  self.seeMinLevel = 0
  self.seeMaxLevel = 0
  self.seeLevel = 0
  bpDataMgr = GetInst("NewBattlePassDataManager")
  local rewardData = bpDataMgr:GetCurSeasonBPConfReward_New()
  self.model:SetRewardInfo(rewardData)
  local data, lv, state = GetShouldShowModel(rewardData, bHasCard, curLevel)
  if lv ~= self.showModelLv then
    self.showModelLv = lv
    self:ShowReward(data, bHasCard, lv, curLevel, state)
  end
  local notreceivedata = bpDataMgr:GetBPPlayerRewardList()
  local isHave = false
  if notreceivedata and next(notreceivedata) then
    isHave = true
  end
  self.view:setHaveReward(isHave)
  self.view:SetObtainText(bHasCard)
  self.view.reward_list:setNumItems(totalLevel)
  self:FindFirstReward(curLevel)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BpReward)
end

function MiniUIBattlePassCtrl:InitData()
  self.nextLevel = 0
  self.actor_def = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -100
    },
    avatarPosition = {
      0,
      0,
      -150
    },
    weaponPosition = {
      0,
      0,
      400
    },
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = 0,
    weaponRotateAngle = 90,
    actorAnimId = 100108,
    actorId = 5000,
    skinScale = 1.6,
    avatarScale = 1.2,
    weaponScale = 1,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg"
  }
  self.modelreward = {}
  self.roleSkinSoundThread = nil
  self.showModelLv = nil
  self.view:InitActor(self.actor_def)
end

function MiniUIBattlePassCtrl:getModel()
  return self.model
end

function MiniUIBattlePassCtrl:getView()
  return self.view
end

function MiniUIBattlePassCtrl:onShow()
  local previewWidth, previewHigh, previewX, previewY = self.view:GetBtnPreviewSize()
  local playContentWidth, playContentHigh, playContentX, playContentY = self.view:GetBtnPlayContentSize()
  local btnSize = {
    previewWidth = previewWidth,
    previewHigh = previewHigh,
    previewX = previewX,
    previewY = previewY,
    playContentWidth = playContentWidth,
    playContentHigh = playContentHigh,
    playContentX = playContentX,
    playContentY = playContentY
  }
  self.btnSize = btnSize
  local oldBpUI = GetInst("UIManager"):GetCtrl("NewBattlePass")
  if oldBpUI and self.curSelectTabIdx and self.curSelectTabIdx ~= 4 then
    GetInst("UIManager"):Hide("NewBattlePass")
  end
  NewBPAdvertMgr:ShowAdvertUI(true)
end

function MiniUIBattlePassCtrl:getBtnSize()
  return self.btnSize
end

function MiniUIBattlePassCtrl:SetViewState(state, level, curLevel, isReceive)
  self.view:SetViewState(state, level, curLevel, isReceive)
end

function MiniUIBattlePassCtrl:ShowSeasonInfo()
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local curSeason = BPDataMgr:GetCurSeasonId()
  local exp = BPDataMgr:GetBPPlayerExp() or 0
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  local curExp = BPDataMgr:GetCurSeasonBPConfExpByLevel(curLevel)
  local nextExp = BPDataMgr:GetCurSeasonBPConfExpByLevel(curLevel + 1)
  local downvalue = nextExp.Exp - curExp.Exp
  local upvalue = exp - curExp.Exp
  self.view:SetProgressValue(curLevel, upvalue, downvalue)
  local Setting = BPDataMgr:GetBPConfBySeasonId(curSeason)
  if Setting and Setting.New_SeasonNamePic3 then
    local filePath = g_photo_root .. getHttpUrlLastPart(Setting.New_SeasonNamePic3) .. "_"
    if gFunc_isFileExist(filePath) then
      self.view:SetSeasonPic(filePath)
    else
      local function downloadFinish()
        if gFunc_isFileExist(filePath) then
          self.view:SetSeasonPic(filePath)
        end
      end
      
      ns_http.func.downloadPng(Setting.New_SeasonNamePic3, filePath, nil, nil, downloadFinish)
    end
  end
end

function MiniUIBattlePassCtrl:Update()
  self:SetSeasonTime()
end

function MiniUIBattlePassCtrl:SetSeasonTime()
  local seasonInfo = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  self.view:SetSeasonTime(seasonInfo)
end

function MiniUIBattlePassCtrl:onRemove()
  print("[BP\231\138\182\230\128\129]MiniUIBattlePassCtrl.onRemove")
  if self.updateKey then
    GetInst("MiniUIScheduler"):unreg(self.updateKey)
  end
  self.view:DetachActor()
  getglobal("MItemTipsFrame"):Hide()
  getglobal("MItemTipsFrameFullSceenClose"):Hide()
  self:removeRedDotListeners()
  NewBPAdvertMgr:DestroyAdvertUI()
end

function MiniUIBattlePassCtrl:onHide()
  if self.updateKey then
    GetInst("MiniUIScheduler"):unreg(self.updateKey)
  end
end

function MiniUIBattlePassCtrl:CloseView()
  print("[BP\231\138\182\230\128\129]MiniUIBattlePassCtrl.CloseView")
  self:StopRoleSkinSound()
  GetInst("MiniUIManager"):CloseUI("MiniUIBattlePassCtrl")
  if not getglobal("NewBattlePass"):IsShown() then
    GetInst("UIManager"):Show("NewBattlePass")
  end
  GetInst("UIManager"):Close("NewBattlePass")
end

function MiniUIBattlePassCtrl:HideView()
  GetInst("MiniUIManager"):HideUI("MiniUIBattlePassCtrl")
end

function MiniUIBattlePassCtrl:ClainAllBtnClick()
  local dataMgr = GetInst("NewBattlePassDataManager")
  local data = dataMgr:GetBPPlayerAllRewardData()
  if data then
    local bHasCard = dataMgr:IsBPPlayerHaveCard()
    if #data.LevelReward == 0 and (#data.AddedReward == 0 or not bHasCard) then
      local function messageCallback(messageRet)
        standReportEvent(55, "NEW_BP_GO_TO_MISSION", "GoToMission", "click")
        
        self:SwitchTabBtn_OnClicked(3)
      end
      
      standReportEvent(55, "NEW_BP_GO_TO_MISSION", "-", "view")
      MessageBox(75, GetS(55516), messageCallback)
    else
      standReportEvent(55, "NEW_BP_REWARD", "AllReceive", "click")
      GetInst("NewBattlePassService"):GetBPPlayerAllReward()
    end
  end
end

function MiniUIBattlePassCtrl:ReceivedAllSuccessCallBack()
  local data = GetInst("NewBattlePassDataManager"):GetBPPlayerAllRewardData()
  if #data.LevelReward == 0 and #data.AddedReward == 0 then
    return
  end
  GetInst("UIManager"):Open("NewBPAward", data)
end

function MiniUIBattlePassCtrl:PreviewBtnClick()
  standReportEvent(55, "NEW_BP_TOP", "Preview", "click")
  GetInst("UIManager"):Open("NewBPSeasonShow")
end

function MiniUIBattlePassCtrl:ObtainBtnClick()
  local bpDataMgr = GetInst("NewBattlePassDataManager")
  local bHasCard = bpDataMgr:IsBPPlayerHaveCard()
  local curLevel = bpDataMgr:GetBPPlayerCurLevel()
  if bHasCard then
    standReportEvent(55, "NEW_BP_REWARD", "BuyBP", "click", {standby1 = curLevel, standby2 = 1})
    local miniUIManager = GetInst("MiniUIManager")
    miniUIManager:OpenUI("upgrade", "miniui/miniworld/battlepass_buy", "NewBPBuyLevelFuiAutoGen")
  else
    standReportEvent(55, "NEW_BP_REWARD", "BuyBP", "click", {standby1 = curLevel, standby2 = 0})
    local miniUIManager = GetInst("MiniUIManager")
    miniUIManager:OpenUI("buy", "miniui/miniworld/battlepass_buy", "NewBPBuyCardFuiAutoGen")
  end
end

function MiniUIBattlePassCtrl:SwitchTabBtn_OnClicked(id)
  if id ~= 4 then
    GetInst("UIManager"):GetCtrl("NewBattlePass"):SwitchTabBtn_OnClicked(id)
    self:HideView()
    GetInst("UIManager"):Show("NewBattlePass")
  else
    GetInst("UIManager"):Hide("NewBattlePass")
  end
end

function MiniUIBattlePassCtrl:RewardItemRender(comp, idx, obj)
  idx = idx + 1
  local data = self.model:GetRewardInfoByIndex(idx)
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  local isHaveCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
  self.view:RewardItemRender(obj, data, curLevel, isHaveCard)
  self:SetNextLevelReward(data.Level, curLevel, isHaveCard)
end

function MiniUIBattlePassCtrl:SetNextLevelReward(level, curlevel, isHaveCard)
  if level < self.seeMinLevel then
    self.seeMinLevel = level
  end
  if level > self.seeMaxLevel then
    self.seeMaxLevel = level
  end
  if level < self.seeLevel then
    if self.seeMaxLevel > self.seeMinLevel + 4 then
      self.seeMaxLevel = self.seeMinLevel + 4
    end
  elseif self.seeMinLevel < self.seeMaxLevel - 4 then
    self.seeMinLevel = self.seeMaxLevel - 4
  end
  self.seeLevel = level
  local nextlevel = self:GetNextLevel(self.seeMaxLevel, self.model:GetMaxLevel())
  if nextLevel ~= self.nextLevel then
    self.nextLevel = nextlevel
    local nextdata = self.model:GetRewardInfoByIndex(nextlevel)
    self.view:RewardItemRender(self.view.next_reward, nextdata, curlevel, isHaveCard)
  end
end

function MiniUIBattlePassCtrl:GetNextLevel(level, maxlevel)
  local temp
  if math.floor(level / 10) == level / 10 then
    temp = math.floor(level / 10)
  else
    temp = math.floor(level / 10) + 1
  end
  local nextlevel = temp * 10
  if maxlevel < nextlevel then
    return maxlevel
  else
    return nextlevel
  end
end

function MiniUIBattlePassCtrl:ShowItemReward(itemId, havecard)
  self.view:ShowItemReward(itemId, havecard)
end

function MiniUIBattlePassCtrl:ShowModelReawrd(data, isHaveCard, level, curlevel, state)
  self.view:ShowModelReawrd(data, self.actor_def, isHaveCard, level, curlevel, state)
end

local start_pos = {x = 0, y = 0}
local start_angle = 0

function MiniUIBattlePassCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.loader_role:getOrInitModelView()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  start_angle = modelView:getRotateAngle(start_angle)
end

function MiniUIBattlePassCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.loader_role:getOrInitModelView()
  local deltaX = cur_pos.x - start_pos.x
  local cur_angle = start_angle - deltaX
  modelView:setRotateAngle(cur_angle)
end

function MiniUIBattlePassCtrl:registerUIEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  for i = 1, #self.model.TabDefine do
    self.view.TabGroup[i].Title:setText(self.model.TabDefine[i].tabName)
    MiniUIEventDispatcher:addEventListener(self.view.TabGroup[i].Tab, UIEventType_Click, function()
      self.curSelectTabIdx = i
      self:SwitchTabBtn_OnClicked(i)
    end)
  end
  MiniUIEventDispatcher:addEventListener(self.view.btn_close, UIEventType_Click, cc.handler(self, self.CloseView))
  MiniUIEventDispatcher:addEventListener(self.view.btn_clainall, UIEventType_Click, cc.handler(self, self.ClainAllBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.btn_preview, UIEventType_Click, self.PreviewBtnClick)
  MiniUIEventDispatcher:addEventListener(self.view.btn_playcontent, UIEventType_Click, self.PlayContent_OnClicked)
  MiniUIEventDispatcher:addEventListener(self.view.btn_obtain, UIEventType_Click, self.ObtainBtnClick)
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIComponents:setCallbackWithCaller(self.view.reward_list, "GList.itemRenderer", self.RewardItemRender, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.loader_role, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.loader_role, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
end

function MiniUIBattlePassCtrl:AddEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function MiniUIBattlePassCtrl:OnImgDownLoad()
  self.view:OnImgDown()
end

function MiniUIBattlePassCtrl:FindFirstNotReceiveReward(curlevel)
  local data = GetInst("NewBattlePassDataManager"):FindFirstNotReceiveReward()
  if data then
    return data.level
  end
  return curlevel + 1
end

function MiniUIBattlePassCtrl:ShowReward(data, isHaveCard, level, curlevel, state)
  self.view:SetShouldShowModelData(data)
  if data.ItemType == 0 or data.ItemType == 3 or data.ItemType == 4 then
    self:ShowItemReward(data.ItemId, isHaveCard)
  else
    self:ShowModelReawrd(data, isHaveCard, level, curlevel, state)
  end
end

function MiniUIBattlePassCtrl:FindFirstReward(curlevel)
  local lv = self:FindFirstNotReceiveReward(curlevel)
  self.seeLevel = lv - 1
  self.seeMaxLevel = lv - 1
  self.seeMinLevel = lv - 1
  self.view:ScroolToLevel(lv - 1)
end

function MiniUIBattlePassCtrl:PlayRoleSkinSound(soundPath)
  if self.roleSkinSoundThread then
    return
  end
  GetMusicManager():PlayBGMSound2D2DControl(soundPath, 1, false)
  GetMusicManager():SetMusicPause(true)
  self:CheckRoleSkinSoundPlaying(function()
    self:StopRoleSkinSound()
  end)
end

function MiniUIBattlePassCtrl:StopRoleSkinSound()
  GetMusicManager():PlayBGMSound2D2DControl("", 1, false)
  GetMusicManager():SetMusicPause(false)
  if self.roleSkinSoundThread then
    threadpool:kick(self.roleSkinSoundThread)
    self.roleSkinSoundThread = nil
  end
end

function MiniUIBattlePassCtrl:CheckRoleSkinSoundPlaying(finishCall)
  if self.roleSkinSoundThread then
    return
  end
  self.roleSkinSoundThread = threadpool:timer(60, 1, function()
    local isPlaying = GetMusicManager():IsBGMSound2D2DControlPlaying()
    if not isPlaying and finishCall then
      finishCall()
    end
  end)
end

function MiniUIBattlePassCtrl:BuyBPCardSuccessCallBack()
  GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
  self:ShowSeasonInfo()
end

function MiniUIBattlePassCtrl:UpdateTaskRedTag()
  self.view:UpdateTaskRedTag()
end

function MiniUIBattlePassCtrl:ReceivedSuccessCallBack()
  self.view:ReceivedSuccessCallBack()
  self:InitRewardList()
end

function MiniUIBattlePassCtrl:PlayContent_OnClicked()
  standReportEvent(55, "NEW_BP_TOP", "Expain", "click")
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = DefMgr:getStringDef(41072),
    textContent = DefMgr:getStringDef(50359)
  })
end

function MiniUIBattlePassCtrl:onUpdateRedDot(dataType, redDotType, redDotNum)
  if not self.view then
    return
  end
  self.view:onUpdateRedDot(dataType, redDotType, redDotNum)
end

function MiniUIBattlePassCtrl:addRedDotListeners()
  self.mRedDotListenerKeys = {}
  local keyReward = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.BpReward, cc.handler(self, self.onUpdateRedDot))
  local keyMission = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.BPMission, cc.handler(self, self.onUpdateRedDot))
  local keyChallenge = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.BpChallenge, cc.handler(self, self.onUpdateRedDot))
  self.mRedDotListenerKeys[NewRedDotConst.E_DataType.BpReward] = keyReward
  self.mRedDotListenerKeys[NewRedDotConst.E_DataType.BPMission] = keyMission
  self.mRedDotListenerKeys[NewRedDotConst.E_DataType.BpChallenge] = keyChallenge
  LogRedDot("BP\230\130\166\228\186\171\229\141\161-\230\150\176\229\162\158\231\186\162\231\130\185\231\155\145\229\144\172", self.mRedDotListenerKeys)
end

function MiniUIBattlePassCtrl:removeRedDotListeners()
  for dataType, key in pairs(self.mRedDotListenerKeys) do
    NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
  end
  self.mRedDotListenerKeys = {}
  LogRedDot("BP\230\130\166\228\186\171\229\141\161-\231\167\187\233\153\164\231\186\162\231\130\185\231\155\145\229\144\172")
end

function MiniUIBattlePassCtrl:onEscapeClose()
  self:CloseView()
end

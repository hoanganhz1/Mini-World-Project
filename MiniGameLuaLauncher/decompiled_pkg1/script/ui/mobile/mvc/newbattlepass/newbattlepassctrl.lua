local NewBattlePassCtrl = Class("NewBattlePassCtrl", ClassList.UIBaseCtrl)
local tbShopLuas = {
  "ui/mobile/mvc/shop/shopGain/ShopGainModel.lua",
  "ui/mobile/mvc/shop/shopGain/ShopGainView.lua",
  "ui/mobile/mvc/shop/shopGain/ShopGainCtrl.lua"
}

function NewBattlePassCtrl:Create(param)
  return ClassList.NewBattlePassCtrl.new(param)
end

function NewBattlePassCtrl:Init(param)
  self.define.TabColorDefine = {
    normal = {
      color = {
        r = 221,
        g = 234,
        b = 243
      },
      uvname = "btn_Unselected"
    },
    select = {
      color = {
        r = 111,
        g = 75,
        b = 53
      },
      uvname = "btn_Selected"
    }
  }
  self.define.TabDefine = {
    [1] = {
      tabName = GetS(460),
      openPanel = "NewBattlePassExchange",
      reportName = "Exchange"
    },
    [2] = {
      tabName = GetS(70422),
      openPanel = "NewBattlePassMission",
      reportName = "Challenge"
    },
    [3] = {
      tabName = GetS(70006),
      openPanel = "NewBattlePassMission",
      reportName = "Task"
    },
    [4] = {
      tabName = GetS(70005),
      openPanel = "NewBattlePassReward",
      reportName = "Reward"
    }
  }
  self.define.tabType = {
    exchange = 1,
    challenge = 2,
    mission = 3,
    reward = 4
  }
  self.define.groupType = {week = 1, challenge = 2}
  self.define.ShowSkinSetting = {
    actorId = 5000,
    actorScale = 0.6,
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg",
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.ProgressDef = {ProgressWidth = 186, ProgressWidth_Big = 230}
  self.define.roleSkinSoundThread = nil
  self.enableEscapeClose = true
  print("[BP\231\138\182\230\128\129]NewBattlePassCtrl.Init")
end

local IsShopLuaLoaded = false

function NewBattlePassCtrl:Start()
  if not IsShopLuaLoaded then
    pcall(gFunc_LogTimeStamp, "NewBattlePassCtrl:Start start")
    for i, luapath in ipairs(tbShopLuas) do
      g_LuaPreLoadMgr:LoadALuaFile(luapath)
    end
    IsShopLuaLoaded = true
    pcall(gFunc_LogTimeStamp, "NewBattlePassCtrl:Start end")
  end
  self:RefreshBtnSize()
end

function NewBattlePassCtrl:RefreshBtnSize()
  local MiniUIBattlePassCtrl = GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl")
  if not MiniUIBattlePassCtrl then
    return
  end
  local btnSize = MiniUIBattlePassCtrl:getBtnSize()
  if not btnSize then
    return
  end
  local ContentdBtn = getglobal("NewBattlePassPlayContentdBtn")
  local RewardBtn = getglobal("NewBattlePassCheckBigRewardBtn")
  RewardBtn:SetSize(btnSize.previewWidth, btnSize.previewHigh)
  RewardBtn:SetAnchorOffset(btnSize.previewX, btnSize.previewY)
  ContentdBtn:SetSize(btnSize.playContentWidth, btnSize.playContentHigh)
  ContentdBtn:SetAnchorOffset(21, 0)
end

function NewBattlePassCtrl:Refresh()
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    ShowGameTips(GetS(70455))
    GetInst("UIManager"):Close("NewBattlePass")
    ShowLobbyPage()
    return
  end
  if not self.model:GetReportState() then
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local isHaveBPCard = BPDataMgr:IsBPPlayerHaveCard() and 1 or 0
    local curLevel = BPDataMgr:GetBPPlayerCurLevel()
    local seasonTime = BPDataMgr:GetCurSeasonTime()
    standReportEvent(55, "NEW_BP_TOP", "-", "view", {
      standby1 = isHaveBPCard,
      standby2 = curLevel,
      standby3 = seasonTime
    })
    standReportEvent(55, "NEW_BP_TOP", "Reward", "view")
    standReportEvent(55, "NEW_BP_TOP", "Task", "view")
    standReportEvent(55, "NEW_BP_TOP", "Challenge", "view")
    standReportEvent(55, "NEW_BP_TOP", "Exchange", "view")
    standReportEvent(55, "NEW_BP_TOP", "Close", "view")
    standReportEvent(55, "NEW_BP_TOP", "Preview", "view")
    standReportEvent(55, "NEW_BP_TOP", "Expain", "view")
    self.model:SetReportState(true)
  end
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
  GetInst("NewBattlePassPay"):AddGameEvent()
  GetInst("NewBattlePassPay"):ReqBPCardPurchaseState()
  self.view:RefreshExchangeScore()
  self:AddEventListener()
end

function NewBattlePassCtrl:UpdateTaskRedTag()
  self.view:UpdateTaskRedTag()
end

function NewBattlePassCtrl:Reset()
  print("[BP\231\138\182\230\128\129]NewBattlePassCtrl.Reset")
  RefreshBattlePassRedPoint(true)
  local openedTabId = self.model:GetOpenedUITabId()
  local tabDefine = self.define.TabDefine
  if openedTabId and tabDefine[openedTabId] and tabDefine[openedTabId].openPanel then
    self.view:SetSwitchTabColor(openedTabId, false)
    GetInst("UIManager"):Close(tabDefine[openedTabId].openPanel)
  end
  self.view:SetActorVisible(false)
  self.model:Reset()
  IsHandleBuyBPCardSuccessCallBack = false
  GetInst("NewBattlePassPay"):RemoveGameEvent()
  GetInst("NewBattlePassPay"):CloseBPCardBuyStatusThread()
  self:RemoveEventListener()
end

function NewBattlePassCtrl:CloseBtn_OnClick()
  standReportEvent(55, "NEW_BP_TOP", "Close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "NewBattlePassCtrl"
  })
  if GetNewBpABResult() then
    GetInst("MiniUIManager"):CloseUI("MiniUIBattlePassCtrl")
  end
  ShowLobbyPage()
end

function NewBattlePassCtrl:SwitchTabBtn_OnClicked(tabId)
  self:RefreshBtnSize()
  local tabId = tabId or this:GetClientID()
  local openedTabId = self.model:GetOpenedUITabId()
  local tabDefine = self.define.TabDefine
  if openedTabId == tabId then
    return
  end
  if tabDefine[tabId] and tabDefine[tabId].openPanel then
    standReportEvent(55, "NEW_BP_TOP", tabDefine[tabId].reportName, "click")
    local closeUIName
    if openedTabId and tabDefine[openedTabId] then
      closeUIName = tabDefine[openedTabId].openPanel
      self.view:SetSwitchTabColor(openedTabId, false)
    end
    self.model:SetOpenedUITabId(tabId)
    self.view:SetSwitchTabColor(tabId, true)
    local param = {}
    if tabId == self.define.tabType.mission then
      param.groupType = self.define.groupType.week
    end
    if tabId == self.define.tabType.challenge then
      param.groupType = self.define.groupType.challenge
    end
    if GetNewBpABResult() and tabId == self.define.tabType.reward then
      local miniUIManager = GetInst("MiniUIManager")
      miniUIManager:OpenUI("battlepass", "miniui/miniworld/battlepass", "MiniUIBattlePassCtrl")
      if closeUIName and getglobal(closeUIName) then
        GetInst("UIManager"):Close(closeUIName)
      end
      return
    end
    self.view:SetActorVisible(false)
    self.view:SwitchBPDestailPanel(tabId)
    NewBattlePass_SwitchChildPanel(tabDefine[tabId].openPanel, closeUIName, param)
  end
  self:OnImgDown()
end

function NewBattlePassCtrl:BuyLevelBtn_OnClicked()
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

function NewBattlePassCtrl:GoToTaskBtn_OnClicked()
  standReportEvent(55, "NEW_BP_REWARD", "GetExperience", "click")
  self:SwitchTabBtn_OnClicked(self.define.tabType.mission)
end

function NewBattlePassCtrl:CheckBigRewardBtn_OnClicked()
  standReportEvent(55, "NEW_BP_TOP", "Preview", "click")
  GetInst("UIManager"):Open("NewBPSeasonShow")
end

function NewBattlePassCtrl:PlayContent_OnClicked()
  standReportEvent(55, "NEW_BP_TOP", "Expain", "click")
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = DefMgr:getStringDef(41072),
    textContent = DefMgr:getStringDef(50359)
  })
end

function NewBattlePassCtrl:RotateBtnMouseDown()
  local angle = self.view:GetActorPanelView():getRotateAngle()
  self.model:SetActorViewAngle(angle)
end

function NewBattlePassCtrl:RotateBtnMouseMove()
  local ActorPanelView = self.view:GetActorPanelView()
  local posX = ActorPanelView:getActorPosX()
  local posY = ActorPanelView:getActorPosY()
  local def = self.define.ShowSkinSetting
  if arg2 > posY - def.actorComparePos2 and arg2 < posY + def.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > def.actorCompareAngle then
      angle = angle - def.actorCompareAngle
    end
    if angle < -def.actorCompareAngle then
      angle = angle + def.actorCompareAngle
    end
    angle = angle + self.model:GetActorViewAngle()
    ActorPanelView:setRotateAngle(angle)
  end
end

function NewBattlePassCtrl:UpdateBPPlayerInfo()
  local openedTabId = self.model:GetOpenedUITabId()
  self.view:ShowSeasonInfo(openedTabId)
end

function NewBattlePassCtrl:BuyBPCardSuccessCallBack()
  local lockUI = self.view:GetDescPanelLockUI()
  if lockUI then
    threadpool:work(function()
      local angle = 20
      local index = 1
      while true do
        angle = angle - 2
        if angle <= 0 then
          break
        end
        index = index + 1
        lockUI:SetAngle(index % 2 == 1 and -1 * angle or angle)
        threadpool:wait(0.05)
      end
      lockUI:SetTexUV("icon_lock_small_k")
      local width, heigh = 27, 29
      local value = 0
      while true do
        lockUI:SetColor(255, 255, 255, 255 * (1 - value))
        lockUI:SetSize(width * (1 + value), heigh * (1 + value))
        threadpool:wait(0.01)
        value = value + 0.1
        if 1 < value then
          break
        end
      end
      lockUI:SetAngle(0)
      lockUI:SetSize(27, 29)
      lockUI:SetColor(255, 255, 255, 255)
      GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(false, true)
    end)
  end
end

function NewBattlePassCtrl:OnUpdate()
  local itemIcon = self.view:GetItemIcon()
  if itemIcon and itemIcon:IsShown() and not self.model:GetPauseWave() then
    local dir = 1
    local poxY = itemIcon:GetAnchorOffsetY()
    local poxX = itemIcon:GetAnchorOffsetX()
    if 40 < poxY then
      dir = -2
    elseif poxY <= 40 then
      dir = 2
    end
    itemIcon:SetAnchorOffset(poxX, poxY + dir)
  end
  local SeasonTime, SeasonTimeBig = self.view:GetSeasonTimeUI()
  if SeasonTime and SeasonTime:IsShown() or SeasonTimeBig and SeasonTimeBig:IsShown() then
    SeasonTimeBig:SetShadowColor(0, 0, 0)
    SeasonTimeBig:SetOutline(true)
    local seasonInfo = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
    if seasonInfo then
      local MINUTE = 60
      local HOUR = MINUTE * 60
      local DAY = HOUR * 24
      local interval = seasonInfo.EndTime - getServerTime()
      if interval <= 0 then
        ShowGameTipsWithoutFilter(GetS(70444))
        self:CloseBtn_OnClick()
        return
      end
      local day = math.floor(interval / DAY)
      local hour = math.floor(interval % DAY / HOUR)
      local minute = math.floor(interval % HOUR / MINUTE)
      local second = interval % MINUTE
      local str = ""
      if DAY < interval then
        str = day .. GetS(70436) .. hour .. GetS(70437)
      elseif HOUR < interval then
        str = hour .. GetS(70437) .. minute .. GetS(70438)
      else
        str = minute .. GetS(70438) .. second .. GetS(70439)
      end
      SeasonTime:SetText(GetS(70421, str))
      SeasonTimeBig:SetText(GetS(70421, str))
    end
  end
end

function NewBattlePassCtrl:HandleEvent()
  GetInst("NewBattlePassPay"):HandleEvent()
end

function NewBattlePassCtrl:PlayRoleSkinSound(soundPath)
  if self.define.roleSkinSoundThread then
    return
  end
  GetMusicManager():PlayBGMSound2D2DControl(soundPath, 1, false)
  GetMusicManager():SetMusicPause(true)
  self:CheckRoleSkinSoundPlaying(function()
    self:StopRoleSkinSound()
  end)
end

function NewBattlePassCtrl:StopRoleSkinSound()
  GetMusicManager():PlayBGMSound2D2DControl("", 1, false)
  GetMusicManager():SetMusicPause(false)
  if self.define.roleSkinSoundThread then
    threadpool:kick(self.define.roleSkinSoundThread)
    self.define.roleSkinSoundThread = nil
  end
end

function NewBattlePassCtrl:CheckRoleSkinSoundPlaying(finishCall)
  if self.define.roleSkinSoundThread then
    return
  end
  self.define.roleSkinSoundThread = threadpool:timer(60, 1, function()
    local isPlaying = GetMusicManager():IsBGMSound2D2DControlPlaying()
    if not isPlaying and finishCall then
      finishCall()
    end
  end)
end

function NewBattlePassCtrl:TestClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/C_Cardupgrade"
  })
  GetInst("MiniUIManager"):OpenUI("Comp_upgrade", "miniui/miniworld/C_Cardupgrade", "Comp_upgradeAutoGen")
end

function NewBattlePassCtrl:OnShowBP()
  NewBPAdvertMgr:ShowAdvertUI(true)
  self:OnImgDown()
end

function NewBattlePassCtrl:OnHideBP()
  NewBPAdvertMgr:ShowAdvertUI(false)
end

function NewBattlePassCtrl:OnImgDownLoad()
  self:OnImgDown()
end

function NewBattlePassCtrl:OnImgDown()
  GetInst("NewBattlePassDataManager"):SetPicOldUI(BPDownLoadImgType.levelIcon2, getglobal("NewBattlePassBPDestailPanelBigIcon"))
  GetInst("NewBattlePassDataManager"):SetPicOldUI(BPDownLoadImgType.Bg, getglobal("NewBattlePassBkg"))
end

function NewBattlePassCtrl:AddEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.BattlePass_OnScoreChange, self.OnScoreChange, self)
  eventMgr:register(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBattlePassCtrl:RemoveEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.BattlePass_OnScoreChange, self.OnScoreChange, self)
  eventMgr:unRegister(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBattlePassCtrl:OnScoreChange()
  self.view:RefreshExchangeScore()
end

function NewBattlePassCtrl:OnDefaultTab()
  self:SwitchTabBtn_OnClicked(self.define.tabType.reward)
  self:UpdateBPPlayerInfo()
end

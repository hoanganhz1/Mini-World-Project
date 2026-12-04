local BPMissionNavigator = Class("BPMissionNavigator")
local instance

function BPMissionNavigator:GetInst()
  if instance == nil then
    instance = ClassList.BPMissionNavigator.instance()
  end
  return instance
end

function BPMissionNavigator:Init()
  self.bpMissionGoto = {
    [301] = function()
      self:JumpToMailBind()
    end,
    [302] = function()
      self:JumpToShopAdvert()
    end,
    [303] = function()
      self:ShowPhtoneBindingAwardFrame(false)
    end,
    [305] = function()
      self:JumpToMapInfo()
    end,
    [307] = function()
      self:JumpToFriendMedal()
    end,
    [308] = function()
      self:JumpToShopRole()
    end,
    [309] = function()
      self:JumpToStatus()
    end,
    [310] = function()
      self:BattlePass_JumpToRainforest()
    end,
    [311] = function()
      self:BattlePass_JumpToRainforest()
    end,
    [312] = function()
      self:MiniLobbyFrameCenterHomeChest_OnClick()
    end,
    [313] = function()
      self:BattlePass_JumpToFriendCenter()
    end,
    [314] = function()
      self:JumpToMultiplayerHall(3)
    end,
    [315] = function()
      self:JumpToMultiplayerHall(1)
    end,
    [316] = function()
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
        JumpToMiniWorks()
      else
        getglobal("MiniWorksFrame"):Show()
        MiniworksGotoLabel(1)
      end
    end,
    [317] = function()
      EnterOwnHomeLand()
    end,
    [318] = function()
      JumpToLocalMap()
    end,
    [100] = function()
      GetInst("UIManager"):Open("AccountBind")
    end
  }
end

function BPMissionNavigator:GoTo(jumpID)
  if self.bpMissionGoto[jumpID] then
    self.bpMissionGoto[jumpID]()
    GetInst("UIManager"):Close("NewBattlePass")
    ShowLobbyPage()
    return
  end
  global_jump_ui(jumpID)
  GetInst("UIManager"):Close("NewBattlePass")
  ShowLobbyPage()
end

function BPMissionNavigator:JumpToMultiplayerHall(leftTabIndex)
  JumpToMultiplayer()
  threadpool:delay(1, function()
    RoomFrameLeftBtn_OnClick(leftTabIndex)
  end)
end

function BPMissionNavigator:JumpToMailBind()
  if 0 == AccountSafetyManage:GetBindEmailState() then
    if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
      NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BF, {
        type = NewAccountHelper.ACCOUNT_TAG_EMAIL,
        feature = NewAccountHelper.FEATURE_NORMAL,
        subFeature = NewAccountHelper.FEATURE_SUB_BIND
      })
    elseif _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
      OpenNewAlertPhoneBindPanel("Email", "Bind")
    else
      AccountFrameBindingEmailAcountBtn_OnClick()
    end
  end
end

function BPMissionNavigator:JumpToShopAdvert()
  if ns_shop_config2.battle_pass_sell and check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    if ns_shop_config2.battle_pass_sell.advertisement_jump and ns_shop_config2.battle_pass_sell.advertisement_jump == 0 then
      local adID = 29
      if t_ad_data.canShow(adID) then
        local curWatchADType, id = t_ad_data.getWatchADIDAndType(adID)
        if curWatchADType then
          local function adPlayFinish()
            threadpool:work(function()
              AccountManager:ad_finish(adID)
            end)
          end
          
          t_ad_data.curADCallBack = adPlayFinish
          Advertisement:request(curWatchADType, id, adID)
        end
      else
        ShowGameTips(GetS(4980), 3)
      end
    else
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.advert)
    end
  else
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.advert)
  end
end

function BPMissionNavigator:JumpToStatus()
  OpenNewPlayerCenter(AccountManager:getUin())
  ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabDynamic)
end

function BPMissionNavigator:JumpToMapInfo()
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local ret = recentlyOpenedWorldList:loadRecentlyPlayedMaps()
    if ret then
      local mapInfo = recentlyOpenedWorldList:GetWorldListRecentlyByIndex(0)
      if mapInfo then
        global_jump_ui(25, mapInfo.m_worldid)
        return
      end
    end
  end
  global_jump_ui(11)
end

function BPMissionNavigator:JumpToShopRole()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.role)
end

function BPMissionNavigator:JumpToFriendMedal()
  ReqPlayerDatas(recentPlaymate.playerUins, respGetPlaymate, recentPlaymate.playerUins, {usecache = false})
  MapDownloadReportMgr:SetFriendDownloadType(2)
  local toUin = AccountManager:getUin()
  if recentPlaymate.playerUins and recentPlaymate.playerUins[1] then
    toUin = recentPlaymate.playerUins[1]
  end
  OpenNewPlayerCenter(toUin)
  ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabAchievement)
end

function BPMissionNavigator:BattlePass_JumpToRainforest()
  JumpToLocalMap()
  CreateArchive_OnClick()
  CreateWorldFrameAdvancedSetBtn_OnClick()
  CreateWorldTabBtnTemplate_OnClick(2)
  SetRainForestRule()
end

function BPMissionNavigator:BattlePass_JumpToFriendCenter()
  ReqPlayerDatas(recentPlaymate.playerUins, respGetPlaymate, recentPlaymate.playerUins, {usecache = false})
  MapDownloadReportMgr:SetFriendDownloadType(2)
  local toUin = AccountManager:getUin()
  if recentPlaymate.playerUins and recentPlaymate.playerUins[1] then
    toUin = recentPlaymate.playerUins[1]
  end
  OpenNewPlayerCenter(toUin)
  ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabHome)
end

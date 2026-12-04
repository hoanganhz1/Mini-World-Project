local HomeMainCtrl = Class("HomeMainCtrl", ClassList.UIBaseCtrl)
local myglobal = _G.mnw_my_global

function HomeMainCtrl:Create(param)
  return ClassList.HomeMainCtrl.new(param)
end

function HomeMainCtrl:Init(param)
  self.define.ReportEvent = {
    "-",
    "PlayerInformation",
    "ShortcutPhrase",
    "QuickBackpack",
    "HomelandBackpack"
  }
  self.define.BtnDefine = {
    Top = {
      [1] = {
        isMasterShow = true,
        isNotMasterShow = true,
        isModifyShow = true,
        btnName = "MoreSetting",
        reportEvent = "Setting",
        name = "41162",
        xmlName = "operate",
        iconName = "icon_set"
      },
      [2] = {
        isNotMasterShow = true,
        btnName = "ReturnHome",
        reportEvent = "LeftFriendHomeland",
        name = "41172",
        xmlName = "common_icon",
        iconName = "icon_gohome_w"
      },
      [3] = {
        isMasterShow = true,
        btnName = "EditHome",
        reportEvent = "EditingMap",
        name = "41161",
        xmlName = "common_icon",
        iconName = "icon_renovation_w"
      },
      [4] = {
        isModifyShow = true,
        btnName = "SaveHome",
        reportEvent = "Save",
        name = "33128",
        xmlName = "common_icon",
        iconName = "icon_save_w"
      },
      [5] = {
        isMasterShow = true,
        isNotMasterShow = false,
        btnName = "RecordEvent",
        reportEvent = "EventLog",
        name = "41160",
        xmlName = "common_icon",
        iconName = "icon_events_w"
      },
      [6] = {
        isMasterShow = true,
        isNotMasterShow = true,
        btnName = "FriendChat",
        reportEvent = "HomelandChat",
        name = "4710",
        xmlName = "common_icon",
        iconName = "icon_friend_w"
      },
      [7] = {
        isMasterShow = true,
        isNotMasterShow = false,
        isModifyShow = true,
        btnName = "HomeShop",
        reportEvent = "HomelandShop",
        name = "41159",
        xmlName = "common_icon",
        iconName = "icon_home_shop_o"
      },
      [8] = {
        isMasterShow = true,
        isNotMasterShow = false,
        btnName = "HomeChest",
        reportEvent = "MyHomelandFruits",
        name = "41158",
        xmlName = "common_icon",
        iconName = "icon_home_fruit"
      }
    },
    MorePanel = {
      [1] = {
        isMasterShow = true,
        isNotMasterShow = true,
        btnName = "SysSetting",
        reportEvent = "SystemSetting",
        name = "41163",
        xmlName = "homechest",
        iconName = "icon_set_sys_y"
      },
      [2] = {
        isMasterShow = true,
        btnName = "HomeSetting",
        reportEvent = "HomelandSetting",
        name = "41164",
        xmlName = "homechest",
        iconName = "icon_set_homeland_y"
      },
      [3] = {
        isMasterShow = true,
        isNotMasterShow = true,
        btnName = "PeopleSetting",
        reportEvent = "MemberSetting",
        name = "41165",
        xmlName = "homechest",
        iconName = "icon_set_mem_y"
      },
      [4] = {
        isMasterShow = true,
        btnName = "WareHouse",
        reportEvent = "WarehouseSetting",
        name = "41166",
        xmlName = "homechest",
        iconName = "icon_box_y"
      },
      [5] = {
        isMasterShow = true,
        btnName = "PictureStore",
        reportEvent = "IllustratedHandbookSetting",
        name = "41167",
        xmlName = "homechest",
        iconName = "icon_handbook_y"
      },
      [6] = {
        isMasterShow = true,
        isNotMasterShow = true,
        btnName = "ShareHome",
        reportEvent = "ShareSetting",
        name = "41168",
        xmlName = "homechest",
        iconName = "icon_share_y"
      },
      [7] = {
        isNotMasterShow = true,
        btnName = "InformHome",
        reportEvent = "ReportHomeland",
        name = "41173",
        xmlName = "homechest",
        iconName = "icon_report_r"
      },
      [8] = {
        isMasterShow = true,
        isNotMasterShow = true,
        btnName = "ExitHome",
        reportEvent = "SignOut",
        name = "41171",
        xmlName = "homechest",
        iconName = "icon_track_r"
      }
    }
  }
  self.define.Notice = {
    Color = {
      [0] = "ffffff",
      [1] = "0aafff",
      [2] = "da6fff",
      [3] = "fa7a0f"
    }
  }
  self.define.harvestAnimTime = 0.6
  self.define.harvestAnimUpateTime = 0.02
  self.define.checkDuration = 2592000
  self.define.checkDeltaTime = 1
  self.define.checkPlayerSeq = nil
  self.define.lastRegionType = nil
  self.define.stayTime = 0
end

function HomeMainCtrl:Start()
  self.view.HomeMain:setUpdateTime(0.05)
  self:Register()
  self.view.harvestAnimLayer:setUpdateTime(0.03)
  self:InitHarvestAnim()
end

function HomeMainCtrl:CloseSomeUI()
  if IsInHomeLandMap() then
    if IsMiniLobbyShown() then
      HideMiniLobby()
    end
    if IsUIFrameShown("RoomFrame") then
      CloseRoomFrame()
    end
    if IsUIFrameShown("MiniWorksFrame") then
      getglobal("MiniWorksFrame"):Hide()
    end
    if IsUIFrameShown("HomelandStove") then
      getglobal("HomelandStove"):Hide()
    end
  end
end

function HomeMainCtrl:Refresh()
  self:CloseSomeUI()
  local isMaster = true
  local friendProfile
  local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  local friendLevel = GetInst("HomeLandDataManager"):GetFriendHomeLevel()
  if AccountManager:getMultiPlayer() > 0 then
    local roomOwner = WorldMgr:getRealOwnerUin()
    if IsRoomOwner() then
      friendUin = 0
    elseif not friendUin or friendUin == 0 or friendUin ~= roomOwner then
      friendUin = roomOwner
      if 0 < friendUin then
        local function callback(ret, transdata)
          if not ret or ret.ret ~= 0 then
            HomeLandTestLog("hfb test -- \229\136\171\228\186\186\229\174\182\229\155\173\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
            
            return
          end
          GetInst("HomeLandDataManager"):SetCurVisiteHomeMapUin(friendUin)
          GetInst("HomeLandDataManager"):GetProfileByUin(friendUin)
          GetInst("HomeLandDataManager"):SetCurVisiteHomeMapData(ret)
          threadpool:delay(1, function()
            GetInst("UIManager"):GetCtrl("HomeMain"):Refresh()
          end)
          GetInst("HomeLandService"):ReqFriendAllPetInfo(nil, friendUin)
        end
        
        GetInst("HomeLandService"):ReqManorData("all", callback, friendUin)
        return
      end
    end
  end
  GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(1)
  local homelevel, homeExp = 0, 0
  if friendUin and 0 < friendUin then
    isMaster = false
    GetInst("HomeLandService"):EnterFriendHomeEventReport(friendUin)
    friendProfile = GetInst("HomeLandDataManager"):GetProfileByUin(friendUin)
    homelevel = GetInst("HomeLandDataManager"):GetFriendHomeLevel()
    homeExp = GetInst("HomeLandDataManager"):GetFriendHomeExp()
  else
    friendProfile = GetInst("HomeLandDataManager"):GetProfileByUin(AccountManager:getUin())
    homelevel = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    homeExp = GetInst("HomeLandDataManager"):GetMasterHomeExp()
    ShowHomeLandFirstGift()
  end
  local value, level = self:GetExpProgressValue(homelevel, homeExp)
  self.view:UpdateLevelProgress(value, level)
  local isModify = false
  if CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() then
    isModify = true
  end
  local isNeedReport = GetInst("HomeLandDataManager"):IsNeedReportMainUIEvent()
  if isNeedReport then
    local isReturnMode = self.model:IsReturnFromFriendHome()
    if not (not self.model:isFirstEnterHomeLand() and isMaster) or isReturnMode then
      if not isMaster then
        StopCalcStayInHomeLandMapTime()
      end
      if isReturnMode then
        self.model:SetReturnFromFriendHome(false)
      end
      StartCalcStayInHomeLandMapTime()
      GetInst("HomeLandDataManager"):SetLeaveHomeClick("")
    end
    GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(false)
    self:ReportViewEvent(isModify and "MAP" or "CONTAINER", friendUin, friendLevel, homelevel)
  end
  if GetInst("HomeLandDataManager"):isReEnterHomeland() ~= false then
    GetInst("HomeLandDataManager"):ResetAllStayFriendHomelandTime()
    GetInst("HomeLandDataManager"):setReEnterHomeland(false)
    StartCalcHomelandTotalTime()
  end
  if friendUin and 0 < friendUin then
    standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "-", "view")
    StopCalcFriendHomelandTime()
    StartCalcFriendHomelandTime()
  end
  if isModify then
    StopCalcHomelandGameMakerModeTime()
    StartCalcHomelandGameMakerModeTime()
  end
  self.view:SetHomeMainVisible(true)
  self.view:UpdateUI(isMaster, isModify, friendUin, friendProfile, isNeedReport)
  InitOwnHomeLandMap()
  self:DoCheckNeedHideView()
  if not isMaster then
    if not self.model:isShowWelcomeTip() then
      local nickname = friendProfile and friendProfile.RoleInfo and friendProfile.RoleInfo.NickName
      if nickname then
        threadpool:delay(1, function()
          ShowGameTips(GetS(41502, nickname or ""))
          self.model:setShowWelcomeTip(true)
        end)
      end
    end
  elseif not self.model:isFirstEnterHomeLand() then
    threadpool:delay(0.1, function()
      self:RefreshModeSysTextWhenFirstEnter()
    end)
  end
  CheckAndUpdateMasterHomeMapData()
  CheckAndUpdateMyBackpackData()
  self:CheckPlayerOn()
  if self.model:isFirstEnterHomeLand() then
    threadpool:delay(5, RefreshHomeChestFruitWater)
  else
    RefreshHomeChestFruitWater()
  end
  if not IsMyHomeMap() then
    HomeLandGuideTaskCall("RealClose")
    threadpool:delay(3, function()
      HomelandCallModuleScript("HomelandFarmModule", "initFarmlandUnlockSign", GetS(41508))
    end)
  end
end

function HomeMainCtrl:ReportViewEvent(cid, friendUin, friendLevel, homelevel)
  if (not friendUin or not (0 < friendUin)) and homelevel then
    Homeland_StandReportSingleEvent(cid, "HomelandLevel", "view", {standby1 = homelevel})
  end
  for i = 1, #self.define.ReportEvent do
    if friendUin and 0 < friendUin and self.define.ReportEvent[i] == "PlayerInformation" then
      Homeland_StandReportSingleEvent(cid, "FriendPlayerInformation", "view", {standby1 = friendUin, standby2 = friendLevel})
    else
      Homeland_StandReportSingleEvent(cid, self.define.ReportEvent[i], "view")
    end
  end
end

function HomeMainCtrl:CloseUiByName(uiName)
  local ctrl = GetInst("UIManager"):GetCtrl(uiName)
  if ctrl then
    if uiName == "HomelandShop" then
      ctrl:CloseBtnClicked()
    else
      GetInst("UIManager"):Close(uiName)
    end
  else
    local ui = getglobal(uiName)
    if ui and ui:IsShown() then
      ui:Hide()
    end
  end
end

function HomeMainCtrl:DoCheckNeedHideView()
  local t = {
    "FriendChatFrame",
    "GamePopUpsFrame",
    "SwitchAccountUI",
    "IdentityNameAuth"
  }
  for _, uiName in pairs(t) do
    self:CloseUiByName(uiName)
  end
end

function HomeMainCtrl:RefreshModeSysTextWhenFirstEnter()
  local txt
  if CurWorld then
    if CurWorld:isGameMakerMode() then
      txt = GetS(3241)
    elseif CurWorld:isGameMakerRunMode() then
      txt = GetS(3240)
    end
  end
  if txt then
    ChatContentFrameEvent(nil, 2, "", txt)
  end
end

function HomeMainCtrl:Reset()
  getglobal("HomeChatContentFrame"):Hide()
  getglobal("HomelandFarmTipFrame"):Hide()
  self.view:SetHomeMainVisible(false)
  self:CheckPlayerOff()
end

function HomeMainCtrl:Register()
  self:AddGameEvent()
end

function HomeMainCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.HomelandChangeFarmLand, function(context)
    NewEventBridgeOldEvent(GameEventType.HomelandChangeFarmLand, context)
    arg1 = GameEventType.HomelandChangeFarmLand
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.HomeNpcOpen, function(context)
    NewEventBridgeOldEvent(GameEventType.HomeNpcOpen, context)
    arg1 = GameEventType.HomeNpcOpen
    threadpool:work(function()
      self:HandleEvent()
    end)
  end)
end

function HomeMainCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  local openUiName
  if eventName == "GE_HOMENPC_OPEN" then
    local type = eventData.body.npcInfo.openType
    local npcId = eventData.body.npcInfo.npcId
    print("HomeMainFrame_OnEvent", type)
    if IsMyHomeMap() and CurWorld:isGameMakerMode() then
      local def = DefMgr:getHomeNpcDefByIndex(type, 0)
      if def.InteractiveSwitch == 0 then
        ShowGameTipsWithoutFilter(GetS(41505))
        return
      end
    end
    if CheckHomeLandGuideTaskCall(type) then
      return
    end
    if type == HOMELAND_NPC_BUSINESS then
      local businessManInfo = GetInst("HomeLandDataManager"):GetBusinessManInfo()
      local infoTime = businessManInfo and businessManInfo.getTime or 0
      local iNowTime = AccountManager:getSvrTime()
      local infoDay = math.floor(infoTime / 86400)
      local nowDay = math.floor(iNowTime / 86400)
      if nowDay ~= infoDay or 86400 <= iNowTime - infoTime then
        local function callback(businessInfo)
          if businessInfo then
            businessInfo.getTime = AccountManager:getSvrTime()
            
            GetInst("HomeLandDataManager"):UpdateBusinessManInfo(businessInfo)
            if businessInfo.NpcID ~= businessManInfo.NpcID then
              HomelandCallModuleScript("HomelandNpcModule", "updateMysticalBusinessMan", businessInfo.NpcID or 0)
            end
            GetInst("UIManager"):Open("MysticalShop")
          end
        end
        
        local opUin = 0
        if not IsMyHomeMap() then
          opUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
        end
        GetInst("HomeLandService"):ReqMysticalBusinessManInfo(opUin, callback)
      else
        GetInst("UIManager"):Open("MysticalShop")
      end
      openUiName = "MysticalShop"
      if IsMyHomeMap() then
        if CurWorld:isGameMakerMode() then
          standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "MysteriousBusinessman", "click")
        elseif CurWorld:isGameMakerRunMode() then
          standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "MysteriousBusinessman", "click", {
            standby1 = (businessManInfo.NpcID == 39201 and {"1"} or {"2"})[1]
          })
        end
      end
    elseif type == HOMELAND_NPC_SHOP then
      GetInst("UIManager"):Open("HomelandShop", {selectType = 7})
      openUiName = "HomelandShop"
      if CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "HomelandShopNPC", "click")
      end
    elseif type == HOMELAND_NPC_HOMECHEST then
      self:ReportEventHandle("MyHomelandFruitsNPC")
      JumpToHomeChest()
      local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
      if friendUin and 0 < friendUin then
        EnterFriendHomeLandChestUin = friendUin
      else
        EnterFriendHomeLandChestUin = nil
      end
    elseif type == HOMELAND_NPC_PETDRAW then
      if CurWorld:isGameMakerMode() then
        ShowGameTipsWithoutFilter(GetS(41505))
        return 0
      end
      GetInst("UIManager"):Open("HomelandShop", {selectType = 5})
      openUiName = "HomelandShop"
      if CurWorld:isGameMakerMode() then
        standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "PetBusinessman", "click")
      elseif CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "PetBusinessman", "click")
      end
    elseif type == HOMELAND_NPC_PETEXPEDITION then
      if HomeLandGuideTaskCall("CheckShowTaskDialog", 8) then
        return
      end
      if CurWorld:isGameMakerMode() then
        ShowGameTipsWithoutFilter(GetS(41505))
        return 0
      end
      
      local function callback(data, explore_list)
        GetInst("HomeLandDataManager"):SetAllExploreMapData(data)
        GetInst("HomeLandDataManager"):SetAllExploreMapPastState(explore_list)
        GetInst("UIManager"):Open("PetExplore", {enterUIName = ""})
        local ctrl = GetInst("UIManager"):GetCtrl("PetExplore")
        if ctrl then
          ctrl:DoGuideTask()
        end
        HomelandCallModuleScript("HomelandPetModule", "ClearHomeLandPetExplore")
        for i, v in ipairs(data) do
          local exploredata = PetExploreData()
          exploredata.PetServerID = v.pet_server_id
          exploredata.TotalExploreTime = v.total_explore_time
          exploredata.ExploreTime = v.explore_time
          HomelandCallModuleScript("HomelandPetModule", "updateHomeLandPetExploreList", v.pet_server_id, exploredata)
        end
      end
      
      if not IsMyHomeMap() then
        local uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
        GetInst("HomeLandService"):ReqAllPetExploreInfo(callback, uin)
      else
        GetInst("HomeLandService"):ReqAllPetExploreInfo(callback)
      end
      if CurWorld:isGameMakerMode() then
        standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "PetExpeditionLeader", "click")
      elseif CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "PetExpeditionLeader", "click")
      end
    elseif type == HOMELAND_NPC_ARCHIVE then
      GetInst("UIManager"):Open("HomelandArchive")
      openUiName = "HomelandArchive"
      if CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "IllustratedHandbookNPC", "click")
      end
    elseif type == HOMELAND_NPC_HACIENDA then
      HomeLandShowNpcDialogueFrame(npcId)
    elseif type == HOMELAND_NPC_RANCH then
      HomeLandShowNpcDialogueFrame(npcId)
    elseif type == HOMELAND_NPC_SMITH then
      HomeLandShowNpcDialogueFrame(npcId)
    elseif type == HOMELAND_NPC_COOK then
      HomeLandShowNpcDialogueFrame(npcId)
    end
    if openUiName then
      self:AddOpenUiCtrlName(openUiName)
    end
  elseif eventName == "GE_HOMELAND_CHANGEFARMLAND" then
    local farmlandID = eventData.body.changeFarmland.farmlandID
    local stage = eventData.body.changeFarmland.stage
    HomelandFarm_autoChangeFarmlandState(farmlandID, stage)
  end
end

function HomeMainCtrl:OpenStore()
  if CurWorld:isGameMakerMode() then
    ShowGameTipsWithoutFilter(GetS(41505))
    return 0
  end
  if CurWorld:isGameMakerMode() then
    standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "FarmBusinessman", "click")
  elseif CurWorld:isGameMakerRunMode() then
    standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "FarmBusinessman", "click")
  end
end

function HomeMainCtrl:OpenFarmStore()
  self:OpenStore()
  GetInst("UIManager"):Open("FarmShop", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.FarmStore
  })
  self:AddOpenUiCtrlName("FarmShop")
end

function HomeMainCtrl:OpenProcessingManure()
  self:OpenStore()
  GetInst("UIManager"):Open("HomelandFodder", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.Manure
  })
  self:AddOpenUiCtrlName("HomelandFodder")
end

function HomeMainCtrl:OpenProcessingFodder()
  self:OpenStore()
  GetInst("UIManager"):Open("HomelandFodder", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder
  })
  self:AddOpenUiCtrlName("HomelandFodder")
end

function HomeMainCtrl:OpenRanchStore()
  self:OpenStore()
  if CurWorld:isGameMakerMode() then
    ShowGameTipsWithoutFilter(GetS(41505))
    return 0
  end
  if IsMyHomeMap() and HomeLandGuideTaskCall("CheckShowTaskDialog", 6) then
    return
  end
  GetInst("UIManager"):Open("FarmShop", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.RanchStore
  })
  self:AddOpenUiCtrlName("FarmShop")
end

function HomeMainCtrl:OpenCookStore()
  self:OpenStore()
  GetInst("UIManager"):Open("FarmShop", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore
  })
  self:AddOpenUiCtrlName("FarmShop")
end

function HomeMainCtrl:OpenMenuStore()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("main_menu", "miniui/miniworld/homechest", "MiniUIHomelandMenuMain")
  self:AddOpenUiCtrlName("MenuStore")
end

function HomeMainCtrl:OpenCooking()
  if HomeLandGuideTaskCall("CheckShowTaskDialog", 12) then
    return
  end
  if CurWorld:isGameMakerMode() then
    ShowGameTipsWithoutFilter(GetS(41505))
    return 0
  end
  GetInst("UIManager"):Open("HomelandStove")
  self:AddOpenUiCtrlName("HomelandStove")
  if IsMyHomeMap() then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "CookingBench", "click")
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "CookingBench", "click")
    end
  else
    standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "CookingBench", "click")
  end
end

function HomeMainCtrl:OpenMaking()
  if HomeLandGuideTaskCall("CheckShowTaskDialog", 14) then
    return
  end
  GetInst("UIManager"):Open("HomeProducer")
  self:AddOpenUiCtrlName("HomeProducer")
  if IsMyHomeMap() then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "ProductionStage", "click")
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "ProductionStage", "click")
    end
  else
    standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "ProductionStage", "click")
  end
end

function HomeMainCtrl:openMaterialStore()
  if HomeLandGuideTaskCall("CheckShowTaskDialog", 14) then
    return
  end
  GetInst("UIManager"):Open("FarmShop", {
    id = GetInst("HomeLandConfig").define.interfaceIdCfg.SmithStore
  })
  self:AddOpenUiCtrlName("FarmShop")
end

function HomeMainCtrl:UpdateHomeExpAndLevel(exp)
  local level = 1
  local totalExp = exp == nil and 0 or exp
  level = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
  totalExp = totalExp + GetInst("HomeLandDataManager"):GetMasterHomeExp()
  GetInst("HomeLandDataManager"):SetMasterHomeExp(totalExp)
  if 0 < exp then
    ShowGameTips(GetS(373) .. "+" .. exp)
  end
  if IsUIFrameShown("HomeLevel") then
    return
  end
  local timestr = os.date("%Y-%m-%d %H:%M:%S", os.time())
  print("GetExpProgressValue level = " .. level .. ", totalExp = " .. totalExp .. ", addExp = " .. exp .. ", time = " .. timestr)
  local value, nextLevel = self:GetExpProgressValue(level, totalExp)
  local curValue = self.view.ProcessBar:GetValue() / 100
  local targetValue = level < nextLevel and 1 or value
  if IsMyHomeMap() then
    self.view:UpdateLevelProgress(targetValue, level)
  end
  if level < nextLevel then
    print("From Level " .. level .. " Upgrate To NextLevel " .. nextLevel)
    GetInst("HomeLandDataManager"):SetMasterHomeLevel(nextLevel)
    GetInst("UIManager"):Open("HomeLevel")
    GetInst("UIManager"):GetCtrl("HomeLevel"):UpdateHomeLevel(level, nextLevel)
  end
end

function HomeMainCtrl:GetExpProgressValue(level, totalExp)
  local value = 0
  if level < DefMgr:getHomeLevelDefNum() then
    local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
    local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level + 1)
    if curLevelInfo and nextLevelInfo and nextLevelInfo.Exp then
      value = (totalExp - curLevelInfo.Exp) / (nextLevelInfo.Exp - curLevelInfo.Exp)
    end
    if 1 <= value then
      level = level + 1
      local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
      local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level + 1)
      if curLevelInfo and nextLevelInfo and nextLevelInfo.Exp then
        value = (totalExp - curLevelInfo.Exp) / (nextLevelInfo.Exp - curLevelInfo.Exp)
      end
    end
  end
  print("value = " .. value .. ", nextLevel = " .. level)
  return value, level
end

function HomeMainCtrl:HeadBtn_OnClick()
  local playerUin = AccountManager:getUin()
  local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  if friendUin and 0 < friendUin then
    playerUin = friendUin
  end
  SearchPlayerByUin(playerUin)
end

function HomeMainCtrl:MoreSetting_OnClick()
  self:ReportEventHandle("Setting")
  self.view:SetMorePanelVisible(true)
  if CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() then
    standReportEvent("601", "MINI_MY_HOMELAND_EDIT_SETTING", "SignOut", "view")
  else
    local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if friendUin and 0 < friendUin then
      standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_SETTING", "SignOut", "view")
    end
  end
end

function HomeMainCtrl:IsMorePanelVisible()
  return self.view.MorePanel:IsShown()
end

function HomeMainCtrl:ReturnHome_OnClick()
  if IsInHomeLandMap() then
    GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
    self.model:SetReturnFromFriendHome(true)
    StopCalcStayInHomeLandMapTime()
    StopCalcFriendHomelandTime()
    local diff = GetInst("HomeLandDataManager"):GetEnterGameMakerRunModeTime()
    Homeland_StandReportSingleEvent("CONTAINER", "LeftFriendHomeland", "click", {standby1 = diff})
    local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if friendUin and 0 < friendUin then
      local d = GetInst("HomeLandDataManager"):GetAllEnterFriendHomelandTime()
      local t = 0
      for k, v in pairs(d) do
        t = t + v
      end
      standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "Back", "click", {
        standby1 = tostring(GetInst("HomeLandDataManager"):GetEnterFriendHomelandTime(friendUin)),
        standby2 = t
      })
    end
    GetInst("UIManager"):Close(self.define.uiName)
    setReportParamsCache("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "Back", g_stat_game_src.home_back)
    EnterOwnHomeLand()
  end
end

function HomeMainCtrl:EditHome_OnClick()
  self:ReportEventHandle("EditingMap")
  if IsInHomeLandMap() and CurWorld and CurWorld:isGameMakerRunMode() then
    self.model:setFirstEnterHomeLand(false)
    HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
    local uin = AccountManager:getUin()
    local owid = gFunc_GetHomeGardenWorldIDByUin(uin)
    
    local function respBackpackDataCallback(ret, userdata)
      if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_BAG_PACKAGE then
        HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\232\131\140\229\140\133\230\149\176\230\141\174")
        EnterHomeLandInfo = {}
        HideHomeLandLoading(true)
        return
      end
      if not ret or ret.ret ~= 0 then
        HomeLandTestLog("hfb test -- \229\174\182\229\155\173\232\131\140\229\140\133\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
        EnterHomeLandInfo = {}
        HideHomeLandLoading(true)
        return
      end
      if CurWorld and CurWorld.isGameMakerRunMode and CurWorld:isGameMakerRunMode() then
        ChangeGameModeBtn_OnClick()
        GetInst("UIManager"):Close(self.define.uiName)
        EnterHomeLandInfo.step = HomeLandInterativeStep.ENTER_WORLD_SINGLE
        ExitHomeLandAndTurnToNextOperate()
        GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
      end
    end
    
    ShowHomeLandLoading()
    EnterHomeLandInfo = {
      uin = uin,
      owid = owid,
      step = HomeLandInterativeStep.GET_BAG_PACKAGE
    }
    GetInst("HomeLandService"):ReqAllBackpackData(respBackpackDataCallback)
  end
end

function HomeMainCtrl:SaveHome_OnClick()
  GetInst("HomeLandDataManager"):SetLeaveHomeClick("save")
  GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
  self.model:setFirstEnterHomeLand(false)
  self:SaveHomeLand()
  GetInst("HomeLandGuideTaskManager"):CheckBuildingMapSave()
end

function HomeMainCtrl:SaveHomeLand(justSave)
  if IsInHomeLandMap() and CurWorld and CurWorld:isGameMakerMode() then
    StopCalcHomelandGameMakerModeTime()
    HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", false)
    local uin = AccountManager:getUin()
    local owid = gFunc_GetHomeGardenWorldIDByUin(uin)
    
    local function respBackpackDataCallback(ret, userdata)
      if not EnterHomeLandInfo or EnterHomeLandInfo.step ~= HomeLandInterativeStep.GET_BAG_PACKAGE then
        HomeLandTestLog("hfb test -- \230\137\167\232\161\140\230\173\165\233\170\164\228\184\141\229\175\185--\232\142\183\229\143\150\232\131\140\229\140\133\230\149\176\230\141\174")
        EnterHomeLandInfo = {}
        HideHomeLandLoading(true)
        return
      end
      if not ret or ret.ret ~= 0 then
        HomeLandTestLog("hfb test -- \229\174\182\229\155\173\232\131\140\229\140\133\228\191\161\230\129\175\230\139\137\229\143\150\229\164\177\232\180\165")
        EnterHomeLandInfo = {}
        HideHomeLandLoading(true)
        return
      end
      if CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() then
        GetInst("UIManager"):Close(self.define.uiName)
        EnterHomeLandInfo.step = HomeLandInterativeStep.TRANVERSE_CHUNK
        HomelandCallModuleScript("HomelandCommonModule", "setTranverseChunkSwitch", true)
        ShowHomeLandLoading()
        HomeLandTestLog("hfb test -- \230\137\171trunk")
      end
    end
    
    ShowHomeLandLoading()
    EnterHomeLandInfo = {
      uin = uin,
      owid = owid,
      step = HomeLandInterativeStep.GET_BAG_PACKAGE,
      justSave = justSave
    }
    GetInst("HomeLandService"):ReqAllBackpackData(respBackpackDataCallback)
  end
end

function HomeMainCtrl:RecordEvent_OnClick()
  self:ReportEventHandle("EventLog")
  local uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  if not uin or uin == 0 then
    uin = WorldMgr:getRealOwnerUin()
  end
  if not uin or uin == 0 then
    uin = AccountManager:getUin()
  end
  
  local function call_back(ret)
    if ret and ret.ret == 0 and ret.comm_data then
      GetInst("UIManager"):Open("HomeEventRecord")
      GetInst("UIManager"):GetCtrl("HomeEventRecord"):UpdateUI(ret.comm_data)
    end
  end
  
  GetInst("HomeLandService"):ReqManorData("event_all", call_back, uin)
end

function HomeMainCtrl:FriendChat_OnClick()
  self:ReportEventHandle("HomelandChat")
  Homeland_StandReportSingleEvent("CHAT", "-", "view")
  GetInst("UIManager"):Open("HomeLandChat")
  self:AddOpenUiCtrlName("HomeLandChat")
end

function HomeMainCtrl:HomeShop_OnClick()
  self:ReportEventHandle("HomelandShop")
  GetInst("UIManager"):Open("HomelandShop", {selectType = 7})
  self:AddOpenUiCtrlName("HomelandShop")
end

function HomeMainCtrl:HomeChest_OnClick()
  self:ReportEventHandle("MyHomelandFruits")
  JumpToHomeChest()
end

function HomeMainCtrl:SysSetting_OnClick()
  self:ReportEventHandle("SystemSetting", true)
  self:CloseMorePanel_OnClick()
  GameSet_OnClick()
end

function HomeMainCtrl:MorePanel_OnShow()
  Homeland_StandReportSingleEvent("SETTING", "-", "view")
  ClientCurGame:setOperateUI(true)
end

function HomeMainCtrl:MorePanel_OnHide()
  ClientCurGame:setOperateUI(false)
end

function HomeMainCtrl:HomeSetting_OnClick()
  self:ReportEventHandle("HomelandSetting", true)
  self:CloseMorePanel_OnClick()
  GetInst("UIManager"):Open("HomeLandSysSet", {
    online_access = GetInst("HomeLandDataManager"):GetMasterOnLineAccess()
  })
  self:AddOpenUiCtrlName("HomeLandSysSet")
end

function HomeMainCtrl:PeopleSetting_OnClick()
  self:ReportEventHandle("MemberSetting", true)
  self:CloseMorePanel_OnClick()
  getglobal("RoomUIFrame"):Show()
  self:AddOpenUiCtrlName("RoomUIFrame")
end

function HomeMainCtrl:HomeProducer_OnClick()
  GetInst("UIManager"):Open("HomeProducer")
  self:AddOpenUiCtrlName("HomeProducer")
end

function HomeMainCtrl:WareHouse_OnClick()
  self:ReportEventHandle("WarehouseSetting", true)
  self:CloseMorePanel_OnClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.warehouse)
end

function HomeMainCtrl:PictureStore_OnClick()
  self:ReportEventHandle("IllustratedHandbookSetting", true)
  GetInst("UIManager"):Open("HomelandArchive")
  self:AddOpenUiCtrlName("HomelandArchive")
  self:CloseMorePanel_OnClick()
end

function HomeMainCtrl:ShareHome_OnClick()
  self:ReportEventHandle("ShareSetting", true)
  self:CloseMorePanel_OnClick()
  GongNengFrameScreenshotBtn_OnClick("Home")
end

function HomeMainCtrl:ExitHome_OnClick()
  self:CloseMorePanel_OnClick()
  if IsInHomeLandMap() and CurWorld and CurWorld:isGameMakerMode() then
    GetInst("HomeLandDataManager"):SetLeaveHomeClick("quit")
    self:SaveHomeLand(true)
  else
    GetInst("HomeLandDataManager"):SetNeedReportMainUIEvent(true)
    StopCalcStayInHomeLandMapTime()
    StopCalcFriendHomelandTime()
    StopCalcHomelandTotalTime()
    StopCalcHomelandGameMakerModeTime()
    GetInst("HomeLandDataManager"):setReEnterHomeland(true)
    local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    if friendUin and 0 < friendUin then
      local d = GetInst("HomeLandDataManager"):GetAllEnterFriendHomelandTime()
      local t = 0
      for k, v in pairs(d) do
        t = t + v
      end
      Homeland_StandReportSingleEvent("SETTING", "SignOut", "click", {
        standby1 = tostring(GetInst("HomeLandDataManager"):GetEnterFriendHomelandTime(friendUin)),
        standby2 = tostring(t),
        standby3 = tostring(GetInst("HomeLandDataManager"):GetEnterHomelandTime())
      })
    else
      local diff = GetInst("HomeLandDataManager"):GetEnterGameMakerRunModeTime()
      Homeland_StandReportSingleEvent("SETTING", "SignOut", "click", {standby1 = diff})
    end
    GetInst("HomeLandDataManager"):SetEnterGameMakerModeTime(0)
    self:QuitHomeLand()
  end
  self.model:setFirstEnterHomeLand(true)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "HomeLand"})
end

function HomeMainCtrl:GotoMainMenu()
  if IsInHomeLandMap() then
    HomelandCallModuleScript("HomelandCommonModule", "leaveHomeland")
  end
  if IsUIFrameShown("PcGuideKeySightMode") then
    getglobal("PcGuideKeySightMode"):Hide()
  end
  threadpool:work(function()
    GoToMainMenu()
  end)
end

function HomeMainCtrl:InformHome_OnClick()
  self:ReportEventHandle("ReportHomeland", true)
  if RoomUIFrameReportBtn_OnClick then
    RoomUIFrameReportBtn_OnClick()
  end
end

function HomeMainCtrl:CloseMorePanel_OnClick()
  self:ReportEventHandle("Close", true)
  self.view:SetMorePanelVisible(false)
end

function HomeMainCtrl:FriendBtn_OnClick()
  self:ReportEventHandle("HomelandFriendsList")
  getglobal("HomeChestFrameFriend"):Show()
end

function HomeMainCtrl:ShowOrHideHomeLevelBtn_OnClick()
  local friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  local isMaster = true
  if friendUin and 0 < friendUin then
    isMaster = false
  end
  self.view:UpdateHomeLevelTips(isMaster)
end

function HomeMainCtrl:QuitHomeLand()
  if IsInHomeLandMap() then
    self.model:setShowWelcomeTip(false)
    self:DoCloseOpenUi()
    if getglobal("HomeChestFrameFriend"):IsShown() then
      getglobal("HomeChestFrameFriend"):Hide()
    end
    HomeSysMsg = {}
    ClearGameTips()
    GetInst("UIManager"):Close(self.define.uiName)
    CleanPrayInfo()
    if IsRoomOwner() then
      threadpool:work(function()
        AccountManager:sendToClientKickInfo(2)
        threadpool:wait(0.5)
        self:GotoMainMenu()
      end)
    else
      self:GotoMainMenu()
    end
  end
end

function HomeMainCtrl:OnUpdate()
  if not HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorld") then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  if not (self.view and self.view.HomeMain) or not self.view.HomeMain:IsShown() then
    return
  end
  if not self.myLastUpdateTime then
    self.myLastUpdateTime = 0
  end
  if not self.myCurUpdateTime then
    self.myCurUpdateTime = 0
  end
  self.myCurUpdateTime = self.myCurUpdateTime + arg1
  local richFrame = self.view.NoticeFrame
  if richFrame and richFrame:IsShown() then
    local rich = self.view.NoticeText
    if rich then
      local speed = 2
      local disx = rich:GetDispPosX() + speed
      rich:SetDispPosX(disx)
      local curPosX = rich:GetDispPosX()
      local lineWidth = rich:getLineWidth(0)
      if 0 < lineWidth and curPosX > lineWidth and self.isPlayPrizeNotice then
        self.isPlayPrizeNotice = false
      end
    end
  end
  if self.myCurUpdateTime - self.myLastUpdateTime > 1 then
    self:DoBtnFriendRedTagLogic()
    self:DoPrizeNoticeLogic()
    self.myLastUpdateTime = self.myCurUpdateTime
  end
end

function HomeMainCtrl:DoPrizeNoticeLogic()
  local TimeInterval = Homeland_GetReqGetDrawNoticeIntervalList()
  if self.prizeNoticeTimeCount == nil then
    self.prizeNoticeTimeCount = 0
    self.tmpTimeIntervalCnt = 1
  end
  if self.curPrizeNoticeIdx == nil then
    self.curPrizeNoticeIdx = 1
  end
  if self.isPlayPrizeNotice then
    return
  end
  local noticeData = GetInst("HomeLandDataManager"):GetPrizeNotices()
  local noticeList = noticeData.notis or {}
  if 0 < #noticeList then
    local notice = noticeList[self.curPrizeNoticeIdx]
    if notice then
      local text = self:makePrizeNoticeShowText(notice)
      local uiTextobj = self.view.NoticeText
      if uiTextobj and text and 0 < string.len(text) then
        self.isPlayPrizeNotice = true
        local tWidth = 438
        uiTextobj:resizeRect(uiTextobj:GetTextExtentWidth(text), 20)
        uiTextobj:SetText(text)
        uiTextobj:SetDispPosX(-tWidth)
        uiTextobj:SetWidth(tWidth)
        if not self.view.NoticeFrame:IsShown() then
          self.view.NoticeFrame:Show()
        end
      end
      self.curPrizeNoticeIdx = self.curPrizeNoticeIdx + 1
      return
    else
      self.curPrizeNoticeIdx = 1
      self.isPlayPrizeNotice = false
      GetInst("HomeLandDataManager"):SetPrizeNotices({
        notis = {},
        pos = noticeData.pos or 0
      })
      if self.view.NoticeFrame:IsShown() then
        self.view.NoticeFrame:Hide()
      end
    end
  end
  self.prizeNoticeTimeCount = self.prizeNoticeTimeCount + 1
  local interval = TimeInterval[self.tmpTimeIntervalCnt] or TimeInterval[#TimeInterval]
  if interval <= self.prizeNoticeTimeCount and self.isPlayPrizeNotice ~= true then
    Homeland_ReqGetDrawNotice(2, noticeData.pos, function()
      local noticeData = GetInst("HomeLandDataManager"):GetPrizeNotices()
      local noticeList = noticeData.notis or {}
      if 0 < #noticeList then
        self.tmpTimeIntervalCnt = 1
      else
        self.tmpTimeIntervalCnt = self.tmpTimeIntervalCnt + 1
      end
    end)
    self.prizeNoticeTimeCount = 0
  end
end

function HomeMainCtrl:makePrizeNoticeShowText(notice)
  local text = ""
  if notice then
    local name = notice.name or ""
    local itemId = notice.itemId or 0
    local itemNum = notice.itemNum or 0
    local itemQuality = 0
    local itemdef = ItemDefCsv:get(itemId)
    local homeDef = DefMgr:getHomeItemDef(itemId)
    if itemdef and homeDef and homeDef.Quality then
      text = GetS(100611, name, itemdef.Name, "x" .. itemNum)
      if homeDef and homeDef.Quality then
        itemQuality = homeDef.Quality
      end
      local prizeColor = self.define.Notice.Color[itemQuality] or self.define.Notice.Color[0]
      text = "#c" .. prizeColor .. text .. "#n"
    else
      text = ""
    end
  end
  return text
end

function HomeMainCtrl:DoBtnFriendRedTagLogic()
  local btnHadRed = false
  if friendservice.myfriendsUnreadUinSet then
    for k, v in pairs(friendservice.myfriendsUnreadUinSet) do
      if k ~= GetMiniCaptainUin() and v == true then
        btnHadRed = true
        break
      end
    end
  end
  self.view:SetRedTagVisibleByBtnName("FriendChat", btnHadRed)
end

function HomeMainCtrl:InitHarvestAnim()
  local item = getglobal("HomeMainHarvestAnimItem1")
  local startRect = item:GetAbsRect()
  local backpackIcon = getglobal("PlayMainFrameBackpack")
  local endRect = backpackIcon:GetAbsRect()
  self.model:InitHarvestAnimData(startRect, endRect)
end

function HomeMainCtrl:StartPlayHarvestAnim(itemList)
  local start = 1
  
  local function tick_func()
    local itemData = itemList[start]
    for index = 1, 10 do
      local animCfg = self.model:GetHarvestItemAnimCfg(index)
      if not animCfg.use then
        local item = self.view:SetHarvestItemData(index, itemData.itemID, itemData.num)
        item:Show()
        self.model:SetHarvestItemAnimCfgOffset(index, 0, 0)
        self.model:SetHarvestItemAnimCfgUse(index, true)
        item:SetPoint("center", "HomeMainHarvestAnim", "center", 0, 0)
        break
      end
    end
    start = start + 1
  end
  
  local num = #itemList
  threadpool:timer(0.1 * num, 0.1, tick_func)
end

function HomeMainCtrl:OnHarvestAnimUpdate()
  for index = 1, 10 do
    local animCfg = self.model:GetHarvestItemAnimCfg(index)
    if animCfg.use then
      local speedX, speedY = self.model:GetHarvestAnimSpeed()
      local offsetX, offsetY = self.model:GetHarvestAnimOffset()
      local item = getglobal("HomeMainHarvestAnimItem" .. index)
      self.model:SetHarvestItemAnimCfgOffset(index, animCfg.offsetX + speedX, animCfg.offsetY + speedY)
      item:SetPoint("center", "HomeMainHarvestAnim", "center", animCfg.offsetX + speedX, animCfg.offsetY + speedY)
      if 1 > math.abs(animCfg.offsetX + speedX - offsetX) then
        item:Hide()
        self.model:SetHarvestItemAnimCfgUse(index, false)
      end
    end
  end
end

function HomeMainCtrl:AddOpenUiCtrlName(uiName)
  self.model:addCloseUiWhenQuit(uiName)
end

function HomeMainCtrl:DoCloseOpenUi()
  self.view:SetMorePanelVisible(false)
  local list = self.model:getNeedCloseList()
  for _, ctrlName in pairs(list) do
    self:CloseUiByName(ctrlName)
  end
  self.model:ResetNeedCloseList()
  HomeLandGuideTaskCall("RealClose")
end

function HomeMainCtrl:ReportEventHandle(reportName, isSettingBtn)
  if reportName then
    local cID
    if isSettingBtn then
      cID = "SETTING"
    elseif CurWorld and CurWorld.isGameMakerMode and CurWorld:isGameMakerMode() then
      cID = "MAP"
    else
      cID = "CONTAINER"
    end
    Homeland_StandReportSingleEvent(cID, reportName, "click")
  end
end

function HomeMainCtrl:CheckPlayerAndReportFunc(isExit)
  self.define.stayTime = self.define.stayTime + self.define.checkDeltaTime
  local checkRegionTab = {
    HOMELAND_REGION_TYPE_SELF_BUILD,
    HOMELAND_CHUNK_TYPE_RANK,
    HOMELAND_CHUNK_TYPE_FARM,
    HOMELAND_REGION_TYPE_ACTIVITY
  }
  local find = false
  for k, v in pairs(checkRegionTab) do
    find = HomelandCallModuleScript("HomelandCommonModule", "IsSelfInChunkOfType", v)
    if find then
      if self.define.lastRegionType ~= v then
        if self.define.lastRegionType == nil then
          self:ReportCheckRegion(v, "enter", 0)
        else
          self:ReportCheckRegion(self.define.lastRegionType, "left", self.define.stayTime)
          self:ReportCheckRegion(v, "enter", 0)
        end
        self.define.lastRegionType = v
        break
      end
      if isExit and self.define.lastRegionType then
        self:ReportCheckRegion(self.define.lastRegionType, "left", self.define.stayTime)
      end
      break
    end
  end
  if not find then
    if self.define.lastRegionType then
      self:ReportCheckRegion(self.define.lastRegionType, "left", self.define.stayTime)
    end
    self.define.lastRegionType = nil
  end
end

function HomeMainCtrl:CheckPlayerOn()
  self:KickCheckPlayerSeq()
  self.define.lastRegionType = nil
  self.define.stayTime = 0
  
  local function checkFunc()
    self:CheckPlayerAndReportFunc()
  end
  
  local function finishFunc()
    self:CheckPlayerOff()
    self:CheckPlayerOn()
  end
  
  self.define.checkPlayerSeq = threadpool:timer(self.define.checkDuration, self.define.checkDeltaTime, checkFunc, finishFunc)
end

function HomeMainCtrl:CheckPlayerOff()
  self:KickCheckPlayerSeq()
  self:CheckPlayerAndReportFunc(true)
  self.define.lastRegionType = nil
  self.define.stayTime = 0
end

function HomeMainCtrl:ReportCheckRegion(regionType, event, stayTime)
  local oIdTab = {
    [HOMELAND_REGION_TYPE_SELF_BUILD] = "ConstructionArea",
    [HOMELAND_CHUNK_TYPE_RANK] = "Breeding area",
    [HOMELAND_CHUNK_TYPE_FARM] = "FarmingArea",
    [HOMELAND_REGION_TYPE_ACTIVITY] = "Activity_Area"
  }
  local oId = oIdTab[regionType] or ""
  local eventTb = {}
  if event == "left" then
    eventTb.standby1 = stayTime or 0
  end
  if IsMyHomeMap() then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", oId, event, eventTb)
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", oId, event, eventTb)
    end
  else
    standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", oId, event, eventTb)
  end
  self.define.stayTime = 0
end

function HomeMainCtrl:KickCheckPlayerSeq()
  if self.define.checkPlayerSeq then
    threadpool:kick(self.define.checkPlayerSeq)
    self.define.checkPlayerSeq = nil
  end
end

function HomeMainCtrl:DoGuideTask()
  if not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  
  local function effectShortcut(taskid, taskItem)
    if not taskItem then
      return
    end
    HomeLandGuideTaskCall("HideLightEffect", taskid)
    local parentName = "ToolShortcut8"
    local grid_index
    for i = 1, 8 do
      grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local shortcutItemId = ClientBackpack:getGridItem(grid_index)
      if shortcutItemId == taskItem then
        parentName = "ToolShortcut" .. i
        break
      end
    end
    if grid_index == ClientBackpack:getShortcutStartIndex() + 7 then
      local shortcutItemId = ClientBackpack:getGridItem(grid_index)
      if shortcutItemId ~= taskItem then
        CurMainPlayer:setItem(taskItem, grid_index, GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(taskItem))
      end
    end
    local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
      HomeLandGuideTaskCall("HideLightEffect", taskid)
    end, taskid)
    if GetClientInfo():isPC() then
      effect:SetSize(80, 80)
    else
      effect:SetSize(91, 91)
    end
  end
  
  local ctrl = GetInst("UIManager"):GetCtrl("HomeMain")
  local taskid4 = 4
  local task4Item = 62014
  local taskid7 = 7
  local task7Item = 62101
  local taskid9 = 9
  local task9Item = 68561
  local taskid16 = 16
  local task16Item
  local taskid17 = 17
  HomeLandGuideTaskCall("HideLightEffect", taskid4)
  HomeLandGuideTaskCall("HideLightEffect", taskid7)
  HomeLandGuideTaskCall("HideLightEffect", taskid16)
  HomeLandGuideTaskCall("HideLightEffect", taskid17)
  if CurWorld then
    local task = HomeLandGuideTaskCall("getCurTaskInfo")
    if task then
      if task:getTaskId() == taskid4 and task:isInExecution() then
        effectShortcut(taskid4, task4Item)
      elseif task:getTaskId() == taskid7 and task:isInExecution() then
        effectShortcut(taskid7, task7Item)
      elseif task:getTaskId() == taskid9 and task:isInExecution() then
        effectShortcut(taskid9, task9Item)
      elseif task:getTaskId() == taskid16 and task:isInExecution() then
        local function effectFunc2()
          HomeLandGuideTaskCall("HideLightEffect", taskid16)
          
          local parentName = "HomeMainTopEditHome"
          local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
            if ctrl then
              ctrl:EditHome_OnClick()
            end
            HomeLandGuideTaskCall("HideLightEffect", taskid16)
          end, taskid16, true)
          effect:SetSize(60, 60)
        end
        
        threadpool:delay(3, function()
          if CurWorld then
            if CurWorld:isGameMakerMode() then
              for ownItem = 1551, 1562 do
                local count = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(ownItem)
                if 0 < count then
                  task16Item = ownItem
                  break
                end
              end
              effectShortcut(taskid16, task16Item)
            else
              effectFunc2()
            end
          end
        end)
      elseif CurWorld:isGameMakerMode() and task:getTaskId() == taskid17 and task:isInExecution() then
        local function effectFunc1()
          HomeLandGuideTaskCall("HideLightEffect", taskid17)
          
          local parentName = "HomeMainTopSaveHome"
          local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function(effectObj)
            if effectObj then
              effectObj:Hide()
            end
            if ctrl then
              ctrl:SaveHome_OnClick()
            end
          end, taskid17)
          effect:SetSize(60, 60)
        end
        
        threadpool:delay(0.2, function()
          if CurWorld and CurWorld:isGameMakerMode() then
            effectFunc1()
          end
        end)
      end
    end
  end
end

function HomeMainCtrl:TaskOpenFarmStore()
  threadpool:wait(1)
  local taskDef = DefMgr:getHomeTaskDef(2)
  if taskDef and taskDef.npcIDtype == HOMELAND_NPC_HACIENDA then
    SetOpenDialogueByItemID(taskDef.npcID)
    OpenFarmStore()
  end
end

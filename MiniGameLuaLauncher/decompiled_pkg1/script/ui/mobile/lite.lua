_G.Lite = {
  m_funcGetGlobal = nil,
  m_funcEmpty = function()
  end,
  m_mUiNameToUiObject = {},
  m_aInterceptedGlobalFunctions = {},
  m_mInterceptedTableFunctions = {},
  API_ID_TO_MULTI_UI_NAMES_MAP = {
    [610] = {
      HIDDEN_UI_NAMES = {
        MiniLobbyFrameTopRoleInfoHeadPushedBG = true,
        MiniLobbyFrameTopMiniBean = true,
        MiniLobbyFrameTopMiniCoin = true,
        MiniLobbyFrameTopActivity = true,
        MiniLobbyFrameTopMail = true,
        MiniLobbyFrameCenterHomeChest = true,
        MiniLobbyFrameBottomShrink = true,
        MiniLobbyFrameBottomShop = true,
        MiniLobbyFrameBottomBuddy = true,
        MiniLobbyFrameBottomFacebookThumbUp = true,
        MiniLobbyFrameBottomCommunity = true,
        MiniLobbyFrameBottomVideoLive = true,
        MiniLobbyFrameBottomSubscribe = true,
        MiniLobbyFrameBottomNotice = true,
        MiniLobbyFrameBottomNoticeBkg = true,
        MiniLobbyFrameBottomNoticeText = true,
        SetMenuFrameFAQBtn = true,
        SetMenuFrameFeedBackBtn = true,
        SetMenuFrameFeedBackBtn2 = true,
        SetMenuFrameQueryData = true,
        SetMenuFrameQueryData2 = true,
        SetMenuFrameGotoQQForum = true,
        SetMenuFrameGotoQQForum2 = true,
        GameSetFrameNoticeBtn = true,
        GameSetFrameOfficialWebBtn = true,
        GameSetFrameBaseLayersScrollMotifyName = true,
        GameSetFrameOtherLayersScrollAgreement = true,
        GameSetFrameOtherLayersScrollAgreement3 = true,
        GongNengFrameScreenshotBtn = true,
        GongNengFrameMenuArrow = true,
        CreateBackpackFrameStashBtn = true,
        AccRideCallBtn = true
      },
      GLOBAL_FUNC_NAMES = {
        MiniLobbyFramePlayerCenter_OnClick = true,
        LobbyFrameViewJumpStore_OnClick = true,
        AccelKey_Friends = true,
        AccelKey_Mount = true,
        AccelKey_StoreSkin = true,
        AccelKey_Store = true,
        AccelKey_StoreInventory = true,
        AccelKey_StoreChargeMoney = true,
        NewArchiveInfoFrameIntroduceLinkName_OnClick = true,
        ArchiveInfoFrameHeadBtn_OnClick = true,
        AdvertFrame_OnShow = true,
        GongNengFrameActivityGNBtn_OnClick = true,
        AdvertFrame_OnShow = true,
        MiniLobbyFrameCenterHomeChest_OnClick = true,
        MiniLobbyFrameTopActivity_OnClick = true,
        MiniLobbyFrameTopMail_OnClick = true,
        MiniLobbyFrameTopMiniCoin_OnClick = true,
        MiniLobbyFrameTopMiniBean_OnClick = true,
        MiniLobbyFrameBottomShop_OnClick = true,
        MiniLobbyFrameBottomBuddy_OnClick = true,
        MiniLobbyFrameBottomFacebookThumbUp_OnClick = true,
        MiniLobbyFrameBottomVideoLive_OnClick = true,
        MiniLobbyFrameBottomSubscribe_OnClick = true,
        GameSetOfficialWebBtn_OnClick = true,
        GameSetFrameNoticeBtn_OnClick = true,
        BaseMotifyName_OnClick = true,
        LoginScreenFrameAgreement_OnClick = true,
        LoginScreenFrameAgreement3_OnClick = true,
        AccRideCallBtn_OnClick = true
      },
      GLOBAL_FUNC_NAMES_NEED_RESTORING_IN_ONLINE_ROOM = {AccelKey_Friends = true},
      CLASS_NAMES_TO_FUNC_NAMES = {
        ActivityMainCtrl = {Active = true}
      }
    },
    [501] = {
      HIDDEN_UI_NAMES = {}
    },
    [98] = {
      HIDDEN_UI_NAMES = {}
    },
    [398] = {
      HIDDEN_UI_NAMES = {}
    }
  }
}
Lite.API_ID_TO_MULTI_UI_NAMES_MAP[501] = Lite.API_ID_TO_MULTI_UI_NAMES_MAP[610]
Lite.API_ID_TO_MULTI_UI_NAMES_MAP[98] = Lite.API_ID_TO_MULTI_UI_NAMES_MAP[610]
Lite.API_ID_TO_MULTI_UI_NAMES_MAP[398] = Lite.API_ID_TO_MULTI_UI_NAMES_MAP[610]

function Lite:NeedHiding()
  return self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()] and self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()].HIDDEN_UI_NAMES and true or false
end

function Lite:HideAllUi()
  local function funcSetAllUi()
    local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
    
    if not apiIdToMultiUiNamesMap then
      return false
    end
    local hiddenUiNames = apiIdToMultiUiNamesMap.HIDDEN_UI_NAMES
    if not hiddenUiNames then
      return false
    end
    for k, v in pairs(hiddenUiNames) do
      self:HideUi(k)
    end
  end
  
  threadpool:work(funcSetAllUi)
end

function Lite:HideUi(szUiName)
  local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
  if not (apiIdToMultiUiNamesMap and apiIdToMultiUiNamesMap.HIDDEN_UI_NAMES) or not apiIdToMultiUiNamesMap.HIDDEN_UI_NAMES[szUiName] then
    return false
  end
  if not self.m_funcGetGlobal then
    self.m_funcGetGlobal = _G.getglobal
  end
  local uiNameToUiObjectMap = self.m_mUiNameToUiObject
  if not uiNameToUiObjectMap then
    uiNameToUiObjectMap = {}
    self.m_mUiNameToUiObject = uiNameToUiObjectMap
  end
  local uiObject = uiNameToUiObjectMap[szUiName]
  if not uiObject then
    uiObject = self.m_funcGetGlobal(szUiName)
    uiNameToUiObjectMap[szUiName] = uiObject
  end
  uiObject:Hide()
  return true
end

function Lite:InitInterceptedFunctions()
  local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
  if not apiIdToMultiUiNamesMap then
    return false
  end
  local aFuncNames = apiIdToMultiUiNamesMap.GLOBAL_FUNC_NAMES
  if not aFuncNames then
    return
  end
  local aInterceptedFunctions = self.m_aInterceptedGlobalFunctions
  if not aInterceptedFunctions then
    aInterceptedFunctions = {}
    self.m_aInterceptedGlobalFunctions = aInterceptedFunctions
  end
  local tClass = _G
  for szFuncName, func in pairs(tClass) do
    if type(func) == "function" and func ~= self.m_funcEmpty and aFuncNames[szFuncName] then
      self.m_aInterceptedGlobalFunctions[szFuncName] = func
      tClass[szFuncName] = self.m_funcEmpty
    end
  end
  local mClassNamesToFuncNames = apiIdToMultiUiNamesMap.CLASS_NAMES_TO_FUNC_NAMES
  if not mClassNamesToFuncNames then
    return
  end
  for szClassName, mInterceptedFunctions in pairs(mClassNamesToFuncNames) do
    if _G[szClassName] and type(_G[szClassName]) == "table" then
      for szFuncName, func in pairs(_G[szClassName]) do
        local tInterceptedClass = self.m_mInterceptedTableFunctions[szClassName]
        if mInterceptedFunctions[szFuncName] and _G[szClassName][szFuncName] and type(func) == "function" then
          if not tInterceptedClass then
            tInterceptedClass = {}
            self.m_mInterceptedTableFunctions[szClassName] = tInterceptedClass
          end
          tInterceptedClass[szFuncName] = func
          _G[szClassName][szFuncName] = self.m_funcEmpty
        end
      end
    end
  end
end

function Lite:InterceptFunction(szFuncName, tClass)
  local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
  if not apiIdToMultiUiNamesMap then
    return false
  end
  local aFuncNames = apiIdToMultiUiNamesMap.GLOBAL_FUNC_NAMES
  if not aFuncNames then
    return
  end
  tClass = tClass or _G
  if type(tClass[szFuncName]) == "function" and tClass[szFuncName] ~= self.m_funcEmpty and aFuncNames[szFuncName] then
    self.m_aInterceptedGlobalFunctions[szFuncName] = func
    tClass[szFuncName] = self.m_funcEmpty
  end
end

function Lite:RestoreFunction(szFuncName, tClass)
  if not self.m_aInterceptedGlobalFunctions then
    return
  end
  tClass = tClass or _G
  if tClass[szFuncName] ~= self.m_funcEmpty then
    return
  end
  tClass[szFuncName] = self.m_aInterceptedGlobalFunctions[szFuncName]
end

function Lite:RestoreFunctionsInOnlineRoom()
  local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
  if not apiIdToMultiUiNamesMap then
    return false
  end
  local aFuncNamesNeedStoring = apiIdToMultiUiNamesMap.GLOBAL_FUNC_NAMES_NEED_RESTORING_IN_ONLINE_ROOM
  for szFuncName, ignored in pairs(aFuncNamesNeedStoring) do
    self:RestoreFunction(szFuncName)
  end
end

function Lite:InterceptFunctionsOutsideOnlineRoom()
  local apiIdToMultiUiNamesMap = self.API_ID_TO_MULTI_UI_NAMES_MAP[GetClientInfo():GetAppId()]
  if not apiIdToMultiUiNamesMap then
    return false
  end
  local aFuncNamesNeedStoring = apiIdToMultiUiNamesMap.GLOBAL_FUNC_NAMES_NEED_RESTORING_IN_ONLINE_ROOM
  for szFuncName, ignored in pairs(aFuncNamesNeedStoring) do
    self:InterceptFunction(szFuncName)
  end
end

isEducationalVersion = false

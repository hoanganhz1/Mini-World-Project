local function _onUniverse_triggerTask(tasktType, operateId1, operateId2, num)
  MiniLog("ogc: _onUniverse_triggerTask ", tasktType, operateId1, operateId2, num)
  
  UserTaskTriggerManager:TriggerUserTask(tasktType, operateId1, operateId2, num)
end

local function _onUniverse_getMoney(_moneyType, _moneyId)
  MiniLog("ogc: _onUniverse_getMoney ", _moneyType)
  if not convertTokenMallMgr.GetMoney then
    if _moneyId == TokenMallCoinType.MiniCoin then
      return AccountManager:getAccountData():getMiniCoin()
    elseif _moneyId == TokenMallCoinType.MiniBean then
      return AccountManager:getAccountData():getMiniBean()
    elseif _moneyId == TokenMallCoinType.MiniPoint then
      return AccountManager:getAccountData():getADPoint()
    end
    return 0
  else
    return convertTokenMallMgr:GetMoney(_moneyType, _moneyId)
  end
end

local function _onUniverse_getGoodsInfo(_mallId, _goodIdx, _goodId)
  if not convertTokenMallMgr.GetGoodInfoById then
    MiniLog("ogc: _onUniverse_getGoodsInfo not support method")
    return nil
  end
  local info = convertTokenMallMgr:GetGoodInfoById(_mallId, _goodIdx, _goodId)
  MiniLog("ogc: _onUniverse_getGoodsInfo ", _mallId, _goodIdx, _goodId, info)
  return info
end

local function _onUniverse_canBuyGoods(_mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum)
  if not convertTokenMallMgr.CheckCanBuyGoodById then
    MiniLog("ogc: _onUniverse_canBuyGoods not support method")
    return false
  end
  local isOK = convertTokenMallMgr:CheckCanBuyGoodById(_mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum)
  MiniLog("ogc: _onUniverse_canBuyGoods ", _mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum, ",isOK=", isOK)
  return isOK
end

local function _onUniverse_buyGoods(_mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum)
  local function _callback(_ret, _goodInfo)
    local isOK = _ret
    
    if isOK and _goodInfo.items and type(_goodInfo.items) == "string" then
      local items = string.split(_goodInfo.items, ",")
      if items and type(items) == "table" and #items == 3 then
        MiniLog("ogc: _onUniverse_buyGoods \232\180\173\228\185\176\230\136\144\229\138\159\239\188\140\232\167\166\229\143\145\228\187\187\229\138\161")
        local taskMgr = GetInst("UserTaskTriggerManager")
        taskMgr:TriggerUserTask(17017, items[2], 1)
      end
    end
    if not isOK then
      MiniLog("ogc: _onUniverse_buyGoods \232\180\173\228\185\176\229\164\177\232\180\165")
    end
  end
  
  local isOK = convertTokenMallMgr:BuyGoodById(_mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum, _callback)
  MiniLog("ogc: _onUniverse_buyGoods ", _mallId, _goodIdx, _goodId, _goodPrice, _moneyType, _moneyId, _buyNum, ",isOK=", isOK)
  return isOK
end

local function _onUniverse_openWindow(_windowId, _params, ...)
  MiniLog("ogc: _onUniverse_openWindow ", _mallId, _params, ...)
  global_jump_ui(_windowId, _params, ...)
end

local function _onUniverse_openCommonCompetitionRankWin()
  MiniLog("ogc: _onUniverse_openCommonCompetitionRankWin")
  global_jump_ui(1092)
end

local function _onUniverse_openCommonCompetitionLotteryWin()
  MiniLog("ogc: _onUniverse_openCommonCompetitionLotteryWin")
  global_jump_ui(1093)
end

local function _onUniverse_notifySocialHallMatchStart()
  MiniLog("ogc: _onUniverse_notifySocialHallMatchStart")
  if SocialRoomMatchService then
    SocialRoomMatchService:OnNotifyMatchStart()
  end
end

local function checkABParams(abKey, defValue)
  local TAG = "ogc: _onUniverse_checkABParams-"
  MiniLog(TAG, "abKey=", abKey, ",defValue=", defValue)
  if not abKey then
    MiniLog(TAG, "error abKey is not nil")
    return false
  end
  if type(abKey) ~= "string" then
    MiniLog(TAG, "error abKey is not string")
    return false
  end
  if defValue and type(defValue) ~= "string" then
    MiniLog(TAG, "error defValue is not string")
    return false
  end
  return true
end

local function _onUniverse_getABInfo(abKey, defValue)
  local TAG = "ogc:universe.getABInfo-"
  if not checkABParams(abKey, defValue) then
    return false, nil, defValue
  end
  local hasKey, expType, value = ABTestMgr.GetABInfo(abKey, defValue)
  MiniLog(TAG, "check ok abKey=", abKey, ",defValue=", defValue, ",hasKey=", hasKey, ",exp=", expType, ",val=", value)
  return hasKey, expType, value
end

local function _onUniverse_getABInfoAccount(abKey, defValue)
  local TAG = "ogc:universe.getgetABInfoAccount-"
  if not checkABParams(abKey, defValue) then
    return false, nil, defValue
  end
  local hasKey, expType, value = ABTestMgr.GetABInfoAccount(abKey, defValue)
  MiniLog(TAG, "check ok abKey=", abKey, ",defValue=", defValue, ",hasKey=", hasKey, ",exp=", expType, ",val=", value)
  return hasKey, expType, value
end

local function _onUniverse_getABInfoDevice(abKey, defValue)
  local TAG = "ogc:universe.getABInfoDevice-"
  if not checkABParams(abKey, defValue) then
    return false, nil, defValue
  end
  local hasKey, expType, value = ABTestMgr.GetABInfoDevice(abKey, defValue)
  MiniLog(TAG, "check ok abKey=", abKey, ",defValue=", defValue, ",hasKey=", hasKey, ",exp=", expType, ",val=", value)
  return hasKey, expType, value
end

local function _onUniverse_hideExitUI()
  local TAG = "ogc:universe.displayExitUI-"
  if not ClientCurGame or not ClientCurGame:isInGame() then
    MiniLog(TAG, "error-\230\178\161\230\156\137\229\156\168\230\184\184\230\136\143\229\134\133")
    return false
  end
  MiniLog(TAG, "\233\154\144\232\151\143\233\128\128\229\135\186\232\183\175\229\190\132UI")
  gSetHideExitUIFlag(1)
  gDisplayGameExitPathUI()
  return true
end

local function _onUniverse_jumpMap(mapId)
  local TAG = "ogc:universe.jumpMap-"
  MiniLog(TAG, "mapId=", mapId)
  if setReportParamsCache then
    setReportParamsCache("1003", "MAP_CHANGE", "-")
  end
  gJumpCloudRoom(mapId)
end

local function _onUniverse_openPaymentWindow()
  JumpToMiniCoinRechargeFrame()
end

OgcApiUniverseReg("triggerTask", _onUniverse_triggerTask, "\228\187\187\229\138\161\232\167\166\229\143\145", 0)
OgcApiUniverseReg("getMoney", _onUniverse_getMoney, "\232\142\183\229\143\150\230\159\144\231\177\187\229\158\139\232\180\167\229\184\129\231\154\132\230\149\176\233\135\143", 0)
OgcApiUniverseReg("getGoodsInfo", _onUniverse_getGoodsInfo, "\232\142\183\229\143\150\229\149\134\229\147\129\228\191\161\230\129\175", 0)
OgcApiUniverseReg("canBuyGoods", _onUniverse_canBuyGoods, "\232\131\189\229\144\166\232\180\173\228\185\176\229\149\134\229\147\129", 0)
OgcApiUniverseReg("buyGoods", _onUniverse_buyGoods, "\232\180\173\228\185\176\229\149\134\229\147\129", 0)
OgcApiUniverseReg("openWindow", _onUniverse_openWindow, "\230\137\147\229\188\128\228\184\128\228\184\170\229\188\185\231\170\151", 0)
OgcApiUniverseReg("openCommonCompetitionRankWin", _onUniverse_openCommonCompetitionRankWin, "\230\137\147\229\188\128\233\128\154\231\148\168\232\181\155\228\186\139\230\142\146\232\161\140\230\166\156\231\149\140\233\157\162", 0)
OgcApiUniverseReg("openCommonCompetitionLotteryWin", _onUniverse_openCommonCompetitionLotteryWin, "\230\137\147\229\188\128\233\128\154\231\148\168\232\181\155\228\186\139\230\138\189\229\165\150\230\180\187\229\138\168\231\149\140\233\157\162", 0)
OgcApiUniverseReg("notifySocialHallMatchStart", _onUniverse_notifySocialHallMatchStart, "\233\128\154\231\159\165\231\164\190\228\186\164\229\164\167\229\142\133PartyGame\229\140\185\233\133\141\229\188\128\229\167\139", 0)
OgcApiUniverseReg("getABInfo", _onUniverse_getABInfo, "\232\142\183\229\143\150\232\174\190\229\164\135\229\146\140\232\180\166\229\143\183\231\154\132AB\228\191\161\230\129\175", 0)
OgcApiUniverseReg("getABInfoAccount", _onUniverse_getABInfoAccount, "\232\142\183\229\143\150\232\180\166\229\143\183AB\228\191\161\230\129\175", 0)
OgcApiUniverseReg("getABInfoDevice", _onUniverse_getABInfoDevice, "\232\142\183\229\143\150\232\174\190\229\164\135AB\228\191\161\230\129\175", 0)
OgcApiUniverseReg("hideExitUI", _onUniverse_hideExitUI, "\233\154\144\232\151\143\233\128\128\229\135\186\232\183\175\229\190\132\229\133\165\229\143\163", 0)
OgcApiUniverseReg("jumpMap", _onUniverse_jumpMap, "\232\183\179\232\189\172\229\133\182\228\187\150\229\156\176\229\155\190", 0)
OgcApiUniverseReg("openPaymentWindow", _onUniverse_openPaymentWindow, "\232\183\179\232\189\172\229\136\176\232\191\183\228\189\160\229\184\129\229\133\133\229\128\188\239\188\136\229\149\134\229\159\142\229\133\133\229\128\188\239\188\137", 0)

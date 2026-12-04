DeveloperFromOwid = 0
g_IsFirstOpenDeveloperStore = true
g_IsFirstOpenDeveloperstash = true
g_DeveloperConfig = _G.g_enum_comm
local DeveloperMiniPointDataGuard = 0
local PropItemNumberMax = 200
local PropItemNumber = 5
local SwapBtnSwich = 0
local UserClickStashItemNumber = 0
local DeveloperStashMaxNum = 128
local DeveloperMaxOriginalBlockNum = 603
local CurSelectType = 1
local CurEditorUIName = "DeveloperStoreItemSetFrameSelectItemBtn"
local CurSelectPropValue = 0
local CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
local CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Coin
local CurSelectADExchange = 0
local CurSelectPropTimeLimit = 0
local CurSelectPropDiscount = 999
local CurSelectPropMiniPointValue = 0
local BuyPropIndex = 0
local isFirstClickMoneyLable = false
local isFirstClickItemLable = false
local CurInputNumberVal = 1
local isExtract = false
local isBagExtract = false
local t_SelectTypesId = {
  item = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544,
    [6] = 3128
  }
}
local ItemGroupID2Name = {
  [1] = GetS(23047),
  [2] = GetS(23012),
  [3] = GetS(23013),
  [4] = GetS(23014),
  [5] = GetS(23015),
  [6] = GetS(23016),
  [7] = GetS(23017),
  [8] = GetS(23018),
  [9] = GetS(23019),
  [10] = GetS(23020)
}
local OldItemGroupID2Name = {
  [1] = GetS(427),
  [2] = GetS(23012),
  [3] = GetS(23013),
  [4] = GetS(23014),
  [5] = GetS(23015),
  [6] = GetS(23016),
  [7] = GetS(23017),
  [8] = GetS(23018),
  [9] = GetS(23019),
  [10] = GetS(23020)
}
local PropTypeStandReportState = {}
local ItemGroupID2StandReportKey = {
  [1] = "AllContent",
  [2] = "WeaponContent",
  [3] = "EquipmentContent",
  [4] = "FoodContent",
  [5] = "PropContent",
  [6] = "ConsumablesContent",
  [7] = "OtherContent",
  [8] = "MountContent",
  [9] = "ToolContent",
  [10] = "GiftContent"
}
local PropItemsStandReportState = {}
local ItemGroupID2StandReportKeyForContainer = {
  [1] = "DEVELOPER_SHOP_ALL",
  [2] = "DEVELOPER_SHOP_WEAPON",
  [3] = "DEVELOPER_SHOP_EQUIPMENT",
  [4] = "DEVELOPER_SHOP_FOOD",
  [5] = "DEVELOPER_SHOP_PROP",
  [6] = "DEVELOPER_SHOP_CONSUMABLES",
  [7] = "DEVELOPER_SHOP_OTHER",
  [8] = "DEVELOPER_SHOP_MOUNT",
  [9] = "DEVELOPER_SHOP_TOOL",
  [10] = "DEVELOPER_SHOP_GIFT"
}
local CurGroupTypeID = 1
local IsNeedUpload = false
local DeleteGruopTemp = {}
local DeveloperPropInfo = {
  Name = "",
  Desc = "",
  ItemID = 12831,
  ItemGroup = 1,
  CostType = g_DeveloperConfig.Developer.CurrencyType.Money,
  CostNum = 999,
  Tag = "xxx",
  ADExchange = 0,
  LimitEnd = 9999,
  DiscountCostNum = 999
}
local DeveloperStashPropList = {}
local gPassPortInfo = {
  [1] = 7,
  [2] = 7,
  [3] = 7,
  [4] = 7
}
local DeveloperOriginalInfo = {}
local DeveloperItemsInfo = {}
local CheckedOBName
local DeveloperUserInfo = {}
local CurItemAuthUin = 0
local CurItemMapId = 0
local CurItemId = 0
local WelfareChoose = false
local DEV_STORE_TYPE = {
  EDIT = 1,
  PLAY = 2,
  STASH = 3
}
local STORE_TAB_TYPE = {
  NONE = 0,
  ITEM = 1,
  SKIN = 2,
  EXCHANGE = 3,
  WELFARE = 4,
  VIP = 5,
  STASH = 99
}
local CurTabIdx = STORE_TAB_TYPE.ITEM
local DevConfig = loadwwwcache("res.Developer")
local NotEnoughCoinDataName
local rechargeAmount = 0
OPEN_DEVSTORE_FROM = {
  StoreIcon = 1,
  Trigger = 2,
  UiTrigger = 3,
  Other = 4
}
gOpenDeveloperStoreFrom = OPEN_DEVSTORE_FROM.Other

function NoNetworkEnterDeveloperStore()
  local listview = getglobal("DeveloperStoreSkuFrameList")
  listview:Hide()
  getglobal("DeveloperStoreSkuFrameHead"):Show()
  getglobal("DeveloperStoreSkuFrameTxt"):Show()
  getglobal("DeveloperStoreSkuFrameStashBtn"):Disable()
  standReportEvent("60", "DEVELOPER_SHOP_CONTAINER", "Warehouse", "view", {standby1 = 2})
end

function DoUpateStoreItem(authorUin, mapId, ids, initData, callback)
  GetInst("CreationCenterHomeService"):ReqUpateStoreItem(authorUin, mapId, ids, function(ret)
    print("lwtaoP ReqUpateStoreItem retData", ret)
    if ret then
      GetInst("DevelopStoreDataManager"):UpdateStoreSkuExtInfoList(ret.mapid, ret.data)
    end
    if callback then
      callback()
    end
  end)
end

function LoadDeveloperPropList(donotrefresh)
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local code = 1
  local list = {}
  if not donotrefresh then
    local skus = DeveloperStoreGetItemlist(authorUin, mapId)
    if skus then
      GetInst("DevelopStoreDataManager"):SetStoreSkuList(skus)
      code = ErrorCode.OK
    else
      GetInst("DevelopStoreDataManager"):SetStoreSkuList(list)
      code = ErrorCode.OK
    end
  end
  if code == ErrorCode.OK or donotrefresh then
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    for i = 1, #StoreSkuList do
      StoreSkuList[i].RealPos = i
    end
    GetInst("DevelopStoreDataManager"):SetDeveloperPropList(deep_copy_table(StoreSkuList))
    local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
    local bRemoved = false
    local GroupID = gStoreGroupTypList[gSelectPropType]
    GroupID = GroupID or 1
    for i = #DeveloperPropList, 1, -1 do
      bRemoved = false
      local v = DeveloperPropList[i]
      if v.ItemID == nil then
        table.remove(DeveloperPropList, i)
      elseif GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMapByScreen() and #gStoreGroupTypList == 0 then
        table.remove(DeveloperPropList, i)
      else
        if v.ItemID == ITEM_PASSPORT and v.PassPortInfo and 0 < #v.PassPortInfo then
          for i = 1, #v.PassPortInfo do
            gPassPortInfo[i] = v.PassPortInfo[i]
          end
        end
        if 1 < GroupID and v.ItemGroup ~= GroupID then
          table.remove(DeveloperPropList, i)
          bRemoved = true
        end
        if not bRemoved and CurWorld and CurWorld:isGameMakerRunMode() then
          if v.Visible == 0 or v.Updown == 0 then
            table.remove(DeveloperPropList, i)
          elseif v.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
            v.PropCurTime = v.LimitEnd - utils.ts2day(getServerNow())
            if 0 >= v.PropCurTime then
              table.remove(DeveloperPropList, i)
            end
          end
        end
      end
    end
    if CurWorld and CurWorld:isGameMakerMode() then
      AdjustDeveloperStoreAuthorPropItem()
      UpdateDeveloperAuthorStoreProp()
      if #DeveloperPropList == 0 then
        getglobal("DeveloperStoreMapPurchaseFrameHead"):Show()
        getglobal("DeveloperStoreMapPurchaseFrameTxt1"):Show()
        getglobal("DeveloperStoreMapPurchaseFrameTxt2"):Show()
      else
        getglobal("DeveloperStoreMapPurchaseFrameHead"):Hide()
        getglobal("DeveloperStoreMapPurchaseFrameTxt1"):Hide()
        getglobal("DeveloperStoreMapPurchaseFrameTxt2"):Hide()
      end
    end
  elseif CurWorld and CurWorld:isGameMakerMode() then
    NoNetworkEnterStore()
  else
    NoNetworkEnterDeveloperStore()
  end
end

function DeveloperStoreFrameLeftBtnTemplate_OnClick()
  local checked = getglobal("DeveloperStoreFrameLeftFrameBtn1Checked")
  if not checked:IsShown() then
    checked:Show()
  end
  DeveloperStoreFrame_LeftBtnState(1)
end

function DeveloperStoreFrame_LeftBtnState(id)
  Log("DeveloperStoreFrame_LeftBtnState: id = " .. id)
  if not getglobal("DeveloperStoreFrame"):IsShown() then
    getglobal("DeveloperStoreFrame"):Show()
  end
  local itemPage = getglobal("DeveloperStoreFrameProp")
  local stashPage = getglobal("DeveloperStoreFrameStash")
  local checked = getglobal("DeveloperStoreFrameLeftFrameBtn1Checked")
  local labelName = getglobal("DeveloperStoreFrameLeftFrameBtn1Name")
  if id ~= 0 then
    DeveloperStoreFrame_HideStashPage()
    itemPage:Show()
    labelName:SetTextColor(255, 137, 32)
  elseif id ~= 1 then
    if checked:IsShown() then
      checked:Hide()
      itemPage:Hide()
    end
    stashPage:Show()
    labelName:SetTextColor(158, 225, 231)
  end
end

function DeveloperStoreFrame_HideStashPage()
  local check = getglobal("DeveloperStoreFrameStashBtnChecked")
  local stashPage = getglobal("DeveloperStoreFrameStash")
  if check:IsShown() then
    check:Hide()
    stashPage:Hide()
  end
end

function LoadDeveloperStashPropList()
  DeveloperStashPropList = {}
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local code = 1
  local list = {}
  if g_IsFirstOpenDeveloperstash then
    code, list = AccountManager:dev_mapbag_get_itemlist(authorUin, mapId, true)
    g_IsFirstOpenDeveloperstash = false
  else
    code, list = AccountManager:dev_mapbag_get_itemlist(authorUin, mapId, true)
  end
  if code == ErrorCode.OK then
    DeveloperStashPropList = list
  end
  local numIndex = {}
  for i = 1, #DeveloperStashPropList do
    if DeveloperStashPropList[i].ItemID == 10005 or DeveloperStashPropList[i].ItemID == 10006 or DeveloperStashPropList[i].ItemID == 10007 or DeveloperStashPropList[i].ItemID == 10008 or DeveloperStashPropList[i].ItemID == ITEM_PASSPORT then
      table.insert(numIndex, i)
    end
  end
  for i = #numIndex, 1, -1 do
    table.remove(DeveloperStashPropList, numIndex[i])
  end
  if CurMainPlayer and CurMainPlayer.UploadCheckInfo2Host then
    CurMainPlayer:UploadCheckInfo2Host(2, table2json(DeveloperStashPropList))
  end
end

function DeveloperExtractPropFrame_OnShow()
  getglobal("DeveloperStoreSkuFrameList"):setDealMsg(false)
end

function DeveloperExtractPropFrame_OnHide()
  UserClickStashItemNumber = 0
  getglobal("DeveloperStoreSkuFrameList"):setDealMsg(true)
end

function DeveloperStoreExtractProp_OnClick()
  local index = this:GetClientUserData(0)
  UserClickStashItemNumber = index
  CurInputNumberVal = 1
  getglobal("DeveloperExtractPropFrameNumberNameEdit"):SetText(1)
  DeveloperUpdateExtractItemFrame(index)
  getglobal("DeveloperExtractPropFrame"):Show()
  local standby1 = ""
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  if index and DeveloperPropList and DeveloperPropList[index] then
    local data = DeveloperPropList[index]
    if data.ItemID then
      local id = data.ItemID
      standby1 = standby1 .. id
      local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
      if itemDef and itemDef.Name then
        standby1 = standby1 .. "-" .. itemDef.Name
      end
    end
  end
  standReportEvent("6001", "PROP_WAREHOUSE_TAKEPROPS", "-", "view", {
    cid = tostring(G_GetFromMapid()),
    standby1 = standby1
  })
end

function DeveloperExtractPropFrameCloseBtn_OnClick()
  getglobal("DeveloperExtractPropFrame"):Hide()
  getglobal("DeveloperStoreBuyItemFrameContentFrame"):Hide()
end

function DeveloperExtractPropFrameNumberNameEdit_OnFocusLost()
  if getglobal("DeveloperExtractPropFrame"):IsShown() then
    CurInputNumberVal = ReplaceFilterString(this:GetText())
    if not tonumber(CurInputNumberVal) then
      ShowGameTipsWithoutFilter(GetS(21673), 3)
    else
      this:SetText(CurInputNumberVal)
    end
  end
end

function DeveloperExtractPropFrameNumberNameEdit_OnTabPressed()
  SetCurEditBox("DeveloperExtractPropFrameNumberNameEdit")
  GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
end

function DeveloperExtractPropFrameNumberRightBtn_OnClick()
  if not tonumber(CurInputNumberVal) then
    ShowGameTipsWithoutFilter(GetS(23003), 3)
    return
  end
  CurInputNumberVal = tonumber(CurInputNumberVal) + 1
  if tonumber(CurInputNumberVal) > tonumber(DeveloperStashPropList[ExtractItemIndex].ItemNum) then
    CurInputNumberVal = tonumber(DeveloperStashPropList[ExtractItemIndex].ItemNum)
  end
  getglobal("DeveloperExtractPropFrameNumberNameEdit"):SetText(tostring(CurInputNumberVal))
end

function DeveloperExtractPropFrameNumberLeftBtn_OnClick()
  if not tonumber(CurInputNumberVal) then
    ShowGameTipsWithoutFilter(GetS(23003), 3)
    return
  end
  CurInputNumberVal = tonumber(CurInputNumberVal) - 1
  if CurInputNumberVal < 1 then
    CurInputNumberVal = 1
  end
  getglobal("DeveloperExtractPropFrameNumberNameEdit"):SetText(tostring(CurInputNumberVal))
end

function DeveloperExtractPropFrameMaxNumBtn_OnClick()
  CurInputNumberVal = DeveloperStashPropList[ExtractItemIndex].ItemNum
  getglobal("DeveloperExtractPropFrameNumberNameEdit"):SetText(tostring(CurInputNumberVal))
end

function DeveloperExtractPropFrameConfirmBtn_OnClick(itemID, isExtract)
  local ExtractItemIndexId = 0
  local itemNum = 0
  if itemID then
    ExtractItemIndexId = itemID
    itemNum = GetDeveloperStashPropNumByItemID(itemID)
  else
    ExtractItemIndexId = DeveloperStashPropList[UserClickStashItemNumber].ItemID
    itemNum = DeveloperStashPropList[ExtractItemIndex].ItemNum
  end
  local def = ModEditorMgr:getItemDefById(ExtractItemIndexId) or ModEditorMgr:getBlockItemDefById(ExtractItemIndexId) or ItemDefCsv:get(ExtractItemIndexId)
  if def == nil then
    ShowGameTipsWithoutFilter(GetS(23004), 3)
    return
  elseif not tonumber(CurInputNumberVal) then
    ShowGameTipsWithoutFilter(GetS(21673), 3)
    return
  elseif tonumber(CurInputNumberVal) > tonumber(itemNum) then
    ShowGameTipsWithoutFilter(GetS(21669), 3)
    return
  end
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local uin = AccountManager:getUin()
  local standby1 = ""
  if ExtractItemIndexId and itemNum then
    local id = ExtractItemIndexId
    standby1 = standby1 .. id
    if def and def.Name then
      standby1 = standby1 .. "-" .. def.Name
    end
    local num = itemNum
    standby1 = standby1 .. "-" .. num
  end
  if not isExtract then
    standReportEvent("6001", "PROP_WAREHOUSE_TAKEPROPS", "Take", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = standby1
    })
  end
  local reportEvent = "purchase_failed"
  if ClientBackpack:enoughGridForItem(ExtractItemIndexId, tonumber(CurInputNumberVal)) then
    ShowNoTransparentLoadLoop()
    isBagExtract = true
    local code, ltype = DeveloperExtraStoreItem(uin, authorUin, mapId, ExtractItemIndexId, tonumber(CurInputNumberVal))
    if 1 == code and ltype then
      LoadDeveloperStashPropList()
      buildStoreSkuList()
      if isExtract then
        ShowGameTipsWithoutFilter(GetS(25103, def.Name), 3)
      else
        ShowGameTipsWithoutFilter(GetS(132), 3)
      end
      AddExtractPropTag(ExtractItemIndexId)
      reportEvent = "purchase_succeed"
    end
    HideNoTransparentLoadLoop()
  else
    local num = ClientBackpack:enoughGridForItemMaxNum(ExtractItemIndexId, tonumber(CurInputNumberVal))
    if num and 0 < num then
      ShowNoTransparentLoadLoop()
      isBagExtract = false
      local code, ltype = DeveloperExtraStoreItem(uin, authorUin, mapId, ExtractItemIndexId, num)
      if 1 == code and ltype then
        LoadDeveloperStashPropList()
        buildStoreSkuList()
        ShowGameTipsWithoutFilter(GetS(21674, num), 3)
        AddExtractPropTag(ExtractItemIndexId)
        reportEvent = "purchase_succeed"
      end
      HideNoTransparentLoadLoop()
    else
      if isExtract then
        ShowGameTipsWithoutFilter(GetS(25102), 3)
      else
        ShowGameTipsWithoutFilter(GetS(3678), 3)
      end
      SetItemCanBuyAgain(true)
    end
  end
  if not isExtract then
    standReportEvent("6001", "PROP_WAREHOUSE_TAKEPROPS", "Take", reportEvent, {
      cid = tostring(G_GetFromMapid()),
      standby1 = standby1
    })
  end
  getglobal("DeveloperExtractPropFrame"):Hide()
end

function GetGameMapidAndAuthorUin()
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  return mapId, authorUin
end

function DeveloperExtraStoreSuccess(itemID, itemnum)
  local mapid, authorUin = GetGameMapidAndAuthorUin()
  LoadDeveloperStashPropList()
  buildStoreSkuList()
  AddExtractPropTag(itemID)
  if isBagExtract then
    if isExtract then
      local def = ModEditorMgr:getItemDefById(itemID) or ModEditorMgr:getBlockItemDefById(itemID) or ItemDefCsv:get(itemID)
      if def then
        ShowGameTipsWithoutFilter(GetS(25103, def.Name), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(132), 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(21674, itemnum), 3)
  end
end

function DeveloperStoreResh(seq, reshtype, uin, authoruin, mapid, itemid, num, orderid)
  if reshtype == ErrorCode.DEV_MAPSTORE_NEED_REFRESH then
    local synccode = AAccountManager.cluster.developer.mapstore_info(authoruin, mapid, true)
    if synccode ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[synccode]), 3)
      return
    end
  end
  if reshtype == ErrorCode.DEV_MAPBAG_NEED_REFRESH then
    local synccode = AccountManager.cluster.developer.mapbag_info(mapid, true)
    if synccode ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[synccode]), 3)
      return
    end
  end
  local code, bag = AccountManager.cluster.developer.mapbag_info(mapid)
  if code ~= ErrorCode.OK then
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    return
  end
  local verSion = bag.Version
  SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOHOST, {
    order_id = orderid,
    role_id = uin,
    mapid = mapid,
    itemid = itemid,
    itemnum = num,
    authoruin = authoruin,
    version = verSion,
    seq = seq + 1
  })
end

function DeveloperExtraStoreItem(uin, authorUin, mapId, itemID, num)
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    local code = AccountManager:dev_mapbag_consume_item(0, authorUin, mapId, itemID, num)
    if code == ErrorCode.OK then
      if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
        CurMainPlayer:gainItems(itemID, num)
        SetItemCanBuyAgain(true)
        OnDeveloperBuyItemTriggerEventHost(itemID, CurMainPlayer:getUin(), num)
        return 1, true
      end
    else
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      SetItemCanBuyAgain(true)
      return 1, false
    end
  elseif CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
    if ns_shop_config2 and ns_shop_config2.Shop_ExtractItem_Switch and check_apiid_ver_conditions(ns_shop_config2.Shop_ExtractItem_Switch) then
      if AccountManager.cluster.developer.mapbag_info then
        local code, bag = AccountManager.cluster.developer.mapbag_info(mapId)
        if code == ErrorCode.OK then
          local luin = uin
          local seq = 1
          local lauthorUin = authorUin
          local lmapId = mapId
          local litemID = itemID
          local lnum = num
          local verSion = bag.Version
          
          local function callFun(ret)
            if ret and ret.ret == 0 and ret.data and ret.data.token then
              SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOHOST, {
                order_id = ret.data.token,
                role_id = luin,
                mapid = lmapId,
                itemid = litemID,
                itemnum = lnum,
                authoruin = lauthorUin,
                version = verSion,
                seq = seq
              })
            end
          end
          
          local url = g_http_root .. "miniw/mall?"
          local reqParams = {
            act = "extract_bag_item",
            item_id = itemID,
            item_num = num,
            get_type = 1
          }
          local paramStr, md5 = http_getParamMD5(reqParams)
          url = table.concat({
            url,
            paramStr,
            "&md5=",
            md5
          })
          ns_http.func.rpc(url, callFun, nil, nil, true, true)
          return 2, true
        end
      end
    else
      local code = AccountManager:dev_mapbag_consume_item(0, authorUin, mapId, itemID, num)
      if code == ErrorCode.OK then
        if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
          if isAbroadEvn() then
            SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.DEVELOPERSTORE_EXTRASTOREITEM_TOHOST, {
              itemid = itemID,
              itemnum = num,
              role_id = AccountManager:getUin()
            })
          else
            CurMainPlayer:ExtraStoreItem(1, itemID, num)
            SetItemCanBuyAgain(true)
          end
          return 1, true
        end
      else
        SetItemCanBuyAgain(true)
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
        return 1, false
      end
    end
  end
  return 1, true
end

function DeveloperUpdateExtractItemFrame(index)
  if 0 < index and index <= #DeveloperStashPropList then
    ExtractItemIndex = index
    local stashDef = DeveloperStashPropList[ExtractItemIndex]
    ExtractItemIndexId = stashDef.ItemID
    local itemDef = ModEditorMgr:getItemDefById(ExtractItemIndexId) or ModEditorMgr:getBlockItemDefById(ExtractItemIndexId) or ItemDefCsv:get(ExtractItemIndexId)
    local icon = getglobal("DeveloperExtractPropFrameIcon")
    local num = getglobal("DeveloperExtractPropFrameNum")
    local name = getglobal("DeveloperExtractPropFrameName")
    local chipIcon = getglobal("DeveloperExtractPropFrameChipIcon")
    local proTitle = getglobal("DeveloperExtractPropFrameProTitle")
    local proBkg = getglobal("DeveloperExtractPropFrameProBkg")
    local pro = getglobal("DeveloperExtractPropFramePro")
    local count = getglobal("DeveloperExtractPropFrameCount")
    local desc = getglobal("DeveloperExtractPropFrameDesc")
    if itemDef == nil then
      getglobal("DeveloperExtractPropFrameConfirmBtn"):Enable()
      getglobal("DeveloperExtractPropFrameConfirmBtnNormal"):SetGray(false)
      num:SetText(stashDef.ItemNum)
      name:SetText(GetS(23002))
      desc:SetText(GetS(21677))
      SetItemIcon(icon, 0)
    else
      getglobal("DeveloperExtractPropFrameConfirmBtn"):Enable()
      getglobal("DeveloperExtractPropFrameConfirmBtnNormal"):SetGray(false)
      SetItemIcon(icon, stashDef.ItemID)
      num:SetText(stashDef.ItemNum)
      name:SetText(itemDef.Name)
      chipIcon:Hide()
      proTitle:Hide()
      proBkg:Hide()
      pro:Hide()
      count:SetText("")
      desc:SetText(GetS(21675, itemDef.Name))
      local recycleDef = DefMgr:getRecycleDef(ExtractItemIndexId)
      local isUnLockItem = false
      if itemDef.Chip == 1 then
        local involvedDef = ItemDefCsv:get(itemDef.InvolvedID)
        if involvedDef ~= nil and 0 < involvedDef.UnlockFlag and not isItemUnlockByItemId(involvedDef.ID) then
          isUnLockItem = true
        end
      end
    end
  end
end

function DeveloperStoreMapPurchaseFrame_OnLoad()
  getglobal("DeveloperStoreMapPurchaseFrameTitleFrameName"):SetText(GetS(3745))
  getglobal("DeveloperStoreMapPurchaseFrameTitleFrameName"):SetPoint("left", "DeveloperStoreMapPurchaseFrameTitleFrame", "left", 80, 3)
  getglobal("DeveloperStoreItemSetFrameTitleFrameName"):SetText(GetS(21663))
  getglobal("DeveloperChooseOriginalFrameTitleFrameName"):SetText(GetS(21613))
end

function DeveloperStoreMapPurchaseFrame_OnShow()
  if ns_minidian_config and ns_minidian_config.MiniPointDataGuard then
    DeveloperMiniPointDataGuard = ns_minidian_config.MiniPointDataGuard
  end
  DeveloperStoreDealButtonShow()
  for i = 1, 50 do
    getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Hide()
  end
  if GetClientInfo():getNetworkState() == 0 then
    NoNetworkEnterStore()
  else
    buildPropTypeList(1, true)
    LoadDeveloperPropList()
    UpdateDeveloperStoreBoxPlane()
    if IsDeveloperStoreModeEdit() then
      standReportEvent("6002", "PROP_WARES", "-", "view", {
        cid = G_GetFromMapid()
      })
    end
  end
  ClientCurGame:setOperateUI(true)
  DeveloperStoreSetBtnChecked(true)
  DeveloperStoreDealSubmintButton()
  if IsDeveloperStoreModeEdit() then
    standReportEvent("6002", "PROP", "-", "view", {
      cid = G_GetFromMapid()
    })
  end
end

function DeveloperStoreMapPurchaseFrame_OnHide()
  GetInst("DevelopStoreDataManager"):SetDeleteDeveloperPropListTemp({})
  DeleteGruopTemp = {}
  ClientCurGame:setOperateUI(false)
  local tipsFrame = getglobal("PropTypeTipsFrame")
  if tipsFrame:IsShown() then
    tipsFrame:Hide()
  end
  GetInst("NewDeveloperStoreInterface"):CloseAll()
end

function DeveloperStoreMapPurchaseFrameProp_OnLoad()
  for i = 1, PropItemNumberMax / 2 do
    for j = 1, 2 do
      local prop = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. (i - 1) * 2 + j)
      prop:SetPoint("topleft", "DeveloperStoreMapPurchaseFramePropBoxPlane", "topleft", 12 + (j - 1) * 502, (i - 1) * 143)
    end
    local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Bkg")
  end
  NoNetworkEnterStore()
end

function cleanAllDeveloperSet()
  for i = 1, #GetInst("DevelopStoreDataManager"):GetDeveloperPropList() do
    getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Hide()
  end
end

function DeveloperStoreMapPurchaseFrameProp_OnShow()
  cleanAllDeveloperSet()
end

function UpdateDeveloperStoreBoxPlane(brefreshoffset)
  local listFrame = getglobal("DeveloperStoreMapPurchaseFramePropBox")
  local plane = getglobal("DeveloperStoreMapPurchaseFramePropBoxPlane")
  local rownum = math.floor((#GetInst("DevelopStoreDataManager"):GetDeveloperPropList() + 2) / 2)
  local height = 143 * rownum
  if height < listFrame:GetHeight() then
    height = listFrame:GetHeight()
  end
  plane:SetSize(1012, height)
  if brefreshoffset then
    listFrame:setCurOffsetY(0)
  end
end

function NoNetworkEnterStore()
  for i = 1, PropItemNumberMax do
    getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Hide()
  end
  getglobal("DeveloperStoreMapPurchaseFramePropAddItem"):Hide()
  getglobal("DeveloperStoreMapPurchaseFrameHead"):Show()
  getglobal("DeveloperStoreMapPurchaseFrameTxt"):Show()
  getglobal("DeveloperStoreMapPurchaseFrameTxt1"):Hide()
  getglobal("DeveloperStoreMapPurchaseFrameTxt2"):Hide()
  getglobal("DeveloperStoreMapPurchaseFrameSaveDeveloperItem"):Disable()
  return
end

function AdjustDeveloperStoreAuthorPropItem()
  for i = 1, PropItemNumberMax do
    local name = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Name")
    local icon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Icon")
    local rightNum = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "RightNum")
    local currencyIcon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "CurrencyIcon")
    local cost = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Cost")
    local tag = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Tag")
    local tagName = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TagName")
    local chip = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Chip")
    local redTag = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "RedTag")
    local hideIcon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "HideIcon")
    icon:Show()
    chip:Hide()
    redTag:Hide()
    rightNum:Show()
    currencyIcon:Show()
    cost:Show()
    tag:Show()
    tagName:Show()
    hideIcon:Hide()
  end
end

function UpdateDeveloperAuthorStoreProp()
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  for i = 1, PropItemNumberMax do
    local item = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i)
    if i <= #DeveloperPropList then
      item:Show()
      local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Bkg")
      local icon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Icon")
      local rightNum = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "RightNum")
      local name = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Name")
      local currencyIcon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "CurrencyIcon")
      local cost = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Cost")
      local desc = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Desc")
      local tag = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Tag")
      local tagName = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TagName")
      local discountCost = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "DiscountCost")
      local discountLine = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "DiscountLine")
      local swapBtnBkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapBkg")
      local miniPointIcon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "MiniPointIcon")
      local miniPoint = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "MiniPoint")
      local hideIcon = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "HideIcon")
      local downTips = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "DownTips")
      miniPointIcon:Hide()
      miniPoint:Hide()
      icon:Show()
      rightNum:Show()
      name:Show()
      currencyIcon:Show()
      cost:Show()
      desc:Show()
      tag:Show()
      tagName:Show()
      discountCost:Hide()
      discountLine:Hide()
      swapBtnBkg:SetBlendAlpha(0.25)
      hideIcon:Hide()
      downTips:Hide()
      name:SetTextColor(255, 255, 255)
      rightNum:SetTextColor(255, 253, 232)
      tagName:SetTextColor(255, 255, 255)
      cost:SetTextColor(255, 227, 38)
      discountCost:SetTextColor(165, 163, 163)
      miniPoint:SetTextColor(255, 227, 38)
      local id = DeveloperPropList[i].ItemID
      local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
      if itemDef == nil then
        SetItemIcon(icon, 0)
        name:SetText(GetS(23002))
        desc:SetText(GetS(23002), 228, 218, 207)
      else
        SetItemIcon(icon, DeveloperPropList[i].ItemID)
        name:SetText(itemDef.Name)
        local newDesc = ReplaceItemIdToItemName(DeveloperPropList[i].Desc)
        desc:SetText(newDesc, 228, 218, 207)
      end
      rightNum:SetText("\195\1511")
      cost:SetText(DeveloperPropList[i].CostNum)
      local scale = UIFrameMgr:GetScreenScaleY()
      local offsetX = name:GetTextExtentWidth(DeveloperPropList[i].CostNum) / scale + 3
      if DeveloperPropList[i].CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
        currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        currencyIcon:SetTexUV("icon_coin")
      elseif DeveloperPropList[i].CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
        currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        currencyIcon:SetTexUV("icon_bean")
      elseif DeveloperPropList[i].CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
        currencyIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
        currencyIcon:SetTexUV("icon10009")
        cost:SetText(DeveloperPropList[i].MiniPoint)
      elseif DeveloperPropList[i].CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
        currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        currencyIcon:SetTexUV("icon_coin")
        miniPointIcon:Show()
        miniPoint:Show()
        miniPoint:SetText(DeveloperPropList[i].MiniPoint)
      end
      currencyIcon:SetPoint("right", "DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "Cost", "left", -4, 2)
      cost:SetPoint("bottomright", "DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i, "bottomright", -5, -12)
      if DeveloperPropList[i].Tag > g_DeveloperConfig.Developer.TagType.None then
        tag:Show()
        if DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.Hot then
          tagName:SetText(GetS(21670))
          tag:SetTexUV("label_shop_set_hot")
        elseif DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.New then
          tagName:SetText(GetS(21671))
          tag:SetTexUV("label_shop_set_new")
        elseif DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.Recommend then
          tagName:SetText(GetS(21629))
          tag:SetTexUV("label_shop_set_commend")
        elseif DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.Popular then
          tagName:SetText(GetS(21630))
          tag:SetTexUV("label_shop_set_rage")
        elseif DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
          DeveloperPropList[i].PropCurTime = DeveloperPropList[i].LimitEnd - utils.ts2day(getServerNow())
          local str = ""
          if 0 >= DeveloperPropList[i].PropCurTime then
            str = GetS(23185)
          else
            str = GetS(23186, DeveloperPropList[i].PropCurTime)
          end
          tagName:SetText(str)
          tag:SetTexUV("label_shop_set_time")
        elseif DeveloperPropList[i].Tag == g_DeveloperConfig.Developer.TagType.Discount then
          if DeveloperPropList[i].LimitStart ~= DeveloperPropList[i].LimitEnd then
            DeveloperPropList[i].PropCurTime = DeveloperPropList[i].LimitEnd - utils.ts2day(getServerNow())
            local str = ""
            if 0 >= DeveloperPropList[i].PropCurTime then
              str = GetS(23187)
            else
              str = GetS(23188, DeveloperPropList[i].PropCurTime)
              discountCost:Show()
              discountLine:Show()
              discountCost:SetText(DeveloperPropList[i].CostNum)
              cost:SetText(DeveloperPropList[i].DiscountCostNum)
              local discountCostWidth = discountCost:GetTextExtentWidth(DeveloperPropList[i].CostNum)
              discountLine:SetWidth(discountCostWidth + 10)
              discountCost:SetPoint("bottomright", "DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i, "bottomright", -52, -14)
              discountLine:SetPoint("bottomright", "DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i, "bottomright", -45, -22)
              currencyIcon:SetPoint("right", "DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "DiscountCost", "right", -discountCostWidth - 10, 0)
            end
            tagName:SetText(str)
          else
            tagName:SetText(GetS(23187))
          end
          tag:SetTexUV("label_shop_set_sale")
        end
      else
        tag:Hide()
        tagName:SetText("")
      end
      if DeveloperPropList[i].Visible == 0 then
        hideIcon:Show()
        local nameWidth = name:GetTextExtentWidth(itemDef and itemDef.Name or GetS(23002))
        hideIcon:SetPoint("left", name:GetName(), "left", nameWidth + 4, 0)
      end
      item:SetGray(DeveloperPropList[i].Updown == 0)
      if DeveloperPropList[i].Updown == 0 then
        downTips:Show()
        currencyIcon:Hide()
        cost:Hide()
        discountCost:Hide()
        discountLine:Hide()
        miniPointIcon:Hide()
        miniPoint:Hide()
        name:SetTextColor(255, 255, 255)
        rightNum:SetTextColor(255, 253, 232)
        tagName:SetTextColor(255, 255, 255)
        downTips:SetTextColor(255, 255, 255)
      end
    else
      item:Hide()
    end
  end
  local code = 1001
  local info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
    end
  end
  getglobal("DeveloperStoreMapPurchaseFrameSaveDeveloperItem"):Enable()
  getglobal("DeveloperStoreMapPurchaseFrameHead"):Hide()
  getglobal("DeveloperStoreMapPurchaseFrameTxt"):Hide()
  local addBtn = getglobal("DeveloperStoreMapPurchaseFramePropAddItem")
  addBtn:Show()
  if code == ErrorCode.OK then
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    if #StoreSkuList >= (cfg and cfg.LimitMapStoreItem or 0) then
      addBtn:Hide()
    end
    getglobal("DeveloperStoreMapPurchaseFrameNumberTips"):SetText(GetS(21662) .. #DeveloperPropList .. "/" .. (cfg and cfg.LimitMapStoreItem or 0))
  else
    addBtn:Hide()
    getglobal("DeveloperStoreMapPurchaseFrameNumberTips"):SetText(GetS(21662) .. "\239\188\15430/30")
  end
  UpdateDeveloperStoreBoxPlane()
end

function DeveloperGetLimtStr()
  local code, cfg = GetInst("DevelopStoreDataManager"):GetDeveloperCfg()
  return GetS(21662) .. #GetInst("DevelopStoreDataManager"):GetDeveloperPropList() .. "/" .. (cfg and cfg.LimitMapStoreItem or 0)
end

function DeveloperPropAddGridTemplate_OnClick()
  GetInst("DevelopStoreDataManager"):SetIsSelectAddPropBtn(true)
  isFirstClickMoneyLable = true
  isFirstClickItemLable = true
  CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
  CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Money
  cancelLockStateOfMoveItem()
  if getglobal("DeveloperStoreMapPurchaseFrame"):IsShown() then
    standReportEvent("6002", "PROP_WARES", "WaresAdd", "click", {
      cid = G_GetFromMapid()
    })
    GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(0)
    OpenDevelopStoreItemSet()
  end
  getglobal("DeveloperChooseOriginalFrameOkBtn"):SetClientID(0)
  standReportEvent("6002", "PROP_STOREBUY", "AddGoods", "click", {
    cid = G_GetFromMapid()
  })
end

function cancelLockStateOfMoveItem()
  if SwapBtnSwich ~= 0 then
    for i = 1, #GetInst("DevelopStoreDataManager"):GetDeveloperPropList() do
      local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TransparentBkg")
      local btn = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapMoveBtn")
      bkg:Hide()
      btn:Hide()
      SwapBtnSwich = 0
      getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Enable()
    end
  end
end

function ItemMoveOpenBtn_OnClick()
  local number = string.sub(this:GetName(), 46, -9)
  local swapBkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. number .. "TransparentBkg")
  local swapBtn = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. number .. "SwapMoveBtn")
  local propList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  if number == SwapBtnSwich then
    for i = 1, #propList do
      local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TransparentBkg")
      local btn = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapMoveBtn")
      bkg:Hide()
      btn:Hide()
      SwapBtnSwich = 0
      local item = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i)
      item:Enable()
      if propList[i].Updown == 0 then
        item:SetGray(true)
      end
    end
    return
  end
  for i = 1, #propList do
    local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TransparentBkg")
    local btn = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapMoveBtn")
    local swapBtnBkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapBkg")
    if SwapBtnSwich ~= number then
      bkg:Show()
      btn:Show()
      swapBtnBkg:Show()
      getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Disable()
    else
      bkg:Hide()
      btn:Hide()
      if i == #propList then
        SwapBtnSwich = 0
        return
      end
    end
  end
  swapBkg:Hide()
  swapBtn:Hide()
  SwapBtnSwich = number
end

function ItemSwapBtn_OnClick()
  local strname = this:GetName()
  local number1 = GetDeveloperStoreItemSwapNum(strname)
  local number2 = tonumber(SwapBtnSwich)
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  local data1, data2 = DeveloperPropList[number1], DeveloperPropList[number2]
  if not data1 or not data2 then
    ShowGameTips("\230\149\176\230\141\174\233\148\153\232\175\175\239\188\140\232\175\183\233\135\141\230\150\176\230\137\147\229\188\128\229\149\134\229\186\151")
    return
  end
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  StoreSkuList[data1.RealPos], StoreSkuList[data2.RealPos] = StoreSkuList[data2.RealPos], StoreSkuList[data1.RealPos]
  LoadDeveloperPropList(true)
  for i = 1, #DeveloperPropList do
    local bkg = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "TransparentBkg")
    local btn = getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i .. "SwapMoveBtn")
    bkg:Hide()
    btn:Hide()
    SwapBtnSwich = 0
    getglobal("DeveloperStoreMapPurchaseFramePropBoxPropItem" .. i):Enable()
  end
end

function GetDeveloperStoreItemSwapNum(strname)
  local strnum = string.gsub(strname, "DeveloperStoreMapPurchaseFramePropBoxPropItem", "")
  strnum = string.gsub(strnum, "SwapMoveBtn", "")
  return tonumber(strnum)
end

function DeveloperStoreSaveBtn_OnClick()
  standReportEvent("6002", "PROP", "Save", "click", {
    cid = G_GetFromMapid(),
    standby1 = GetInst("DevelopStoreDataManager"):GetCurShopType()
  })
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  cancelLockStateOfMoveItem()
  local delete_code = -1
  if #DeleteGruopTemp ~= 0 then
    for k, v in pairs(DeleteGruopTemp) do
      DeveloperStoreRmitemgroup(AccountManager:getUin(), mapId, v, true)
    end
  end
  local DeleteDeveloperPropListTemp = GetInst("DevelopStoreDataManager"):GetDeleteDeveloperPropListTemp()
  if #DeleteDeveloperPropListTemp ~= 0 and DeveloperStoreRmitemlist(AccountManager:getUin(), mapId, DeleteDeveloperPropListTemp) then
    delete_code = ErrorCode.OK
  end
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  local bShowTips = false
  if StoreSkuList and 0 < #StoreSkuList then
    if DeveloperStoreSetItemlist(AccountManager:getUin(), mapId, StoreSkuList) then
      bShowTips = true
    end
  elseif not DeveloperStoreIsExit() then
    local mapId, authorUin = GetMapIdAndUin()
    if mapId ~= 0 and authorUin ~= 0 then
      local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
      local list = {}
      for k, v in pairs(StoreGroupTypeMap) do
        table.insert(list, v)
      end
      if #list ~= 0 and DeveloperStoreSetGroups(authorUin, mapId, list) then
        bShowTips = true
      end
    end
  end
  if delete_code == ErrorCode.OK then
    bShowTips = true
  end
  GetInst("NewDeveloperStoreInterface"):SaveInfo(function(code)
    getglobal("DeveloperStoreMapPurchaseFrame"):Hide()
    if bShowTips or code == 0 then
      if DeveloperStoreMapIsUpload(mapId) then
        ShowGameTipsWithoutFilter(GetS(21609), 3)
      else
        ShowGameTipsWithoutFilter(GetS(23049), 3)
      end
    end
    if bShowTips and type(StoreSkuList) == "table" then
      SSMgrAd:OnDeverloperStoreSave(deep_copy_table(StoreSkuList))
    end
    local GroupID = gStoreGroupTypList[gSelectPropType]
    if not GroupID then
      return
    end
    local standby1 = getGroupTypeName(GroupID)
    standReportEvent("6002", "PROP_STOREBUY", "AddGoodsList", "click", {
      cid = G_GetFromMapid(),
      standby1 = standby1
    })
  end)
end

function DeveloperStoreMapPurchaseFrameCloseBtn_OnClick()
  cancelLockStateOfMoveItem()
  getglobal("DeveloperStoreMapPurchaseFrame"):Hide()
end

function DeveloperStoreMapPurchaseFrameHelpBtn_OnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(23170),
    textContent = GetS(23169)
  })
  standReportEvent("6002", "PROP", "Help", "click", {
    cid = G_GetFromMapid()
  })
  standReportEvent("6002", "PROP_HELP", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function UpdateDeveloperStoreBuyItemFrameActDesc(index)
  local frame = getglobal("DeveloperStoreBuyItemFrame")
  if not frame or not frame:IsShown() then
    return
  end
  local actDesc = getglobal("DeveloperStoreBuyItemFrameActDesc")
  if not actDesc then
    return
  end
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  if index and 0 < index and index <= #DeveloperPropList then
    local propDef = DeveloperPropList[index]
    local actDescStr = ""
    if propDef.Tag == g_DeveloperConfig.Developer.TagType.Timelimit and propDef.LimitTimeSaleNum and 0 < propDef.LimitTimeSaleNum then
      local mapId = G_GetFromMapid()
      local stock = GetInst("DevelopStoreDataManager"):GetStoreSkuItemStock(mapId, propDef.ItemID)
      actDescStr = string.format("%s#cFFE326%s#n%s", GetS(23191), stock, GetS(23190))
    end
    if propDef.LimitBuyNum and 0 < propDef.LimitBuyNum then
      actDescStr = actDescStr .. string.format(" %s#cFFE326%s#n%s", GetS(23189), propDef.LimitBuyNum, GetS(23190))
    end
    if actDescStr ~= "" then
      actDesc:Show()
      actDesc:SetText(actDescStr, 255, 255, 255)
    end
  end
end

function UpdateDeveloperStoreBuyItemFrame(index)
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  if 0 < index and index <= #DeveloperPropList then
    local propDef = DeveloperPropList[index]
    BuyItemIndex = index
    local icon = getglobal("DeveloperStoreBuyItemFrameIcon")
    local num = getglobal("DeveloperStoreBuyItemFrameNum")
    local name = getglobal("DeveloperStoreBuyItemFrameName")
    local desc = getglobal("DeveloperStoreBuyItemFrameDesc")
    local costtips1 = getglobal("DeveloperStoreBuyItemFrameCostTips1")
    local costtips = getglobal("DeveloperStoreBuyItemFrameCostTips")
    local costtipsContent = getglobal("DeveloperStoreBuyItemFrameContentFrameContent")
    local tag = getglobal("DeveloperStoreBuyItemFrameTag")
    local tagName = getglobal("DeveloperStoreBuyItemFrameTagName")
    local actDesc = getglobal("DeveloperStoreBuyItemFrameActDesc")
    tag:Hide()
    tagName:Hide()
    actDesc:Hide()
    if IsOpenSavePlayerData() then
      costtips1:Show()
      costtips:Hide()
      costtips1:SetText(GetS(9312200), 253, 230, 66)
      costtipsContent:SetText(GetS(9312201), 224, 220, 202)
    else
      costtips1:Hide()
      costtips:Show()
    end
    SetItemIcon(icon, propDef.ItemID)
    num:SetText("x1")
    local buyBtn = getglobal("DeveloperStoreBuyItemFrameBuyBtn")
    local buyBtnIcon = getglobal("DeveloperStoreBuyItemFrameBuyBtnIcon")
    local buyBtnDisCost = getglobal("DeveloperStoreBuyItemFrameBuyBtnDiscountCost")
    local buyBtnDistLine = getglobal("DeveloperStoreBuyItemFrameBuyBtnDiscountLine")
    local buyBtnNum = getglobal("DeveloperStoreBuyItemFrameBuyBtnNum")
    local miniCoinBuyBtn = getglobal("DeveloperStoreBuyItemFrameMiniCoinBuyBtn")
    local miniCoinBuyBtnIcon = getglobal("DeveloperStoreBuyItemFrameMiniCoinBuyBtnIcon")
    local miniCoinBuyBtnDisCost = getglobal("DeveloperStoreBuyItemFrameMiniCoinBuyBtnDiscountCost")
    local miniCoinBuyBtnDisLine = getglobal("DeveloperStoreBuyItemFrameMiniCoinBuyBtnDiscountLine")
    local miniCoinBuyBtnNum = getglobal("DeveloperStoreBuyItemFrameMiniCoinBuyBtnNum")
    local miniPointBuyBtn = getglobal("DeveloperStoreBuyItemFrameMiniPointBuyBtn")
    buyBtn:Show()
    buyBtnDisCost:Hide()
    buyBtnDistLine:Hide()
    miniCoinBuyBtn:Hide()
    miniCoinBuyBtnDisCost:Hide()
    miniCoinBuyBtnDisLine:Hide()
    miniPointBuyBtn:Hide()
    buyBtnIcon:SetPoint("center", buyBtn:GetName(), "center", -15, 0)
    buyBtnNum:SetPoint("left", buyBtnIcon:GetName(), "right", 5, 0)
    if propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
      buyBtnIcon:SetTexUV("icon_coin")
    elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
      buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      buyBtnIcon:SetTexUV("icon_bean")
    elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      buyBtnIcon:SetTexUV("icon10009")
    elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      buyBtnIcon:SetTexUV("icon_coin")
      if DeveloperMiniPointDataGuard == 0 then
        buyBtn:Hide()
        miniCoinBuyBtn:Show()
        miniPointBuyBtn:Show()
        miniCoinBuyBtnNum:Show()
        miniCoinBuyBtnNum:SetText(propDef.CostNum)
        local miniPointNum = getglobal("DeveloperStoreBuyItemFrameMiniPointBuyBtnNum")
        miniPointNum:Show()
        miniPointNum:SetText(propDef.MiniPoint)
      end
    end
    local itemDef = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
    if itemDef == nil then
      name:SetText(GetS(23002))
      desc:SetText(GetS(23002), 255, 255, 255)
    else
      name:SetText(itemDef.Name)
      local newDesc = ReplaceItemIdToItemName(itemDef.Desc)
      desc:SetText(newDesc, 255, 255, 255)
      local nameWidth = name:GetTextExtentWidth(itemDef.Name)
      tag:SetPoint("left", "DeveloperStoreBuyItemFrameName", "left", nameWidth + 4, 0)
      if propDef.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
        tag:SetTexUV("frame_xianshi")
        propDef.PropCurTime = propDef.LimitEnd - utils.ts2day(getServerNow())
        if 0 >= propDef.PropCurTime then
          tagName:SetText(GetS(23185))
        else
          tagName:SetText(GetS(23186, propDef.PropCurTime))
        end
        tag:Show()
        tagName:Show()
      elseif propDef.Tag == g_DeveloperConfig.Developer.TagType.Discount then
        tag:SetTexUV("frame_youhui")
        if propDef.LimitStart ~= propDef.LimitEnd then
          propDef.PropCurTime = propDef.LimitEnd - utils.ts2day(getServerNow())
          if 0 >= propDef.PropCurTime then
            tagName:SetText(GetS(23187))
          else
            tagName:SetText(GetS(23188, propDef.PropCurTime))
          end
        end
        tag:Show()
        tagName:Show()
      end
      UpdateDeveloperStoreBuyItemFrameActDesc(index)
    end
    if itemDef and itemDef.Type == ITEM_TYPE_PACK then
      getglobal("DeveloperStoreBuyItemFrameCatInfo"):Show()
    else
      getglobal("DeveloperStoreBuyItemFrameCatInfo"):Hide()
    end
    buyBtnNum:SetText(propDef.CostNum)
    if propDef.Tag == g_DeveloperConfig.Developer.TagType.Discount and propDef.DiscountCostNum ~= propDef.CostNum and 0 < propDef.PropCurTime then
      buyBtnDisCost:Show()
      buyBtnDistLine:Show()
      buyBtnNum:SetText(propDef.DiscountCostNum)
      buyBtnDisCost:SetText(propDef.CostNum)
      local disCostWidth = buyBtnDisCost:GetTextExtentWidth(propDef.CostNum)
      buyBtnDistLine:SetWidth(disCostWidth + 10)
      buyBtnIcon:SetPoint("center", buyBtn:GetName(), "center", -30, 0)
      buyBtnDisCost:SetPoint("left", buyBtnIcon:GetName(), "right", 5, 0)
      buyBtnDistLine:SetPoint("left", buyBtnDisCost:GetName(), "left", -5, 0)
      buyBtnNum:SetPoint("left", buyBtnIcon:GetName(), "right", disCostWidth + 12, 0)
    elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      buyBtnNum:SetText(propDef.MiniPoint)
    else
      if propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      else
      end
    end
    if propDef.ADExchange == 1 and IsDeveloperStoreAdCanShow(101) then
      getglobal("DeveloperStoreBuyItemFrameADBtn"):Show()
      getglobal("DeveloperStoreBuyItemFrameBuyBtn"):SetPoint("bottom", "DeveloperStoreBuyItemFrameChenDi", "bottom", -130, -7)
      getglobal("DeveloperStoreBuyItemFrameBuyBtn"):setAbsRect(0, 0, 182, 61)
      local mapId = 0
      local authorUin = 0
      if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
        local wdesc = AccountManager:getCurWorldDesc()
        mapId = wdesc.fromowid
        authorUin = getFromOwid(wdesc.fromowid)
        if wdesc.fromowid == 0 then
          mapId = wdesc.worldid
          authorUin = AccountManager:getUin()
        end
      else
        mapId = DeveloperFromOwid
        authorUin = getFromOwid(mapId)
      end
      setCurItemSimpleInfos(authorUin, mapId, propDef.ItemID)
      StatisticsAD("show", 101, nil, authorUin, mapId, propDef.ItemID)
    else
      getglobal("DeveloperStoreBuyItemFrameADBtn"):Hide()
      getglobal("DeveloperStoreBuyItemFrameBuyBtn"):SetPoint("bottom", "DeveloperStoreBuyItemFrameChenDi", "bottom", 0, -7)
    end
    if DeveloperMiniPointDataGuard == 1 then
      if propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
        buyBtn:Hide()
        getglobal("DeveloperStoreBuyItemFrameADBtn"):Show()
        getglobal("DeveloperStoreBuyItemFrameADBtn"):SetPoint("bottomright", "DeveloperStoreBuyItemFrameChenDi", "bottomright", -160, -7)
        getglobal("DeveloperStoreBuyItemFrameADBtn"):setAbsRect(0, 0, 182, 61)
      elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
        getglobal("DeveloperStoreBuyItemFrameADBtn"):Show()
        getglobal("DeveloperStoreBuyItemFrameADBtn"):SetPoint("bottomright", "DeveloperStoreBuyItemFrameChenDi", "bottomright", -28, -7)
        getglobal("DeveloperStoreBuyItemFrameADBtn"):setAbsRect(0, 0, 182, 61)
        buyBtn:SetPoint("bottom", "DeveloperStoreBuyItemFrameChenDi", "bottom", -130, -7)
        buyBtn:setAbsRect(0, 0, 182, 61)
        buyBtn:Show()
        miniCoinBuyBtn:Hide()
        miniPointBuyBtn:Hide()
      end
    elseif propDef.ADExchange == 1 and IsDeveloperStoreAdCanShow(101) then
      getglobal("DeveloperStoreBuyItemFrameADBtn"):SetPoint("bottomright", "DeveloperStoreBuyItemFrameChenDi", "bottomright", -28, -7)
      getglobal("DeveloperStoreBuyItemFrameADBtn"):setAbsRect(0, 0, 182, 61)
    end
  end
end

function DeveloperStoreItem_OnClick()
  isFirstClickMoneyLable = true
  isFirstClickItemLable = true
  local index = tonumber(string.sub(this:GetName(), -1, -1))
  if string.find(this:GetName(), "DeveloperStoreMapPurchaseFramePropBoxPropItem") then
    index = tonumber(string.sub(this:GetName(), 46, -1))
  elseif string.find(this:GetName(), "DeveloperStoreSkuFrameListItem") then
    index = this:GetClientUserData(0)
  end
  GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(index)
  if getglobal("DeveloperStoreSkuFrame"):IsShown() then
    local GroupID = gStoreGroupTypList[gSelectPropType]
    if ItemGroupID2StandReportKeyForContainer[GroupID] then
      local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
      local Item = DeveloperPropList[index]
      local slot = index
      local standby1 = Item.ItemID == ITEM_PASSPORT and 1 or 2
      local standby2
      if Item.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
        standby2 = 1
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
        standby2 = 2
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
        standby2 = 3
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
        standby2 = 5
      elseif Item.ADExchange == 1 then
        standby2 = 4
      end
      standReportEvent("60", ItemGroupID2StandReportKeyForContainer[GroupID], "Props", "click", {
        slot = slot,
        standby1 = standby1,
        standby2 = standby2
      })
      ReportStoreCardPpopDetails(true, slot)
    end
    getglobal("DeveloperStoreBuyItemFrame"):Show()
    UpdateDeveloperStoreBuyItemFrame(index)
  elseif getglobal("DeveloperStoreMapPurchaseFrame"):IsShown() then
    OpenDevelopStoreItemSet()
  end
end

function DeveloperStoreBuyItemFrameCloseBtn_OnClick()
  getglobal("DeveloperStoreBuyItemFrame"):Hide()
  local mapid = G_GetFromMapid()
  standReportEvent("6001", "PROP_DETAILS", "Close", "click", {
    cid = tostring(mapid)
  })
end

function DeveloperStoreAdGetItem(ispassport, entryType)
  Log("----DeveloperStoreAdGetItem---")
  local propDef
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  if ispassport and ishost then
    propDef = getPassPortDef()
  else
    propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  end
  if not propDef then
    return
  end
  local needNum = propDef.CostNum
  local mapId = 0
  local authorUin = 0
  local mapversion = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    mapversion = wdesc.shareVersion
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local def = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
  if def == nil then
    ShowGameTipsWithoutFilter(GetS(23005), 3)
    return
  end
  local adPos = 101
  if ispassport and propDef.ItemID == ITEM_PASSPORT then
    adPos = 103
  end
  local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
  local code = AccountManager:dev_mapbag_dev_ad_buy_item(0, authorUin, tostring(mapId), propDef.ItemID, 1, propDef.Name, adPos, GetCurrentCSRoomId(), extend_data)
  if code == ErrorCode.OK then
    if isAbroadEvn() and (propDef.LimitTimeSaleNum and 0 < propDef.LimitTimeSaleNum or propDef.LimitBuyNum and 0 < propDef.LimitBuyNum) then
      DoUpateStoreItem(authorUin, mapId, propDef.ItemID, nil, function()
        buildStoreSkuList()
      end)
    end
    SetPlayerPurchaseFlag(true, 4, 1)
    local b_report = false
    if propDef.ItemID == ITEM_PASSPORT then
      if propDef.PassPortInfo and #propDef.PassPortInfo == 4 and 0 < mapId then
        local iEndTime = AccountManager:getCurWorldPassPortEndTime(mapId)
        if -1 <= iEndTime then
          local nowTime = AccountManager:getSvrTime()
          if iEndTime <= nowTime then
            iEndTime = AccountManager:getSvrTime() + propDef.PassPortInfo[1] * 86400
          else
            iEndTime = iEndTime + propDef.PassPortInfo[1] * 86400
          end
          AccountManager:setCurWorldPassPortEndTime(mapId, iEndTime)
          gPassPortEndTime = iEndTime
        end
        if getglobal("PassPortConfirmBuyFrame"):IsShown() then
          getglobal("PassPortConfirmBuyFrame"):Hide()
        end
        ShowGameTipsWithoutFilter(GetS(23010), 3)
        getglobal("PassPortBuySuccessFrame"):Show()
      end
      if not ispassport then
        b_report = true
      end
    else
      b_report = true
      DeveloperStoreBuyItemSuccess(propDef.ItemID, true)
    end
    if b_report then
      local entryType
      if IsAdUseNewLogic(101) then
        entryType = ad_data_new.entryType
      else
        StatisticsAD("finish", 101, nil, authorUin, mapId, propDef.ItemID)
        entryType = t_ad_data.entryType
      end
      if mapId == nil or mapId == 0 then
        mapId = G_GetFromMapid()
      end
      local extra = {
        cid = tostring(mapId),
        standby3 = 101
      }
      if propDef then
        extra.standby1 = propDef.ItemID
        extra.standby2 = propDef.Name
      end
      local standby1 = ""
      local standby2 = gOpenDeveloperStoreFrom
      if propDef and propDef.ItemID and propDef.Name then
        standby1 = propDef.ItemID .. "-" .. propDef.Name
      end
      local reportParam = {
        cid = tostring(mapId),
        standby1 = standby1,
        standby2 = standby2
      }
      if "DeveloperStore" == entryType then
        standReportEvent("6001", "PROP_DETAILS", "AdPurchaseButton", "ad_complete", reportParam)
      end
      if "TopPurchaseInMap" == entryType then
        standReportEvent("1003", "FAST_PURCHASE_POPUP", "AdPurchaseButton", "ad_complete", extra)
        standReportEvent("6001", "STORE_POPUP", "AdPurchaseButton", "ad_complete", reportParam)
      end
      if "TopPurchaseInMapOnline" == entryType then
        standReportEvent("1001", "FAST_PURCHASE_POPUP", "AdPurchaseButton", "ad_complete", extra)
        standReportEvent("6001", "STORE_POPUP", "AdPurchaseButton", "ad_complete", reportParam)
      end
    end
  elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    local lv = DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
    local sid = t_ErrorCodeToString[code]
    if sid and lv then
      local s = GetS(sid, lv)
      if s and s ~= "" then
        ShowGameTipsWithoutFilter(s, 3)
      end
    end
  else
    return
  end
end

function DeveloperStoreBuyItemSuccess(itemId, isExtract)
  if isExtract then
    LoadDeveloperStashPropList()
    CurInputNumberVal = GetDeveloperStashPropNumByItemID(itemId)
    DeveloperExtractPropFrameConfirmBtn_OnClick(itemId, isExtract)
  else
    ShowGameTipsWithoutFilter(GetS(131), 3)
  end
end

function DeveloperStoreBuyItemStandReport(isSuccess, getItemType, entryType, propDef, reportParam)
  local extra = {
    cid = tostring(G_GetFromMapid())
  }
  if propDef then
    extra.standby1 = propDef.ItemID
    extra.standby2 = propDef.Name
  end
  if reportParam and reportParam.standby3 then
    reportParam.standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
  end
  if isSuccess then
    if getItemType == "Buy" then
      if "DeveloperStore" == entryType then
        standReportEvent("6001", "PROP_DETAILS", "PurchaseButton", "purchase_succeed", reportParam)
      end
      if "TopPurchaseInMap" == entryType then
        standReportEvent("1003", "FAST_PURCHASE_POPUP", "PurchaseButton", "purchase_succeed", extra)
        standReportEvent("6001", "STORE_POPUP", "PurchaseButton", "purchase_succeed", reportParam)
      end
      if "TopPurchaseInMapOnline" == entryType then
        standReportEvent("1001", "FAST_PURCHASE_POPUP", "PurchaseButton", "purchase_succeed", extra)
        standReportEvent("6001", "STORE_POPUP", "PurchaseButton", "purchase_succeed", reportParam)
      end
    elseif getItemType == "Ad" then
    end
  elseif getItemType == "Buy" then
    if "DeveloperStore" == entryType then
      standReportEvent("6001", "PROP_DETAILS", "PurchaseButton", "purchase_failed", reportParam)
    end
    if "TopPurchaseInMap" == entryType then
      standReportEvent("1003", "FAST_PURCHASE_POPUP", "PurchaseButton", "purchase_failed", extra)
      standReportEvent("6001", "STORE_POPUP", "PurchaseButton", "purchase_failed", reportParam)
    end
    if "TopPurchaseInMapOnline" == entryType then
      standReportEvent("1001", "FAST_PURCHASE_POPUP", "PurchaseButton", "purchase_failed", extra)
      standReportEvent("6001", "STORE_POPUP", "PurchaseButton", "purchase_failed", reportParam)
    end
  elseif getItemType == "Ad" then
  end
end

function DeveloperStoreBuyItemFrameBuyBtn_OnClick()
  DeveloperStoreBuyItemFrameBuyBtn(nil, {isExtract = true, isClick = true})
end

function GetDeveloperStoreBuyItemMiniCoinCostNum(miniCoinData)
  if not miniCoinData then
    return 0
  end
  local costNum = 0
  if GetClientInfo():getApiId() >= 300 then
    if GetClientInfo():getApiId() == 307 and GetHuaweiLoginFlag() then
      costNum = GetHuaweiPricesInfo()
    elseif GetClientInfo():getApiId() == 336 then
      local rate = vivoGetCurrencyRate()
      local code = vivoGetCurrencyCode()
      costNum = miniCoinData.Cost * rate
    else
      costNum = miniCoinData.Cost
    end
  else
    costNum = miniCoinData.Cost
  end
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if vipinfo then
    if isQQGame() then
      if isBlueVip(vipInfo) and vipInfo.vipLevel >= 1 and vipInfo.vipLevel <= 8 then
        costNum = miniCoinData.Cost * 0.8
      end
    elseif GetClientInfo():getApiId() == 109 and isYellowVip(vipInfo) and vipInfo.vipLevel >= 1 and vipInfo.vipLevel <= 8 then
      costNum = miniCoinData.Cost * 0.8
    end
  end
  return costNum
end

function DeveloperStoreBuyItemForMoneyNotEnough(needNum, hasNum, itemID)
  local lackNum = needNum - hasNum
  local tCoinListDef = GetInst("ShopDataManager"):InitMiniCoinList()
  if tCoinListDef then
    local coinListDef = copy_table(tCoinListDef)
    for k, v in pairs(coinListDef) do
      v.SrcNum = v.Num
      if v.MiniCoinWithLimit and v.MiniCoinWithLimit ~= 0 then
        v.SrcNum = v.MiniCoinWithLimit
      end
    end
    table.sort(coinListDef, function(a, b)
      return a.SrcNum < b.SrcNum
    end)
    local rechargeData = coinListDef[#coinListDef]
    for i = 1, #coinListDef do
      print("lwtaoP coinListDef num = ", coinListDef[i].Num)
      if lackNum <= coinListDef[i].SrcNum then
        rechargeData = coinListDef[i]
        break
      end
    end
    local reportData = {
      standby1 = itemID,
      standby2 = rechargeData.Name,
      cid = tostring(G_GetFromMapid())
    }
    
    local function cb(btnName, data)
      if btnName == "right" and data then
        standReportEvent("6001", "PROP_DETAILS", "PROP_DETAILS_RECHARGE", "click", reportData)
        GetInst("DevelopStoreDataManager"):CreatePropRechargeEvent(reportData)
        BuyMiniCoin(data)
      end
    end
    
    local costNum = GetDeveloperStoreBuyItemMiniCoinCostNum(rechargeData)
    rechargeAmount = costNum
    local text = GetS(453, costNum, rechargeData.Num)
    local from = 1
    if isAbroadEvn() then
      local cost, buyNum = GetPayRealCost(lackNum)
      text = GetS(453, cost, buyNum)
      StoreMsgBox(20, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost, from)
    else
      StoreMsgBox(20, text, GetS(456), -1, lackNum, needNum, nil, cb, rechargeData, from)
    end
    standReportEvent("6001", "PROP_DETAILS", "PROP_DETAILS_RECHARGE", "view", reportData)
    GetInst("UGCCommon"):DispatchStoreMsgBoxUI("")
    NotEnoughCoinDataName = rechargeData.Name
  end
end

local bItemCanBuy = false
local lastBuyTime = 0

function IsItemCanBuy()
  if os.time() - lastBuyTime >= 10 then
    return true
  end
  return bItemCanBuy
end

function SetItemCanBuyAgain(bCan)
  bItemCanBuy = bCan
end

function DeveloperStoreBuyItemFrameBuyBtn(ispassport, param)
  if not IsItemCanBuy() then
    ShowGameTips(GetS(23206))
    return
  end
  NotEnoughCoinDataName = nil
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local mapId = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
    end
  else
    mapId = DeveloperFromOwid
  end
  if not DeveloperStoreMapIsUpload(mapId) then
    ShowGameTipsWithoutFilter(GetS(23048))
    return
  end
  isExtract = false
  if param and param.isExtract then
    isExtract = param.isExtract
  end
  GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(GetInst("DevelopStoreDataManager"):GetUserClickPropNumber(), param and param.propId)
  if isExtract then
    lastBuyTime = os.time()
    SetItemCanBuyAgain(false)
  end
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local propDef = GetDeveloperStorePropDef(ispassport, ishost, param)
  if not propDef then
    return
  end
  local needNum = propDef.CostNum
  if propDef.Tag == g_DeveloperConfig.Developer.TagType.Discount then
    needNum = propDef.DiscountCostNum
  end
  local mapId = 0
  local authorUin = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local entryType = "DeveloperStore"
  if param and param.entryType then
    entryType = param.entryType
  end
  local standby1 = ""
  local standby2 = gOpenDeveloperStoreFrom
  local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
  if propDef.ItemID and propDef.Name and propDef.CostType and propDef.CostNum then
    standby1 = propDef.ItemID .. "-" .. propDef.Name .. "-" .. propDef.CostType .. "-" .. propDef.CostNum
  end
  local reportParam = {
    cid = tostring(G_GetFromMapid()),
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  }
  local def = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
  if def == nil then
    ShowGameTipsWithoutFilter(GetS(23005), 3)
    DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
    return
  end
  if param.isClick then
    standReportEvent("6001", "PROP_DETAILS", "PurchaseButton", "click", reportParam)
  end
  local buyBtn = getglobal("DeveloperStoreBuyItemFrameBuyBtn")
  buyBtn:Disable()
  local buy_ok = false
  if propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      local wdesc = AccountManager:getCurWorldDesc()
      local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
      local reportInfo = {
        scene_id = "6001",
        card_id = "PROP_DETAILS",
        comp_id = "PurchaseButton",
        trace_id = ""
      }
      local code = AccountManager:dev_mapbag_buy_item(0, authorUin, mapId, propDef.ItemID, 1, GetCurrentCSRoomId(), extend_data, reportInfo)
      if code == ErrorCode.OK then
        buy_ok = true
        local aggActInterface = GetInst("AggActInterface")
        if aggActInterface then
          aggActInterface:SetAggDevShopTaskFinish()
        end
        SetPlayerPurchaseFlag(true, 1, needNum)
        if propDef.ItemID == ITEM_PASSPORT then
          if propDef.PassPortInfo and #propDef.PassPortInfo == 4 then
            local iEndTime = AccountManager:getCurWorldPassPortEndTime(mapId)
            if -1 <= iEndTime then
              local nowTime = AccountManager:getSvrTime()
              if iEndTime <= nowTime then
                iEndTime = AccountManager:getSvrTime() + propDef.PassPortInfo[1] * 86400
              else
                iEndTime = iEndTime + propDef.PassPortInfo[1] * 86400
              end
              AccountManager:setCurWorldPassPortEndTime(mapId, iEndTime)
              gPassPortEndTime = iEndTime
            end
            if getglobal("PassPortConfirmBuyFrame"):IsShown() then
              getglobal("PassPortConfirmBuyFrame"):Hide()
            end
          end
          ShowGameTipsWithoutFilter(GetS(23010), 3)
          getglobal("PassPortBuySuccessFrame"):Show()
        else
          DeveloperStoreBuyItemSuccess(propDef.ItemID, isExtract)
        end
        DeveloperStoreBuyItemStandReport(true, "Buy", entryType, propDef, reportParam)
      elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
        local lv = other and DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
        local sid = t_ErrorCodeToString[code]
        if sid and lv then
          local s = GetS(sid, lv)
          if s and s ~= "" then
            ShowGameTipsWithoutFilter(s, 3)
          end
        end
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
      else
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
        SetItemCanBuyAgain(true)
        buyBtn:Enable()
        return
      end
    else
      if propDef.ItemID == ITEM_PASSPORT then
        ShowGameTipsWithoutFilter(GetS(456), 3)
      else
        DeveloperStoreBuyItemForMoneyNotEnough(needNum, hasNum, propDef.ItemID)
      end
      DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
    end
  elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    local hasNum = AccountManager:getAccountData():getMiniBean()
    if needNum <= hasNum then
      local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
      local reportInfo = {
        scene_id = "6001",
        card_id = "PROP_DETAILS",
        comp_id = "PurchaseButton",
        trace_id = ""
      }
      local code = AccountManager:dev_mapbag_buy_item(0, authorUin, mapId, propDef.ItemID, 1, GetCurrentCSRoomId(), extend_data, reportInfo)
      if code == ErrorCode.OK then
        buy_ok = true
        SetPlayerPurchaseFlag(true, 2, needNum)
        DeveloperStoreBuyItemSuccess(propDef.ItemID, isExtract)
        DeveloperStoreBuyItemStandReport(true, "Buy", entryType, propDef, reportParam)
      elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
        local lv = DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
        local sid = t_ErrorCodeToString[code]
        if sid and lv then
          local s = GetS(sid, lv)
          if s and s ~= "" then
            ShowGameTipsWithoutFilter(s, 3)
          end
        end
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
      else
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
        SetItemCanBuyAgain(true)
        buyBtn:Enable()
        return
      end
    else
      if isAbroadEvn() then
        ShowGameTipsWithoutFilter(GetS(23008), 3)
      else
        NotEnoughMiniBeanToConvert(needNum - hasNum)
      end
      DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
    end
  elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    local miniPoint = AccountManager:getAccountData():getADPoint()
    needNum = propDef.MiniPoint or 0
    if miniPoint >= needNum then
      local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
      local reportInfo = {
        scene_id = "6001",
        card_id = "PROP_DETAILS",
        comp_id = "PurchaseButton",
        trace_id = ""
      }
      local code = AccountManager:dev_mapbag_dev_adpoint_buy_item(0, authorUin, mapId, propDef.ItemID, 1, propDef.Desc, GetCurrentCSRoomId(), extend_data, reportInfo)
      if code == ErrorCode.OK then
        buy_ok = true
        SetPlayerPurchaseFlag(true, 3, needNum)
        DeveloperStoreBuyItemSuccess(propDef.ItemID, isExtract)
        DeveloperStoreBuyItemStandReport(true, "Buy", entryType, propDef, reportParam)
      else
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
      end
    else
      if GetClientInfo():isPC() then
        ShowGameTipsWithoutFilter(GetS(23045))
      else
        ShowGameTipsWithoutFilter(GetS(30113))
      end
      DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
    end
  elseif propDef.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    local btnId = 0
    if param and param.tid then
      btnId = param.tid
    else
      btnId = this:GetClientID()
    end
    if btnId == 2 then
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if needNum <= hasNum then
        local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
        local reportInfo = {
          scene_id = "6001",
          card_id = "PROP_DETAILS",
          comp_id = "PurchaseButton",
          trace_id = ""
        }
        local code = AccountManager:dev_mapbag_buy_item(0, authorUin, mapId, propDef.ItemID, 1, GetCurrentCSRoomId(), extend_data, reportInfo)
        if code == ErrorCode.OK then
          buy_ok = true
          SetPlayerPurchaseFlag(true, 1, needNum)
          if propDef.ItemID == ITEM_PASSPORT then
            if propDef.PassPortInfo and #propDef.PassPortInfo == 4 then
              local iEndTime = AccountManager:getCurWorldPassPortEndTime(mapId)
              if -1 <= iEndTime then
                local nowTime = AccountManager:getSvrTime()
                if iEndTime <= nowTime then
                  iEndTime = AccountManager:getSvrTime() + propDef.PassPortInfo[1] * 86400
                else
                  iEndTime = iEndTime + propDef.PassPortInfo[1] * 86400
                end
                AccountManager:setCurWorldPassPortEndTime(mapId, iEndTime)
                gPassPortEndTime = iEndTime
              end
              if getglobal("PassPortConfirmBuyFrame"):IsShown() then
                getglobal("PassPortConfirmBuyFrame"):Hide()
              end
            end
            ShowGameTipsWithoutFilter(GetS(23010), 3)
            getglobal("PassPortBuySuccessFrame"):Show()
          else
            DeveloperStoreBuyItemSuccess(propDef.ItemID, isExtract)
          end
          DeveloperStoreBuyItemStandReport(true, "Buy", entryType, propDef, reportParam)
        elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
          local lv = other and DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
          local sid = t_ErrorCodeToString[code]
          if sid and lv then
            local s = GetS(sid, lv)
            if s and s ~= "" then
              ShowGameTipsWithoutFilter(s, 3)
            end
          end
          DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
        else
          DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
          SetItemCanBuyAgain(true)
          buyBtn:Enable()
          return
        end
      else
        if propDef.ItemID == ITEM_PASSPORT then
          ShowGameTipsWithoutFilter(GetS(456), 3)
        else
          DeveloperStoreBuyItemForMoneyNotEnough(needNum, hasNum, propDef.ItemID)
        end
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
      end
    elseif btnId == 3 then
      local miniPoint = AccountManager:getAccountData():getADPoint()
      needNum = propDef.MiniPoint or 0
      if miniPoint >= needNum then
        local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
        local reportInfo = {
          scene_id = "6001",
          card_id = "PROP_DETAILS",
          comp_id = "PurchaseButton",
          trace_id = ""
        }
        local code = AccountManager:dev_mapbag_dev_adpoint_buy_item(0, authorUin, mapId, propDef.ItemID, 1, propDef.Desc, GetCurrentCSRoomId(), extend_data, reportInfo)
        if code == ErrorCode.OK then
          buy_ok = true
          SetPlayerPurchaseFlag(true, 3, needNum)
          DeveloperStoreBuyItemSuccess(propDef.ItemID, isExtract)
          DeveloperStoreBuyItemStandReport(true, "Buy", entryType, propDef, reportParam)
        else
          DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
        end
      else
        if GetClientInfo():isPC() then
          ShowGameTipsWithoutFilter(GetS(23045))
        else
          ShowGameTipsWithoutFilter(GetS(30113))
        end
        DeveloperStoreBuyItemStandReport(false, "Buy", entryType, propDef, reportParam)
      end
    end
  end
  if buy_ok and propDef.LimitTimeSaleNum and 0 < propDef.LimitTimeSaleNum then
    DoUpateStoreItem(authorUin, mapId, propDef.ItemID, nil, function()
      UpdateDeveloperStoreBuyItemFrameActDesc(GetInst("DevelopStoreDataManager"):GetUserClickPropNumber())
      buildStoreSkuList()
    end)
  end
  buyBtn:Enable()
  if not buy_ok and isExtract then
    SetItemCanBuyAgain(true)
  end
end

function DeveloperStoreBuyItemFrame_OnShow()
  local index = GetInst("DevelopStoreDataManager"):GetUserClickPropNumber()
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  local standby1 = ""
  local standby2 = gOpenDeveloperStoreFrom
  if index and DeveloperPropList and DeveloperPropList[index] then
    local propDef = DeveloperPropList[index]
    if propDef and propDef.ItemID and propDef.Name and propDef.CostType and propDef.CostNum then
      standby1 = propDef.ItemID .. "-" .. propDef.Name .. "-" .. propDef.CostType .. "-" .. propDef.CostNum
    end
  end
  getglobal("DeveloperStoreSkuFrameList"):setDealMsg(false)
  getglobal("DeveloperStoreSkuFramePropTypeList"):setDealMsg(false)
  standReportEvent("6001", "PROP_DETAILS", "-", "view", {
    slot = index,
    cid = tostring(G_GetFromMapid()),
    standby1 = standby1,
    standby2 = standby2
  })
  standReportEvent("6001", "PROP_DETAILS", "Close", "view", {
    cid = tostring(G_GetFromMapid())
  })
  standReportEvent("6001", "PROP_DETAILS", "PurchaseButton", "view", {
    cid = tostring(G_GetFromMapid())
  })
end

function DeveloperStoreBuyItemFrame_OnHide()
  getglobal("DeveloperStoreSkuFrameList"):setDealMsg(true)
  getglobal("DeveloperStoreSkuFramePropTypeList"):setDealMsg(true)
end

function DeveloperStoreItemSetFrame_OnLoad()
  getglobal("DeveloperStoreItemSetFrameTitleName"):SetText(GetS(21641), 61, 69, 70)
end

function DeveloperStoreItemSetFrame_OnShow()
  getglobal("DeveloperStoreItemSetFrameSelectItemBtnDel"):Hide()
  getglobal("DeveloperStoreItemSetFrameSelectItemBtnAddIcon"):Hide()
  if GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    CurSelectADExchange = 0
    CurGroupTypeID = gStoreGroupTypList[gSelectPropType]
    if not CurGroupTypeID then
      CurGroupTypeID = 1
    end
    CleanDeveloperStoreSetView()
  else
    UpdateCurSelectPropValue()
  end
  getglobal("DeveloperStoreMapPurchaseFramePropBox"):setDealMsg(false)
end

function DeveloperStoreItemSetFrame_OnHide()
  GetInst("DevelopStoreDataManager"):SetIsSelectAddPropBtn(false)
  getglobal("DeveloperStoreMapPurchaseFramePropBox"):setDealMsg(true)
end

local listItemInfo = {
  [1] = {name = "MoneyType", x = 230},
  [2] = {name = "ItemLable", x = 230},
  [3] = {name = "PropType", x = 230},
  [4] = {name = "Value3", x = 113},
  [5] = {name = "Value", x = 113},
  [6] = {name = "Value1", x = 113},
  [7] = {name = "Value2", x = 113},
  [8] = {name = "SliderBar1", x = 13},
  [9] = {name = "SliderBar2", x = 13},
  [10] = {name = "SliderBar3", x = 13},
  [11] = {name = "SliderBar4", x = 13},
  [12] = {name = "Switch", x = 113}
}

function loadDetailListItem(showlist)
  if not showlist then
    return
  end
  local totalsize, item = #listItemInfo
  local height, h = 25, 30
  for i = 1, totalsize do
    item = getglobal("DeveloperStoreItemSetFrame" .. listItemInfo[i].name)
    if showlist[i] then
      item:Show()
      item:SetPoint("topleft", "DeveloperStoreItemSetFrameDetailListPlane", "topleft", listItemInfo[i].x, height)
      height = height + h + item:GetHeight()
    else
      item:Hide()
    end
  end
  local listPanel = getglobal("DeveloperStoreItemSetFrameDetailListPlane")
  listPanel:SetHeight(height)
end

function CleanDeveloperStoreSetView()
  getglobal("DeveloperStoreItemSetFrameSelectItemBtnIcon"):Hide()
  getglobal("DeveloperStoreItemSetFrameSelectItemBtnAddIcon"):Show()
  getglobal("DeveloperStoreItemSetFrameDescription"):SetText("")
  getglobal("DeveloperStoreItemSetFrameItemName"):SetText("")
  local code = 1001
  local info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
    end
  end
  if code == ErrorCode.OK then
    local maxMiniCoinPrice = cfg.LimitMapStoreItemMiniCoinPrice - 1
    getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(maxMiniCoinPrice)
    getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(maxMiniCoinPrice)
  end
  getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
  getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(8)
  getglobal("DeveloperStoreItemSetFrameMoneyTypeName"):SetText(GetS(74))
  getglobal("DeveloperStoreItemSetFrameItemLableName"):SetText(GetS(21611))
  getglobal("DeveloperStoreItemSetFramePropTypeName"):SetText(getGroupTypeName(CurGroupTypeID))
  TemplateSwitchBtn_SetState("DeveloperStoreItemSetFrameAdSwitchBtn", 0, true)
  freshDeveloperStoreItemSetFrame(g_DeveloperConfig.Developer.TagType.None, true)
end

function resetSetFrame(bShow)
  local code = 1001
  local info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
    end
  end
  if code == ErrorCode.OK then
    local maxMiniCoinPrice = cfg.LimitMapStoreItemMiniCoinPrice - 1
    getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(maxMiniCoinPrice)
    getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(0)
  end
  getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
  CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Money
  CurSelectPropTag = 1
  if not CurGroupTypeID then
    CurGroupTypeID = 1
  end
  getglobal("DeveloperStoreItemSetFrameMoneyTypeName"):SetText(GetS(74))
  getglobal("DeveloperStoreItemSetFrameItemLableName"):SetText(GetS(58))
  getglobal("DeveloperStoreItemSetFramePropTypeName"):SetText(getGroupTypeName(CurGroupTypeID))
  TemplateSwitchBtn_SetState("DeveloperStoreItemSetFrameAdSwitchBtn", 0, true)
  freshDeveloperStoreItemSetFrame(g_DeveloperConfig.Developer.TagType.None, true, bShow)
end

function managePassPortView(bShow)
  if bShow then
    loadDetailListItem({
      [1] = 1,
      [2] = 2,
      [3] = 3,
      [5] = 5,
      [8] = 8,
      [9] = 9,
      [10] = 10,
      [11] = 11,
      [12] = 12
    })
  end
  for i = 1, 4 do
    setSliderBar(i, bShow)
  end
end

local sliderMaxValue = {
  [1] = {
    max_val = 90,
    name = GetS(21621)
  },
  [2] = {
    min_val = 60,
    max_val = 360,
    name = GetS(21620)
  },
  [3] = {
    max_val = 365,
    name = GetS(21619)
  },
  [4] = {
    max_val = 10,
    name = GetS(21618)
  }
}

function setSliderBar(sliderIdx, bShow)
  local sliderBar = getglobal("DeveloperStoreItemSetFrameSliderBar" .. sliderIdx)
  if not sliderBar or sliderIdx > #gPassPortInfo then
    return
  end
  if not bShow then
    sliderBar:Hide()
    return
  end
  local sliderName = getglobal(sliderBar:GetName() .. "Name")
  sliderName:SetText(sliderMaxValue[sliderIdx].name)
  local bar = getglobal(sliderBar:GetName() .. "Bar")
  bar:SetMinValue(sliderMaxValue[sliderIdx].min_val or 1)
  bar:SetMaxValue(sliderMaxValue[sliderIdx].max_val)
  bar:SetValue(gPassPortInfo[sliderIdx])
  sliderBar:Show()
end

function freshDeveloperStoreItemSetFrame(tag, isFirst, bShowPassport)
  local moneyItem = getglobal("DeveloperStoreItemSetFrameMoneyType")
  local labelItem = getglobal("DeveloperStoreItemSetFrameItemLable")
  local lable = getglobal("DeveloperStoreItemSetFrameItemLableName")
  local bar = getglobal("DeveloperStoreItemSetFrameValue")
  local barName = getglobal("DeveloperStoreItemSetFrameValueName")
  local bar1 = getglobal("DeveloperStoreItemSetFrameValue1")
  local bar1Name = getglobal("DeveloperStoreItemSetFrameValue1Name")
  local bar2 = getglobal("DeveloperStoreItemSetFrameValue2")
  local bar2Name = getglobal("DeveloperStoreItemSetFrameValue2Name")
  local adItem = getglobal("DeveloperStoreItemSetFrameAdSwitchBtn")
  local adtext = getglobal("DeveloperStoreItemSetFrameTitleName")
  if tag == g_DeveloperConfig.Developer.TagType.None then
    lable:SetText(GetS(21611))
  elseif tag == g_DeveloperConfig.Developer.TagType.Hot then
    lable:SetText(GetS(21670))
  elseif tag == g_DeveloperConfig.Developer.TagType.New then
    lable:SetText(GetS(21671))
  elseif tag == g_DeveloperConfig.Developer.TagType.Recommend then
    lable:SetText(GetS(21629))
  elseif tag == g_DeveloperConfig.Developer.TagType.Popular then
    lable:SetText(GetS(21630))
  elseif tag == g_DeveloperConfig.Developer.TagType.Timelimit then
    lable:SetText(GetS(21631))
  elseif tag == g_DeveloperConfig.Developer.TagType.Discount then
    lable:SetText(GetS(21632))
  end
  if tag == g_DeveloperConfig.Developer.TagType.Timelimit then
    if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [4] = 4,
        [5] = 5,
        [6] = 6
      })
      barName:SetText(GetS(23043))
      getglobal("DeveloperStoreItemSetFrameValue3Name"):SetText(GetS(23044))
      bar1Name:SetText(GetS(21623))
    else
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [5] = 5,
        [6] = 6,
        [12] = 12
      })
      barName:SetText(GetS(21666))
      bar1Name:SetText(GetS(21623))
    end
    if isFirst then
      getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetValue(7)
    else
      getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetValue(CurSelectPropTimeLimit)
    end
  elseif tag == g_DeveloperConfig.Developer.TagType.Discount then
    loadDetailListItem({
      [1] = 1,
      [2] = 2,
      [3] = 3,
      [5] = 5,
      [6] = 6,
      [7] = 7
    })
    barName:SetText(GetS(21627))
    bar1Name:SetText(GetS(21635))
    bar2Name:SetText(GetS(21633))
    bar2Name:resizeRect(81, 24)
    if isFirst then
      getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetValue(7)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(9)
    else
      getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetValue(CurSelectPropTimeLimit)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(CurSelectPropDiscount)
    end
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    managePassPortView(bShowPassport)
    if not bShowPassport then
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [4] = 4,
        [5] = 5
      })
    end
    barName:SetText(GetS(23043))
    getglobal("DeveloperStoreItemSetFrameValue3Name"):SetText(GetS(23044))
  else
    managePassPortView(bShowPassport)
    if not bShowPassport then
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [5] = 5,
        [12] = 12
      })
    end
    barName:SetText(GetS(21666))
  end
  getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetMaxValue(90)
  if get_game_env() == 1 then
    getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetMinValue(1)
  else
    getglobal("DeveloperStoreItemSetFrameValue1Bar"):SetMinValue(7)
  end
end

function UpdateCurSelectPropValue()
  local icon = getglobal("DeveloperStoreItemSetFrameSelectItemBtnIcon")
  local moneyType = getglobal("DeveloperStoreItemSetFrameMoneyTypeName")
  local lable = getglobal("DeveloperStoreItemSetFrameItemLableName")
  local valFont = getglobal("DeveloperStoreItemSetFrameValueVal")
  local name = getglobal("DeveloperStoreItemSetFrameItemName")
  local desc = getglobal("DeveloperStoreItemSetFrameDescription")
  local propType = getglobal("DeveloperStoreItemSetFramePropTypeName")
  local moneyItem = getglobal("DeveloperStoreItemSetFrameMoneyType")
  local labelItem = getglobal("DeveloperStoreItemSetFrameItemLable")
  local bar = getglobal("DeveloperStoreItemSetFrameValueBar")
  local bar1 = getglobal("DeveloperStoreItemSetFrameValue1")
  local bar2 = getglobal("DeveloperStoreItemSetFrameValue2")
  local adItem = getglobal("DeveloperStoreItemSetFrameAdSwitchBtn")
  local adtext = getglobal("DeveloperStoreItemSetFrameTitleName")
  local propInfo = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  if not propInfo then
    return
  end
  local id = propInfo.ItemID
  local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  icon:Show()
  if def == nil then
    SetItemIcon(icon, 0)
    name:SetText(GetS(23002))
    desc:SetText(GetS(23002))
  else
    SetItemIcon(icon, id)
    name:SetText(def.Name)
    local newDesc = ReplaceItemIdToItemName(def.Desc)
    desc:SetText(newDesc)
  end
  CurSelectPropCurrencyType = propInfo.CostType
  CurSelectPropTag = propInfo.Tag
  CurSelectPropValue = propInfo.CostNum
  CurSelectPropMiniPointValue = propInfo.MiniPoint
  local code = 1001
  local info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
    end
  end
  if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Money then
    moneyType:SetText(GetS(74))
    if code == ErrorCode.OK then
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(0)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(0)
    end
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    moneyType:SetText(GetS(372))
    if code == ErrorCode.OK then
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniBeanPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(4)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniBeanPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(3)
    end
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    moneyType:SetText(GetS(23042))
    if code == ErrorCode.OK then
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(4)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(4)
    end
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    local text = GetS(23042) .. "+" .. GetS(74)
    moneyType:SetText(text)
    if code == ErrorCode.OK then
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(0)
      getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
      getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetMinValue(4)
      if CurSelectPropMiniPointValue then
        getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetValue(CurSelectPropMiniPointValue - 0.7)
      else
        getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetValue(9)
      end
    end
  end
  if propInfo.Tag == g_DeveloperConfig.Developer.TagType.None then
    lable:SetText(GetS(21611))
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.Hot then
    lable:SetText(GetS(21670))
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.New then
    lable:SetText(GetS(21671))
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.Recommend then
    lable:SetText(GetS(21629))
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.Popular then
    lable:SetText(GetS(21630))
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
    propInfo.PropCurTime = propInfo.LimitEnd - utils.ts2day(getServerNow())
    local str = GetS(21610, propInfo.PropCurTime)
    lable:SetText(str)
  elseif propInfo.Tag == g_DeveloperConfig.Developer.TagType.Discount then
    if propInfo.LimitStart ~= propInfo.LimitEnd then
      propInfo.PropCurTime = propInfo.LimitEnd - utils.ts2day(getServerNow())
      local str = GetS(21610, propInfo.PropCurTime)
      lable:SetText(str)
    else
      lable:SetText(GetS(21632))
    end
  end
  CurGroupTypeID = propInfo.ItemGroup == nil and 1 or propInfo.ItemGroup
  propType:SetText(getGroupTypeName(CurGroupTypeID))
  adtext:SetText(GetS(21641))
  TemplateSwitchBtn_SetState("DeveloperStoreItemSetFrameAdSwitchBtn", propInfo.ADExchange, true)
  if propInfo.ADExchange then
    CurSelectADExchange = propInfo.ADExchange
  end
  if propInfo.LimitStart ~= propInfo.LimitEnd then
    CurSelectPropTimeLimit = propInfo.LimitEnd - propInfo.LimitStart
  end
  if propInfo.DiscountCostNum then
    CurSelectPropDiscount = propInfo.DiscountCostNum
  end
  getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(CurSelectPropValue - 0.7)
  freshDeveloperStoreItemSetFrame(CurSelectPropTag, false, id == ITEM_PASSPORT)
  getglobal("DeveloperChooseOriginalFrameOkBtn"):SetClientID(id)
end

function cleanPropSetInfo()
  CurSelectPropValue = 0
  CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
end

function DeveloperStoreItemSetFrameDetermineBtn_OnClick()
  local id = getglobal("DeveloperChooseOriginalFrameOkBtn"):GetClientID()
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  if GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    for i = 1, #StoreSkuList do
      if StoreSkuList[i].ItemID == id then
        ShowGameTipsWithoutFilter(GetS(23006), 3)
        return
      end
    end
  else
    local skuinfo = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
    if not skuinfo then
      return
    end
    for i = 1, #StoreSkuList do
      if skuinfo.RealPos ~= StoreSkuList[i].RealPos and StoreSkuList[i].ItemID == id then
        ShowGameTipsWithoutFilter(GetS(23006), 3)
        return
      end
    end
  end
  if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Discount and CurSelectPropDiscount >= CurSelectPropValue then
    ShowGameTipsWithoutFilter(GetS(21607), 3)
    return
  end
  local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if not def then
    getglobal("DeveloperStoreItemSetFrame"):Hide()
    return
  end
  if id == ITEM_PASSPORT then
    if #gPassPortInfo < 4 then
      return
    end
    if gPassPortInfo[1] > gPassPortInfo[3] then
      ShowGameTipsWithoutFilter(GetS(21603), 3)
      return
    end
  end
  if GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    local DeveloperPropAttrTemp = GetInst("DevelopStoreDataManager"):GetDeveloperPropAttr()
    DeveloperPropAttrTemp.Name = def.Name
    DeveloperPropAttrTemp.ItemID = id
    DeveloperPropAttrTemp.Desc = def.Desc
    if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      DeveloperPropAttrTemp.ADExchange = CurSelectADExchange
      DeveloperPropAttrTemp.CostNum = CurSelectPropValue
      DeveloperPropAttrTemp.MiniPoint = CurSelectPropValue
    elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      DeveloperPropAttrTemp.ADExchange = 0
      DeveloperPropAttrTemp.CostNum = CurSelectPropValue
      DeveloperPropAttrTemp.MiniPoint = CurSelectPropMiniPointValue
    else
      DeveloperPropAttrTemp.ADExchange = CurSelectADExchange
      DeveloperPropAttrTemp.CostNum = CurSelectPropValue
      DeveloperPropAttrTemp.MiniPoint = 0
    end
    DeveloperPropAttrTemp.Tag = CurSelectPropTag
    DeveloperPropAttrTemp.CostType = CurSelectPropCurrencyType
    DeveloperPropAttrTemp.LimitEnd = utils.ts2day(getServerNow() + CurSelectPropTimeLimit * 3600 * 24)
    DeveloperPropAttrTemp.DiscountCostNum = CurSelectPropDiscount
    DeveloperPropAttrTemp.LimitStart = utils.ts2day(getServerNow())
    DeveloperPropAttrTemp.ItemGroup = CurGroupTypeID
    DeveloperPropAttrTemp.RealPos = #StoreSkuList + 1
    if id == ITEM_PASSPORT then
      DeveloperPropAttrTemp.PassPortInfo = {}
      for i = 1, 4 do
        table.insert(DeveloperPropAttrTemp.PassPortInfo, gPassPortInfo[i])
      end
    elseif DeveloperPropAttrTemp.PassPortInfo then
      DeveloperPropAttrTemp.PassPortInfo = nil
    end
    table.insert(StoreSkuList, deep_copy_table(DeveloperPropAttrTemp))
  else
    local clickItemData = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
    if not clickItemData then
      ShowGameTipsWithoutFilter(GetS(23038), 3)
      return
    end
    clickItemData.Name = def.Name
    clickItemData.ItemID = id
    clickItemData.Desc = def.Desc
    clickItemData.ADExchange = CurSelectADExchange
    if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      clickItemData.CostNum = CurSelectPropValue
      clickItemData.MiniPoint = CurSelectPropValue
    elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      clickItemData.ADExchange = 0
      clickItemData.CostNum = CurSelectPropValue
      clickItemData.MiniPoint = CurSelectPropMiniPointValue
    else
      clickItemData.CostNum = CurSelectPropValue
      clickItemData.MiniPoint = 0
    end
    clickItemData.Tag = CurSelectPropTag
    clickItemData.CostType = CurSelectPropCurrencyType
    clickItemData.LimitEnd = utils.ts2day(getServerNow() + CurSelectPropTimeLimit * 3600 * 24)
    clickItemData.DiscountCostNum = CurSelectPropDiscount
    clickItemData.LimitStart = utils.ts2day(getServerNow())
    clickItemData.ItemGroup = CurGroupTypeID
    if id == ITEM_PASSPORT then
      clickItemData.PassPortInfo = {}
      for i = 1, 4 do
        table.insert(clickItemData.PassPortInfo, gPassPortInfo[i])
      end
    elseif clickItemData.PassPortInfo then
      clickItemData.PassPortInfo = nil
    end
    StoreSkuList[clickItemData.RealPos] = deep_copy_table(clickItemData)
  end
  DeveloperStoreDealSubmintButtonShow()
  getglobal("DeveloperChooseOriginalFrameOkBtn"):SetClientID(0)
  getglobal("DeveloperStoreItemSetFrame"):Hide()
  LoadDeveloperPropList(true)
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local mini_money = 0
  local mini_coin = 0
  local mini_point = 0
  if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Money then
    mini_money = CurSelectPropValue
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    mini_coin = CurSelectPropValue
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    mini_point = CurSelectPropValue
  elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    mini_money = CurSelectPropValue
    mini_point = CurSelectPropMiniPointValue
  end
  statisticsGameEventNew(1350, mapId, id, CurSelectPropCurrencyType, CurSelectPropValue, CurSelectADExchange, mini_money, mini_coin, mini_point)
  print("------authorUin,mapId,id,CurSelectPropCurrencyType,CurSelectPropValue,mini_money,mini_coin,mini_point---------", authorUin, mapId, id, CurSelectPropCurrencyType, CurSelectPropValue, CurSelectADExchange, mini_money, mini_coin, mini_point)
end

function DeveloperStoreItemSetFrameCloseBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrame"):Hide()
  GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(0)
  CurSelectPropValue = 10
  CurSelectPropMiniPointValue = 10
  CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
  CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Money
  getglobal("DeveloperChooseOriginalFrameOkBtn"):SetClientID(0)
end

function DeveloperStoreItemSetFrameDelBtn_OnClick()
  if not GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    local propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    if propDef and #StoreSkuList >= propDef.RealPos then
      local DeleteDeveloperPropListTemp = GetInst("DevelopStoreDataManager"):GetDeleteDeveloperPropListTemp()
      table.insert(DeleteDeveloperPropListTemp, propDef.ItemID)
      table.remove(StoreSkuList, propDef.RealPos)
      LoadDeveloperPropList(true)
    end
  end
  DeveloperStoreDealSubmintButtonShow()
  getglobal("DeveloperStoreItemSetFrame"):Hide()
end

function DeveloperAnalysisSpeedTemplateBar_OnValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local valFont = getglobal(this:GetParent() .. "Val")
  local multiple = 1 + string.format("%d", value)
  if multiple < 1 then
    multiple = 1
  end
  local apiid = GetClientInfo():getApiId()
  local env = GetClientInfo():getGameData("game_env")
  if 19999 < multiple and apiid ~= 999 and env ~= 1 then
    multiple = 19999
  end
  valFont:SetText(multiple)
  CurSelectPropValue = multiple
end

function DeveloperAnalysisSpeedTemplateBar1_OnMouseUp()
  local value = this:GetValue()
  if get_game_env() ~= 1 then
    if 7 < value and value < 30 then
      this:SetValue(30)
    elseif 30 < value and value < 60 then
      this:SetValue(60)
    elseif 60 < value and value < 90 then
      this:SetValue(90)
    end
  end
end

function DeveloperAnalysisSpeedTemplateBar1_OnValueChanged()
  print("DeveloperAnalysisSpeedTemplateBar1_OnValueChanged:")
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  if value < minvalue or value > maxvalue then
    return
  end
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local valFont = getglobal(this:GetParent() .. "Val")
  local multiple = 0 + string.format("%d", value)
  if multiple < 1 then
    multiple = 1
  end
  local apiid = GetClientInfo():getApiId()
  local env = GetClientInfo():getGameData("game_env")
  if 19999 < multiple and apiid ~= 999 and env ~= 1 then
    multiple = 19999
  end
  multiple = GetS(21610, multiple)
  valFont:SetText(multiple)
  CurSelectPropTimeLimit = value
end

function DeveloperAnalysisSpeedTemplateBar2_OnValueChanged()
  print("DeveloperAnalysisSpeedTemplateBar2_OnValueChanged:")
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local valFont = getglobal(this:GetParent() .. "Val")
  local multiple = 0 + string.format("%d", value)
  if multiple < 1 then
    multiple = 1
  end
  local apiid = GetClientInfo():getApiId()
  local env = GetClientInfo():getGameData("game_env")
  if 19999 < multiple and apiid ~= 999 and env ~= 1 then
    multiple = 19999
  end
  valFont:SetText(multiple)
  CurSelectPropDiscount = multiple
end

function DeveloperAnalysisSpeedTemplateBar3_OnValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local valFont = getglobal(this:GetParent() .. "Val")
  local multiple = 1 + string.format("%d", value)
  if multiple < 1 then
    multiple = 1
  end
  local apiid = GetClientInfo():getApiId()
  local env = GetClientInfo():getGameData("game_env")
  if 19999 < multiple and apiid ~= 999 and env ~= 1 then
    multiple = 19999
  end
  valFont:SetText(multiple)
  CurSelectPropMiniPointValue = multiple
end

function DeveloperAnalysisSpeedTemplateLeftBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  local minValue = getglobal(this:GetParent() .. "Bar"):GetMinValue()
  if value <= minValue then
    value = minValue
  else
    value = value - ratio
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

function DeveloperAnalysisSpeedTemplateRightBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  local maxValue = getglobal(this:GetParent() .. "Bar"):GetMaxValue()
  if value >= maxValue then
    value = maxValue
  else
    value = value + ratio
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

function DeveloperAnalysisSpeedTemplateLeftBtn1_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  if value == 7 then
    return
  end
  local ratio = 1
  if value == 30 then
    ratio = 23
  elseif 30 <= value then
    ratio = 30
  end
  value = value - ratio
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  CurSelectPropTimeLimit = value
end

function DeveloperAnalysisSpeedTemplateRightBtn1_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  if value == 90 then
    return
  end
  local ratio = 1
  if value == 7 then
    ratio = 23
  elseif 30 <= value then
    ratio = 30
  end
  value = value + ratio
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  CurSelectPropTimeLimit = value
end

function DeveloperAnalysisSpeedTemplateLeftBtn2_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  local minValue = getglobal(this:GetParent() .. "Bar"):GetMinValue()
  if value <= minValue then
    value = minValue
  else
    value = value - ratio
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  CurSelectPropDiscount = value
end

function DeveloperAnalysisSpeedTemplateRightBtn2_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  local maxValue = getglobal(this:GetParent() .. "Bar"):GetMaxValue()
  if value >= maxValue then
    value = maxValue
  else
    value = value + ratio
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  CurSelectPropDiscount = value
end

function SliderBarTemplateBar_OnValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local valFont = getglobal(this:GetParent() .. "Val")
  local multiple = 0 + string.format("%d", value)
  if multiple < 1 then
    multiple = 1
  end
  local apiid = GetClientInfo():getApiId()
  local env = GetClientInfo():getGameData("game_env")
  if 19999 < multiple and apiid ~= 999 and env ~= 1 then
    multiple = 19999
  end
  if not this:GetParentFrame() then
    return
  end
  local idx = this:GetParentFrame():GetClientID() - 1007 + 1
  local txt = ""
  if idx == 2 then
    txt = GetS(559)
  elseif idx == 4 then
    txt = GetS(502)
  else
    txt = GetS(3118)
  end
  valFont:SetText(multiple .. txt)
  if idx <= #gPassPortInfo then
    gPassPortInfo[idx] = value
  end
end

function SliderBarTemplateLeftBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  value = value - ratio
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

function SliderBarTemplateRightBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local ratio = 1
  value = value + ratio
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

local MoneyType = 2
local ItemLable = 7

function MoneyTypeFrame_OnLoad()
  if ns_minidian_config and ns_minidian_config.DeveloperStoreMiniPoint then
    if ns_minidian_config.DeveloperStoreMiniPoint == 2 and ns_minidian_config and ns_minidian_config.white_list then
      local temps = loadstring("return {" .. ns_minidian_config.white_list .. "}")()
      for _, value in ipairs(temps) do
        if tonumber(value) == AccountManager:getUin() then
          MoneyType = 4
        end
      end
    end
    if ns_minidian_config.DeveloperStoreMiniPoint == 1 then
      MoneyType = 4
    end
  end
  local boxUI = "DeveloperStoreItemSetFrameMoneyTypeFrameMoneyTypeList"
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  local y = 14
  getglobal("DeveloperStoreItemSetFrameMoneyTypeFrameTitleBkgTitle"):SetText(GetS(21668))
  getglobal("DeveloperStoreItemSetFrameMoneyTypeFrameTitle2"):SetText(GetS(21614))
  for i = 1, MoneyType do
    local btnUI = boxUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local index = btn:GetClientID() or 0
    btn:Show()
    if i == 1 then
      getglobal(btnUI .. "Name"):SetText(GetS(74))
      getglobal("DeveloperStoreItemSetFrameItemLableFrameItemLableListBtn1Checked"):Show()
    elseif i == 2 then
      getglobal(btnUI .. "Name"):SetText(GetS(372))
    elseif i == 3 then
      getglobal(btnUI .. "Name"):SetText(GetS(23042))
    elseif i == 4 then
      getglobal(btnUI .. "Name"):SetText(GetS(23042) .. "+" .. GetS(74))
    end
    btn:SetPoint("top", planeUI, "top", 0, y)
    y = y + btn:GetHeight() + 8
    getglobal(btnUI):Show()
  end
end

function MoneyTypeFrame_OnShow()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(false)
  for i = 1, MoneyType do
    local checked = "DeveloperStoreItemSetFrameMoneyTypeFrameMoneyTypeListBtn" .. i
    getglobal(checked .. "Checked"):Hide()
    if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Money and i == 1 then
      getglobal(checked .. "Checked"):Show()
    elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.Coin and i == 2 then
      getglobal(checked .. "Checked"):Show()
    elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint and i == 3 then
      getglobal(checked .. "Checked"):Show()
    elseif CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin and i == 4 then
      getglobal(checked .. "Checked"):Show()
    end
  end
end

function ItemLableFrame_OnShow()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(false)
  local id = getglobal("DeveloperChooseOriginalFrameOkBtn"):GetClientID()
  local showNum = 7
  if id == ITEM_PASSPORT then
    showNum = 5
  end
  if CurSelectPropCurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    showNum = 6
  end
  local boxUI = "DeveloperStoreItemSetFrameItemLableFrameItemLableList"
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  local y = 14
  getglobal("DeveloperStoreItemSetFrameItemLableFrameTitleBkgTitle"):SetText(GetS(21672))
  getglobal("DeveloperStoreItemSetFrameItemLableFrameTitle2"):SetText(GetS(21612))
  for i = 1, ItemLable do
    local btnUI = boxUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    if showNum < i then
      getglobal(btnUI):Hide()
    else
      local btn = getglobal(btnUI)
      local index = btn:GetClientID() or 0
      btn:Show()
      getglobal(btnUI .. "Checked"):Hide()
      if i == g_DeveloperConfig.Developer.TagType.None then
        getglobal(btnUI .. "Name"):SetText(GetS(21611))
        getglobal("DeveloperStoreItemSetFrameMoneyTypeFrameMoneyTypeListBtn1Checked"):Show()
      elseif i == g_DeveloperConfig.Developer.TagType.Hot then
        getglobal(btnUI .. "Name"):SetText(GetS(21670))
      elseif i == g_DeveloperConfig.Developer.TagType.New then
        getglobal(btnUI .. "Name"):SetText(GetS(21671))
      elseif i == g_DeveloperConfig.Developer.TagType.Recommend then
        getglobal(btnUI .. "Name"):SetText(GetS(21629))
      elseif i == g_DeveloperConfig.Developer.TagType.Popular then
        getglobal(btnUI .. "Name"):SetText(GetS(21630))
      elseif i == g_DeveloperConfig.Developer.TagType.Timelimit then
        getglobal(btnUI .. "Name"):SetText(GetS(21631))
      elseif i == g_DeveloperConfig.Developer.TagType.Discount then
        getglobal(btnUI .. "Name"):SetText(GetS(21632))
      end
      btn:SetPoint("top", planeUI, "top", 0, y)
      y = y + btn:GetHeight() + 8
      getglobal(btnUI):Show()
      if i == CurSelectPropTag then
        getglobal(btnUI .. "Checked"):Show()
      end
    end
  end
  plane:SetHeight(y)
end

function PropTypeFrame_OnShow()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(false)
  buildSelectPropTypeList()
end

function buildSelectPropTypeList()
  local boxUI = "DeveloperStoreItemSetFrameSelectPropTypeFrameList"
  local planeUI, data = boxUI .. "Plane"
  local plane, addBtn = getglobal(planeUI), getglobal(boxUI .. "Btn100")
  local y, showNum, btnUI, btn = 14, #gStoreGroupTypList
  if showNum >= GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum() then
    addBtn:Hide()
  else
    addBtn:Show()
  end
  for i = 1, GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum() do
    btnUI = boxUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    if i > showNum then
      getglobal(btnUI):Hide()
    else
      btn = getglobal(btnUI)
      btn:Show()
      getglobal(btnUI .. "Checked"):Hide()
      getglobal(btnUI .. "Name"):SetText(getGroupTypeName(gStoreGroupTypList[i]))
      btn:SetClientUserData(0, gStoreGroupTypList[i])
      btn:SetPoint("top", planeUI, "top", 0, y)
      y = y + btn:GetHeight() + 8
    end
  end
  if addBtn:IsShown() and btn then
    addBtn:SetPoint("top", planeUI, "top", 0, y)
    y = y + addBtn:GetHeight() + 8
  end
  plane:SetHeight(y)
end

function MoneyTypeFrame_OnHide()
  isFirstClickMoneyLable = false
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(true)
end

function ItemLableFrame_OnHide()
  isFirstClickItemLable = false
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(true)
end

function PropTypeFrame_OnHide()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(true)
end

function MoneyTypeFrameCloseBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrameMoneyTypeFrame"):Hide()
  isFirstClickMoneyLable = true
end

function ItemLableFrameCloseBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrameItemLableFrame"):Hide()
  isFirstClickItemLable = true
end

function PropTypeFrameCloseBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrameSelectPropTypeFrame"):Hide()
end

function MoneyTypeFrameBtn_OnClick()
  local id = getglobal("DeveloperChooseOriginalFrameOkBtn"):GetClientID()
  if id == ITEM_PASSPORT then
    return
  end
  getglobal("DeveloperStoreItemSetFrameMoneyTypeFrame"):Show()
  if isFirstClickMoneyLable then
    if not GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
      local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
      local currencyType = DeveloperPropList[GetInst("DevelopStoreDataManager"):GetUserClickPropNumber()].CostType
      if currencyType == g_DeveloperConfig.Developer.CurrencyType.Money then
      elseif currencyType == g_DeveloperConfig.Developer.CurrencyType.Coin then
      end
    else
      CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Money
    end
  end
end

function ItemLableFrameBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrameItemLableFrame"):Show()
  if isFirstClickItemLable and GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
  end
end

function PropTypeFrameBtn_OnClick()
  getglobal("DeveloperStoreItemSetFrameSelectPropTypeFrame"):Show()
end

function GroupTypeAddItem_OnClick()
  OpenPropTypeConfirmFrame({type = 1})
  standReportEvent("6002", "PROP_WARES", "WaresGroupAdd", "click", {
    cid = G_GetFromMapid()
  })
end

function DeveloperStoreItemSetFrameSelectItemBtn_OnClick()
  ShowDeveloperChooseOriginalFrame()
end

function WelfareChooseOriginal()
  WelfareChoose = true
  ShowDeveloperChooseOriginalFrame()
end

function DeveloperStoreItemSetFrameAdSwitchBtn_OnMouseUp()
  Log("DeveloperStoreItemSetFrameAdSwitchBtn_OnMouseUp")
  local switchName = this:GetName()
  local state = 0
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    state = 0
  else
    state = 1
  end
  local name = getglobal(switchName .. "Name")
  if state == 1 then
    point:SetPoint("right", switchName, "right", 0, 0)
    bkg:Show()
    name:SetPoint("center", switchName .. "Point", "center", 0, 0)
    getglobal(switchName .. "Name"):SetText(GetS(21742))
  else
    point:SetPoint("left", switchName, "left", -2, 0)
    bkg:Hide()
    name:SetPoint("center", switchName .. "Point", "center", 0, 0)
    getglobal(switchName .. "Name"):SetText(GetS(21743))
  end
  Log("state = " .. state)
  CurSelectADExchange = state
end

function DeveloperStoreItemSetFrameTitleName_OnClick()
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsBkg"):SetPoint("top", "DeveloperStoreItemSetFrameTitleName", "bottomright", 20, 8)
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTips"):Show()
end

function DeveloperStoreItemSetFrameBar2TitleName_OnClick()
  if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Timelimit then
    getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsBkg"):SetPoint("top", "DeveloperStoreItemSetFrameValue1Name", "bottomright", 20, 8)
    getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsText"):SetText(GetS(21624))
  end
  if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Discount then
    getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsBkg"):SetPoint("top", "DeveloperStoreItemSetFrameValue1Name", "bottomright", 20, 8)
    getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsText"):SetText(GetS(21636))
  end
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTips"):Show()
end

function DeveloperStoreItemSetFrameBar3TitleName_OnClick()
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsBkg"):SetPoint("top", "DeveloperStoreItemSetFrameValue2Name", "bottomright", 20, 8)
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTipsText"):SetText(GetS(21634))
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTips"):Show()
end

function DeveloperStoreItemSetFrameSafetyCheckTips_OnClick()
  getglobal("DeveloperStoreItemSetFrameSafetyCheckTips"):Hide()
end

function MoneyItemTypeBtn_OnClick()
  local btn = this:GetName()
  local name = btn .. "Name"
  local text = getglobal(name):GetText()
  local code = 1001
  local info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
    end
  end
  if string.find(btn, "MoneyTypeFrame") then
    getglobal("DeveloperStoreItemSetFrameMoneyTypeName"):SetText(text)
    getglobal("DeveloperStoreItemSetFrameMoneyTypeFrame"):Hide()
    if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Timelimit then
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [5] = 5,
        [6] = 6,
        [12] = 12
      })
    elseif CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Discount then
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [5] = 5,
        [6] = 6,
        [7] = 7
      })
    else
      loadDetailListItem({
        [1] = 1,
        [2] = 2,
        [3] = 3,
        [5] = 5,
        [12] = 12
      })
    end
    for i = 1, MoneyType do
      local checked = "DeveloperStoreItemSetFrameMoneyTypeFrameMoneyTypeListBtn" .. i
      if string.find(btn, checked) then
        getglobal(btn .. "Checked"):Show()
        getglobal("DeveloperStoreItemSetFrameValueName"):SetText(GetS(21666))
        if i == 1 then
          CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Money
          if code == ErrorCode.OK then
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(0)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
            SliderUVChange("DeveloperStoreItemSetFrameValueBar")
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(8)
          end
        elseif i == 2 then
          CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.Coin
          if code == ErrorCode.OK then
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniBeanPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
            SliderUVChange("DeveloperStoreItemSetFrameValueBar")
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniBeanPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(8)
          end
        elseif i == 3 then
          CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.MiniPoint
          if code == ErrorCode.OK then
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
            SliderUVChange("DeveloperStoreItemSetFrameValueBar")
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValue2Bar"):SetValue(9)
          end
        elseif i == 4 then
          CurSelectPropCurrencyType = g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin
          if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Timelimit then
            loadDetailListItem({
              [1] = 1,
              [2] = 2,
              [3] = 3,
              [5] = 5,
              [6] = 6
            })
          else
            loadDetailListItem({
              [1] = 1,
              [2] = 2,
              [3] = 3,
              [4] = 4,
              [5] = 5
            })
          end
          if code == ErrorCode.OK then
            if CurSelectPropTag == g_DeveloperConfig.Developer.TagType.Discount then
              CurSelectPropTag = g_DeveloperConfig.Developer.TagType.None
              getglobal("DeveloperStoreItemSetFrameItemLableName"):SetText(GetS(21611))
            end
            CurSelectPropMiniPointValue = 10
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMaxValue(cfg.LimitMapStoreItemMiniCoinPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetMinValue(0)
            getglobal("DeveloperStoreItemSetFrameValueBar"):SetValue(9)
            SliderUVChange("DeveloperStoreItemSetFrameValueBar")
            getglobal("DeveloperStoreItemSetFrameValueName"):SetText(GetS(23043))
            getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetMaxValue(cfg.LimitMapStoreItemMiniPointPrice - 1)
            getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetMinValue(4)
            getglobal("DeveloperStoreItemSetFrameValue3Bar"):SetValue(9)
            SliderUVChange("DeveloperStoreItemSetFrameValue3Bar")
            getglobal("DeveloperStoreItemSetFrameValue3Name"):SetText(GetS(23044))
          end
        end
      elseif not getglobal(checked .. "Checked"):IsShown() then
        getglobal(checked .. "Checked"):Hide()
      end
    end
  end
  if string.find(btn, "ItemLableFrame") then
    getglobal("DeveloperStoreItemSetFrameItemLableName"):SetText(text)
    getglobal("DeveloperStoreItemSetFrameItemLableFrame"):Hide()
    for i = 1, ItemLable do
      local checked = "DeveloperStoreItemSetFrameItemLableFrameItemLableListBtn" .. i
      if string.find(btn, checked) then
        getglobal(btn .. "Checked"):Show()
        CurSelectPropTag = i
        freshDeveloperStoreItemSetFrame(CurSelectPropTag, true, getglobal("DeveloperChooseOriginalFrameOkBtn"):GetClientID() == ITEM_PASSPORT)
      elseif not getglobal(checked .. "Checked"):IsShown() then
        getglobal(checked .. "Checked"):Hide()
      end
    end
  elseif string.find(btn, "SelectPropTypeFrame") then
    getglobal("DeveloperStoreItemSetFramePropTypeName"):SetText(text)
    getglobal("DeveloperStoreItemSetFrameSelectPropTypeFrame"):Hide()
    CurGroupTypeID = this:GetClientUserData(0)
  end
end

function SliderUVChange(SliderName)
  local slider = getglobal(SliderName)
  local value = slider:GetValue() + 1
  local maxvalue = slider:GetMaxValue()
  local minvalue = slider:GetMinValue()
  local width = (value - minvalue) / (maxvalue - minvalue) * 300
  getglobal(slider:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(slider:GetName() .. "Pro"):SetWidth(width)
end

function updatePropLableAndCurrencyType()
end

function DeveloperChooseOriginalFrame_OnLoad()
  local listWidth = getglobal("DeveloperOriginalGridBox"):GetRealWidth2()
  local listHeight = getglobal("DeveloperOriginalGridBox"):GetRealHeight2()
  getglobal("DeveloperOriginalGridBox"):initData(listWidth, listHeight, 0, 9, false)
end

function DeveloperChooseOriginalFrame_OnShow()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(false)
  LoadDeveloperOriginalDef()
  DeveloperUpdateEditorOriginalBox(1)
  DeveloperSetChooseOriginalFrameTab(1)
  DeveloperUpdateUpDownStatus()
end

function LoadDeveloperOriginalDef()
  DeveloperOriginalInfo = {}
  DeveloperItemsInfo = {}
  local t_originalitem, idx = {}, 1
  local iNum = ItemDefCsv:getNum()
  for i = 1, iNum do
    local def = ItemDefCsv:get(i - 1)
    if def then
      if ModEditorMgr:getItemDefById(def.ID) then
        def = ModEditorMgr:getItemDefById(def.ID)
      end
      if def then
        table.insert(t_originalitem, {
          Type = def.DropType,
          Def = def
        })
        if def.CopyID > 0 then
          if def.Type ~= ITEM_TYPE_BLOCK then
            table.insert(t_originalitem, idx, {Type = 5, Def = def})
            idx = idx + 1
          else
            table.insert(t_originalitem, {Type = 5, Def = def})
          end
        end
      end
    end
  end
  iNum = #t_originalitem
  table.insert(DeveloperOriginalInfo, {EditType = 5})
  for i = 1, iNum do
    local def, type
    def = t_originalitem[i].Def
    type = t_originalitem[i].Type
    if def and 0 < type and (not def.gamemod or def.gamemod:getIsCCModType(CCModType_National) or def.gamemod:getIsCCModType(CCModType_MapPool)) then
      local t = GetTableDeveloperItemType(type)
      if t == nil then
        if type ~= 5 then
          table.insert(DeveloperOriginalInfo, {EditType = type})
        end
        table.insert(DeveloperItemsInfo, {
          EditType = type,
          t = {def}
        })
      else
        table.insert(t, def)
      end
    end
  end
  if if_open_creator_password(GetInst("DevelopStoreDataManager"):GetUserLevel()) then
    local itemdef = ItemDefCsv:get(ITEM_PASSPORT)
    table.insert(DeveloperOriginalInfo, {EditType = 6})
    table.insert(DeveloperItemsInfo, {
      EditType = 6,
      t = {itemdef}
    })
  end
end

function HideDeveloperChooseOriginalFrame()
  GetInst("MiniUIManager"):CloseUI("PluginChooseOriginalDlgAutoGen")
end

function ShowDeveloperChooseOriginalFrame()
  local frameParam = {}
  frameParam.resetScrollOffset = true
  frameParam.titleName = GetS(21613)
  frameParam.tabListData = GetSelectItemData()
  frameParam.disableOperateUI = true
  
  function frameParam.okCallBack(param)
    if param and param.blockID and type(param.blockID) == "number" then
      local id = param.blockID
      local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
      if not def then
        return
      end
      if not WelfareChoose then
        if IsUseFguiDevelopStoreItemSet() then
          if not GetInst("MiniUIManager"):IsShown("DeveloperStoreItemSet") then
            return
          end
          local ctrl = GetInst("MiniUIManager"):GetCtrl("DeveloperStoreItemSet")
          if ctrl and ctrl.SelectedItem then
            ctrl:SelectedItem(id)
          end
        else
          DeveloperCurSelectUICallBack(id)
        end
      else
        WelfareChoose = false
        SandboxLua.eventDispatcher:Emit(nil, "DEVELOPERICO_SELECT", MNSandbox.SandboxContext():SetData_Number("itemid", id))
      end
    end
  end
  
  function frameParam.cancelCallBack()
  end
  
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_pluginChooseDlg"
  })
  GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", frameParam)
end

function GetSelectItemData()
  local function getTable(DeveloperItemsInfo, editType)
    for i = 1, #DeveloperItemsInfo do
      if editType == DeveloperItemsInfo[i].EditType then
        return DeveloperItemsInfo[i].BlockList
      end
    end
    return nil
  end
  
  local typeString = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  }
  local DeveloperOriginalInfo = {}
  local DeveloperItemsInfo = {}
  local t_originalitem, idx = {}, 1
  local iNum = ItemDefCsv:getNum()
  for i = 1, iNum do
    local def = ItemDefCsv:get(i - 1)
    if def then
      if ModEditorMgr:getItemDefById(def.ID) then
        def = ModEditorMgr:getItemDefById(def.ID)
      end
      if def then
        table.insert(t_originalitem, {
          Type = def.DropType,
          Def = def
        })
        if def.CopyID > 0 then
          if def.Type ~= ITEM_TYPE_BLOCK then
            table.insert(t_originalitem, idx, {Type = 5, Def = def})
            idx = idx + 1
          else
            table.insert(t_originalitem, {Type = 5, Def = def})
          end
        end
      end
    end
  end
  iNum = #t_originalitem
  table.insert(DeveloperOriginalInfo, {EditType = 5})
  table.insert(DeveloperItemsInfo, {
    EditType = 5,
    tabName = typeString[5],
    BlockList = {},
    showEmpty = true,
    emptyString = GetS(23175)
  })
  for i = 1, iNum do
    local def, type
    def = t_originalitem[i].Def
    type = t_originalitem[i].Type
    if def and 0 < type and (not def.gamemod or def.gamemod:getIsCCModType(CCModType_National) or def.gamemod:getIsCCModType(CCModType_MapPool)) then
      local t = getTable(DeveloperItemsInfo, type)
      if t == nil then
        if type ~= 5 then
          table.insert(DeveloperOriginalInfo, {EditType = type})
        end
        local blockList = {}
        local t = {Type = type, Def = def}
        table.insert(blockList, t)
        table.insert(DeveloperItemsInfo, {
          EditType = type,
          tabName = typeString[type],
          BlockList = blockList
        })
      else
        table.insert(t, {Type = type, Def = def})
      end
    end
  end
  return DeveloperItemsInfo
end

function DeveloperUpdateEditorOriginalBox(index)
  CurSelectType = DeveloperOriginalInfo[index].EditType
  if CheckedOBName then
    getglobal(CheckedOBName .. "Checked"):Hide()
  end
  getglobal("DeveloperOriginalGridBox"):resetOffsetPos()
  local noItem = false
  local t = GetTableDeveloperItemType(CurSelectType)
  if t == nil then
    noItem = true
    local listWidth = getglobal("DeveloperOriginalGridBox"):GetRealWidth2()
    local listHeight = getglobal("DeveloperOriginalGridBox"):GetRealHeight2()
    getglobal("DeveloperOriginalGridBox"):initData(listWidth, listHeight, 0, 9, false)
  else
    local num = #t
    local listWidth = getglobal("DeveloperOriginalGridBox"):GetRealWidth2()
    local listHeight = getglobal("DeveloperOriginalGridBox"):GetRealHeight2()
    getglobal("DeveloperOriginalGridBox"):initData(listWidth, listHeight, math.ceil(num / 9), 9, false)
    if num == 0 then
      noItem = true
    end
  end
  local emptyBkg = getglobal("DeveloperChooseOriginalFrameEmptyBkg")
  local noItemTips = getglobal("DeveloperChooseOriginalFrameNoItemTips")
  if noItem and CurSelectType == 5 then
    emptyBkg:Show()
    noItemTips:Show()
  else
    emptyBkg:Hide()
    noItemTips:Hide()
  end
end

function DeveloperOriginalGridBox_tableCellAtIndex(tableView, index)
  local i = index + 1
  local templateName = "DeveloperOriginalGridTemplate"
  local uiFrame = getglobal("DeveloperOriginalGridBox")
  local grid, uiIndex = uiFrame:dequeueCell(0)
  if not grid then
    local itemName = uiFrame:GetName() .. "Grid" .. uiIndex
    local tableViewName = uiFrame:GetName()
    grid = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  local t = GetTableDeveloperItemType(CurSelectType)
  if t == nil or not t[i] then
    grid:Hide()
  else
    grid:Show()
    local icon = getglobal(grid:GetName() .. "Icon")
    SetItemIcon(icon, t[i].ID)
    grid:SetClientUserData(0, t[i].ID)
  end
  return grid
end

function DeveloperOriginalGridBox_numberOfCellsInTableView(tableView)
  local t = GetTableDeveloperItemType(CurSelectType)
  if t == nil then
    return 0
  else
    return #t
  end
end

function DeveloperOriginalGridBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 9)
  return 6 + colidx * 84, 6, 78, 78
end

function DeveloperOriginalGridBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function GetTableDeveloperItemType(editType)
  for i = 1, #DeveloperItemsInfo do
    if editType == DeveloperItemsInfo[i].EditType then
      return DeveloperItemsInfo[i].t
    end
  end
  return nil
end

function DeveloperItemSelectTabTemplate_OnClick()
  local tabindex = this:GetClientID()
  local btnName = this:GetName()
  local checked = getglobal(btnName .. "Checked")
  if string.find(btnName, "DeveloperChooseOriginalFrameTabs") then
    DeveloperUpdateEditorOriginalBox(tabindex)
    local startIndex = getglobal("DeveloperChooseOriginalFrameTabs1"):GetClientID()
    DeveloperSetChooseOriginalFrameTab(startIndex)
  end
end

function DeveloperSetChooseOriginalFrameTab(startIndex)
  Log("DeveloperSetChooseOriginalFrameTab startIndex:" .. startIndex)
  local num = #DeveloperOriginalInfo
  local cur_num, max_num = 0, 5
  local info = GetTableDeveloperItemType(6)
  if info and 0 < #info then
    max_num = 6
  end
  for i = 1, 8 do
    local index = startIndex + i - 1
    local tab = getglobal("DeveloperChooseOriginalFrameTabs" .. i)
    local name = getglobal("DeveloperChooseOriginalFrameTabs" .. i .. "Name")
    tab:SetClientID(index)
    local normal = getglobal("DeveloperChooseOriginalFrameTabs" .. i .. "Normal")
    local checked = getglobal("DeveloperChooseOriginalFrameTabs" .. i .. "Checked")
    if DeveloperOriginalInfo[index] and DeveloperOriginalInfo[index].EditType == CurSelectType then
      normal:Hide()
      checked:Show()
    else
      normal:Show()
      checked:Hide()
    end
    if num >= index and cur_num < max_num then
      cur_num = cur_num + 1
      tab:Show()
      local editType = DeveloperOriginalInfo[index].EditType
      name:SetText(GetS(t_SelectTypesId.item[editType]))
    else
      tab:Hide()
    end
  end
end

function DeveloperOriginalGridTemplate_OnClick()
  local id = this:GetClientUserData(0)
  if CheckedOBName then
    getglobal(CheckedOBName .. "Checked"):Hide()
  end
  CheckedOBName = this:GetName()
  getglobal(CheckedOBName .. "Checked"):Show()
  getglobal("DeveloperChooseOriginalFrameOkBtn"):SetClientID(id)
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if itemDef then
    print("itemDef.Name:", itemDef.Name)
    UpdateTipsFrame(itemDef.Name, 0)
  end
end

function DeveloperChooseOriginalFrameOkBtn_OnClick()
  if not WelfareChoose then
    getglobal("DeveloperStoreItemSetFrameSelectItemBtnIcon"):Show()
    getglobal("DeveloperStoreItemSetFrameSelectItemBtnAddIcon"):Hide()
  end
  local id = getglobal("DeveloperChooseOriginalFrameOkBtn"):GetClientID()
  if id == 0 then
    ShowGameTipsWithoutFilter(GetS(4880))
    return
  end
  local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if not def then
    return
  end
  if not WelfareChoose then
    if IsUseFguiDevelopStoreItemSet() then
      if not GetInst("MiniUIManager"):IsShown("DeveloperStoreItemSet") then
        return
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("DeveloperStoreItemSet")
      if ctrl and ctrl.SelectedItem then
        ctrl:SelectedItem(id)
      end
    else
      DeveloperCurSelectUICallBack(id)
    end
  else
    WelfareChoose = false
    SandboxLua.eventDispatcher:Emit(nil, "DEVELOPERICO_SELECT", MNSandbox.SandboxContext():SetData_Number("itemid", id))
  end
  getglobal("DeveloperChooseOriginalFrame"):Hide()
end

function DeveloperCurSelectUICallBack(val)
  if not CurEditorUIName then
    return
  end
  local icon = getglobal(CurEditorUIName .. "Icon")
  resetSetFrame(val == ITEM_PASSPORT)
  local def = ItemDefCsv:get(val)
  local del = getglobal(CurEditorUIName .. "Del")
  if del:IsShown() then
    del:Hide()
  end
  SetItemIcon(icon, val)
  getglobal("DeveloperStoreItemSetFrameItemName"):SetText(def.Name)
  local newDesc = ReplaceItemIdToItemName(def.Desc)
  getglobal("DeveloperStoreItemSetFrameDescription"):SetText(newDesc)
end

function DeveloperChooseOriginalFrame_OnHide()
  getglobal("DeveloperStoreItemSetFrameDetailList"):setDealMsg(true)
end

function DeveloperChooseOriginalFrameClose_OnClick()
  getglobal("DeveloperChooseOriginalFrame"):Hide()
end

function DeveloperChooseOriginalFrameUpBtn_OnClick()
  local max_num, info = 5, GetTableDeveloperItemType(6)
  if info and 0 < #info then
    max_num = 6
  end
  local startIndex = getglobal("DeveloperChooseOriginalFrameTabs1"):GetClientID() - max_num
  DeveloperSetChooseOriginalFrameTab(startIndex)
  DeveloperUpdateUpDownStatus()
end

function DeveloperChooseOriginalFrameDownBtn_OnClick()
  local max_num, info = 5, GetTableDeveloperItemType(6)
  if info and 0 < #info then
    max_num = 5
  end
  local startIndex = getglobal("DeveloperChooseOriginalFrameTabs1"):GetClientID() + max_num
  DeveloperSetChooseOriginalFrameTab(startIndex)
  DeveloperUpdateUpDownStatus()
end

function DeveloperUpdateUpDownStatus()
  local num, max_num = #DeveloperOriginalInfo, 5
  local id = getglobal("DeveloperChooseOriginalFrameTabs1"):GetClientID()
  local info = GetTableDeveloperItemType(6)
  if info and 0 < #info then
    max_num = 6
  end
  if id > max_num then
    getglobal("DeveloperChooseOriginalFrameTabsUpBtn"):Show()
  else
    getglobal("DeveloperChooseOriginalFrameTabsUpBtn"):Hide()
  end
  if id < max_num then
    getglobal("DeveloperChooseOriginalFrameTabsDownBtn"):Show()
  else
    getglobal("DeveloperChooseOriginalFrameTabsDownBtn"):Hide()
  end
  if num <= max_num then
    getglobal("DeveloperChooseOriginalFrameTabsDownBtn"):Hide()
  end
end

function IsOuNumber(num)
  local num1, num2 = math.modf(num / 2)
  if num2 == 0 then
    return true
  else
    return false
  end
end

function getFromOwid(fromid)
  if fromid == nil or fromid == "" then
    return 0
  else
    return tonumber(fromid) % math.pow(2, 32)
  end
end

function ShowDeveloperStoreBtn()
  if isEducationalVersion then
    return
  end
  if WorldMgr and WorldMgr.getFromWorldID then
    DeveloperFromOwid = WorldMgr:getFromWorldID()
  end
  getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
  getglobal("GongNengFrameDeveloperStoreBtnRedTag"):Hide()
  if CurWorld and (CurWorld:isGameMakerMode() or CurWorld:isGameMakerRunMode()) and (if_open_creator_buy_inside() or if_open_creator_buy_config()) then
    local mapId, authorUin, uin = 0, 0, AccountManager:getUin()
    if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc == nil then
        return
      end
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = uin
      end
    else
      mapId = DeveloperFromOwid
      authorUin = getFromOwid(mapId)
    end
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SHOP) then
      getglobal("GongNengFrameDeveloperStoreBtn"):Show()
    end
    WolrdGameTopBtnLayout()
    if IsCanShowRedPoint(uin, mapId) then
    end
  end
end

g_DeveloperInfo = nil

function loadDeveloperInfo()
  threadpool:work(function()
    local code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if code == ErrorCode.OK then
      g_DeveloperInfo = cfg
      if info and type(info) == "table" and info.Level ~= nil then
        GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
        ns_data.my_creator_level = info.Level
      end
    else
      g_DeveloperInfo = nil
      ns_data.my_creator_level = -1
    end
    ActivityMainCtrl:RequestWelfareRewardData()
    GetInst("WorkSpaceDataManager"):InitWorkInfo()
  end)
end

function SynloadDeveloperInfo()
  local code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
  if code == ErrorCode.OK then
    g_DeveloperInfo = cfg
    if info and type(info) == "table" and info.Level ~= nil then
      GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
      ns_data.my_creator_level = info.Level
    end
  else
    g_DeveloperInfo = nil
    ns_data.my_creator_level = -1
  end
  return code
end

function JumpDeveloperBoxDown()
  open_http_link("https://www.miniworldbox.com/", "posting")
end

function DeveloperStoreBuyItemFrameCatInfo_OnClick()
  local propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  if not propDef then
    return
  end
  local def = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
  if def then
    ShowGiftPackFrame(0, def.ID)
  end
end

function setCurItemSimpleInfos(authorUin, mapId, itemId)
  CurItemAuthUin = authorUin
  CurItemMapId = mapId
  CurItemId = itemId
end

function getCurItemSimpleInfos()
  return CurItemAuthUin, CurItemMapId, CurItemId
end

function DeveloperStoreItemADBtn_OnShow()
  local standby1 = ""
  local standby2 = gOpenDeveloperStoreFrom
  local propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  if propDef and propDef.ItemID and propDef.Name then
    standby1 = propDef.ItemID .. "-" .. propDef.Name
  end
  standReportEvent("6001", "PROP_DETAILS", "AdPurchaseButton", "view", {
    cid = tostring(G_GetFromMapid()),
    standby1 = standby1,
    standby2 = standby2
  })
end

function DeveloperStoreItemADBtn_OnClick()
  DeveloperStoreItemOrder(false, true)
end

function GetDeveloperStorePropDef(ispassport, ishost, params)
  local propDef
  if ispassport and ishost then
    propDef = getPassPortDef()
  elseif params and params.propId then
    propDef = GetInst("DevelopStoreDataManager"):GetDeveloperStoreSkuByItemId(params and params.propId)
  else
    propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  end
  return propDef
end

function DeveloperStoreItemOrder(ispassport, isClick, params)
  local propDef
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local propDef = GetDeveloperStorePropDef(ispassport, ishost, params)
  if not propDef then
    return
  end
  local needNum = propDef.CostNum
  local mapId = 0
  local authorUin = 0
  local mapversion = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    if not wdesc then
      return
    end
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    mapversion = wdesc.shareVersion
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local standby1 = ""
  local standby2 = gOpenDeveloperStoreFrom
  if propDef and propDef.ItemID and propDef.Name then
    standby1 = propDef.ItemID .. "-" .. propDef.Name
  end
  local reportParam = {
    cid = tostring(G_GetFromMapid()),
    standby1 = standby1,
    standby2 = standby2
  }
  local def = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
  if def == nil then
    ShowGameTipsWithoutFilter(GetS(23005), 3)
    return
  end
  if isClick then
    standReportEvent("6001", "PROP_DETAILS", "AdPurchaseButton", "click", reportParam)
  end
  local adPos = 101
  if ispassport and propDef.ItemID == ITEM_PASSPORT then
    adPos = 103
  end
  if propDef.Tag == g_DeveloperConfig.Developer.TagType.Timelimit and propDef.LimitTimeSaleNum and 0 < propDef.LimitTimeSaleNum then
    local stock = GetInst("DevelopStoreDataManager"):GetStoreSkuItemStock(mapId, propDef.ItemID)
    if stock <= 0 then
      ShowGameTipsWithoutFilter(GetS(23183))
      return
    end
  end
  if propDef.LimitBuyNum and 0 < propDef.LimitBuyNum then
    local buyNum = GetInst("DevelopStoreDataManager"):GetStoreSkuItemBuyNum(mapId, propDef.ItemID)
    if buyNum >= propDef.LimitBuyNum then
      ShowGameTipsWithoutFilter(GetS(23182))
      return
    end
  end
  local extend_data = GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam()
  local code, orderInfo = AccountManager:dev_mapbag_ad_buy_item_order(0, authorUin, tostring(mapId), propDef.ItemID, 1, propDef.Name, adPos, GetCurrentCSRoomId(), extend_data)
  if code == ErrorCode.OK then
    DeveloperStoreSetOrderId(orderInfo)
    DeveloperStoreItemADBtn(params or {isExtract = true})
  elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    local lv = DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
    local sid = t_ErrorCodeToString[code]
    if sid and lv then
      local s = GetS(sid, lv)
      if s and s ~= "" then
        ShowGameTipsWithoutFilter(s, 3)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    return
  end
end

local m_order_id

function DeveloperStoreSetOrderId(orderInfo)
  if orderInfo and orderInfo.order_id then
    m_order_id = orderInfo.order_id
  end
end

function DeveloperStoreGetOrderId()
  return m_order_id
end

function RegisterDeveloperStoreServiceListeners()
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("dev_ad_add_item_by_order_notify", DeveloperStoreOrderResult)
  end
end

function DeveloperStoreOrderResult(param)
  if not param then
    return
  end
  local ispassport = false
  local entryType = "DeveloperStore"
  local propInfo = param.content.info
  local isExtract = true
  local propDef
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  if ispassport and ishost then
    propDef = getPassPortDef()
  else
    propDef = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  end
  if not propDef then
    return
  end
  local needNum = propDef.CostNum
  local mapId = 0
  local authorUin = 0
  local mapversion = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    if not wdesc then
      return
    end
    mapId = wdesc.fromowid
    authorUin = getFromOwid(wdesc.fromowid)
    mapversion = wdesc.shareVersion
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
      authorUin = AccountManager:getUin()
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local def = ModEditorMgr:getItemDefById(propDef.ItemID) or ModEditorMgr:getBlockItemDefById(propDef.ItemID) or ItemDefCsv:get(propDef.ItemID)
  if def == nil then
    ShowGameTipsWithoutFilter(GetS(23005), 3)
    return
  end
  local code = param.content and param.content.code
  if propDef and propInfo and propDef.ItemID ~= propInfo.ItemID then
    ShowGameTipsWithoutFilter("\232\180\173\228\185\176\233\129\147\229\133\183\230\156\137\232\175\175,\232\175\183\233\135\141\230\150\176\232\180\173\228\185\176")
    return
  end
  if code == ErrorCode.OK then
    SetPlayerPurchaseFlag(true, 4, 1)
    local b_report = false
    if propDef.ItemID == ITEM_PASSPORT then
      if propDef.PassPortInfo and #propDef.PassPortInfo == 4 and 0 < mapId then
        local iEndTime = AccountManager:getCurWorldPassPortEndTime(mapId)
        if -1 <= iEndTime then
          local nowTime = AccountManager:getSvrTime()
          if iEndTime <= nowTime then
            iEndTime = AccountManager:getSvrTime() + propDef.PassPortInfo[1] * 86400
          else
            iEndTime = iEndTime + propDef.PassPortInfo[1] * 86400
          end
          AccountManager:setCurWorldPassPortEndTime(mapId, iEndTime)
          gPassPortEndTime = iEndTime
        end
        if getglobal("PassPortConfirmBuyFrame"):IsShown() then
          getglobal("PassPortConfirmBuyFrame"):Hide()
        end
        ShowGameTipsWithoutFilter(GetS(23010), 3)
        getglobal("PassPortBuySuccessFrame"):Show()
      end
      if not ispassport then
        b_report = true
      end
    else
      b_report = true
      DeveloperStoreBuyItemSuccess(propDef.ItemID, true)
    end
    if b_report then
      DeveloperStoreStandReport(authorUin, propDef, mapId)
    end
    if propDef.LimitTimeSaleNum and 0 < propDef.LimitTimeSaleNum or propDef.LimitBuyNum and 0 < propDef.LimitBuyNum then
      DoUpateStoreItem(authorUin, mapId, propDef.ItemID, nil, function()
        if propDef.LimitTimeSaleNum and propDef.LimitTimeSaleNum > 0 then
          UpdateDeveloperStoreBuyItemFrameActDesc(GetInst("DevelopStoreDataManager"):GetUserClickPropNumber())
          local DeveloperStoreSkuFrameList = getglobal("DeveloperStoreSkuFrameList")
          if DeveloperStoreSkuFrameList and DeveloperStoreSkuFrameList:IsShown() then
            buildStoreSkuList()
          end
        end
      end)
    end
  elseif code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    local lv = DevConfig and DevConfig.Config and DevConfig.Config.MinChestLevel
    local sid = t_ErrorCodeToString[code]
    if sid and lv then
      local s = GetS(sid, lv)
      if s and s ~= "" then
        ShowGameTipsWithoutFilter(s, 3)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    return
  end
end

function DeveloperStoreStandReport(authorUin, propDef, mapId)
  local entryType
  if IsAdUseNewLogic(101) then
    entryType = ad_data_new.entryType
  else
    StatisticsAD("finish", 101, nil, authorUin, mapId, propDef.ItemID)
    entryType = t_ad_data.entryType
  end
  if mapId == nil or mapId == 0 then
    mapId = G_GetFromMapid()
  end
  local extra = {
    cid = tostring(mapId)
  }
  if propDef then
    extra.standby1 = propDef.ItemID
    extra.standby2 = propDef.Name
  end
  local standby1 = ""
  local standby2 = gOpenDeveloperStoreFrom
  if propDef and propDef.ItemID and propDef.Name then
    standby1 = propDef.ItemID .. "-" .. propDef.Name
  end
  local reportParam = {
    cid = tostring(mapId),
    standby1 = standby1,
    standby2 = standby2
  }
  if "DeveloperStore" == entryType then
    standReportEvent("6001", "PROP_DETAILS", "AdPurchaseButton", "ad_complete", reportParam)
  end
  if "TopPurchaseInMap" == entryType then
    standReportEvent("1003", "FAST_PURCHASE_POPUP", "AdPurchaseButton", "ad_complete", extra)
    standReportEvent("6001", "STORE_POPUP", "AdPurchaseButton", "ad_complete", reportParam)
  end
  if "TopPurchaseInMapOnline" == entryType then
    standReportEvent("1001", "FAST_PURCHASE_POPUP", "AdPurchaseButton", "ad_complete", extra)
    standReportEvent("6001", "STORE_POPUP", "AdPurchaseButton", "ad_complete", reportParam)
  end
end

function DeveloperStoreItemADBtn(param)
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local mapId = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    mapId = wdesc.fromowid
    if wdesc.fromowid == 0 then
      mapId = wdesc.worldid
    end
  else
    mapId = DeveloperFromOwid
  end
  if not DeveloperStoreMapIsUpload(mapId) then
    ShowGameTipsWithoutFilter(GetS(23048))
    return
  end
  isExtract = false
  if param and param.isExtract then
    isExtract = param.isExtract
  end
  GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(GetInst("DevelopStoreDataManager"):GetUserClickPropNumber(), param and param.propId)
  if GetClientInfo():isPC() and not GetClientInfo():getApiId() == 999 then
    ShowGameTipsWithoutFilter(GetS(32004), 3)
    return
  end
  if GetClientInfo() and GetClientInfo():getApiId() == 5 then
    ShowGameTipsWithoutFilter(GetS(100512), 3)
    return
  end
  local position_id = 101
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):IsAdCanShow(position_id, function(result)
      if result then
        local authUin, mapId, itemId = getCurItemSimpleInfos()
        StatisticsADNew("onclick", position_id, nil, authUin, mapId, itemId)
        if WatchADNetworkTips(OnReqWatchADDeveloperShop) then
          local entryType = "DeveloperStore"
          if param and param.entryType then
            entryType = param.entryType
          end
          OnReqWatchADDeveloperShop(nil, nil, entryType)
        end
      else
        ShowGameTipsWithoutFilter(GetS(4980))
      end
    end)
  elseif t_ad_data.canShow(position_id) then
    local authUin, mapId, itemId = getCurItemSimpleInfos()
    StatisticsAD("onclick", position_id, nil, authUin, mapId, itemId)
    if WatchADNetworkTips(OnReqWatchADDeveloperShop) then
      local entryType = "DeveloperStore"
      if param and param.entryType then
        entryType = param.entryType
      end
      OnReqWatchADDeveloperShop(nil, nil, entryType)
    end
  else
    ShowGameTipsWithoutFilter(GetS(4980))
  end
end

function DeveloperStoreItemADBtnNew(param)
  isExtract = false
  if param and param.isExtract then
    isExtract = param.isExtract
  end
  GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(GetInst("DevelopStoreDataManager"):GetUserClickPropNumber(), param and param.propId)
  local entryType = ""
  if param and param.entryType then
    entryType = param.entryType
  end
  if GetClientInfo():isPC() then
    OnReqWatchADDeveloperShop(nil, nil, entryType)
  else
    threadpool:work(function()
      DeveloperStoreAdGetItem(false, "")
    end)
  end
end

gPassPortPropDef = {}

function setPassPortDef(owid, iteminfo)
  gPassPortPropDef[owid] = iteminfo
end

function getPassPortDef()
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      local mapId = wdesc.fromowid == 0 and wdesc.worldid or wdesc.fromowid
      return gPassPortPropDef[mapId]
    end
  end
  return nil
end

function PassPortConfirmBuyFrame_OnShow()
  local mapId, authorUin = GetMapIdAndUin()
  if mapId == 0 or authorUin == 0 then
    return
  end
  local extra = {
    cid = tostring(mapId),
    standby3 = 103
  }
  DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "-", "view", extra)
  DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "Close", "view", extra)
  local propDef = getPassPortDef()
  ClientCurGame:setOperateUI(true)
  if propDef then
    getglobal("PassPortConfirmBuyFrameLeftBtnName"):SetPoint("center", "PassPortConfirmBuyFrameLeftBtn", "center", 0, -13)
    local price = propDef.CostNum or "1"
    getglobal("PassPortConfirmBuyFrameLeftBtnCost"):SetText(tostring(price))
    getglobal("PassPortConfirmBuyFrameLeftBtnIcon"):Show()
    getglobal("PassPortConfirmBuyFrameLeftBtnCost"):Show()
    if propDef.ADExchange == 1 and IsDeveloperStoreAdCanShow(103) then
      getglobal("PassPortConfirmBuyFrameText"):SetText(GetS(21617), 55, 54, 47)
      getglobal("PassPortConfirmBuyFrameLeftBtn"):SetPoint("bottomleft", "PassPortConfirmBuyFrameChenDi", "bottomleft", 67, -35)
      getglobal("PassPortConfirmBuyFrameRightBtn"):Show()
      local mapId = 0
      local authorUin = 0
      if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
        local wdesc = AccountManager:getCurWorldDesc()
        mapId = wdesc.fromowid
        authorUin = getFromOwid(wdesc.fromowid)
        if wdesc.fromowid == 0 then
          mapId = wdesc.worldid
          authorUin = AccountManager:getUin()
        end
      end
      if mapId == 0 or authorUin == 0 then
        return
      end
      setCurItemSimpleInfos(authorUin, mapId, propDef.ItemID)
      if IsAdUseNewLogic(103) then
        StatisticsADNew("show", 103, nil, authorUin, mapId, propDef.ItemID)
      else
        StatisticsAD("show", 103, nil, authorUin, mapId, propDef.ItemID)
      end
      DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "view", extra)
      DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "MiniCoinPurchase", "view", extra)
    else
      getglobal("PassPortConfirmBuyFrameText"):SetText(GetS(21606), 55, 54, 47)
      getglobal("PassPortConfirmBuyFrameLeftBtn"):SetPoint("bottomleft", "PassPortConfirmBuyFrameChenDi", "bottomleft", 220, -35)
      getglobal("PassPortConfirmBuyFrameRightBtn"):Hide()
      DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "view", extra)
      DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "MiniCoinPurchase", "view", extra)
    end
  else
    getglobal("PassPortConfirmBuyFrameText"):SetText(GetS(21606), 55, 54, 47)
    getglobal("PassPortConfirmBuyFrameLeftBtn"):SetPoint("bottomleft", "PassPortConfirmBuyFrameChenDi", "bottomleft", 220, -35)
    getglobal("PassPortConfirmBuyFrameRightBtn"):Hide()
    getglobal("PassPortConfirmBuyFrameLeftBtnName"):SetPoint("center", "PassPortConfirmBuyFrameLeftBtn", "center", 0, 0)
    getglobal("PassPortConfirmBuyFrameLeftBtnIcon"):Hide()
    getglobal("PassPortConfirmBuyFrameLeftBtnCost"):Hide()
    DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "view", extra)
    DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "MiniCoinPurchase", "view", extra)
  end
end

function PassPortConfirmBuyFrame_OnHide()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function PassPortConfirmBuyFrameLeftBtn_OnClick()
  local mapId, authorUin = GetMapIdAndUin()
  if mapId == 0 or authorUin == 0 then
    return
  end
  local extra = {
    cid = tostring(mapId),
    standby3 = 103
  }
  DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "MiniCoinPurchase", "click", extra)
  if IsStandAloneMode() then
    return
  end
  DeveloperStoreBuyItemFrameBuyBtn(true)
end

function PassPortConfirmBuyFrameRightBtn_OnClick()
  local mapId, authorUin = GetMapIdAndUin()
  if mapId == 0 or authorUin == 0 then
    return
  end
  local position_id = 103
  local extra = {
    cid = tostring(mapId),
    standby3 = position_id
  }
  DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "click", extra)
  local authUin, mapId, itemId = getCurItemSimpleInfos()
  if not (authUin and mapId) or itemId ~= ITEM_PASSPORT then
    return
  end
  if IsAdUseNewLogic(position_id) then
    StatisticsADNew("onclick", position_id, nil, authUin, mapId, itemId)
  else
    StatisticsAD("onclick", position_id, nil, authUin, mapId, itemId)
  end
  if WatchADNetworkTips(OnReqWatchADGetPassPort) then
    OnReqWatchADGetPassPort()
  end
end

function PassPortConfirmBuyFrameCloseBtn_OnClick()
  local mapId, authorUin = GetMapIdAndUin()
  if mapId == 0 or authorUin == 0 then
    return
  end
  local extra = {
    cid = tostring(mapId),
    standby3 = 103
  }
  DeveloperStore_StandReportEvent("MAP_PASS_POPUP", "Close", "click", extra)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  getglobal("PassPortConfirmBuyFrame"):Hide()
  if getglobal("CreateRoomFrame") and getglobal("CreateRoomFrame"):IsShown() then
    getglobal("CreateRoomFrame"):Hide()
  end
  GoToMainMenu()
end

function PassPortBuySuccessFrame_OnShow()
  local propDef = getPassPortDef() or GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  if not (propDef and propDef.PassPortInfo) or #propDef.PassPortInfo ~= 4 or propDef.ItemID ~= ITEM_PASSPORT then
    return
  end
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
  local itemdef = ItemDefCsv:get(ITEM_PASSPORT)
  local name = itemdef and itemdef.Name or propDef.Name
  getglobal("PassPortBuySuccessFrameName"):SetText(name or "")
  getglobal("PassPortBuySuccessFrameTime"):SetText(GetS(4086) .. propDef.PassPortInfo[1] .. GetS(4087))
end

function PassPortBuySuccessFrame_OnHide()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function PassPortBuySuccessFrameCloseBtn_OnClick()
  getglobal("PassPortBuySuccessFrame"):Hide()
end

gCorfirmData = {}

function EditCharSize(ch)
  if not ch then
    return 0
  elseif 252 <= ch then
    return 6
  elseif 248 <= ch and ch < 252 then
    return 5
  elseif 240 <= ch and ch < 248 then
    return 4
  elseif 224 <= ch and ch < 240 then
    return 3
  elseif 192 <= ch and ch < 224 then
    return 2
  elseif ch < 192 then
    return 1
  end
end

function EditUtf8Len(s)
  local str = tostring(s)
  if not str then
    return 0
  end
  local len = 0
  local aNum = 0
  local hNum = 0
  local currentIndex = 1
  while currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local cs = EditCharSize(char)
    currentIndex = currentIndex + cs
    len = len + 1
    if cs == 1 then
      aNum = aNum + 1
    elseif 2 <= cs then
      hNum = hNum + 1
    end
  end
  return len, aNum, hNum
end

function EditSubString(s, lenth)
  local str = tostring(s)
  if not str then
    return ""
  end
  local len = 0
  local currentIndex = 1
  local result = ""
  while currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local cs = EditCharSize(char)
    currentIndex = currentIndex + cs
    len = len + 1
    if len == lenth then
      result = string.sub(str, 1, currentIndex - 1)
      break
    end
  end
  return result
end

function ReMoveStoreInfo(indexs)
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  table.sort(indexs, sortNumber)
  for i = 1, #indexs do
    local StoreSkuInfo = StoreSkuList[indexs[i]]
    local DeleteDeveloperPropListTemp = GetInst("DevelopStoreDataManager"):GetDeleteDeveloperPropListTemp()
    table.insert(DeleteDeveloperPropListTemp, StoreSkuInfo.ItemID)
    table.remove(StoreSkuList, indexs[i])
  end
end

function sortNumber(a, b)
  return b < a
end

function HidePropTypeConfirmFrame()
  GetInst("MiniUIManager"):CloseUI("RenameAutoGen")
end

function OpenPropTypeConfirmFrame(data)
  if not data or not data.type then
    return
  end
  gCorfirmData = data
  
  local function checkStringCallBack(name)
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
    local mapId, authorUin = GetMapIdAndUin()
    if mapId == 0 or authorUin == 0 then
      return
    end
    if gCorfirmData.type == 1 then
      local lenth, aNum, hNum = EditUtf8Len(name)
      local len = string.len(name)
      if name == "" then
        ShowGameTipsWithoutFilter(GetS(23035))
        return false
      elseif 15 < len or 10 < lenth then
        ShowGameTipsWithoutFilter(GetS(23031))
        return false
      elseif CheckFilterString(name) then
        ShowGameTipsWithoutFilter(GetS(23032))
        return false
      end
      local StoreGroupType = {}
      StoreGroupType.GroupID = GenStoreGroupID()
      if StoreGroupType.GroupID == 0 then
        ShowGameTipsWithoutFilter(GetS(23037))
        return false
      end
    elseif gCorfirmData.type == 2 and gCorfirmData.Pos and #gStoreGroupTypList >= gCorfirmData.Pos then
      local StoreGroupType = StoreGroupTypeMap[gStoreGroupTypList[gCorfirmData.Pos]]
      if StoreGroupType then
        local lenth, aNum, hNum = EditUtf8Len(name)
        local len = string.len(name)
        if name == "" then
          ShowGameTipsWithoutFilter(GetS(3642))
          return false
        elseif 15 < len or 10 < lenth then
          ShowGameTipsWithoutFilter(GetS(23031))
          return false
        elseif CheckFilterString(name) then
          ShowGameTipsWithoutFilter(GetS(23032))
          return false
        end
      end
    end
    return true
  end
  
  local function callback(name)
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
    local mapId, authorUin = GetMapIdAndUin()
    if mapId == 0 or authorUin == 0 then
      return
    end
    if gCorfirmData.type == 1 then
      local lenth, aNum, hNum = EditUtf8Len(name)
      local len = string.len(name)
      if name == "" then
        ShowGameTipsWithoutFilter(GetS(23035))
        return
      elseif 15 < len or 10 < lenth then
        ShowGameTipsWithoutFilter(GetS(23031))
        return
      elseif CheckFilterString(name) then
        ShowGameTipsWithoutFilter(GetS(23032))
        return
      end
      local StoreGroupType = {}
      StoreGroupType.GroupID = GenStoreGroupID()
      if StoreGroupType.GroupID == 0 then
        ShowGameTipsWithoutFilter(GetS(23037))
        return
      end
      if not uploadStoreGroupInfo() then
        return
      end
      StoreGroupType.GroupName = name
      StoreGroupType.Pos = #gStoreGroupTypList == 0 and 11 or #gStoreGroupTypList + 1
      if DeveloperStoreAdditemgroup(authorUin, mapId, StoreGroupType) then
        table.insert(gStoreGroupTypList, StoreGroupType.GroupID)
        StoreGroupTypeMap[StoreGroupType.GroupID] = deep_copy_table(StoreGroupType)
        ShowGameTipsWithoutFilter(GetS(4079))
        buildPropTypeList(1, false, true)
        buildSelectPropTypeList()
        HidePropTypeConfirmFrame()
      end
    elseif gCorfirmData.type == 2 and gCorfirmData.Pos and #gStoreGroupTypList >= gCorfirmData.Pos then
      local StoreGroupType = StoreGroupTypeMap[gStoreGroupTypList[gCorfirmData.Pos]]
      if StoreGroupType then
        local lenth, aNum, hNum = EditUtf8Len(name)
        local len = string.len(name)
        if name == "" then
          ShowGameTipsWithoutFilter(GetS(3642))
          return
        elseif 15 < len or 10 < lenth then
          ShowGameTipsWithoutFilter(GetS(23031))
          return
        elseif CheckFilterString(name) then
          ShowGameTipsWithoutFilter(GetS(23032))
          return
        end
        if not uploadStoreGroupInfo() then
          return
        end
        StoreGroupType.GroupName = name
        if DeveloperStoreGroupsRame(authorUin, mapId, StoreGroupType) then
          ShowGameTipsWithoutFilter(GetS(23028))
          StoreGroupType.GroupName = name
          local listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
          local cell = listview:cellAtIndex(gCorfirmData.Pos - 1)
          if cell then
            local lab = getglobal(cell:GetName() .. "BtnName")
            if lab then
              local filterStr = DefMgr:filterString(name, true)
              if filterStr ~= name or FilterMgr.GetFilterScore(name) then
                lab:SetText(filterStr)
              else
                lab:SetText(StoreGroupType.GroupName)
              end
            end
          end
          HidePropTypeConfirmFrame()
        end
      end
    elseif gCorfirmData.type == 3 and gCorfirmData.Pos and #gStoreGroupTypList >= gCorfirmData.Pos then
      local GroupID = gStoreGroupTypList[gCorfirmData.Pos]
      if not uploadStoreGroupInfo() then
        return
      end
      if DeveloperStoreRmitemgroup(authorUin, mapId, GroupID) then
        ShowGameTipsWithoutFilter(GetS(3992))
        StoreGroupTypeMap[GroupID] = nil
        table.remove(gStoreGroupTypList, gCorfirmData.Pos)
        for i = 1, #gStoreGroupTypList do
          local StoreGroupType = StoreGroupTypeMap[gStoreGroupTypList[i]]
          if StoreGroupType then
            StoreGroupType.Pos = i
          end
        end
        if gSelectPropType == gCorfirmData.Pos then
          gSelectPropType = 1
          buildPropTypeList(1)
        else
          buildPropTypeList(1, false, true)
        end
        local bChanged = false
        local indexs = {}
        for i = 1, #StoreSkuList do
          local StoreSkuInfo = StoreSkuList[i]
          if GroupID == StoreSkuInfo.ItemGroup then
            table.insert(indexs, i)
            bChanged = true
          end
        end
        if bChanged then
          ReMoveStoreInfo(indexs)
          LoadDeveloperPropList(true)
        end
        HidePropTypeConfirmFrame()
      end
    end
  end
  
  local param = {}
  param.callback = callback
  param.checkStringCallBack = checkStringCallBack
  param.notChangeForce = true
  if data.type == 1 then
    param.placeHolder = GetS(23035)
    param.title = GetS(23036)
    param.controllerIndex = 0
  elseif data.type == 2 then
    param.placeHolder = GetS(23021)
    param.title = GetS(23025)
    param.controllerIndex = 0
  elseif data.type == 3 then
    param.title = GetS(23024)
    param.controllerIndex = 1
  end
  GetInst("MiniUIManager"):OpenUI("Rename", "miniui/miniworld/DeveloperRename", "RenameAutoGen", param)
end

function GenStoreGroupID()
  if #gStoreGroupTypList == GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum() then
    return 0
  end
  local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
  for i = 2, 16 do
    if not StoreGroupTypeMap[i] then
      return i
    end
  end
  return 0
end

gSelectPropType = 1
gStoreGroupTypList = {}
gSwapTypeInfo = {bSwap = false}

function GetMapIdAndUin()
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  return mapId, authorUin
end

function LoadStoreGroupInfo(bneedfresh)
  local mapId, authorUin = GetMapIdAndUin()
  gStoreGroupTypList = {}
  if mapId == 0 or authorUin == 0 then
    return
  end
  local tmplist = {}
  local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
  if bneedfresh or not StoreGroupTypeMap[1] then
    GetInst("DevelopStoreDataManager"):SetStoreGroupTypeMap({})
    StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
    local code, list, needaddGroup = DeveloperStoreGetItemgrouplist(authorUin, mapId)
    if code and type(list) == "table" then
      local maxnum, baselist = #ItemGroupID2Name, {}
      local haveall = false
      for k, v in pairs(list) do
        if type(v) == "table" and v.GroupID and v.Pos then
          table.insert(tmplist, v)
          StoreGroupTypeMap[v.GroupID] = v
          if 1 == v.GroupID then
            haveall = true
          end
          if maxnum >= v.GroupID then
            baselist[v.GroupID] = 1
          end
        end
      end
      if #baselist < 1 then
        if needaddGroup then
          maxnum = #OldItemGroupID2Name
          for i = 1, maxnum do
            if not baselist[i] then
              local StoreGroupType = {}
              StoreGroupType.GroupID = i
              StoreGroupType.Pos = i
              StoreGroupType.GroupName = OldItemGroupID2Name[i]
              StoreGroupTypeMap[i] = StoreGroupType
              table.insert(tmplist, StoreGroupType)
              IsNeedUpload = true
            end
          end
        else
          for i = 1, 1 do
            if not baselist[i] then
              local StoreGroupType = {}
              StoreGroupType.GroupID = i
              StoreGroupType.Pos = i
              StoreGroupType.GroupName = ItemGroupID2Name[i]
              StoreGroupTypeMap[i] = StoreGroupType
              table.insert(tmplist, StoreGroupType)
              IsNeedUpload = true
            end
          end
        end
      elseif not haveall then
        local StoreGroupType = {}
        StoreGroupType.GroupID = 1
        StoreGroupType.Pos = 1
        StoreGroupType.GroupName = ItemGroupID2Name[1]
        StoreGroupTypeMap[1] = StoreGroupType
        table.insert(tmplist, StoreGroupType)
      end
    else
      local maxnum, baselist = #ItemGroupID2Name, {}
      if #baselist < 1 then
        for i = 1, 1 do
          if not baselist[i] then
            local StoreGroupType = {}
            StoreGroupType.GroupID = i
            StoreGroupType.Pos = i
            StoreGroupType.GroupName = ItemGroupID2Name[i]
            StoreGroupTypeMap[i] = StoreGroupType
            table.insert(tmplist, StoreGroupType)
            IsNeedUpload = true
          end
        end
      end
    end
  else
    for k, v in pairs(StoreGroupTypeMap) do
      table.insert(tmplist, StoreGroupTypeMap[k])
    end
  end
  if not CurWorld:isGameMakerMode() and tmplist and 1 < #tmplist then
    local screenData = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMapByScreen()
    
    local function isScreenData(groupID)
      for m, n in pairs(screenData) do
        if groupID == n.GroupID then
          return true
        end
      end
      return false
    end
    
    local skus = DeveloperStoreGetItemlist(authorUin, mapId)
    local itemGroupKey = {}
    itemGroupKey[1] = true
    for k, v in pairs(skus or {}) do
      local itemGroup = v.ItemGroup or 1
      if v.Visible ~= 0 and v.Updown ~= 0 then
        if v.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
          v.PropCurTime = v.LimitEnd - utils.ts2day(getServerNow())
          if v.PropCurTime and 0 < v.PropCurTime then
            itemGroupKey[itemGroup] = true
          end
        else
          itemGroupKey[itemGroup] = true
        end
      end
    end
    for i = #tmplist, 1, -1 do
      local bRemove = false
      local groupID = tmplist[i].GroupID
      if groupID and not itemGroupKey[groupID] then
        bRemove = true
      end
      if screenData and not isScreenData(groupID) then
        bRemove = true
      end
      if bRemove then
        table.remove(tmplist, i)
      end
    end
  end
  table.sort(tmplist, function(a, b)
    return a.Pos < b.Pos
  end)
  for i = 1, #tmplist do
    gStoreGroupTypList[i] = tmplist[i].GroupID
    tmplist[i].Pos = i
  end
end

function uploadStoreGroupInfo()
  if IsNeedUpload then
    local mapId, authorUin = GetMapIdAndUin()
    if mapId == 0 or authorUin == 0 then
      return false
    end
    local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
    local list = {}
    for k, v in pairs(StoreGroupTypeMap) do
      table.insert(list, v)
    end
    if #list == 0 then
      return true
    end
    if DeveloperStoreSetGroups(authorUin, mapId, list) then
      IsNeedUpload = false
      return true
    else
      return false
    end
  end
  return true
end

function getGroupTypeName(groupID)
  if not groupID then
    return ItemGroupID2Name[1]
  elseif groupID <= 10 then
  end
  local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
  local data = StoreGroupTypeMap[groupID]
  if data then
    return data.GroupName
  elseif ItemGroupID2Name[groupID] then
    return ItemGroupID2Name[groupID]
  end
  return ItemGroupID2Name[1]
end

function DeveloperStoreTabList_tableCellAtIndex(tableview, idx)
  local bEditorModel, listname = true, tableview:GetName()
  if string.find(listname, "DeveloperStoreSkuFrame") then
    bEditorModel = false
  end
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    if bEditorModel then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", listname .. "Item" .. uiidx, "DeveloperStorePropTypeTemplate", listname)
    else
      cell = UIFrameMgr:CreateFrameByTemplate("Button", listname .. "Item" .. uiidx, "DeveloperStorePropTypeBtnTemplate", listname)
    end
  else
    cell:Show()
  end
  local index = idx + 1
  cell:SetClientUserData(0, index)
  setPropTypeInfo(cell:GetName(), index, bEditorModel)
  local cellname = cell:GetName()
  local GroupID = gStoreGroupTypList[index]
  if string.find(cellname, "DeveloperStoreSkuFramePropTypeList") and not PropTypeStandReportState[GroupID] and ItemGroupID2StandReportKey[GroupID] then
    standReportEvent("60", "DEVELOPER_SHOP_CONTAINER", ItemGroupID2StandReportKey[GroupID], "view")
    PropTypeStandReportState[GroupID] = true
  end
  return cell
end

function DeveloperStoreTabList_numberOfCellsInTableView(tableview)
  return #gStoreGroupTypList
end

function DeveloperStoreTabList_tableCellSizeForIndex(tableview, idx)
  return (idx + 1) * 13 + idx * 128, 11, 128, 40
end

function DeveloperStoreTabList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function buildPropTypeList(type, bneedfresh, notRefreshOffset)
  if bneedfresh then
    gSwapTypeInfo = {}
  end
  LoadStoreGroupInfo(bneedfresh)
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "-", "view")
  local listview_name = type == 1 and "DeveloperStoreMapPurchaseFramePropTypeList" or "DeveloperStoreSkuFramePropTypeList"
  local listview = getglobal(listview_name)
  if type == 2 then
    PropTypeStandReportState = {}
    PropItemsStandReportState = {}
    standReportEvent("60", "DEVELOPER_SHOP_CONTAINER", "Warehouse", "view", {standby1 = 1})
  end
  local width = 1012
  local addTypeBtn = getglobal("DeveloperStoreMapPurchaseFramePropAddTypeBtn")
  if type == 1 then
    width = 858
    setAddTypeBtnEnable()
  end
  if gStoreGroupTypList and #gStoreGroupTypList == 1 then
    width = 141
  end
  listview:SetWidth(width)
  if notRefreshOffset then
    listview:initData(width, 40, 1, GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum(), true)
  else
    listview:initData(width, 40, 1, GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum())
  end
  local plane_width = #gStoreGroupTypList * 141 + 13
  if width > plane_width then
    plane_width = width
  end
  getglobal(listview_name .. "Plane"):SetWidth(plane_width)
end

function setAddTypeBtnEnable()
  local enable = true
  local addTypeBtn = getglobal("DeveloperStoreMapPurchaseFramePropAddTypeBtn")
  if #gStoreGroupTypList >= GetInst("DevelopStoreDataManager"):GetGroupTypeMaxNum() or gSwapTypeInfo.bSwap then
    enable = false
  end
  if isAbroadEvn() and get_game_lang() ~= 0 and get_game_lang() ~= 2 then
    local addTypeBtntitle = getglobal("DeveloperStoreMapPurchaseFramePropAddTypeBtnName")
    if addTypeBtntitle then
      addTypeBtntitle:SetFontSize(14)
    end
  end
  if addTypeBtn and enable then
    addTypeBtn:Enable()
  elseif addTypeBtn then
    addTypeBtn:Disable()
  end
end

function setPropTypeInfo(cellname, idx, bEditorModel)
  local name = bEditorModel and "Btn" or ""
  local lab = getglobal(cellname .. name .. "Name")
  local normal = getglobal(cellname .. "BtnNormal")
  local operateBtn = getglobal(cellname .. "OperateBtn")
  local swapBtn = getglobal(cellname .. "SwapMoveBtn")
  local GroupID = gStoreGroupTypList[idx]
  if not GroupID then
    return
  end
  local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
  local data = StoreGroupTypeMap[GroupID]
  if not data then
    return
  end
  local labname = getGroupTypeName(GroupID)
  local filterStr = DefMgr:filterString(labname, true)
  if filterStr ~= labname or FilterMgr.GetFilterScore(labname) then
    lab:SetText(filterStr)
  else
    lab:SetText(labname)
  end
  if bEditorModel then
    if gSwapTypeInfo.bSwap then
      operateBtn:Hide()
      local selectId = gStoreGroupTypList[gSwapTypeInfo.selectIdx]
      if GroupID == 1 or GroupID == selectId then
        normal:SetGray(true)
        swapBtn:Hide()
      else
        normal:SetGray(false)
        swapBtn:Show()
      end
    else
      normal:SetGray(false)
      swapBtn:Hide()
      if GroupID == 1 then
        operateBtn:Hide()
      else
        operateBtn:Show()
      end
    end
  end
  managePropTypeTab(cellname .. name, idx, gSwapTypeInfo.bSwap)
end

function managePropTypeTab(cellname, idx, bSwap)
  local normal = getglobal(cellname .. "Normal")
  local check = getglobal(cellname .. "Check")
  if not normal or not check then
    return
  end
  if idx == gSelectPropType and not bSwap then
    normal:Hide()
    check:Show()
  else
    normal:Show()
    check:Hide()
  end
end

function DeveloperStorePropTypeBtnTemplate_OnClick(index, cellName)
  Other_OnClick()
  local data = index or this:GetClientUserData(0)
  if gSelectPropType == data then
    return
  end
  local listview = getglobal("DeveloperStoreSkuFramePropTypeList")
  
  local function setCell(index)
    local cell = listview:cellAtIndex(index)
    if cell then
      managePropTypeTab(cell:GetName(), data)
    end
  end
  
  if 0 < gSelectPropType then
    setCell(gSelectPropType - 1)
  else
    for i = 1, #gStoreGroupTypList do
      setCell(i)
    end
  end
  gSelectPropType = data
  managePropTypeTab(cellName or this:GetName(), data)
  gDeveloperStoreType = DEV_STORE_TYPE.PLAY
  manageStoreType()
  LoadDeveloperPropList()
  buildStoreSkuList()
  if ItemGroupID2StandReportKey[data] then
    standReportEvent("60", "DEVELOPER_SHOP_CONTAINER", ItemGroupID2StandReportKey[data], "click")
  end
  if ItemGroupID2StandReportKeyForContainer[data] then
    standReportEvent("60", ItemGroupID2StandReportKeyForContainer[data], "-", "view")
  end
  ReportStoreCardPpopDetails()
end

function DeveloperStorePropTypeTemplateBtn_OnClick()
  Other_OnClick()
  local data = this:GetParentFrame():GetClientUserData(0)
  if data == #gStoreGroupTypList + 1 then
    GroupTypeAddItem_OnClick()
  else
    if gSwapTypeInfo.bSwap then
      if data ~= gSwapTypeInfo.selectIdx then
        return
      else
        gSwapTypeInfo.bSwap = false
        gSelectPropType = gSwapTypeInfo.selectIdx
        buildPropTypeList(1, false, true)
      end
    end
    if gSelectPropType == data then
      return
    end
    local listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
    local cell = listview:cellAtIndex(gSelectPropType - 1)
    if cell then
      managePropTypeTab(cell:GetName() .. "Btn", data)
    end
    gSelectPropType = data
    managePropTypeTab(this:GetName(), data)
    LoadDeveloperPropList(true)
    UpdateDeveloperStoreBoxPlane(true)
  end
end

function DeveloperStorePropTypeTemplateOperateBtn_OnClick()
  local index = this:GetParentFrame():GetClientUserData(0)
  openPropTypeTips(index)
end

function DeveloperStorePropTypeTemplateSwapMoveBtn_OnClick()
  local index = this:GetParentFrame():GetClientUserData(0)
  if gSwapTypeInfo and gSwapTypeInfo.bSwap then
    local mapId, authorUin = GetMapIdAndUin()
    if mapId == 0 or authorUin == 0 then
      return
    end
    if not uploadStoreGroupInfo() then
      return
    end
    local id1, id2 = gStoreGroupTypList[gSwapTypeInfo.selectIdx], gStoreGroupTypList[index]
    if not id1 or not id2 then
      return
    end
    local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
    local tab1, tab2 = StoreGroupTypeMap[id1], StoreGroupTypeMap[id2]
    if not tab1 or not tab2 then
      return
    end
    local tmp1, tmp2 = deep_copy_table(tab1), deep_copy_table(tab2)
    tmp2.Pos, tmp1.Pos = gSwapTypeInfo.selectIdx, index
    local swaplist = {}
    table.insert(swaplist, tmp1)
    table.insert(swaplist, tmp2)
    if DeveloperStoreswapGroups(authorUin, mapId, swaplist) then
      gSwapTypeInfo.bSwap = false
      StoreGroupTypeMap[id2].Pos, StoreGroupTypeMap[id1].Pos = gSwapTypeInfo.selectIdx, index
      gStoreGroupTypList[index], gStoreGroupTypList[gSwapTypeInfo.selectIdx] = gStoreGroupTypList[gSwapTypeInfo.selectIdx], gStoreGroupTypList[index]
      gSelectPropType = index
      buildPropTypeList(1, false, true)
      ShowGameTipsWithoutFilter(GetS(23029))
    end
  end
end

local gBeanNum, gCoinNum = 1, 1
local isShowPoint = false
local gPointNum = 0

function DeveloperStoreSkuFrame_OnLoad()
  RegisterDeveloperStoreServiceListeners()
end

function DeveloperStoreSkuFrame_OnShow()
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "-", "view")
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "Close", "view")
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "MiniBeanRecharge", "view")
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "MiniCoinRecharge", "view")
  standReportEvent("6001", "PROP", "-", "view", {
    cid = G_GetFromMapid(),
    standby1 = gOpenDeveloperStoreFrom
  })
  standReportEvent("6001", "PROP_STORE", "-", "view", {
    cid = G_GetFromMapid(),
    standby1 = gOpenDeveloperStoreFrom
  })
  DeveloperStoreDealButtonShow()
  ClientCurGame:setOperateUI(true)
  gBeanNum, gCoinNum = AccountManager:getAccountData():getMiniBean(), AccountManager:getAccountData():getMiniCoin()
  getglobal("DeveloperStoreSkuFrameMyMiniBeanFont"):SetText(gBeanNum)
  getglobal("DeveloperStoreSkuFrameMyMiniCoinFont"):SetText(gCoinNum)
  manageStoreType()
  gPointNum = AccountManager:getAccountData():getADPoint() or 0
  if gPointNum < 0 then
    gPointNum = 0
  end
  getglobal("DeveloperStoreSkuFrameMyMiniPointFont"):SetText(gPointNum)
  local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  DeveloperStoreSkuFrameCheckMiniPoint(true)
  if IsOpenSavePlayerData() then
    getglobal("DeveloperStoreSkuFrameCostTips"):Show()
    getglobal("DeveloperStoreSkuFrameCostTips"):SetText(GetS(9312202), 250, 122, 15)
  else
    getglobal("DeveloperStoreSkuFrameCostTips"):Hide()
  end
  standReportEvent("6001", "PROP_DETAILS", "Explain", "view", {
    cid = G_GetFromMapid()
  })
  getglobal("DeveloperStoreSkuFrameContentFrameContent"):SetText(GetS(9312201), 224, 220, 202)
  if GetClientInfo():getNetworkState() == 0 then
    NoNetworkEnterDeveloperStore()
  else
    local mapId, authorUin = GetMapIdAndUin()
    DoUpateStoreItem(authorUin, mapId)
    buildPropTypeList(2, true)
    LoadDeveloperPropList()
    buildStoreSkuList()
    if ItemGroupID2StandReportKeyForContainer[1] then
      standReportEvent("60", ItemGroupID2StandReportKeyForContainer[1], "-", "view")
    end
    local name = "XXX"
    if IsRoomClient() then
      if g_ScreenshotShareRoomDesc and g_ScreenshotShareRoomDesc.worldname then
        name = g_ScreenshotShareRoomDesc.worldname
      else
        local map = GetMapInfoFromCache and GetMapInfoFromCache(G_GetFromMapid()) or mapservice.mapInfoCache[G_GetFromMapid()]
        if map then
          name = map.name
        else
          name = nil
        end
      end
    else
      name = AccountManager:getCurWorldDesc().worldname
    end
    if name == nil then
      getglobal("DeveloperStoreSkuFrameTitleFrameName"):SetText(GetS(3745))
    else
      getglobal("DeveloperStoreSkuFrameTitleFrameName"):SetText(GetS(23153, name))
    end
    if GetInst("DevelopStoreDataManager"):GetStoreShopName() then
      getglobal("DeveloperStoreSkuFrameTitleFrameName"):SetText(GetInst("DevelopStoreDataManager"):GetStoreShopName())
    end
    ReportStoreCardPpopDetails()
  end
  NotEnoughCoinDataName = nil
  if this then
    payResult_ = SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
      NewEventBridgeOldEvent(GameEventType.PayResult, context)
      arg1 = GameEventType.PayResult
      DeveloperStoreSkuFrame_HandleEvent()
    end)
  end
  getglobal("DeveloperStoreSkuFramePropTypeList"):Show()
  DeveloperStoreSetBtnChecked(true)
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabTotalName"):SetText(GetS(23218))
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabSkinName"):SetText(GetS(23219))
end

function DeveloperStoreSkuFrame_OnHide()
  ClientCurGame:setOperateUI(false)
  NotEnoughCoinDataName = nil
  if this then
    UnsubscribeGameEvent(nil, GameEventType.PayResult, payResult_)
  end
  GetInst("NewDeveloperStoreInterface"):CloseAll()
  GetInst("DevelopStoreDataManager"):RemovePropRechargeEvent()
  GetInst("DevelopStoreDataManager"):SetHidePropType()
end

function DeveloperStoreSkuFrame_OnUpdate()
  if gBeanNum ~= AccountManager:getAccountData():getMiniBean() then
    gBeanNum = AccountManager:getAccountData():getMiniBean()
    getglobal("DeveloperStoreSkuFrameMyMiniBeanFont"):SetText(gBeanNum)
  end
  if gCoinNum ~= AccountManager:getAccountData():getMiniCoin() then
    if gCoinNum < AccountManager:getAccountData():getMiniCoin() then
      if getglobal("PayQrFrame"):IsShown() then
        getglobal("PayQrFrame"):Hide()
        if GetInst("IntegralMallManager") then
          GetInst("IntegralMallManager"):ShowPointsGetTips(rechargeAmount * 10)
        end
        rechargeAmount = 0
      end
      ShowGameTipsWithoutFilter(GetS(604))
    end
    gCoinNum = AccountManager:getAccountData():getMiniCoin()
    getglobal("DeveloperStoreSkuFrameMyMiniCoinFont"):SetText(gCoinNum)
  end
  if gPointNum ~= AccountManager:getAccountData():getADPoint() then
    gPointNum = AccountManager:getAccountData():getADPoint() or 0
    if gPointNum < 0 then
      gPointNum = 0
    end
    getglobal("DeveloperStoreSkuFrameMyMiniPointFont"):SetText(gPointNum)
  end
end

function DeveloperStoreSkuFrame_HandleEvent()
  if arg1 == "GIE_PAY_RESULT" then
    local eventData = GameEventQue:getCurEvent()
    local result = eventData.body.paydata.result
    if NotEnoughCoinDataName then
      if result == 1 then
        standReportEvent("6001", "PROP_DETAILS", "Accomplish", "purchase_succeed", {standby1 = NotEnoughCoinDataName})
      else
        standReportEvent("6001", "PROP_DETAILS", "Accomplish", "purchase_failed", {standby1 = NotEnoughCoinDataName})
      end
      GetInst("DevelopStoreDataManager"):HandlePropRechargeEvent(result)
      NotEnoughCoinDataName = nil
    end
  end
end

function DeveloperStoreSkuFrameCloseBtn_OnClick()
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "Close", "click")
  getglobal("DeveloperStoreSkuFrame"):Hide()
  getglobal("DeveloperStoreSkuFrameContentFrame"):Hide()
end

function DeveloperStoreOpenBeanConvertFrame_OnClick()
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "MiniBeanRecharge", "click")
  JumpToBeanConvertFrame()
end

function DeveloperStoreOpenCoinConvertFrame_OnClick()
  standReportEvent("60", "DEVELOPER_SHOP_TOP", "MiniCoinRecharge", "click")
  if isAbroadEvn() then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
  elseif GetInst("ShopService"):IsRechargeNewOpen() then
    if IsStoreOpen() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ShopRecharge",
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("StoreRecharge", "miniui/miniworld/ShopRecharge", "StoreRechargeAutoGen", {
        tabTag = "ShopRechargeNew",
        shopRechargeType = 2,
        fullScreen = {Type = "Normal"}
      })
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ShopRecharge",
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("ShopRechargeNew", "miniui/miniworld/ShopRecharge", "ShopRechargeNewAutoGen", {
        tabTag = "ShopRechargeNew",
        shopRechargeType = 2,
        fullScreen = {Type = "Normal"}
      })
    end
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_Mini_Recharge",
      "miniui/miniworld/C_QQVIP_icon"
    })
    GetInst("MiniUIManager"):OpenUI("main_Recharge", "miniui/miniworld/c_Mini_Recharge", "main_RechargeAutoGen")
  end
end

function DeveloperStoreSkuFrameCheckMiniPoint(bool)
  if bool and isShowPoint == false then
    isShowPoint = true
    getglobal("DeveloperStoreSkuFrameMyMiniPoint"):Show()
    getglobal("DeveloperStoreSkuFrameMyMiniCoin"):SetPoint("left", "DeveloperStoreSkuFrameMyMiniBean", "right", 32, 0)
    getglobal("DeveloperStoreSkuFrameMyMiniBean"):SetSize(160, 32)
    getglobal("DeveloperStoreSkuFrameMyMiniCoin"):SetSize(160, 32)
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetSize(38, 39)
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetSize(38, 39)
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetTexUV("icon_add_btn_money_s.png")
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetTexUV("icon_add_btn_money_s.png")
    getglobal("DeveloperStoreSkuFrameMyMiniBeanFont"):SetFontSize(18)
    getglobal("DeveloperStoreSkuFrameMyMiniCoinFont"):SetFontSize(18)
  elseif not bool and isShowPoint == true then
    isShowPoint = false
    getglobal("DeveloperStoreSkuFrameMyMiniPoint"):Hide()
    getglobal("DeveloperStoreSkuFrameMyMiniCoin"):SetPoint("left", "DeveloperStoreSkuFrameMyMiniBean", "right", 80, 0)
    getglobal("DeveloperStoreSkuFrameMyMiniBean"):SetSize(203, 36)
    getglobal("DeveloperStoreSkuFrameMyMiniCoin"):SetSize(203, 36)
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetSize(40, 43)
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetSize(40, 43)
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    getglobal("DeveloperStoreSkuFrameMyMiniBeanAddIcon"):SetTexUV("icon_add_btn_money.png")
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    getglobal("DeveloperStoreSkuFrameMyMiniCoinAddIcon"):SetTexUV("icon_add_btn_money.png")
    getglobal("DeveloperStoreSkuFrameMyMiniBeanFont"):SetFontSize(20)
    getglobal("DeveloperStoreSkuFrameMyMiniCoinFont"):SetFontSize(20)
  end
end

function DeveloperStoreSkuFrameStashBtn_OnClick()
  standReportEvent("60", "DEVELOPER_SHOP_CONTAINER", "Warehouse", "click")
  Other_OnClick()
  DeveloperStoreSetBtnChecked()
  local checked = getglobal("DeveloperStoreSkuFrameStashBtnChecked")
  if checked:IsShown() or gSelectPropType == 0 then
    return
  end
  getglobal("DeveloperStoreSkuFramePropTypeList"):Hide()
  gSelectPropType = 0
  gDeveloperStoreType = DEV_STORE_TYPE.STASH
  LoadDeveloperStashPropList()
  buildStoreSkuList()
  manageStoreType()
  local isStashTabOpen = GetInst("NewDeveloperStoreSkinDataHelper"):CheckStashSwitchOpen()
  DeveloperStoreSetStashTabVisible(isStashTabOpen)
  if isStashTabOpen and 0 < GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinListNum() then
    DeveloperStoreStashTabSkin_OnClick(true)
  else
    DeveloperStoreStashTabTotal_OnClick()
  end
  standReportEvent("6001", "PROP_WAREHOUSE", "-", "view", {
    cid = GetMapIdAndUin() or 0
  })
end

gDeveloperStoreType = DEV_STORE_TYPE.EDIT

function openDeveloperStore(storetype, groupData, shopName)
  if ClientCurGame and not ClientCurGame:isInGame() then
    return
  end
  GetInst("NewDeveloperStoreInterface"):InitInfo(function()
    gDeveloperStoreType = storetype
    gSelectPropType = 1
    if storetype == 1 then
      GetInst("DevelopStoreDataManager"):SetStoreGroupTypeMapByScreen(nil)
      GetInst("DevelopStoreDataManager"):SetStoreShopName(nil)
      if getglobal("DeveloperStoreMapPurchaseFrame"):IsShown() then
        return
      end
      getglobal("DeveloperStoreMapPurchaseFrame"):Show()
    else
      GetInst("DevelopStoreDataManager"):SetStoreGroupTypeMapByScreen(groupData)
      GetInst("DevelopStoreDataManager"):SetStoreShopName(shopName)
      if getglobal("DeveloperStoreSkuFrame"):IsShown() then
        return
      end
      getglobal("DeveloperStoreSkuFrame"):Show()
    end
  end)
end

function manageStoreType()
  local checked = getglobal("DeveloperStoreSkuFrameStashBtnChecked")
  local desc = getglobal("DeveloperStoreSkuFrameDescTips")
  local desc1 = getglobal("DeveloperStoreSkuFrameDescTips1")
  local desc2 = getglobal("DeveloperStoreSkuFrameDescTips2")
  local namelab = getglobal("DeveloperStoreSkuFrameStashBtnName")
  if IsDeveloperStoreModeStash() then
    checked:Show()
    desc:Show()
    desc1:Hide()
    desc2:Hide()
    namelab:SetTextColor(54, 53, 53)
  else
    checked:Hide()
    desc:Hide()
    desc1:Show()
    desc2:Show()
    namelab:SetTextColor(55, 52, 51)
  end
end

function DeveloperStoreSkuFrameList_tableCellAtIndex(tableview, idx)
  local listname = tableview:GetName()
  local tmpname = "DeveloperStoreItemTemplate"
  local typename = "Frame"
  if IsDeveloperStoreModeStash() then
    tmpname = "DeveloperItemTemplate"
    typename = "Button"
  end
  local cell, uiidx = tableview:dequeueCell(0, tmpname)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate(typename, listname .. "Item" .. uiidx, tmpname, listname)
  else
    cell:Show()
  end
  local index = idx + 1
  cell:SetClientUserData(0, index)
  if IsDeveloperStoreModePlay() then
    local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
    setStoreSkuInfo(cell:GetName(), DeveloperPropList[index])
    local GroupID = gStoreGroupTypList[gSelectPropType]
    if not PropItemsStandReportState[GroupID] and ItemGroupID2StandReportKeyForContainer[GroupID] then
      PropItemsStandReportState[GroupID] = {}
    end
    if PropItemsStandReportState[GroupID] and not PropItemsStandReportState[GroupID][index] and ItemGroupID2StandReportKeyForContainer[GroupID] then
      local Item = DeveloperPropList[index]
      local slot = index
      local standby1 = Item.ItemID == ITEM_PASSPORT and 1 or 2
      local standby2
      if Item.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
        standby2 = 1
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
        standby2 = 2
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
        standby2 = 3
      elseif Item.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
        standby2 = 5
      elseif Item.ADExchange == 1 then
        standby2 = 4
      end
      standReportEvent("60", ItemGroupID2StandReportKeyForContainer[GroupID], "Props", "view", {
        slot = slot,
        standby1 = standby1,
        standby2 = standby2
      })
      standReportEvent("6001", "PROP_DETAILS", "Pulluprecharge", "view", {
        standby1 = Item.ItemID,
        standby2 = ""
      })
      PropItemsStandReportState[GroupID][index] = true
    end
  else
    setStashStoreInfo(cell:GetName(), DeveloperStashPropList[index])
  end
  return cell
end

function DeveloperStoreSkuFrameList_numberOfCellsInTableView(tableview)
  if IsDeveloperStoreModePlay() then
    return #GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  end
  return #DeveloperStashPropList
end

function DeveloperStoreSkuFrameList_tableCellSizeForIndex(tableview, idx)
  local colidx = math.mod(idx, 2)
  return 13 + 498 * colidx, 10, 487, 133
end

function DeveloperStoreSkuFrameList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function buildStoreSkuList()
  local listview = getglobal("DeveloperStoreSkuFrameList")
  if not listview:IsShown() then
    listview:Show()
    getglobal("DeveloperStoreSkuFrameHead"):Hide()
    getglobal("DeveloperStoreSkuFrameTxt"):Hide()
    getglobal("DeveloperStoreSkuFrameStashBtn"):Enable()
  end
  listview:initData(1012, 465, 3, 2)
  if IsDeveloperStoreModeStash() and #DeveloperStashPropList == 0 then
    getglobal("DeveloperStoreSkuFrameHead"):Show()
    getglobal("DeveloperStoreSkuFrameNoItemTips"):Show()
  else
    getglobal("DeveloperStoreSkuFrameHead"):Hide()
    getglobal("DeveloperStoreSkuFrameNoItemTips"):Hide()
  end
end

function setStoreSkuInfo(cellname, data)
  local bkg = getglobal(cellname .. "Bkg")
  local icon = getglobal(cellname .. "Icon")
  local rightNum = getglobal(cellname .. "RightNum")
  local name = getglobal(cellname .. "Name")
  local currencyIcon = getglobal(cellname .. "CurrencyIcon")
  local cost = getglobal(cellname .. "Cost")
  local desc = getglobal(cellname .. "Desc")
  local tag = getglobal(cellname .. "Tag")
  local tagName = getglobal(cellname .. "TagName")
  local discountCost = getglobal(cellname .. "DiscountCost")
  local discountLine = getglobal(cellname .. "DiscountLine")
  local miniPointIcon = getglobal(cellname .. "MiniPointIcon")
  local miniPoint = getglobal(cellname .. "MiniPoint")
  local swapBkg = getglobal(cellname .. "SwapBkg")
  local shopMove = getglobal(cellname .. "ShopMove")
  local hideIcon = getglobal(cellname .. "HideIcon")
  local actDesc = getglobal(cellname .. "ActDesc")
  icon:Show()
  rightNum:Show()
  name:Show()
  currencyIcon:Show()
  cost:Show()
  desc:Show()
  tag:Show()
  tagName:Show()
  discountCost:Hide()
  discountLine:Hide()
  miniPointIcon:Hide()
  miniPoint:Hide()
  swapBkg:Hide()
  shopMove:Hide()
  hideIcon:Hide()
  actDesc:Hide()
  if not data then
    return
  end
  local itemDef = ModEditorMgr:getItemDefById(data.ItemID) or ModEditorMgr:getBlockItemDefById(data.ItemID) or ItemDefCsv:get(data.ItemID)
  if itemDef == nil then
    SetItemIcon(icon, 0)
    name:SetText(GetS(23002))
    desc:SetText(GetS(23002), 228, 218, 207)
  else
    SetItemIcon(icon, data.ItemID)
    name:SetText(itemDef.Name)
    local newDesc = ReplaceItemIdToItemName(itemDef.Desc)
    desc:SetText(newDesc, 228, 218, 207)
    local actDescStr = ""
    if data.Tag == g_DeveloperConfig.Developer.TagType.Timelimit and data.LimitTimeSaleNum and 0 < data.LimitTimeSaleNum then
      local mapId = G_GetFromMapid()
      local stock = GetInst("DevelopStoreDataManager"):GetStoreSkuItemStock(mapId, data.ItemID)
      actDescStr = string.format("%s#cFFE326%s#n%s", GetS(23191), stock, GetS(23190))
    end
    if data.LimitBuyNum and 0 < data.LimitBuyNum then
      actDescStr = actDescStr .. string.format(" %s#cFFE326%s#n%s", GetS(23189), data.LimitBuyNum, GetS(23190))
    end
    if actDescStr ~= "" then
      actDesc:Show()
      actDesc:SetText(actDescStr, 255, 255, 255)
    end
  end
  rightNum:SetText("\195\1511")
  cost:SetText(data.CostNum)
  if data.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
    currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    currencyIcon:SetTexUV("icon_coin")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    currencyIcon:SetTexUV("icon_bean")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    currencyIcon:SetTexUV("icon10009")
    cost:SetText(data.MiniPoint)
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    currencyIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    currencyIcon:SetTexUV("icon_coin")
    miniPointIcon:Show()
    miniPoint:Show()
    miniPoint:SetText(data.MiniPoint)
  end
  currencyIcon:SetPoint("right", cellname .. "Cost", "left", -4, 2)
  cost:SetPoint("bottomright", cellname, "bottomright", -5, -12)
  if data.Tag > g_DeveloperConfig.Developer.TagType.None then
    tag:Show()
    if data.Tag == g_DeveloperConfig.Developer.TagType.Hot then
      tagName:SetText(GetS(21670))
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_hot")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.New then
      tagName:SetText(GetS(21671))
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_new")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Recommend then
      tagName:SetText(GetS(21629))
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_commend")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Popular then
      tagName:SetText(GetS(21630))
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_rage")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
      data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
      local str = ""
      if 0 > data.PropCurTime then
        data.PropCurTime = 0
        str = GetS(23185)
      else
        str = GetS(23186, data.PropCurTime)
      end
      tagName:SetText(str)
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_time")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Discount then
      if data.LimitStart ~= data.LimitEnd then
        data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
        if 0 < data.PropCurTime then
          local str = GetS(23188, data.PropCurTime)
          discountCost:Show()
          discountLine:Show()
          discountCost:SetText(data.CostNum)
          cost:SetText(data.DiscountCostNum)
          tagName:SetText(str)
          local discountCostWidth = discountCost:GetTextExtentWidth(data.CostNum)
          discountLine:SetWidth(discountCostWidth + 10)
          discountCost:SetPoint("bottomright", cellname, "bottomright", -52, -14)
          discountLine:SetPoint("bottomright", cellname, "bottomright", -45, -22)
          currencyIcon:SetPoint("bottomright", cellname, "bottomright", -discountCostWidth - 58, -10)
        else
          tagName:SetText("")
          tag:Hide()
        end
      else
        tagName:SetText(GetS(23188))
      end
      tag:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      tag:SetTexUV("label_shop_set_sale")
    end
  else
    tag:Hide()
    tagName:SetText("")
  end
end

function setStashStoreInfo(cellname, data)
  local icon = getglobal(cellname .. "Icon")
  local num = getglobal(cellname .. "Num")
  local name = getglobal(cellname .. "Name")
  local desc = getglobal(cellname .. "Desc")
  local chip = getglobal(cellname .. "Chip")
  local redTag = getglobal(cellname .. "RedTag")
  icon:Show()
  num:Show()
  name:Show()
  desc:Show()
  chip:Hide()
  redTag:Hide()
  if not data then
    return
  end
  local id = data.ItemID
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if itemDef == nil then
    name:SetText(GetS(23002))
    desc:SetText(GetS(23002), 101, 116, 118)
    SetItemIcon(icon, 0)
  else
    name:SetText(itemDef.Name)
    if itemDef.Chip == 1 then
      chip:Show()
    end
    local newDesc = ReplaceItemIdToItemName(itemDef.Desc)
    desc:SetText(newDesc, 101, 116, 118)
    SetItemIcon(icon, id)
  end
  num:SetText("\195\151" .. data.ItemNum)
end

local selectTypeIdx = 0

function openPropTypeTips(index)
  local tipsFrame = getglobal("PropTypeTipsFrame")
  if selectTypeIdx == index then
    tipsFrame:Hide()
    return
  end
  local listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
  local cell = listview:cellAtIndex(index - 1)
  if not cell then
    return
  end
  selectTypeIdx = index
  if not tipsFrame:IsShown() then
    tipsFrame:Show()
  end
  getglobal("PropTypeTipsFrameOperate"):SetPoint("topleft", cell:GetName(), "right", 12, -30)
  listview:setDealMsg(false)
  getglobal("DeveloperStoreMapPurchaseFramePropBox"):setDealMsg(false)
end

function PropTypeTipsFrame_OnShow()
  local GroupID = gStoreGroupTypList[selectTypeIdx]
  if not GroupID then
    return
  end
  local reNameBtn = getglobal("PropTypeTipsFrameOperateReNameBtn")
  local deleteBtn = getglobal("PropTypeTipsFrameOperateDeleteBtn")
  local exchangeRangeBtn = getglobal("PropTypeTipsFrameOperateExchangeRangeBtn")
  reNameBtn:Show()
  deleteBtn:Show()
  if #gStoreGroupTypList > 2 then
    exchangeRangeBtn:SetPoint("top", "PropTypeTipsFrameOperateBkg", "top", 0, 120)
    exchangeRangeBtn:Show()
  else
    exchangeRangeBtn:Hide()
  end
end

function PropTypeTipsFrame_OnHide()
  local listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
  listview:setDealMsg(true)
  getglobal("DeveloperStoreMapPurchaseFramePropBox"):setDealMsg(true)
  selectTypeIdx = 0
end

function PropTypeTipsFrameReNameBtn_OnClick()
  OpenPropTypeConfirmFrame({type = 2, Pos = selectTypeIdx})
  getglobal("PropTypeTipsFrame"):Hide()
end

function PropTypeTipsFrameDeleteBtn_OnClick()
  OpenPropTypeConfirmFrame({type = 3, Pos = selectTypeIdx})
  getglobal("PropTypeTipsFrame"):Hide()
end

function PropTypeTipsFrameExchangeRangeBtn_OnClick()
  gSwapTypeInfo = {}
  gSwapTypeInfo.selectIdx = selectTypeIdx
  gSwapTypeInfo.bSwap = true
  getglobal("PropTypeTipsFrame"):Hide()
  buildPropTypeList(1, false, true)
end

function PropTypeTipsFrameBtn_OnClick()
  getglobal("PropTypeTipsFrame"):Hide()
end

function OpenDevGoodsBuyDialog(itemid, customDesc, msg)
  local param = {
    disableOperateUI = true,
    itemId = itemid,
    recommend = customDesc,
    fromid = msg
  }
  threadpool:work(function(param)
    local offsetY = 12
    local durationTime = 0.3
    if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
      GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
    end
    gOpenDeveloperStoreFrom = OPEN_DEVSTORE_FROM.UiTrigger
    if GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap") then
      GetInst("MiniUIManager"):GetCtrl("TopPurchaseInMap"):ResetGoodInfo(param)
    else
      SceneEditorUIInterface:OpenUI("TopPurchaseInMap", "miniui/miniworld/ugc_topPurchaseInMap", "TopPurchaseInMapAutoGen", param)
    end
  end, param)
end

function OpenDevGoodsBuyDetailedDialog(itemid, msg)
  local param = {
    disableOperateUI = true,
    itemId = itemid,
    fromid = msg
  }
  threadpool:work(function(param)
    gSelectPropType = 1
    LoadDeveloperPropList()
    local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
    for key, value in pairs(DeveloperPropList) do
      if value and value.ItemID and param.itemId and param.itemId == value.ItemID then
        getglobal("DeveloperStoreBuyItemFrame"):Show()
        GetInst("DevelopStoreDataManager"):SetUserClickPropNumber(key, param.itemId)
        UpdateDeveloperStoreBuyItemFrame(key)
      end
    end
  end, param)
end

function isGetDeveloperPropList(lastFromOwid)
  if lastFromOwid and lastFromOwid == DeveloperFromOwid then
    local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
    if DeveloperPropList and 0 < #DeveloperPropList then
      return true
    end
  end
  return false
end

function GetDeveloperStorePropByItemID(itemID)
  local DeveloperPropList = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
  for i, v in pairs(DeveloperPropList) do
    if v.ItemID == itemID then
      return i, v
    end
  end
  return 0, nil
end

function GetDeveloperStashPropNumByItemID(itemID)
  for i, v in pairs(DeveloperStashPropList) do
    if v.ItemID == itemID then
      return v.ItemNum, i
    end
  end
  return 0, 0
end

function DeveloperStore_StandReportEvent(cID, oID, event, eventTb)
  local sceneID = ""
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    sceneID = "1003"
  else
    sceneID = "1001"
  end
  eventTb = eventTb or {}
  if not eventTb.cid then
    eventTb.cid = tostring(G_GetFromMapid())
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function DeveloperStoreGetCurDir(owid)
  owid = owid or DeveloperStoreGetCurOwid()
  if not owid then
    return nil
  end
  if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
    return "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/"
  end
  return "data/w" .. tostring(owid) .. "/"
end

function DeveloperStoreGetCurOwid()
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc then
    return wdesc.worldid
  end
end

function DeveloperStoreGetPath(owid)
  local dir = DeveloperStoreGetCurDir(owid)
  if dir then
    return dir .. "storeInfo"
  else
    return nil
  end
end

function DeveloperStoreMapIsUpload(mapid)
  local worldDesc = AccountManager:findWorldDescIncludeFromowid(mapid)
  if worldDesc then
    local worldopen = worldDesc.open
    if worldopen ~= 0 then
      return true
    elseif worldDesc.realowneruin and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  elseif 0 < AccountManager:getMultiPlayer() and not IsRoomOwner() then
    return true
  end
  return false
end

function DeveloperStoreSetting(ouruin, owid)
  local isUpload = DeveloperStoreMapIsUpload(owid)
  if isUpload then
    local worldDesc = AccountManager:findWorldDescIncludeFromowid(owid)
    if worldDesc and worldDesc.realowneruin and worldDesc.realowneruin ~= AccountManager:getUin() then
      return
    end
    local mapId = worldDesc.fromowid
    local authorUin = getFromOwid(worldDesc.fromowid)
    if worldDesc.fromowid == 0 then
      mapId = worldDesc.worldid
      authorUin = AccountManager:getUin()
    end
    threadpool:work(function()
      local code, list = GetInst("DevelopStoreDataManager"):SyncGetMapStoreItemList(ouruin, mapId, false)
      threadpool:wait(1)
      if code == ErrorCode.OK and (not list or #list == 0) then
        local path = DeveloperStoreGetPath(owid)
        if path and gFunc_isFileExist(path) then
          local readtype, data = DeveloperStoreRead(owid)
          if readtype then
            local groupItems = data.Groups
            local skuItems = data.Sku
            if groupItems and 0 < #groupItems then
            else
              groupItems = {}
              local StoreGroupType = {}
              StoreGroupType.GroupID = 1
              StoreGroupType.Pos = 1
              StoreGroupType.GroupName = ItemGroupID2Name[1]
              table.insert(groupItems, StoreGroupType)
            end
            local code = AccountManager:dev_mapstore_set_itemgroup_list(ouruin, mapId, groupItems)
            if code ~= ErrorCode.OK then
              print("hx upload   DeveloperStore  group err")
            end
            if skuItems and 0 < #skuItems then
              threadpool:wait(1)
              local code = GetInst("DevelopStoreDataManager"):SyncSetMapStoreItemList(ouruin, mapId, skuItems)
              if code ~= ErrorCode.OK then
                print("hx upload   DeveloperStore  skuItems err")
              end
            end
            GetInst("NewDeveloperStoreInterface"):ReadUpload(owid, mapId)
          end
        end
      end
    end)
  end
end

function DeveloperStoreGetItemlist(authorUin, mapId)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  local code = -1
  local list = {}
  if isUpload then
    code, list = GetInst("DevelopStoreDataManager"):SyncGetMapStoreItemList(authorUin, mapId, false)
    if code == ErrorCode.OK then
      print("hx skudata ", list)
      return list
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path and gFunc_isFileExist(path) then
      local readtype, data = DeveloperStoreRead(mapId)
      if readtype then
        list = data.Sku
        if list then
          return list
        end
      end
    end
  end
  return nil
end

function DeveloperStoreGetItemgrouplist(authorUin, mapId)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    local code, grouplist = AccountManager:dev_mapstore_get_itemgroup_list(authorUin, mapId, false)
    if code == ErrorCode.OK and type(grouplist) == "table" then
      local needaddNum = false
      if #grouplist == 0 then
        local skulist
        local code, skulist = GetInst("DevelopStoreDataManager"):SyncGetMapStoreItemList(authorUin, mapId, false)
        if code == ErrorCode.OK and 0 < #skulist then
          needaddNum = true
        end
      end
      return true, grouplist, needaddNum
    end
  else
    local list = {}
    local path = DeveloperStoreGetPath(mapId)
    if path and gFunc_isFileExist(path) then
      local readtype, data = DeveloperStoreRead(mapId)
      if readtype then
        list = data.Groups
        if list then
          return true, list, false
        end
      end
    end
  end
  return false, nil, false
end

function DeveloperStoreSetItemlistAndGroup(authorUin, mapId, skudata, groupdata)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    if groupdata and 0 < #groupdata then
      local code = AccountManager:dev_mapstore_set_itemgroup_list(authorUin, mapId, groupdata)
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreSetItemlist groupdata err")
      end
    end
    if skudata and 0 < #skudata then
      local code = GetInst("DevelopStoreDataManager"):SyncSetMapStoreItemList(authorUin, mapId, skudata)
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreSetItemlist  skuItems err")
      end
    end
  elseif skudata and 0 < #skudata and groupdata and 0 < #groupdata then
    local ldata = {}
    ldata.Sku = skudata
    ldata.Groups = groupdata
    DeveloperStoreSave(ldata, mapId)
  end
end

function DeveloperStoreSetItemlist(authorUin, mapId, skudata)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    if skudata and 0 < #skudata then
      local code = GetInst("DevelopStoreDataManager"):SyncSetMapStoreItemList(authorUin, mapId, skudata)
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreSetItemlist  skuItems err")
      else
        return true
      end
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path then
      if gFunc_isFileExist(path) then
        local readtype, data = DeveloperStoreRead(mapId)
        if readtype then
          data.Sku = skudata
          DeveloperStoreSave(data, mapId)
          return true
        end
      end
      local ldata = {}
      ldata.Sku = skudata
      DeveloperStoreSave(ldata, mapId)
      return true
    end
  end
  return false
end

function DeveloperStoreSetGroups(authorUin, mapId, groupdata)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    if groupdata and 0 < #groupdata then
      local code = AccountManager:dev_mapstore_set_itemgroup_list(authorUin, mapId, {groupdata})
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreSetItemlist  skuItems err")
      else
        return true
      end
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path then
      if gFunc_isFileExist(path) then
        local readtype, data = DeveloperStoreRead(mapId)
        if readtype then
          data.Groups = groupdata
          return DeveloperStoreSave(data, mapId)
        end
      end
      local ldata = {}
      ldata.Groups = groupdata
      return DeveloperStoreSave(ldata, mapId)
    end
  end
  return false
end

function DeveloperStoreGroupsRame(authorUin, mapId, groupdata)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    if groupdata then
      local code = AccountManager:dev_mapstore_set_itemgroup_list(authorUin, mapId, {groupdata})
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreSetItemlist  skuItems err")
      else
        return true
      end
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path and gFunc_isFileExist(path) then
      local readtype, data = DeveloperStoreRead(mapId)
      if readtype then
        local groups = data.Groups
        if groups then
          for k, v in pairs(groups) do
            if v.GroupID == groupdata.GroupID then
              v.GroupName = groupdata.GroupName
            end
          end
          data.Groups = groups
          return DeveloperStoreSave(data, mapId)
        end
      end
    end
  end
  return false
end

function DeveloperStoreAdditemgroup(authorUin, mapId, StoreGroupType)
  if #DeleteGruopTemp ~= 0 then
    cancelLockStateOfMoveItem()
    for k, v in pairs(DeleteGruopTemp) do
      DeveloperStoreRmitemgroup(AccountManager:getUin(), mapId, v, true)
    end
    DeleteGruopTemp = {}
  end
  local DeleteDeveloperPropListTemp = GetInst("DevelopStoreDataManager"):GetDeleteDeveloperPropListTemp()
  if #DeleteDeveloperPropListTemp ~= 0 then
    DeveloperStoreRmitemlist(AccountManager:getUin(), mapId, DeleteDeveloperPropListTemp)
    GetInst("DevelopStoreDataManager"):SetDeleteDeveloperPropListTemp({})
  end
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    local code = AccountManager:dev_mapstore_add_itemgroup(authorUin, mapId, StoreGroupType)
    if code ~= ErrorCode.OK then
      print("hx DeveloperStoreAdditemgroup  group err")
    else
      return true
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path and gFunc_isFileExist(path) then
      local readtype, data = DeveloperStoreRead(mapId)
      if readtype then
        local groups = data.Groups
        if groups then
          table.insert(groups, StoreGroupType)
          data.Groups = groups
          return DeveloperStoreSave(data, mapId)
        end
      end
    end
  end
  return false
end

function DeveloperStoreswapGroups(authorUin, mapId, groupdata)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    if groupdata and 0 < #groupdata then
      local code = AccountManager:dev_mapstore_set_itemgroup_list(authorUin, mapId, groupdata)
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreswapGroups  skuItems err")
      else
        return true
      end
    end
  else
    local path = DeveloperStoreGetPath(mapId)
    if path and gFunc_isFileExist(path) then
      local readtype, data = DeveloperStoreRead(mapId)
      if readtype then
        local groups = data.Groups
        if groups then
          print("hx groups", groups)
          local pos1, pos2 = groupdata[1].Pos, groupdata[2].Pos
          if groups[pos1] and groups[pos2] then
            groups[pos1], groups[pos2] = groups[pos2], groups[pos1]
            groups[pos1].Pos = pos1
            groups[pos2].Pos = pos2
            print("hx groups2", groups)
            data.Groups = groups
            return DeveloperStoreSave(data, mapId)
          end
        end
      end
    end
  end
  return false
end

function DeveloperStoreRmitemgroup(authorUin, mapId, GroupID, IsRm)
  if IsRm then
    local isUpload = DeveloperStoreMapIsUpload(mapId)
    if isUpload then
      local code = AccountManager:dev_mapstore_rm_itemgroup(authorUin, mapId, GroupID)
      if code ~= ErrorCode.OK then
        print("hx DeveloperStoreRmitemgroup  group err")
      else
        return true
      end
    else
      local path = DeveloperStoreGetPath(mapId)
      if path and gFunc_isFileExist(path) then
        local readtype, data = DeveloperStoreRead(mapId)
        if readtype then
          local groups = data.Groups
          if groups then
            for k, v in pairs(groups) do
              if v.GroupID == GroupID then
                table.remove(groups, k)
                break
              end
            end
            data.Groups = groups
            return DeveloperStoreSave(data, mapId)
          end
        end
      end
    end
    return false
  else
    table.insert(DeleteGruopTemp, GroupID)
    return true
  end
end

function DeveloperStoreRmitemlist(authorUin, mapId, deleteItems)
  local isUpload = DeveloperStoreMapIsUpload(mapId)
  if isUpload then
    local code = AccountManager:dev_mapstore_rm_iteminfo_list(authorUin, tostring(mapId), deleteItems)
    if code ~= ErrorCode.OK then
      print("hx DeveloperStoreRmitemlist  itemlis err")
    else
      return true
    end
  else
    local readtype, data = DeveloperStoreRead(mapId)
    if readtype then
      local skus = data.Sku
      if skus then
        local indes = {}
        for k, v in ipairs(deleteItems) do
          for i, val in ipairs(skus) do
            if val.ItemID == v then
              table.insert(indes, i)
            end
          end
        end
        table.sort(indes, sortNumber)
        for i = 1, #indes do
          table.remove(skus, indes[i])
        end
        data.Sku = skus
        DeveloperStoreSave(data, mapId)
        return true
      end
    end
  end
  return false
end

function DeveloperStoreIsExit()
  local wid = DeveloperStoreGetCurOwid()
  local path = DeveloperStoreGetPath(wid)
  if path then
    return gFunc_isFileExist(path)
  else
    return false
  end
end

function DeveloperStoreGetPack()
  local mp = gPackages.MessagePack
  if mp then
    mp.set_number("float")
    mp.set_array("without_hole")
    if mp.setPackerDecimal then
      mp.setPackerDecimal(mp)
      return mp
    end
  end
  return nil
end

function DeveloperStoreSave(tabledata, wid)
  local filepath = DeveloperStoreGetPath(wid)
  if filepath == nil or tabledata == nil then
    return false
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, tabledata)
  if ok and jsonstr then
    local mp = DeveloperStoreGetPack()
    if mp then
      jsonstr = jsonstr and mp.pack(jsonstr)
      if xxtea then
        local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
        gFunc_deleteStdioFile(filepath)
        return gFunc_writeTxtFile(filepath, b64string)
      end
    end
  end
  return false
end

function DeveloperStoreRead(wid)
  local filepath = DeveloperStoreGetPath(wid)
  if filepath then
    local b64string = gFunc_readTxtFile(filepath)
    if xxtea and b64string ~= "" then
      local Str = xxtea.decrypt(b64string, string.len(b64string), "b64")
      local mp = DeveloperStoreGetPack()
      local jsonStr = Str
      if mp then
        jsonStr = mp.unpack(Str)
      end
      local ret, data = pcall(JSON.decode, JSON, jsonStr)
      return ret, data
    end
  end
  return false, nil
end

function IsDeveloperStoreAdCanShow(position_id, extraInfo, bIgnoreAdLoad)
  if IsAdUseNewLogic(position_id) then
    local ad_info = GetInst("AdService"):GetAdInfoByPosId(position_id)
    if ad_info then
      return ad_data_new.canShow(position_id, ad_info, extraInfo, bIgnoreAdLoad)
    else
      GetInst("AdService"):GetAdInfo(position_id)
      return false
    end
  else
    return t_ad_data.canShow(position_id, extraInfo, bIgnoreAdLoad)
  end
end

_G.G_DeveloperStoreSkinBtnShowCache = {}

function DeveloperStoreBtnSkinProductCfgCheckReqTk()
  return RoomInteractiveData.initTk == G_DeveloperStoreSkinBtnShowCache.lastReqTk and G_DeveloperStoreSkinBtnShowCache.lastReqTk ~= nil
end

function DeveloperStoreBtnReqSkinProductCfg(callBack)
  callBack = callBack or function()
  end
  local tk = RoomInteractiveData.initTk
  GetInst("NewDeveloperStoreSkinDataHelper"):ReqGetSkinProductCfg(function(data, argMapid, argAuthorUin)
    _G.G_DeveloperStoreSkinBtnShowCache.lastReqTk = tk
    local skinNum = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
    local cacheKey = string.format("%s_%s", tostring(argMapid), tostring(argAuthorUin))
    G_DeveloperStoreSkinBtnShowCache[cacheKey] = {}
    G_DeveloperStoreSkinBtnShowCache[cacheKey].num = skinNum
    if 0 < skinNum then
      G_DeveloperStoreSkinBtnShowCache[cacheKey].outTime = os.time() + 3600
    else
      G_DeveloperStoreSkinBtnShowCache[cacheKey].outTime = os.time() + 600
    end
    callBack(data, argMapid, argAuthorUin)
  end)
end

function DeveloperStoreBtnShowCheckCache()
  local used = false
  local bShow = false
  local cacheKey = string.format("%s_%s", tostring(mapId), tostring(authorUin))
  if G_DeveloperStoreSkinBtnShowCache[cacheKey] and G_DeveloperStoreSkinBtnShowCache[cacheKey].outTime < os.time() then
    MiniLog("G_DeveloperStoreSkinBtnShowCache matched num " .. G_DeveloperStoreSkinBtnShowCache[cacheKey].num)
    if G_DeveloperStoreSkinBtnShowCache[cacheKey].num > 0 then
      getglobal("GongNengFrameDeveloperStoreBtn"):Show()
      WolrdGameTopBtnLayout()
      bShow = true
    end
    used = true
  end
  return used, bShow
end

function DealDeveloperStoreBtn()
  if not CurWorld then
    return
  end
  local ishost = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local mapId = 0
  local authorUin = 0
  if ishost then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local bShow = false
  
  local function checkSkinProduct()
    if bShow then
      return
    end
    local used, visible = DeveloperStoreBtnShowCheckCache()
    if used then
      if visible then
        bShow = true
      end
      return
    end
    print("\232\175\183\230\177\130\229\188\128\229\143\145\232\128\133\229\149\134\229\159\142\231\154\174\232\130\164\229\149\134\229\147\129\233\133\141\231\189\174")
    DeveloperStoreBtnReqSkinProductCfg(function(_, argMapid, argAuthorUin)
      local skinNum = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
      if argMapid == mapId and argAuthorUin == authorUin then
        MiniLog("\231\154\174\232\130\164\233\129\147\229\133\183\230\149\176\233\135\143\239\188\154", skinNum)
        if bShow then
          return
        end
        if 0 < skinNum then
          bShow = true
          getglobal("GongNengFrameDeveloperStoreBtn"):Show()
          WolrdGameTopBtnLayout()
        end
      end
    end)
  end
  
  local skus = DeveloperStoreGetItemlist(authorUin, mapId)
  if skus and 0 < #skus then
    bShow = true
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SHOP) then
      getglobal("GongNengFrameDeveloperStoreBtn"):Show()
    end
    WolrdGameTopBtnLayout()
  else
    local isUGCEditing = UGCModeMgr and UGCModeMgr:IsEditing()
    if AccountManager:getMultiPlayer() == 0 and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getUin() == authorUin then
      bShow = true
      if not isUGCEditing then
        getglobal("GongNengFrameDeveloperStoreBtn"):Show()
      end
    else
      getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
      GetInst("NewDeveloperStoreInterface"):InitInfo(function()
        if bShow then
          return
        end
        if GetInst("NewDeveloperStoreInterface"):VipInfoIsNull() and GetInst("NewDeveloperStoreInterface"):AdAndWelfareIsNull() then
          getglobal("GongNengFrameDeveloperStoreBtn"):Hide()
        else
          if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.SHOP) then
            getglobal("GongNengFrameDeveloperStoreBtn"):Show()
          end
          WolrdGameTopBtnLayout()
          bShow = true
        end
        checkSkinProduct()
      end)
    end
  end
  checkSkinProduct()
end

function DeveloperStoreMapPurchaseFramePropTypeFrameBuy_OnClick()
  DeveloperStoreSetBtnChecked(true, false, false, false)
  local listview
  standReportEvent("6001", "PROP", "Buy", "click", {
    cid = G_GetFromMapid()
  })
  if IsDeveloperStoreModeEdit() then
    DeveloperStorePropTypeTemplateBtn_OnClick()
    listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
    gSelectPropType = 1
    for index = 0, #gStoreGroupTypList - 1 do
      local cell = listview:cellAtIndex(index)
      if cell and cell:GetClientUserData(0) == 1 then
        managePropTypeTab(cell:GetName() .. "Btn", 1)
      end
    end
  else
    getglobal("DeveloperStoreSkuFramePropTypeList"):Show()
    getglobal("DeveloperStoreSkuFrameStashBtnChecked"):Hide()
    listview = getglobal("DeveloperStoreSkuFramePropTypeList")
    local cell_name = ""
    for index = 0, #gStoreGroupTypList - 1 do
      local cell = listview:cellAtIndex(index)
      if cell and cell:GetClientUserData(0) == 1 then
        cell_name = cell:GetName()
      end
    end
    DeveloperStorePropTypeBtnTemplate_OnClick(1, cell_name)
  end
  standReportEvent("6001", "PROP_STORE", "-", "view", {
    cid = G_GetFromMapid(),
    standby1 = gOpenDeveloperStoreFrom
  })
  SetDeveloperStoreSkinSortBtnVisible(false)
  getglobal("DeveloperStoreSkuFrameDescTips"):SetText(GetS(21827))
end

function DeveloperStoreMapPurchaseFramePropTypeFrameSkin_OnClick()
  local mapId = GetMapIdAndUin()
  standReportEvent(sceneID, "PROP_AVATAT", "Avatar", "click", {
    cid = mapId or 0
  })
  if CurTabIdx == STORE_TAB_TYPE.SKIN then
    return
  end
  if IsDeveloperStoreModeEdit() then
    gDeveloperStoreType = DEV_STORE_TYPE.EDIT
  else
    gDeveloperStoreType = DEV_STORE_TYPE.PLAY
  end
  DeveloperStoreSetBtnChecked(false, false, false, false, true)
  OtherButtonsChange()
  GetInst("NewDeveloperStoreInterface"):OPenFrom(3)
  getglobal("DeveloperStoreSkuFrameDescTips"):Show()
  getglobal("DeveloperStoreSkuFrameDescTips"):SetText(GetS(23227))
  local standby1 = gOpenDeveloperStoreFrom
  local sceneID = IsDeveloperStoreModeEdit() and "6002" or "6001"
  standReportEvent(sceneID, "PROP_AVATAT", "-", "view", {
    cid = mapId or 0,
    standby1 = standby1
  })
  standReportEvent("6001", "PROP", "Avatar", "click", {
    cid = G_GetFromMapid()
  })
end

function DeveloperStoreMapPurchaseFramePropTypeFrameExchange_OnClick()
  standReportEvent("6001", "PROP", "AD", "click", {
    cid = G_GetFromMapid()
  })
  
  function getCtrl()
    local page = GetInst("NewDeveloperStoreInterface").pageInfo[2]
    if page and page.code then
      return page.code.ctrl
    end
    return nil
  end
  
  local ctrl = getCtrl()
  if GetInst("NewDeveloperStoreInterface"):IndexFromIsShow(2) and ctrl and ctrl:GetSelctTab() == 1 then
    return
  end
  DeveloperStoreSetBtnChecked(false, true, false, false)
  OtherButtonsChange()
  GetInst("NewDeveloperStoreInterface"):OPenFrom(2)
  ctrl = getCtrl()
  if ctrl then
    ctrl:SetSelctTab(1)
  end
  standReportEvent("6002", "PROP_ADAWARD", "AdWard", "click", {
    cid = G_GetFromMapid()
  })
  SetDeveloperStoreSkinSortBtnVisible(false)
end

function DeveloperStoreMapPurchaseFramePropTypeFrameVip_OnClick()
  if GetInst("NewDeveloperStoreInterface"):IndexFromIsShow(1) then
    return
  end
  DeveloperStoreSetBtnChecked(false, false, false, true)
  OtherButtonsChange()
  GetInst("NewDeveloperStoreInterface"):OPenFrom(1)
  SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 0))
  SetDeveloperStoreSkinSortBtnVisible(false)
  standReportEvent("6001", "PROP", "Warehouse", "click", {
    cid = G_GetFromMapid()
  })
end

function OtherButtonsChange()
  local listview
  if IsDeveloperStoreModeEdit() then
    getglobal("DeveloperStoreMapPurchaseFramePropBox"):Hide()
    listview = getglobal("DeveloperStoreMapPurchaseFramePropTypeList")
    local cell = listview:cellAtIndex(gSelectPropType - 1)
    if cell then
      managePropTypeTab(cell:GetName() .. "Btn", 0)
    end
  else
    getglobal("DeveloperStoreSkuFrameList"):Hide()
    listview = getglobal("DeveloperStoreSkuFramePropTypeList")
    local checked = getglobal("DeveloperStoreSkuFrameStashBtnChecked")
    local desc = getglobal("DeveloperStoreSkuFrameDescTips")
    local desc1 = getglobal("DeveloperStoreSkuFrameDescTips1")
    local desc2 = getglobal("DeveloperStoreSkuFrameDescTips2")
    local namelab = getglobal("DeveloperStoreSkuFrameStashBtnName")
    checked:Hide()
    desc:Hide()
    desc1:Hide()
    desc2:Hide()
    namelab:SetTextColor(55, 52, 51)
    local cell = listview:cellAtIndex(gSelectPropType - 1)
    if cell then
      managePropTypeTab(cell:GetName(), 0)
    end
  end
end

function ButtonTabChange(cellname, idex)
  local normal = getglobal(cellname .. "Normal")
  local check = getglobal(cellname .. "Check")
  if idex == 1 then
    normal:Hide()
    check:Show()
  else
    normal:Show()
    check:Hide()
  end
end

function Other_OnClick()
  if GetInst("NewDeveloperStoreInterface"):FromIsShow() then
    gSelectPropType = -1
    DeveloperStoreSetBtnChecked(true)
    GetInst("NewDeveloperStoreInterface"):HideCurrentFrom()
    SandboxLua.eventDispatcher:Emit(nil, "DEV_NUMRESH", MNSandbox.SandboxContext():SetData_Number("fromtype", 0))
  end
end

function DeveloperStoreSetBtnChecked(buy, exchange, welfare, vip, skin)
  if IsDeveloperStoreModeEdit() then
    if buy then
      GetInst("DevelopStoreDataManager"):SetCurShopType(GetInst("DevelopStoreDataManager"):GetShopTypeTbl().buy)
      standReportEvent("6002", "PROP_WARES", "WARES", "click", {
        cid = G_GetFromMapid()
      })
    elseif exchange then
      GetInst("DevelopStoreDataManager"):SetCurShopType(GetInst("DevelopStoreDataManager"):GetShopTypeTbl().exchange)
    elseif welfare then
      GetInst("DevelopStoreDataManager"):SetCurShopType(GetInst("DevelopStoreDataManager"):GetShopTypeTbl().welfare)
    elseif vip then
      GetInst("DevelopStoreDataManager"):SetCurShopType(GetInst("DevelopStoreDataManager"):GetShopTypeTbl().vip)
    end
    getglobal("DeveloperStoreMapPurchaseFramePropBox"):Show()
    ButtonTabChange("DeveloperStoreMapPurchaseFramePropTypeFrameBuy", buy and 1 or 0)
    ButtonTabChange("DeveloperStoreMapPurchaseFramePropTypeFrameSkin", skin and 1 or 0)
    ButtonTabChange("DeveloperStoreMapPurchaseFramePropTypeFrameExchange", exchange and 1 or 0)
    ButtonTabChange("DeveloperStoreMapPurchaseFramePropTypeFrameWelfare", welfare and 1 or 0)
    ButtonTabChange("DeveloperStoreMapPurchaseFramePropTypeFrameVip", vip and 1 or 0)
  else
    getglobal("DeveloperStoreSkuFrameList"):Show()
    ButtonTabChange("DeveloperStoreSkuFramePropTypeFrameBuy", buy and 1 or 0)
    ButtonTabChange("DeveloperStoreSkuFramePropTypeFrameSkin", skin and 1 or 0)
    ButtonTabChange("DeveloperStoreSkuFramePropTypeFrameExchange", exchange and 1 or 0)
    ButtonTabChange("DeveloperStoreSkuFramePropTypeFrameWelfare", welfare and 1 or 0)
    ButtonTabChange("DeveloperStoreSkuFramePropTypeFrameVip", vip and 1 or 0)
  end
  if buy then
    CurTabIdx = STORE_TAB_TYPE.ITEM
  elseif exchange then
    CurTabIdx = STORE_TAB_TYPE.EXCHANGE
  elseif welfare then
    CurTabIdx = STORE_TAB_TYPE.WELFARE
  elseif vip then
    CurTabIdx = STORE_TAB_TYPE.VIP
  elseif skin then
    CurTabIdx = STORE_TAB_TYPE.SKIN
  else
    CurTabIdx = STORE_TAB_TYPE.NONE
  end
  DeveloperStoreSetStashTabVisible(false)
end

function DeveloperStoreMapPurchaseFramePropTypeFrameWelfare_OnClick()
  standReportEvent("6001", "PROP", "Freeaward", "click", {
    cid = G_GetFromMapid()
  })
  
  function getCtrl()
    local page = GetInst("NewDeveloperStoreInterface").pageInfo[2]
    if page and page.code then
      return page.code.ctrl
    end
    return nil
  end
  
  local ctrl = getCtrl()
  if GetInst("NewDeveloperStoreInterface"):IndexFromIsShow(2) and ctrl and ctrl:GetSelctTab() == 2 then
    return
  end
  DeveloperStoreSetBtnChecked(false, false, true, false)
  OtherButtonsChange()
  GetInst("NewDeveloperStoreInterface"):OPenFrom(2)
  ctrl = getCtrl()
  if ctrl then
    ctrl:SetSelctTab(2)
  end
end

function DeveloperStoreDealButtonShow()
  GetInst("NewDeveloperStoreInterface"):GetShowType(gDeveloperStoreType)
  local framname = ""
  local isEdit = IsDeveloperStoreModeEdit()
  local iswhite = GetInst("NewDeveloperStoreInterface"):GetOpenType()
  local isShowSkinbutton = GetInst("NewDeveloperStoreSkinDataHelper"):CheckSkinSwitchOpen(isEdit)
  local isShowExchangebutton = GetInst("NewDeveloperStoreInterface"):CheckExchange(isEdit)
  local isShowWelfarebutton = GetInst("NewDeveloperStoreInterface"):CheckWelfare(isEdit)
  local isShowVipbutton = GetInst("NewDeveloperStoreInterface"):CheckVip(isEdit)
  if isEdit then
    framname = "DeveloperStoreMapPurchaseFramePropTypeFrame"
    if iswhite then
      isShowExchangebutton = true
      isShowWelfarebutton = true
      isShowVipbutton = true
    end
  else
    framname = "DeveloperStoreSkuFramePropTypeFrame"
  end
  local anchorNodeName = framname .. "Buy"
  local buybtn = getglobal(anchorNodeName)
  buybtn:Show()
  local skinbutton = getglobal(framname .. "Skin")
  local exchangebutton = getglobal(framname .. "Exchange")
  local welfarebutton = getglobal(framname .. "Welfare")
  local vipbutton = getglobal(framname .. "Vip")
  skinbutton:Hide()
  exchangebutton:Hide()
  welfarebutton:Hide()
  vipbutton:Hide()
  if isShowSkinbutton then
    skinbutton:Show()
    skinbutton:SetPoint("top", anchorNodeName, "top", 0, 72)
    anchorNodeName = framname .. "Skin"
  end
  if isShowExchangebutton then
    exchangebutton:Show()
    exchangebutton:SetPoint("top", anchorNodeName, "top", 0, 72)
    anchorNodeName = framname .. "Exchange"
  end
  if isShowWelfarebutton then
    welfarebutton:Show()
    welfarebutton:SetPoint("top", anchorNodeName, "top", 0, 72)
    anchorNodeName = framname .. "Welfare"
  end
  if isShowVipbutton then
    vipbutton:Show()
    vipbutton:SetPoint("top", anchorNodeName, "top", 0, 72)
  end
  if not isEdit and GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMapByScreen() then
    exchangebutton:Hide()
    welfarebutton:Hide()
    vipbutton:Hide()
  end
  local tab = GetInst("DevelopStoreDataManager"):GetHidePropType()
  if tab and next(tab) then
    local ix = 0
    for k, v in pairs(tab) do
      local btn = getglobal(framname .. k)
      if btn and btn:IsShown() then
        if v then
          btn:SetPoint("top", framname .. "Buy", "top", 0, 72 * ix)
          if ix == 0 then
            ButtonTabChange(framname .. k, 1)
          end
          ix = ix + 1
        else
          btn:Hide()
        end
      end
    end
  end
end

function DeveloperStoreGetSkuNum()
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  local skus = StoreSkuList
  if skus then
    return #skus
  else
    return 0
  end
end

function DeveloperStoreDealSubmintButton()
  local SaveDeveloperItem = getglobal("DeveloperStoreMapPurchaseFrameSaveDeveloperItem")
  local skusnum = DeveloperStoreGetSkuNum()
  local adnum = GetInst("NewDeveloperStoreInterface"):GetAdNum()
  local welfarenum = GetInst("NewDeveloperStoreInterface"):GetWelfareNum()
  local vipnum = GetInst("NewDeveloperStoreInterface"):GetVipNum()
  local skinnum = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinProductNum()
  if 0 < skusnum or 0 < adnum or 0 < welfarenum or 0 < vipnum or 0 < skinnum then
    SaveDeveloperItem:Show()
  else
    SaveDeveloperItem:Hide()
  end
end

function DeveloperStoreDealSubmintButtonShow()
  local SaveDeveloperItem = getglobal("DeveloperStoreMapPurchaseFrameSaveDeveloperItem")
  SaveDeveloperItem:Show()
end

function DeveloperStoreMiniPointBtn_OnClick()
  if not GetClientInfo():isPC() then
    ShopJumpTabView(11)
  else
    ShowGameTipsWithoutFilter(GetS(23168))
  end
end

function ReportStoreCardPpopDetails(isClick, slot)
  if IsDeveloperStoreModePlay() then
    local list = GetInst("DevelopStoreDataManager"):GetDeveloperPropList()
    local idStr = ""
    for i, v in ipairs(list) do
      local id = v.ItemID
      local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
      if def and def.Name then
        local connectStr = ""
        if i ~= #list then
          connectStr = ","
        end
        idStr = string.format("%s%d_%s%s", idStr, id, def.Name, connectStr)
      end
    end
    local GroupID = gStoreGroupTypList[gSelectPropType]
    if not GroupID then
      return
    end
    local standby1 = idStr
    local standby2 = GroupID .. "_" .. getGroupTypeName(GroupID)
    if isClick then
      standReportEvent("6001", "PROP_DETAILS", "StoreCard", "click", {
        cid = G_GetFromMapid(),
        slot = slot,
        standby1 = standby1,
        standby2 = standby2
      })
    else
      standReportEvent("6001", "PROP_DETAILS", "StoreCard", "view", {
        cid = G_GetFromMapid(),
        standby1 = standby1,
        standby2 = standby2
      })
    end
  end
end

function DeveloperStoreCostTipsOnClick(frametype)
  if frametype == 1 then
    local content = getglobal("DeveloperStoreBuyItemFrameContentFrame")
    if content:IsShown() then
      content:Hide()
    else
      content:Show()
    end
  else
    local content = getglobal("DeveloperStoreSkuFrameContentFrame")
    if content:IsShown() then
      content:Hide()
    else
      content:Show()
    end
    standReportEvent("6001", "PROP_DETAILS", "Explain", "click", {
      cid = G_GetFromMapid()
    })
  end
end

function DeveloperStoreBtn_OnShow()
  local wdesc = AccountManager:getCurWorldDesc()
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getMultiPlayer() == 0 and wdesc and wdesc.realowneruin == AccountManager:getUin() and wdesc.worldtype ~= 9 then
    return
  end
  if not GetInst("NewDeveloperStoreInterface"):IsFristReqDeveloperStoreRedPoint() then
    GetInst("NewDeveloperStoreInterface"):SetFristReqDeveloperStoreRedPoint(true)
    getglobal("GongNengFrameDeveloperStoreBtnRedTag"):Hide()
    getglobal("DeveloperStoreSkuFramePropTypeFrameWelfareRedTag"):Hide()
    local mapId = GetMapIdAndUin()
    local isUpload = DeveloperStoreMapIsUpload(mapId)
    if isUpload then
      ReqMapLikeStateByOwid(mapId)
    end
  end
end

function IsOpenSavePlayerData()
  if not WorldMgr then
    return false
  end
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    local state1 = gameRule:getPlayerAttrState(1)
    local state2 = gameRule:getPlayerAttrState(2)
    local state3 = gameRule:getPlayerAttrState(4)
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(GMRULE_PLAYERATTR_SAVE, curOpId, val)
    if val == 1 and state1 and state2 and state3 then
      return true
    end
  end
  return false
end

function IsDeveloperStoreModeEdit()
  return gDeveloperStoreType == DEV_STORE_TYPE.EDIT
end

function IsDeveloperStoreModePlay()
  return gDeveloperStoreType == DEV_STORE_TYPE.PLAY
end

function IsDeveloperStoreModeStash()
  return gDeveloperStoreType == DEV_STORE_TYPE.STASH
end

function DeveloperStoreStashTabTotal_OnClick()
  DeveloperStoreSetStashTabItemSelected()
  GetInst("NewDeveloperStoreInterface"):CloseCurrentFrom(3)
end

function DeveloperStoreStashTabSkin_OnClick(bIgnoreReport)
  DeveloperStoreSetStashTabVisible(false)
  GetInst("NewDeveloperStoreInterface"):OPenFrom(3)
  if not bIgnoreReport then
    standReportEvent("6001", "PROP_WAREHOUSE", "AvatarTag", "click", {
      cid = GetMapIdAndUin() or 0
    })
  end
  standReportEvent("6001", "PROP_WAREHOUSE", "AvatarTag", "view", {
    cid = GetMapIdAndUin() or 0
  })
end

function DeveloperStoreSetStashTabVisible(bView)
  if bView then
    getglobal("DeveloperStoreSkuFrameStashTabFrame"):Show()
  else
    getglobal("DeveloperStoreSkuFrameStashTabFrame"):Hide()
  end
end

function DeveloperStoreSetStashTabItemSelected()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabTotalNormal"):Hide()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabTotalCheck"):Show()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabSkinNormal"):Show()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabSkinCheck"):Hide()
end

function DeveloperStoreSetStashTabSkinSelected()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabSkinNormal"):Hide()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabSkinCheck"):Show()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabTotalNormal"):Show()
  getglobal("DeveloperStoreSkuFrameStashTabFrameTabTotalCheck"):Hide()
end

function DeveloperStoreSkinSortBtn_OnClick()
  standReportEvent("6002", "PROP_AVATAT", "SortButton", "click", {
    cid = GetMapIdAndUin() or 0,
    slot = idx,
    standby1 = itemData and itemData.product_id
  })
  g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_SKIN_SORT_LIST)
end

function SetDeveloperStoreSkinSortBtnVisible(bView)
  if bView then
    getglobal("DeveloperStoreMapPurchaseFrameSortDeveloperSkinItem"):Show()
  else
    getglobal("DeveloperStoreMapPurchaseFrameSortDeveloperSkinItem"):Hide()
  end
end

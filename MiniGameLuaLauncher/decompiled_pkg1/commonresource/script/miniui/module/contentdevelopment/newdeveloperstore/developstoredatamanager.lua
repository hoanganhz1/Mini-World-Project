local DevelopStoreDataManager = Class("DevelopStoreDataManager")
local instance

function DevelopStoreDataManager:GetInst()
  if instance == nil then
    instance = ClassList.DevelopStoreDataManager.instance()
  end
  return instance
end

function DevelopStoreDataManager:Init()
  self.UserLevel = 0
  self.StoreGroupTypeMap = {}
  self.GroupTypeMaxNum = 16
  self.UserClickPropNumber = 0
  self.DeveloperPropList = {}
  self.StoreSkuList = {}
  self.IsSelectAddPropBtn = false
  self.DeleteDeveloperPropListTemp = {}
  self.DeveloperPropAttr = {
    Name = "",
    Desc = "",
    ItemID = 12831,
    ItemGroup = 1,
    CostType = g_DeveloperConfig.Developer.CurrencyType.Money,
    CostNum = 999,
    Tag = g_DeveloperConfig.Developer.TagType.None,
    ADExchange = 0,
    LimitEnd = 9999,
    LimitStart = 0,
    PropCurTime = 9999,
    LimitTimeSaleNum = 0,
    DiscountCostNum = 999,
    RealPos = 1,
    LimitBuyNum = 0,
    Visible = 0,
    Updown = 1
  }
  self.curShopType = self:GetShopTypeTbl().buy
  self.developerstore_redpoint_data = nil
  self.StoreSkuExtInfoList = {}
end

function DevelopStoreDataManager:GetDeveloperCfg()
  local code, info, cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
    if code == ErrorCode.OK then
      if info and type(info) == "table" and info.Level ~= nil then
        GetInst("DevelopStoreDataManager"):SetUserLevel(info.Level)
      end
    else
      print("DevelopStoreDataManager:GetDeveloperCfg() dev_developer_info error", code, debug.traceback())
      cfg = {LimitMapStoreItem = 0}
    end
  end
  return code, cfg
end

function DevelopStoreDataManager:SyncGetMapStoreItemList(authorUin, mapId, force)
  if not authorUin or not mapId then
    return ErrorCode.NONE, {}
  end
  local code, list = AccountManager:dev_mapstore_get_itemlist(authorUin, mapId, force)
  return code, list
end

function DevelopStoreDataManager:SyncSetMapStoreItemList(authorUin, mapId, storeItemData)
  if not authorUin or not mapId then
    return ErrorCode.NONE, {}
  end
  local code = AccountManager:dev_mapstore_set_iteminfo_list(authorUin, mapId, storeItemData)
  return code
end

function DevelopStoreDataManager:SetUserLevel(level)
  self.UserLevel = level
end

function DevelopStoreDataManager:GetUserLevel()
  return self.UserLevel
end

function DevelopStoreDataManager:SetIsSelectAddPropBtn(IsSelectAddPropBtn)
  self.IsSelectAddPropBtn = IsSelectAddPropBtn
end

function DevelopStoreDataManager:GetIsSelectAddPropBtn()
  return self.IsSelectAddPropBtn
end

function DevelopStoreDataManager:GetStoreGroupTypeMap()
  return self.StoreGroupTypeMap
end

function DevelopStoreDataManager:SetStoreGroupTypeMap(data)
  self.StoreGroupTypeMap = data
end

function DevelopStoreDataManager:SetStoreGroupTypeMapByScreen(data)
  self.StoreGroupTypeMapScreen = data
end

function DevelopStoreDataManager:GetStoreGroupTypeMapByScreen()
  return self.StoreGroupTypeMapScreen
end

function DevelopStoreDataManager:SetStoreShopName(name)
  self.storeShopName = name
end

function DevelopStoreDataManager:GetStoreShopName()
  return self.storeShopName
end

function DevelopStoreDataManager:GetGroupTypeMaxNum()
  return self.GroupTypeMaxNum
end

function DevelopStoreDataManager:SetUserClickPropNumber(UserClickPropNumber, propID)
  self.propID = propID
  self.UserClickPropNumber = UserClickPropNumber
end

function DevelopStoreDataManager:GetUserClickPropNumber()
  return self.UserClickPropNumber
end

function DevelopStoreDataManager:GetCurClickPropDef()
  local propDef
  if self.propID then
    propDef = self:GetDeveloperStoreSkuByItemId(self.propID)
    return propDef
  end
  local devPropList = self:GetDeveloperPropList()
  local index = self:GetUserClickPropNumber()
  if 0 < index and index <= #devPropList then
    propDef = devPropList[index]
  end
  return propDef
end

function DevelopStoreDataManager:SetDeveloperPropList(DeveloperPropList)
  self.DeveloperPropList = DeveloperPropList
end

function DevelopStoreDataManager:GetDeveloperPropList()
  return self.DeveloperPropList
end

function DevelopStoreDataManager:SetStoreSkuList(StoreSkuList)
  self.StoreSkuList = StoreSkuList
end

function DevelopStoreDataManager:GetStoreSkuList()
  return self.StoreSkuList
end

function DevelopStoreDataManager:GetDeveloperStoreSkuByItemId(itemId)
  local StoreSkuList = self:GetStoreSkuList()
  for i = 1, #StoreSkuList do
    if StoreSkuList[i].ItemID == itemId then
      return StoreSkuList[i]
    end
  end
  return nil
end

function DevelopStoreDataManager:GetDeveloperPropAttr()
  return deep_copy_table(self.DeveloperPropAttr)
end

function DevelopStoreDataManager:SetDeleteDeveloperPropListTemp(DeleteDeveloperPropListTemp)
  self.DeleteDeveloperPropListTemp = DeleteDeveloperPropListTemp
end

function DevelopStoreDataManager:GetDeleteDeveloperPropListTemp()
  return self.DeleteDeveloperPropListTemp
end

function DevelopStoreDataManager:SetCurShopType(curShopType)
  self.curShopType = curShopType
end

function DevelopStoreDataManager:GetCurShopType()
  return self.curShopType
end

function DevelopStoreDataManager:GetShopTypeTbl()
  self.shopTypeTbl = self.shopTypeTbl or {
    buy = 1,
    exchange = 2,
    welfare = 3,
    vip = 4
  }
  return self.shopTypeTbl
end

function DevelopStoreDataManager:RemovePropRechargeEvent()
  for k, v in pairs(self.rechargeEventTbl or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, k, v)
    self.rechargeEventTbl[k] = nil
  end
end

function DevelopStoreDataManager:HandlePropRechargeEvent(result)
  if self.propRechargeReportData then
    if self.bPayQrFrame then
      if result == 1 then
        standReportEvent("6001", "PROP_DETAILS_RECHARGE_PC", "Recharge", "purchase_succeed", self.propRechargeReportData)
      else
        standReportEvent("6001", "PROP_DETAILS_RECHARGE_PC", "Recharge", "purchase_failed", self.propRechargeReportData)
      end
    elseif self.bChoosePayTypeFrame then
      if self.bChoosePayTypeFrameWeChatOnClick then
        if result == 1 then
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeWechat", "purchase_succeed", self.propRechargeReportData)
        else
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeWechat", "purchase_failed", self.propRechargeReportData)
        end
      elseif self.bChoosePayTypeFrameAlipayOnClick then
        if result == 1 then
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeAlipay", "purchase_succeed", self.propRechargeReportData)
        else
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeAlipay", "purchase_failed", self.propRechargeReportData)
        end
      elseif self.bChoosePayTypeFrameQQOnClick then
        if result == 1 then
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeQQ", "purchase_succeed", self.propRechargeReportData)
        else
          standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeQQ", "purchase_failed", self.propRechargeReportData)
        end
      end
    elseif result == 1 then
      standReportEvent("6001", "PROP_DETAILS_RECHARGE", "Pulluprecharge", "purchase_succeed", self.propRechargeReportData)
    else
      standReportEvent("6001", "PROP_DETAILS_RECHARGE", "Pulluprecharge", "purchase_failed", self.propRechargeReportData)
    end
  end
  GetInst("DevelopStoreDataManager"):RemovePropRechargeEvent()
end

function DevelopStoreDataManager:CreatePropRechargeEvent(reportData)
  self.rechargeEventTbl = self.rechargeEventTbl or {}
  self.propRechargeReportData = reportData
  self.bPayQrFrame = false
  self.bChoosePayTypeFrame = false
  self:RemovePropRechargeEvent()
  SandboxLua.eventDispatcher:CreateEvent(nil, "PayQrFrame_OnShow")
  self.rechargeEventTbl.PayQrFrame_OnShow = SandboxLua.eventDispatcher:SubscribeEvent(nil, "PayQrFrame_OnShow", function(context)
    self.bPayQrFrame = true
    standReportEvent("6001", "PROP_DETAILS_RECHARGE_PC", "Recharge", "view", self.propRechargeReportData)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "ChoosePayTypeFrame_OnShow")
  self.rechargeEventTbl.ChoosePayTypeFrame_OnShow = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ChoosePayTypeFrame_OnShow", function(context)
    self.bChoosePayTypeFrame = true
    self.bChoosePayTypeFrameWeChatOnClick = false
    self.bChoosePayTypeFrameAlipayOnClick = false
    self.bChoosePayTypeFrameQQOnClick = false
    standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "-", "view", self.propRechargeReportData)
    SandboxLua.eventDispatcher:CreateEvent(nil, "ChoosePayTypeFrame_WeChat_OnClick")
    self.rechargeEventTbl.ChoosePayTypeFrame_WeChat_OnClick = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ChoosePayTypeFrame_WeChat_OnClick", function(context)
      self.bChoosePayTypeFrameWeChatOnClick = true
      standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeWechat", "click", self.propRechargeReportData)
    end)
    SandboxLua.eventDispatcher:CreateEvent(nil, "ChoosePayTypeFrame_Alipay_OnClick")
    self.rechargeEventTbl.ChoosePayTypeFrame_Alipay_OnClick = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ChoosePayTypeFrame_Alipay_OnClick", function(context)
      self.bChoosePayTypeFrameAlipayOnClick = true
      standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeAlipay", "click", self.propRechargeReportData)
    end)
    SandboxLua.eventDispatcher:CreateEvent(nil, "ChoosePayTypeFrame_QQ_OnClick")
    self.rechargeEventTbl.ChoosePayTypeFrame_QQ_OnClick = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ChoosePayTypeFrame_QQ_OnClick", function(context)
      self.bChoosePayTypeFrameQQOnClick = true
      standReportEvent("6001", "PROP_DETAILS_RECHARGE_ANDROID", "RechargeQQ", "click", self.propRechargeReportData)
    end)
  end)
end

function DevelopStoreDataManager:SetDeveloperStoreReqRedPoint(mapid, val)
  local uin = AccountManager:getUin()
  if not self.developerstore_redpoint_data then
    self.developerstore_redpoint_data = {}
    if not self.developerstore_redpoint_data[uin] then
      self.developerstore_redpoint_data[uin] = {}
      if not self.developerstore_redpoint_data[uin][mapid] then
        self.developerstore_redpoint_data[uin][mapid] = val
      end
    end
  elseif not self.developerstore_redpoint_data[uin] then
    self.developerstore_redpoint_data[uin] = {}
    if not self.developerstore_redpoint_data[uin][mapid] then
      self.developerstore_redpoint_data[uin][mapid] = val
    end
  end
end

function DevelopStoreDataManager:GetDeveloperStoreReqRedPoint()
  return self.developerstore_redpoint_data or {}
end

function DevelopStoreDataManager:GetStoreSkuExtInfoList()
  return self.StoreSkuExtInfoList
end

function DevelopStoreDataManager:GetStoreSkuExtInfoListByMapId(mapId)
  return self.StoreSkuExtInfoList[mapId] or {}
end

function DevelopStoreDataManager:GetStoreSkuItemStock(mapId, itemId)
  local list = self.StoreSkuExtInfoList[mapId] or {}
  local data = list[itemId]
  if not list[itemId] then
    local tmpMapId, authorUin = GetMapIdAndUin()
    local skus = DeveloperStoreGetItemlist(authorUin, tmpMapId)
    for k, v in pairs(skus or {}) do
      if v.ItemID == itemId then
        if v.LimitTimeSaleNum and v.LimitTimeSaleNum > 0 then
          list[itemId] = {
            stock = v.LimitTimeSaleNum
          }
          data = list[itemId]
        end
        break
      end
    end
  end
  return data.stock or 0
end

function DevelopStoreDataManager:GetStoreSkuItemBuyNum(mapId, itemId)
  local list = self.StoreSkuExtInfoList[mapId] or {}
  local data = list[itemId] or {}
  return data.buy_num or 0
end

function DevelopStoreDataManager:UpdateStoreSkuExtInfoList(mapId, data)
  if not mapId or type(data) ~= "table" or not next(data) then
    return
  end
  self.StoreSkuExtInfoList[mapId] = self.StoreSkuExtInfoList[mapId] or {}
  for k, v in pairs(data) do
    self.StoreSkuExtInfoList[mapId][v.itemid] = self.StoreSkuExtInfoList[mapId][v.itemid] or {}
    self.StoreSkuExtInfoList[mapId][v.itemid].stock = v.stock or 0
    self.StoreSkuExtInfoList[mapId][v.itemid].buy_num = v.buy_num or 0
  end
end

function DevelopStoreDataManager:UpdateStoreSkuExtInfo(mapId, itemId, stock)
  if not (mapId and itemId) or not stock then
    return
  end
  self.StoreSkuExtInfoList[mapId] = self.StoreSkuExtInfoList[mapId] or {}
  self.StoreSkuExtInfoList[mapId][itemId] = self.StoreSkuExtInfoList[mapId][itemId] or {}
  self.StoreSkuExtInfoList[mapId][itemId].stock = stock or 0
end

function DevelopStoreDataManager:SetHidePropType(tab)
  self.PropType = tab
end

function DevelopStoreDataManager:GetHidePropType()
  return self.PropType
end

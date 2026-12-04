local ShopCustomSkinLibv2Ctrl = Class("ShopCustomSkinLibv2Ctrl", ClassList.UIBaseCtrl)

function ShopCustomSkinLibv2Ctrl:Create(param)
  return ClassList.ShopCustomSkinLibv2Ctrl.new(param)
end

function ShopCustomSkinLibv2Ctrl:Init(param)
  self.super:Init()
  self.colorType = {
    hue = 1,
    saturability = 2,
    luminance = 3
  }
  self.coloBlockNum = 3
  self.ShopCustomSkinLibv2SearchRedPointKey = "ShopCustomSkinLibv2SearchRedPointKey"
  self.avatarADPlayerPosition = 39
  self.enum_ADPlayStatus = {Idle = 1, Playing = 2}
  self.adPlayStatus = nil
end

function ShopCustomSkinLibv2Ctrl:Start()
  if not GetClientInfo():isPC() then
    local adPosition = 39
    local _, platform_id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
    Advertisement:preload(platform_id, adPosition)
  end
  self.super:Start()
  self.ShopDataManager = GetInst("ShopDataManager")
  self.model = self.model
  self.view = self.view
  self.model:Start()
  self.view:Start()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:Start")
  local curPartSortType = self.model:GetCurPartSortType()
  self.model:OrganizeSkinPartDefs()
  self.view:SetSkinPartSelectVirtual()
  local typeNum = self.model:getDressPartTypesNum()
  self.view:SkinPartTypeNum(typeNum)
  self:ChangePartType(self.model:GetPartTypeByIndex(1), false)
  threadpool:work(function()
    self:UpdateCurrentWearAvatarSkin()
  end)
  self.view:InitSkinPartSortTypeBox(self.model:GetSortText())
  local data = GetInst("ShopDataManager"):GetSkinPartDefs()
  self.haveAdvert = false
  for index, value in pairs(data) do
    if value.CostType == self.define.costType.advert then
      self.haveAdvert = true
      break
    end
  end
  if self.haveAdvert then
    self:RegisterAdTaskEvent()
    self.ReqCfg()
  end
  self:RegisterEvent()
  self:ReqRecommendedList()
  self.view:SetTodayTotalADPlayTimes(nil)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:Start end")
end

function ShopCustomSkinLibv2Ctrl:Refresh(isOpen)
  if isOpen then
    self.view:ShowSkinPartSortTypeDropPopup(true)
    self.view.widgets.color_panel_controler:setSelectedIndex(0)
  end
  local isChange = GetInst("ShopDataManager"):GetAvatarWearIsChange()
  print("ShopCustomSkinLibv2Ctrl:Refresh", isOpen, isChange)
  local data = self.model:getIncomingParam()
  local openData = data and data.openData
  if openData and next(openData) then
    threadpool:work(function()
      self:UpdateCurrentWearAvatarSkin(openData)
      self:FreshListView()
    end)
  elseif not isOpen and isChange then
    threadpool:work(function()
      self:UpdateCurrentWearAvatarSkin()
      self:FreshListView()
    end)
  end
  GetInst("ShopDataManager"):SetAvatarWearIsChange(false)
  self:UpdateSearchRedPoint()
  self:RefreshTodayTotalADPlayTimes(function()
    self:FreshListView()
  end)
  if data.fatherNodeName then
    self:OpenStatusProtect(data.fatherNodeName)
  end
  if isOpen then
    self:StartTimer()
  end
end

function ShopCustomSkinLibv2Ctrl:OpenStatusProtect(fatherNodeName)
  print("ShopCustomSkinLibv2Ctrl:OpenStatusProtect", fatherNodeName)
  GetInst("MiniUIScheduler"):regPrivate(self.view.root, function(dt)
    if not IsUIFrameShown(fatherNodeName) then
      local miniUIManager = GetInst("MiniUIManager")
      miniUIManager:HideUI("ShopCustomSkinLibv2AutoGen")
    end
  end, 0.03333333333333333, nil, nil, false)
end

function ShopCustomSkinLibv2Ctrl:onRemove(obj, context)
  self.view:ModuleOnRemove()
  if self.haveAdvert then
    self:RegisterAdTaskEvent(true)
  end
  self:RegisterEvent(true)
end

function ShopCustomSkinLibv2Ctrl:onHide()
  print("ShopCustomSkinLibv2Ctrl:onHide")
  self:StopTimer()
  self.view:ShowSkinPartSortTypeDropPopup(false)
  self:SkinPartShowDetails(false)
  self.view:onHide()
end

function ShopCustomSkinLibv2Ctrl:StartTimer()
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function(dt)
      self:onUpdate(dt)
    end, 0.03333333333333333, nil, nil, false)
  end
end

function ShopCustomSkinLibv2Ctrl:StopTimer()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

local oneMinutesTimes = 60
local oneSecondTimes = 30
local timePassCount = 1
local secondPassCount = oneMinutesTimes

function ShopCustomSkinLibv2Ctrl:onUpdate(dt)
  timePassCount = timePassCount - dt
  if timePassCount < 0 then
    timePassCount = 1
    secondPassCount = secondPassCount - 1
    if not GetInst("MiniUIManager"):IsShown("ShopCustomSkinLibv2AutoGen") then
      return
    end
    self:FreshListView()
    if secondPassCount < 0 then
      secondPassCount = oneMinutesTimes
      self:OnMinutesUpdate()
    end
  end
end

function ShopCustomSkinLibv2Ctrl:OnMinutesUpdate()
  if self.enableCycleUpdateAvatarRemainTime then
    if self.lastTimerStamp then
      local nowTimeStamp = getServerNow()
      local lastTime = os.date("!*t", self.lastTimerStamp)
      local nowTime = os.date("!*t", nowTimeStamp)
      local cfg = GetInst("ShopDataManager"):GetADPlayTimesConfig()
      if cfg and cfg.refreshtime then
        local refreshHour = tonumber(cfg.refreshtime)
        if refreshHour and (nowTime.hour + 8) % 24 == refreshHour then
          local Timer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
            self:RefreshTodayTotalADPlayTimes()
          end, 0, 0, 60, false)
        end
      end
      if lastTime.day ~= nowTime.day then
      end
    end
    self.lastTimerStamp = getServerNow()
  end
end

function ShopCustomSkinLibv2Ctrl:ReqRecommendedList()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "skinshop_customize"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(data, userData)
    print("ShopCustomSkinLibv2Ctrl:ReqRecommendedList ret", data)
    if data and data.ret == 0 then
      self.model:SetRecommendedList(data.skin_list)
    end
  end, nil, nil, true, true)
end

function ShopCustomSkinLibv2Ctrl:RefreshSkinPartTypeButton(index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  local btn = tolua.cast(obj, "miniui.GButton")
  btn:setCustomData(index)
  local itemData = self.model:getSkinPartTypeData(index)
  self.view:UpdateSkinPartTypeButton(index, itemObj, itemData)
end

function ShopCustomSkinLibv2Ctrl:RefreshSkinPartSelectButton(index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  local btn = tolua.cast(obj, "miniui.GButton")
  btn:setCustomData(index)
  local itemData = self.model:getSkinPartSelectData(index)
  self.view:UpdateSkinPartSelectButton(index, itemObj, itemData)
  if itemData.adCfg then
    AD_StandReportEventShow("0", itemData.adCfg.ad_id, false, index)
  end
  if itemData.ExperimentState then
    self.enableCycleUpdateAvatarRemainTime = true
  end
  local preDownloadPartDefs = {}
  local itemData1 = self.model:getSkinPartSelectData(index + 12)
  local itemData2 = self.model:getSkinPartSelectData(index + 24)
  local itemData3 = self.model:getSkinPartSelectData(index + 36)
  if itemData1 and itemData1.partDef and GetInst("ShopService"):CheckSkinPartRes(itemData1.partDef.ModelID, nil, nil, true) ~= ErrorCode.OK then
    table.insert(preDownloadPartDefs, itemData1.partDef)
  end
  if itemData2 and itemData2.partDef and GetInst("ShopService"):CheckSkinPartRes(itemData2.partDef.ModelID, nil, nil, true) ~= ErrorCode.OK then
    table.insert(preDownloadPartDefs, itemData2.partDef)
  end
  if itemData3 and itemData3.partDef and GetInst("ShopService"):CheckSkinPartRes(itemData3.partDef.ModelID, nil, nil, true) ~= ErrorCode.OK then
    table.insert(preDownloadPartDefs, itemData3.partDef)
  end
  if 0 < #preDownloadPartDefs then
    GetInst("ShopService"):DownloadPartRes(preDownloadPartDefs)
  end
  local loader_avatar = itemObj:getChild("loader_avatar")
  loader_avatar:setCustomData(index)
  local btn_buy = itemObj:getChild("btn_buy")
  btn_buy:setCustomData(index)
  local btn_advert = itemObj:getChild("btn_advert")
  btn_advert:setCustomData(index)
  local btn_advert_v2 = itemObj:getChild("btn_advert2")
  btn_advert_v2:setCustomData(index)
  local btn_tryon = itemObj:getChild("btn_tryon")
  btn_tryon:setCustomData(index)
  local btn_jump = itemObj:getChild("btn_jump")
  btn_jump:setCustomData(index)
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if not MiniUIEventDispatcher:hasGameEventListener(loader_avatar, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(loader_avatar, UIEventType_Click, function(obj, context)
      self:onSkinPartSelectClick(obj, context)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(loader_avatar, UIEventType_RollOver) then
    MiniUIEventDispatcher:addEventListener(loader_avatar, UIEventType_RollOver, function(obj, context)
      if not self:CheckOldFrameIsShow() then
        return
      end
      print("loader_avatar, UIEventType_RollOver")
      local partIndex = obj:getCustomData()
      local curPartType = self.model:GetCurPartType()
      local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
      local skinPartDef = skinPartTypeDefs[partIndex]
      self:SkinPartShowDetails(true, skinPartDef, obj)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(loader_avatar, UIEventType_RollOut) then
    MiniUIEventDispatcher:addEventListener(loader_avatar, UIEventType_RollOut, function(obj, context)
      print("loader_avatar, UIEventType_RollOut")
      self:SkinPartShowDetails(false)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(btn_buy, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_buy, UIEventType_Click, function(obj, context)
      self:onSkinPartBuyClick(obj, context)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(btn_advert, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_advert, UIEventType_Click, function(obj, context)
      self:PushAdvert(obj, context)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(btn_advert_v2, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_advert_v2, UIEventType_Click, function(obj, context)
      self:PushAdvert_v2(obj, context)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(btn_tryon, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_tryon, UIEventType_Click, function(obj, context)
      self:onSkinPartSelectClick(obj, context)
    end)
  end
  if not MiniUIEventDispatcher:hasGameEventListener(btn_jump, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_jump, UIEventType_Click, function(obj, context)
      self:SkinPartJumpBtnClicked(obj, context)
    end)
  end
  self:AddJump2Listener(itemObj, index)
end

function ShopCustomSkinLibv2Ctrl:AddJump2Listener(itemObj, index)
  local btn_jump2 = itemObj:getChild("btn_jump2")
  btn_jump2:setCustomData(index)
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if not MiniUIEventDispatcher:hasGameEventListener(btn_jump2, UIEventType_Click) then
    MiniUIEventDispatcher:addEventListener(btn_jump2, UIEventType_Click, function(obj, context)
      self:OnJump2BtnClicked(obj, context)
    end)
  end
end

function ShopCustomSkinLibv2Ctrl:OnJump2BtnClicked(obj, context)
  local clickIndex = obj:getCustomData()
  local partIndex = clickIndex
  self.model:SetCurPartIndex(partIndex)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if skinPartDef then
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.ShopJump_OnJumpClick, skinPartDef.ModelID, ShopJumpCfgType.Avata)
  end
end

function ShopCustomSkinLibv2Ctrl:PushAdvert(obj, context)
  local adPosition = 39
  
  local function OnPlayAd(itemId)
    local ad_platform_id = 0
    
    local function adPlaySuccess()
      if not IsAdUseNewLogic(adPosition) then
        local adPlatform = {platform_id = ad_platform_id}
        local code, result = AccountManager:ad_finish(adPosition, adPlatform)
      end
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
      local taskMgr = GetInst("UserTaskTriggerManager")
      taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_AvatarWatchAD, itemId, 1, nil, nil, true)
      AD_StandReportEventResult("0", adPosition)
    end
    
    local function adPlayFailed(resultCode)
      print("===##playCompetitionAd: adPlayFailed")
      AD_StandReportEventResult("0", adPosition, true, resultCode)
    end
    
    if IsAdUseNewLogic(adPosition) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
      if curWatchADType and id then
        ad_platform_id = id
        statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
        AD_StandReportEventShow("0", adPosition, true)
        ad_data_new.curADCallBack = adPlaySuccess
        ad_data_new.curADFailedCallBack = adPlayFailed
        t_ad_data.positionId = adPosition
        GetInst("AdService"):Ad_StartPlay(adPosition, function()
          local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
          AD_StandReportEventActive(0, adPosition)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
      if curWatchADType and id then
        ad_platform_id = id
        t_ad_data.positionId = adPosition
        AD_StandReportEventShow("0", adPosition, true)
        statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
        t_ad_data.curADCallBack = adPlaySuccess
        t_ad_data.curADFailedCallBack = adPlayFailed
        local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
        AD_StandReportEventActive(0, adPosition)
      end
    end
  end
  
  local clickIndex = obj:getCustomData()
  local partIndex = clickIndex
  self.model:SetCurPartIndex(partIndex)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if skinPartDef then
    local game_env = get_game_env()
    local str = string.split(skinPartDef.AdTaskId, ",")
    local taskId = 0
    if game_env == 10 or #str == 1 then
      taskId = str[1]
    else
      taskId = str[2]
    end
    if IsAdUseNewLogic(adPosition) then
      isLoaded = ad_data_new.getAdLoadStatus(adPosition)
    else
      isLoaded = t_ad_data.getAdLoadStatus(adPosition)
    end
    if isLoaded then
      OnPlayAd(self.model:getTaskGiftId(taskId))
    else
      ShowGameTips(GetS(4977))
    end
  end
end

function ShopCustomSkinLibv2Ctrl:PushAdvert_v2(obj, context)
  local clickIndex = obj:getCustomData()
  local partIndex = clickIndex
  self.model:SetCurPartIndex(partIndex)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  local isADPlayTimesUseUp = self.model:IsADPlayTimesUseUp()
  self:ADPlayReport(partIndex, skinPartDef, {
    standby3 = isADPlayTimesUseUp and 2 or 1
  })
  if isADPlayTimesUseUp then
    ShowGameTips(GetS(55709))
    return
  end
  if self.adPlayStatus == self.enum_ADPlayStatus.Playing then
    DebugRechargeActivityToast("\229\185\191\229\145\138\230\146\173\230\148\190\228\184\173")
    return
  end
  self:StartAdPlayWait()
  local adPosition = self.avatarADPlayerPosition
  
  local function OnPlayAd(skinPartDef)
    local ad_platform_id = 0
    
    local function adPlaySuccess()
      DebugRechargeActivityPrint("PushAdvert_v2 adPlaySuccess", skinPartDef.ModelID)
      self:StopAdPlayWait()
      self.adPlayStatus = self.enum_ADPlayStatus.Idle
      self:ReportADFinishToAccountService(skinPartDef)
      AD_StandReportEventResult("0", adPosition)
    end
    
    local function adPlayFailed(resultCode)
      print("===##playCompetitionAd: adPlayFailed")
      self:StopAdPlayWait()
      self.adPlayStatus = self.enum_ADPlayStatus.Idle
      AD_StandReportEventResult("0", adPosition, true, resultCode)
    end
    
    DebugRechargeActivityPrint("\229\185\191\229\145\138\230\146\173\230\148\190\229\135\134\229\164\135\229\188\128\229\167\139 adPosition:", adPosition)
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
    if curWatchADType and id then
      ad_platform_id = id
      t_ad_data.positionId = adPosition
      AD_StandReportEventShow("0", adPosition, true, partIndex)
      statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
      t_ad_data.curADCallBack = adPlaySuccess
      t_ad_data.curADFailedCallBack = adPlayFailed
      DebugRechargeActivityPrint("\229\185\191\229\145\138\230\146\173\230\148\190\232\175\183\230\177\130\230\139\137\232\181\183", curWatchADType, id, adPosition)
      local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
      if isSuccess then
        threadpool:work(function()
          DebugRechargeActivityPrint("\229\185\191\229\145\138\230\146\173\230\148\190\230\139\137\232\181\183\230\136\144\229\138\159\239\188\140\228\184\138\230\138\165\232\180\166\229\143\183\230\156\141")
          AccountManager:ad_show(adPosition)
        end)
      else
        self:StopAdPlayWait()
        self.adPlayStatus = self.enum_ADPlayStatus.Idle
      end
      AD_StandReportEventActive(0, adPosition)
    end
  end
  
  if skinPartDef then
    local adCfg = self.ShopDataManager:GetADPlayConfigByModelId(skinPartDef.ModelID)
    if not adCfg then
      return
    end
    adPosition = adCfg.ad_id
    local game_env = get_game_env()
    local isLoaded = t_ad_data.getAdLoadStatus(adPosition)
    DebugRechargeActivityPrint("\229\185\191\229\145\138\230\146\173\230\148\190\229\135\134\229\164\135 adPosition \227\128\129 isLoaded:", adPosition, isLoaded)
    local enablePCTest = self.model:enablePCTest()
    if enablePCTest and GetClientInfo():getApiId() == 999 then
      self:ADGainAvatarPCTest(adPosition, skinPartDef)
    elseif isLoaded then
      OnPlayAd(skinPartDef)
    else
      self:StopAdPlayWait()
      self.adPlayStatus = self.enum_ADPlayStatus.Idle
      ShowGameTips(GetS(4977))
    end
  end
end

function ShopCustomSkinLibv2Ctrl:WatchADFinishThenRefresh(retInfo)
  DebugRechargeActivityPrint("avatar_shopsvr_ad_finish_by_business retInfo\239\188\154", table.tostring(retInfo))
  DebugRechargeActivityToast("\231\156\139\229\185\191\229\145\138\229\143\145\232\174\161\230\149\176\230\136\144\229\138\159, \230\152\175\229\144\166\232\166\129\229\143\145\229\165\150\229\138\177" .. tostring(retInfo ~= nil))
  if retInfo ~= nil then
    for _, singleData in ipairs(retInfo) do
      DebugRechargeActivityPrint("ShopDataManager:UpdateSingleAvatarExpireTime", singleData.id, singleData.expire_time)
      self.ShopDataManager:UpdateSingleAvatarExpireTime(singleData.id, singleData.expire_time)
    end
  end
  self:RefreshTodayTotalADPlayTimes(function()
    self:FreshListView()
  end)
end

function ShopCustomSkinLibv2Ctrl:ReportADFinishToAccountService(skinPartDef)
  local adCfg = self.ShopDataManager:GetADPlayConfigByModelId(skinPartDef.ModelID)
  if not adCfg then
    return
  end
  local code, retInfo = AccountManager:avatar_shopsvr_ad_finish_by_business(adCfg.set_id, adCfg.list_id, skinPartDef.ModelID, adCfg.ad_id)
  if code == ErrorCode.OK then
    self:WatchADFinishThenRefresh(retInfo)
    local doGetItem = retInfo ~= nil
    if self.tryGainSkinPartRecordData and self.tryGainSkinPartRecordData[skinPartDef.ModelID] and doGetItem then
      standReportEvent("22", "SHOP_AVATAR_SHOP", "Avatar", "success", self.tryGainSkinPartRecordData[skinPartDef.ModelID])
    end
  else
    DebugRechargeActivityToast("\231\156\139\229\185\191\229\145\138\233\128\154\231\159\165\232\180\166\229\143\183\230\156\141\232\174\161\230\149\176\229\164\177\232\180\165")
  end
end

function ShopCustomSkinLibv2Ctrl:ADGainAvatarPCTest(adPosition, skinPartDef)
  AccountManager:ad_show(adPosition)
  DebugRechargeActivityPrint("AccountManager:ad_show", skinPartDef.ModelID)
  DebugRechargeActivityToast("\229\144\175\229\138\168\230\168\161\230\139\159\231\156\139\229\185\191\229\145\138")
  local timer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self:StopAdPlayWait()
    self.adPlayStatus = self.enum_ADPlayStatus.Idle
    threadpool:work(function()
      self:ReportADFinishToAccountService(skinPartDef)
    end)
  end, 0, 0, 2, false)
end

function ShopCustomSkinLibv2Ctrl:onSkinPartSelectClick(obj, context)
  local clickIndex = obj:getCustomData()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onSkinPartSelectClick", clickIndex)
  self:UseSkinPart(clickIndex)
  self:FreshListView()
end

function ShopCustomSkinLibv2Ctrl:SkinPartClickReport(partIndex)
  local curPartType = self.model:GetCurPartType()
  local partTypeIndex = self.model:PartTypeToTypeIndex(curPartType)
  local partTypeData = self.model:getSkinPartTypeData(partTypeIndex)
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  if partTypeData and skinPartTypeDefs[partIndex] then
    local partName = GetS(partTypeData.nameID)
    local oID = "AvatarButton"
    local skinPartDef = skinPartTypeDefs[partIndex]
    standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click", {
      slot = tostring(partIndex),
      standby1 = skinPartDef.ModelID,
      standby2 = partName,
      standby3 = 1
    })
  end
end

function ShopCustomSkinLibv2Ctrl:ReportUseSkinPartClickEvent(partIndex, toBuy, skinPartDef, isTryOn)
  local curPartType = self.model:GetCurPartType()
  local partTypeIndex = self.model:PartTypeToTypeIndex(curPartType)
  local partTypeData = self.model:getSkinPartTypeData(partTypeIndex)
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  if skinPartDef == nil and type(partIndex) == "number" then
    skinPartDef = skinPartTypeDefs[partIndex]
  end
  local oID
  local buyLimitStatus = self.model:GetPartBuyLimitState(skinPartDef)
  local standby3 = buyLimitStatus.standby3
  if toBuy then
    oID = "AvatarButton"
  else
    oID = "Avatar"
  end
  local itemData = {}
  itemData.canBuy = self.model:GetCanBuyStatus(skinPartDef).buyBtnShow
  itemData.isAdvert = skinPartDef.CostType == self.define.costType.advert
  itemData.buyLimit = buyLimitStatus
  itemData.isPc = GetClientInfo():isPC()
  local standby4 = 0
  if not itemData.canBuy then
    if itemData.buyLimit.buyLimitTipsIsShow then
      standby4 = 0
    elseif isTryOn then
      standby4 = 4
    else
      standby4 = 5
    end
  elseif itemData.isAdvert then
    standby4 = 0
  elseif skinPartDef.Tag == 8 then
    standby4 = 6
  elseif itemData.buyLimit.buyLimitTipsIsShow then
    standby4 = 0
  elseif skinPartDef.CostType == self.define.costType.bean then
    standby4 = 2
  elseif skinPartDef.CostType == self.define.costType.point then
    standby4 = 3
  else
    standby4 = 1
  end
  local partName = partTypeData.oID
  if standby3 and partTypeData then
    local extData = {
      slot = partIndex,
      standby1 = skinPartDef.ModelID,
      standby2 = partName,
      standby3 = standby3,
      standby4 = standby4
    }
    standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click", extData)
  end
  if toBuy then
    self:RecordTryGainSkinPartData(skinPartDef, {
      slot = partIndex,
      standby1 = skinPartDef.ModelID,
      standby2 = partName
    })
  end
end

function ShopCustomSkinLibv2Ctrl:RecordTryGainSkinPartData(skinPartDef, standbyData)
  if not self.tryGainSkinPartRecordData then
    self.tryGainSkinPartRecordData = {}
  end
  local ModelID = skinPartDef.ModelID
  if not standbyData.standby3 then
    if skinPartDef.CostType == self.define.costType.bean then
      standbyData.standby3 = 2
    elseif skinPartDef.CostType == self.define.costType.point then
      standbyData.standby3 = 3
    elseif skinPartDef.CostType == self.define.costType.coin then
      standbyData.standby3 = 1
    end
    if standbyData.standby3 then
      standbyData.standby4 = skinPartDef.Num
    end
  end
  self.tryGainSkinPartRecordData[ModelID] = standbyData
  DebugRechargeActivityPrint("RecordTryGainSkinPartData", ModelID)
end

function ShopCustomSkinLibv2Ctrl:ADPlayReport(partIndex, skinPartDef, standbyData)
  local ModelID = skinPartDef.ModelID
  if skinPartDef then
    local adCfg = self.ShopDataManager:GetADPlayConfigByModelId(ModelID)
    local curPartType = self.model:GetCurPartType()
    local partTypeIndex = self.model:PartTypeToTypeIndex(curPartType)
    local partTypeData = self.model:getSkinPartTypeData(partTypeIndex)
    local adPlayCount = self.ShopDataManager:GetAvatarADPlayCount(ModelID)
    standbyData.slot = partIndex
    standbyData.standby1 = ModelID
    standbyData.standby2 = partTypeData.oID
    standbyData.standby4 = adPlayCount
    standbyData.standby5 = adCfg and adCfg.count
    standReportEvent("22", "SHOP_AVATAR_SHOP", "AvatarADButton", "click", standbyData)
    self:RecordTryGainSkinPartData(skinPartDef, {
      slot = partIndex,
      standby1 = skinPartDef.ModelID,
      standby2 = partTypeData.oID,
      standby3 = 4
    })
  end
end

function ShopCustomSkinLibv2Ctrl:FreshListView()
  self.view:UpdatePartListView()
end

function ShopCustomSkinLibv2Ctrl:onSkinPartBuyClick(obj, context)
  local clickIndex = obj:getCustomData()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onSkinPartBuyClick", clickIndex)
  local partIndex = clickIndex
  self.model:SetCurPartIndex(partIndex)
  self:ReportUseSkinPartClickEvent(clickIndex, true)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if skinPartDef then
    local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    threadpool:work(function()
      shopCtrl:BuySkin(2, {
        skinPartDef.ModelID
      })
    end)
  end
end

function ShopCustomSkinLibv2Ctrl:onSkinPartUseClick(obj, context)
  local index = obj:getCustomData()
  self:UseSkinPart(index)
end

function ShopCustomSkinLibv2Ctrl:onSkinPartListScrollEnd(obj, context)
  local scroll = tolua.cast(obj, "miniui.GList"):getScrollPane()
  local index = scroll:getPageY()
  self.view:UpdatePageNum()
end

function ShopCustomSkinLibv2Ctrl:onSkinPartTypeClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local index = itemNode:getCustomData()
  local partTypeData = self.model:getSkinPartTypeData(index)
  if partTypeData then
    local oID = partTypeData.oID
    standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click")
  end
  local isOpen = false
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onSkinPartTypeClick", index)
  local partType = self.model:PartTypeIndexToType(index)
  local curPartType = self.model:GetCurPartType()
  if partType ~= curPartType then
    if partType >= self.model:getPartTypeNum() then
      self.view.widgets.color_state_controler:setSelectedIndex(0)
      self.view.widgets.color_panel_controler:setSelectedIndex(0)
    else
      local tryOnSkinParts = self.model:GetTryOnSkinParts()
      local customSkinDef = GetInst("ShopDataManager"):GetCurrentWearSeatPartDef()
      local skinPart = tryOnSkinParts[partType]
      if skinPart and customSkinDef.skin and next(customSkinDef.skin) then
        self.view.widgets.color_state_controler:setSelectedIndex(1)
        self.view.widgets.color_panel_controler:setSelectedIndex(0)
        self.view:ShowColorBlockBtns(skinPart)
        self.model:SetCurPartDef(skinPart)
      else
        self.view.widgets.color_state_controler:setSelectedIndex(0)
        self.view.widgets.color_panel_controler:setSelectedIndex(0)
      end
    end
    self.model:SetCurPartType(partType)
    local index = self.model:PartTypeToTypeIndex(partType)
    local sortType = self.model:GetCurPartSortType()
    if not isOpen then
      self.model:SetCurPartSortType(sortType)
      self.model:SortSkinPartDefs(sortType)
    end
    if isOpen then
      GetInst("MiniUIScheduler"):regGloabel(function()
        self:FreshListView()
      end, 0, 0, 0.05, false)
    else
      local num = self.model:getCurSkinPartAmount()
      DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:  SkinPartSelectNum", num)
      self.view:SkinPartSelectNum(num)
    end
  end
end

function ShopCustomSkinLibv2Ctrl:UseSkinPart(partIndex, cell)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if self.model:getIsUsingArMode() and skinPartDef.Part == self.model.define.skinPartType.face then
    ShowGameTips(GetS(55584))
    return
  end
  if skinPartDef then
    DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:UseSkinPart  skinPartDef.ModelID", skinPartDef.ModelID)
    local isTryOn = true
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    for k, v in pairs(tryOnSkinParts) do
      if v.Part == skinPartDef.Part and v.ModelID == skinPartDef.ModelID then
        isTryOn = false
        break
      end
    end
    if isTryOn then
      self.view:TryOnSkinPart(skinPartDef)
      self.view.widgets.color_state_controler:setSelectedIndex(1)
      self.view.widgets.color_panel_controler:setSelectedIndex(0)
      if skinPartDef.skin and skinPartDef.skin.Data then
        skinPartDef.skin.Data = nil
      end
      if skinPartDef.serverData and skinPartDef.serverData.Data then
        skinPartDef.serverData.Data = nil
      end
      self.view:ShowColorBlockBtns(skinPartDef)
      self.model:SetCurPartDef(skinPartDef)
      self:ReportUseSkinPartClickEvent(partIndex, nil, skinPartDef, isTryOn)
    else
      self:TakeOffSkinPart(skinPartDef)
      self:closeColorPanel()
      local canBuyTable = self.model:GetCanBuyStatus(skinPartDef)
      local canBuy = canBuyTable.buyBtnShow
      local buyLimit = self.model:GetPartBuyLimitState(skinPartDef)
      if not canBuy and not buyLimit.buyLimitTipsIsShow then
        self:ReportUseSkinPartClickEvent(partIndex, nil, skinPartDef, isTryOn)
      end
    end
    self.model:SetTryOnSkinPart(isTryOn, skinPartDef.Part, skinPartDef.ModelID)
    self:CheckTryOnBindSkinInfo()
  end
end

function ShopCustomSkinLibv2Ctrl:TakeOffSkinPart(skinPartDef)
  self.model:SetTryOnSkinPart(false, skinPartDef.Part, skinPartDef.ModelID)
  local useAr = self.model:getIsUsingArMode()
  self.view:TakeOffSkinPart(skinPartDef, useAr)
end

function ShopCustomSkinLibv2Ctrl:ClearSkinPart(arMode)
  if arMode then
    self.view:ClearSkinPart(true)
    self.model:ClearTryOnSkinParts()
  else
    self.view:ClearSkinPart(false)
    self.model:InitTryOnSkinParts()
  end
  self:CheckTryOnBindSkinInfo()
end

function ShopCustomSkinLibv2Ctrl:ChangePartType(partType, isOpen)
  self.model:SetCurPartType(partType)
  local index = self.model:PartTypeToTypeIndex(partType)
  self.view:UpdatePartTypeTab(index)
  local sortType = self.define.sortBaseType.default
  if not isOpen then
    self.model:SetCurPartSortType(sortType)
    self.model:SortSkinPartDefs(sortType)
    self.view:SetSortText(sortType)
  end
  if isOpen then
    GetInst("MiniUIScheduler"):regGloabel(function()
      self:FreshListView()
    end, 0, 0, 0.05, false)
  else
    local num = self.model:getCurSkinPartAmount()
    DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:ChangePartType num:", num)
    self.view:SkinPartSelectNum(num)
  end
end

function ShopCustomSkinLibv2Ctrl:UpdateCurrentWearAvatarSkin(data)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:UpdateCurrentWearAvatarSkin")
  local customSkinDef
  if data and next(data) then
    customSkinDef = {skin = data}
  else
    customSkinDef = GetInst("ShopDataManager"):GetCurrentWearSeatPartDef()
  end
  local texSeatID = customSkinDef.texture and customSkinDef.texture.seatid or gb_currentWearSeatId
  local texInfo = GetInst("ShopService"):GetTextureInfo(AccountManager:getUin(), texSeatID)
  local useArMode = false
  if texInfo then
    code = GetInst("ShopService"):GetARTexCheckResult(texInfo, customSkinDef.texture and customSkinDef.texture.Path or "")
  end
  if GetInst("ShopService"):IsAllDefaultPart(customSkinDef, texInfo, code) then
    useArMode = false
  else
    useArMode = true
  end
  self.model:setIsUsingArMode(useArMode)
  self:ClearSkinPart(useArMode)
  if useArMode then
    self.view:SetARTexture(customSkinDef.texture)
    self.model:SetARTexture(customSkinDef.texture)
  end
  if customSkinDef and customSkinDef.skin and next(customSkinDef.skin) then
    for key, skinData in pairs(customSkinDef.skin) do
      local defData = skinData.cfg or skinData
      self.view:TryOnSkinPart(defData)
      DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:UpdateCurrentWearAvatarSkin SetTryOnSkinPart", defData.Part, defData.ModelID)
      self.model:SetTryOnSkinPart(true, defData.Part, defData.ModelID, skinData.skin)
      local colorInfo = skinData.skin and skinData.skin.Data and skinData.skin.Data.DyeInfo
      if colorInfo then
        print("\232\176\131\232\175\149\233\162\156\232\137\178 defData=", defData)
        self.view:ShowColorBlockBtns(defData)
        for index, vv in pairs(colorInfo) do
          local color = {}
          color[1] = colorInfo[index][2]
          color[2] = colorInfo[index][3]
          color[3] = colorInfo[index][4]
          self.view:SetActorPartColor(color, defData.ModelID, defData.Part, index - 1)
        end
      end
    end
  else
    self:closeColorPanel()
  end
  self.view:PlayDefaultAnim()
end

function ShopCustomSkinLibv2Ctrl:onGiftBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onGiftBtnClick")
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local str = ""
  for key, value in pairs(tryOnSkinParts) do
    if str ~= "" then
      str = str .. ","
    end
    str = str .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "GiftToFriend", "click", {standby1 = str})
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local defPart = self.define.friendGiftBtn.DefPart
  local partModleList = {}
  print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked0", tryOnSkinParts)
  for k, v in pairs(tryOnSkinParts) do
    if not defPart[k] or defPart[k] ~= v.ModelID then
      table.insert(partModleList, v.ModelID)
    end
  end
  print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked0-1", partModleList)
  if not next(partModleList) then
    ShowGameTips(GetS(self.define.friendGiftBtn.isEmpty))
    return
  end
  local timeLimit = false
  local activityLimit = false
  local notMiniCoin = false
  for k, v in pairs(partModleList) do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
    if partDef then
      local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(partDef.ModelID)
      if limitState == GetInst("ShopDataManager").define.skinPartLimitSaleTag then
        timeLimit = true
      elseif limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag or limitState == GetInst("ShopDataManager").define.skinPartLimitJumpTag then
        activityLimit = true
      end
      print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked1", partDef.CostType, self.define.seatCostType.coin, partDef.ModelID)
      if partDef.CostType ~= self.define.seatCostType.coin then
        notMiniCoin = true
      end
    end
  end
  if timeLimit then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips1))
    return
  end
  if activityLimit then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips2))
    return
  end
  if notMiniCoin then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips3))
    return
  end
  if not timeLimit and not activityLimit and not notMiniCoin then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "GiftToFriend", "active", {standby1 = str})
    local data = {PartModleList = partModleList}
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = data,
      giftType = g_enum_comm.FriendGiftType.CUSTOM_SKIN,
      frameType = 1
    })
  end
end

function ShopCustomSkinLibv2Ctrl:onWishBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onWishBtnClick")
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local str = ""
  for key, value in pairs(tryOnSkinParts) do
    if str ~= "" then
      str = str .. ","
    end
    str = str .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "WishList", "click", {standby1 = str})
  local wishList = GetInst("ShopDataManager"):GetWishList()
  if wishList and 0 < #wishList then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "WishList", "active", {standby1 = str})
    GetInst("UIManager"):Open("ShopWishList")
  else
    self.wishListEmptyTips = 9280
    ShowGameTips(GetS(self.wishListEmptyTips))
  end
end

function ShopCustomSkinLibv2Ctrl:onSaveBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onSaveBtnClick")
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local isEmpty = true
  for k, v in pairs(tryOnSkinParts) do
    isEmpty = false
    break
  end
  if isEmpty then
    self.model:InitTryOnSkinParts()
  end
  local timeLimit = false
  local activityLimit = false
  local isOwnedAll = true
  for k, v in pairs(tryOnSkinParts) do
    local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(v.ModelID)
    if limitState == GetInst("ShopDataManager").define.skinPartLimitSaleTag and v.ownedTime ~= -1 and (not (v.ownedTime > 0) or not (v.ownedTime > AccountManager:getSvrTime())) then
      timeLimit = true
    elseif (limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag or limitState == GetInst("ShopDataManager").define.skinPartLimitJumpTag) and (v.ownedTime == 0 or GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) ~= 0) then
      activityLimit = true
    end
    if not GetInst("ShopDataManager"):IsBasePart(v.ModelID) then
      if v.ownedTime == 0 then
        isOwnedAll = false
      elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) ~= 0 then
        isOwnedAll = false
      end
    end
  end
  if timeLimit then
    ShowGameTips(GetS(self.define.saveBtn.unOwnedTips1))
  end
  if activityLimit then
    ShowGameTips(GetS(self.define.saveBtn.unOwnedTips2))
  end
  if not timeLimit and not activityLimit then
    if isOwnedAll then
      local function callback(btnName)
        if btnName == "right" then
          self:SaveSkin()
          
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Preserve", "click")
        elseif btnName == "left" then
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Cancel", "click")
        end
      end
      
      MessageBox(24, GetS(self.define.saveBtn.sure), callback)
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "-", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Cancel", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Preserve", "view")
      self:ReportSaveBtnClickEvent(tryOnSkinParts, "active")
    else
      for i, v in pairs(tryOnSkinParts) do
        local partId = v.ModelID
        local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
        tryOnSkinParts[i] = partDef
      end
      GetInst("UIManager"):Open("ShopCustomSkinSave", {
        entryType = 1,
        tryOnSkinParts = tryOnSkinParts,
        skinid = skinid
      })
    end
  end
  self:ReportSaveBtnClickEvent(tryOnSkinParts, "click")
end

function ShopCustomSkinLibv2Ctrl:ReportSaveBtnClickEvent(t_tryOnSkinParts, event_code)
  local standby1 = ""
  for key, value in pairs(t_tryOnSkinParts) do
    if standby1 ~= "" then
      standby1 = standby1 .. ","
    end
    standby1 = standby1 .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "Preservation", event_code, {standby1 = standby1})
end

function ShopCustomSkinLibv2Ctrl:SaveSkin(data, callback)
  local define = self.model:GetDefine()
  local seatInfo = {}
  seatInfo.scale = define.saveBtn.defaultScale
  seatInfo.name = GetS(define.saveBtn.defaultName)
  seatInfo.texture = self.model:GetARTexture()
  seatInfo.skin = {}
  local defData
  if data and next(data) then
    defData = data
  else
    defData = self.model:GetTryOnSkinParts()
  end
  local index = 0
  for k, v in pairs(defData) do
    if 0 < v.Part and 0 < v.ModelID then
      index = index + 1
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(v.ModelID)
      local skin = partDef.serverData
      if v.skin and v.skin.Data then
        skin.Data = v.skin.Data
      end
      if partDef then
        seatInfo.skin[v.Part] = {cfg = partDef, skin = skin}
      end
    end
  end
  if seatInfo.skin then
    for k, v in pairs(seatInfo.skin) do
      if next(v) then
        statisticsGameEvent(define.saveBtn.statisticsId, "%s", v.cfg.Part, "%s", v.cfg.ModelID)
      end
    end
  end
  local parts, color, style
  local skinEditCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit")
  if skinEditCtrl then
    parts, color, style = skinEditCtrl:isPartsChanged()
  end
  if parts then
    statisticsInGameToStr(42031, -1, get_userset_lang())
  end
  if color then
    statisticsInGameToStr(42032, -1, get_userset_lang())
  end
  if style then
    statisticsInGameToStr(42033, -1, get_userset_lang())
  end
  local wear_set_data = GetInst("ShopDataManager"):MakeSetWearSeatData(seatInfo)
  local saveCode = AccountManager:avatar_current_wear_set(wear_set_data.scale, wear_set_data.skin, wear_set_data.texture)
  if saveCode == ErrorCode.OK then
    if getglobal("ShopCustomSkinSave"):IsShown() then
      GetInst("UIManager"):Close("ShopCustomSkinSave")
    end
    if callback then
      callback()
    end
    threadpool:work(function()
      GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
      GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
      self.model:OrganizeSkinSeatInfo()
    end)
    local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    if shopCtrl then
      shopCtrl:UseCustomSkinInWorld(gb_currentWearSeatId)
    end
  else
    ShowGameTips(GetS(define.saveBtn.saveFail))
  end
end

function ShopCustomSkinLibv2Ctrl:onClearBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onClearBtnClick")
  standReportEvent("22", "SHOP_AVATAR_SHOP", "CleanUp", "click")
  self:ClearSkinPart()
  self:closeColorPanel()
  self.model:SetARTexture(nil)
  self.model:setIsUsingArMode(false)
  self:FreshListView()
end

function ShopCustomSkinLibv2Ctrl:closeColorPanel()
  self.view.widgets.color_state_controler:setSelectedIndex(0)
  self.view.widgets.color_panel_controler:setSelectedIndex(0)
end

function ShopCustomSkinLibv2Ctrl:onDiceBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onDiceBtnClick")
  self:randomAvatarSkin()
end

function ShopCustomSkinLibv2Ctrl:randomAvatarSkin()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:randomAvatarSkin")
  self:ClearSkinPart()
  self.model:SetARTexture(nil)
  local partList, curIndex = self.model:GetPartList()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SwitchSet", "click", {
    standby1 = self.model:GetPartListStr(partList),
    standby2 = curIndex
  })
  if type(partList) == "table" then
    local preDownloadPartDefs = {}
    for _, partId in pairs(partList) do
      local partDef = {ModelID = partId}
      table.insert(preDownloadPartDefs, partDef)
    end
    if 0 < #preDownloadPartDefs then
      local function finish_downback()
        self:ClearSkinPart()
        
        self.model:SetARTexture(nil)
        local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partList)
        for i = 1, #customSkinDef do
          self.view:TryOnSkinPart(customSkinDef[i], true)
          self.model:SetTryOnSkinPart(true, customSkinDef[i].Part, customSkinDef[i].ModelID)
        end
      end
      
      GetInst("ShopService"):DownloadPartRes(preDownloadPartDefs, finish_downback)
    end
  end
  local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partList)
  for i = 1, #customSkinDef do
    self.view:TryOnSkinPart(customSkinDef[i], true)
    self.model:SetTryOnSkinPart(true, customSkinDef[i].Part, customSkinDef[i].ModelID)
  end
  if self.model:currentTabPageIsHistory() then
    self.view:UpdatePartListView()
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SwitchSet", "active", {
    standby1 = self.model:GetPartListStr(partList),
    standby2 = curIndex
  })
end

function ShopCustomSkinLibv2Ctrl:onSearchBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onSearchBtnClick")
  self.view:ShowSearchBox(true)
end

function ShopCustomSkinLibv2Ctrl:onResetBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onResetBtnClick")
  
  local function okFunc()
    threadpool:work(function()
      self:UpdateCurrentWearAvatarSkin()
      self:FreshListView()
    end)
    self.view.widgets.color_panel_controler:setSelectedIndex(0)
    local curPartType = self.model:GetCurPartType()
    if curPartType >= self.model:getPartTypeNum() then
      self.view.widgets.color_state_controler:setSelectedIndex(0)
    end
  end
  
  local Avatar_Reset_First_Time_Key = "Avatar_Reset_First_Time_Key"
  local Avatar_Reset_First_Time = getkv(Avatar_Reset_First_Time_Key) or 0
  if Avatar_Reset_First_Time == 0 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):OpenUI("MessageBoxCheckBox", "miniui/miniworld/MessageBox", "MessageBoxCheckBoxAutoGen", {
      content = GetS(55545),
      checkBoxFunc = function()
        local kv = getkv(Avatar_Reset_First_Time_Key) or 0
        if kv == 0 then
          setkv(Avatar_Reset_First_Time_Key, 1)
          return
        end
        if kv == 1 then
          setkv(Avatar_Reset_First_Time_Key, 0)
          return
        end
      end,
      sureFunc = okFunc,
      cancelFunc = function()
      end,
      sureTxt = GetS(969),
      cancelTxt = GetS(970),
      key = Avatar_Reset_First_Time_Key
    })
  else
    okFunc()
  end
end

function ShopCustomSkinLibv2Ctrl:onHideSearchBoxBtnClick(obj, context)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onHideSearchBoxBtnClick")
  self.view:ShowSearchBox(false)
  local curPartType = self.model:GetCurPartType()
  self:ChangePartType(curPartType)
end

function ShopCustomSkinLibv2Ctrl:SearchNameInputOK(searchName)
  print("ShopCustomSkinLibv2Ctrl:SearchNameInputOK", searchName)
  self.model:SetSearchKey(searchName)
  self:PartSearch()
end

function ShopCustomSkinLibv2Ctrl:PartSearch()
  local keyText = self.model:GetSearchKey()
  local curPartType = self.model.define.searchPartType
  self:ChangePartType(curPartType)
  standReportEvent("22", "SHOP_AVATAR_SHOP", "KeyUpSearch", "search", {standby1 = keyText})
end

function ShopCustomSkinLibv2Ctrl:addEventListener()
  if taskService and taskService.RegisterEvent then
    DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:addEventListener RegisterEvent", EnumGameEvent.TaskService_GetTaskStatus)
    TaskApi:SetRegisterInfo(TaskType.timeLimitRecharge, self)
    TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onTaskStatueEvent)
  end
end

local type_recharge = 13013
local type_consume = 10

function ShopCustomSkinLibv2Ctrl:onTaskStatueEvent(eventName, msg)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:onTaskStatueEvent eventName, msg = ", eventName, msg)
  local taskType = tostring(UserTaskReportType.UserTaskReportType_RechargeNew)
  self:UpdateCurrentModule()
end

function ShopCustomSkinLibv2Ctrl:SkinPartSelClick(obj, context)
  print("ShopCustomSkinLibv2Ctrl:SkinPartSelClick")
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrder", "click")
  GetInst("ShopConfig"):CommonSaveRedPointKeyByLogin(self.ShopCustomSkinLibv2SearchRedPointKey, 0)
  self:UpdateSearchRedPoint()
end

function ShopCustomSkinLibv2Ctrl:SkinPartSelChanged(obj, context)
  local selectIndex = self.view:getSkinPartSelIndex()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:SkinPartSelChanged selectIndex\239\188\154", selectIndex)
  local sortTypeList = self.model:GetSortType()
  local sortType = sortTypeList[selectIndex]
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:SkinPartSelChanged", self.view:GetSkinPartSelectType())
  self:SkinPartSelType(sortType)
  self.view:SetSkinPartSelectType(0)
end

function ShopCustomSkinLibv2Ctrl:SkinPartSelChanged_Bean()
  local curSortType = self.model:GetCurPartSortType()
  local targetType = self.model.define.sortBaseType.minibean
  local standby1 = 1
  if curSortType == targetType then
    local selectIndex = self.view:getSkinPartSelIndex()
    self:SkinPartSelType(selectIndex)
    self.view:SetSkinPartSelectType(0)
    standby1 = 0
  else
    self:SkinPartSelType(targetType)
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "BeanFilterButton", "click", {standby1 = standby1})
end

function ShopCustomSkinLibv2Ctrl:SkinPartSelChanged_Video()
  local curSortType = self.model:GetCurPartSortType()
  local targetType = self.model.define.sortBaseType.advertobtain
  local standby1 = 1
  if curSortType == targetType then
    local selectIndex = self.view:getSkinPartSelIndex()
    self:SkinPartSelType(selectIndex)
    self.view:SetSkinPartSelectType(0)
    standby1 = 0
  else
    self:SkinPartSelType(targetType)
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "ADFilterButton", "click", {standby1 = standby1})
end

function ShopCustomSkinLibv2Ctrl:SkinPartSelType(sortType)
  local curSortType = self.model:GetCurPartSortType()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:SkinPartSelType", sortType, curSortType)
  if sortType and sortType ~= curSortType then
    local sortText = self.model:GetSortText()
    if sortText[sortType] then
      standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrderList", "click", {
        standby1 = sortText[sortType]
      })
    end
    self.model:SetCurPartSortType(sortType)
    self.model:SortSkinPartDefs(sortType)
    self:FreshListView()
  else
  end
end

function ShopCustomSkinLibv2Ctrl:BtnColorClicked(obj, context)
  local blockIndex = obj:getCustomData()
  local state = self.view.widgets.color_panel_controler:getSelectedIndex()
  self.view.widgets.color_panel_controler:setSelectedIndex(state ~= 0 and 0 or blockIndex)
  self.model:SetCurColorBlockIndex(blockIndex)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTabType = self.model:GetCurPartType()
  local skinPart = tryOnSkinParts[partTabType]
  skinPart = skinPart or self.model:GetCurPartDef()
  if skinPart and skinPart.skin and skinPart.skin.Data and skinPart.skin.Data.DyeInfo and next(skinPart.skin.Data.DyeInfo) ~= nil then
    local dyeInfo = skinPart.skin.Data.DyeInfo
    if dyeInfo[blockIndex] and #dyeInfo[blockIndex] == 4 then
      self.model:SetColorBlockHSB(dyeInfo[blockIndex][2], dyeInfo[blockIndex][3], dyeInfo[blockIndex][4])
    else
      self.model:SetColorBlockHSB(0.5, 0.5, 0.5)
    end
  else
    self.model:SetColorBlockHSB(0.5, 0.5, 0.5)
  end
  self.view:ShowColorPanel(blockIndex, self.model:GetColorBlockHSB())
end

function ShopCustomSkinLibv2Ctrl:ChangePartColor(colortype, obj, context)
  local value = tonumber(obj:getValue())
  self.model:SetColorBlockHSBByType(colortype, value / 100)
  local hsb = self.model:GetColorBlockHSB()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTabType = self.model:GetCurPartType()
  local skinPart = tryOnSkinParts[partTabType]
  skinPart = skinPart or self.model:GetCurPartDef()
  local colorBlockIndex = 0
  local partColor = loadstring("return " .. skinPart.RGBA)()
  if partColor and 0 < #partColor and partColor[self.model:GetCurColorBlockIndex()] then
    colorBlockIndex = partColor[self.model:GetCurColorBlockIndex()][1]
  end
  self.view:ShowColorBlockBtns(skinPart)
  self.view:SetActorPartColor(hsb, skinPart.ModelID, skinPart.Part, colorBlockIndex)
end

function ShopCustomSkinLibv2Ctrl:RegisterAdTaskEvent(unregist)
  self:RegisterAvatarPurchaseEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatus, unregist)
  self:RegisterAvatarPurchaseEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfg, unregist)
  self:RegisterAvatarPurchaseEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts, unregist)
end

function ShopCustomSkinLibv2Ctrl:RegisterEvent(unregist)
  self:RegisterSimpleEvent(EnumGameEvent.Shop_Skin_Buy_Finish, self.OnSkinBuyFinish, unregist)
  self:RegisterSimpleEvent(EnumGameEvent.Shop_Skin_Take_Off, function(ctrl, event, data)
    local partDef = data.partDef
    self:TakeOffSkinPart(partDef)
    self:FreshListView()
  end, unregist)
end

function ShopCustomSkinLibv2Ctrl:RegisterAvatarPurchaseEvent(eventName, callback, unregist)
  local eventMgr = GetInst("eventMgr")
  local registerName = eventName .. "_" .. TaskType.avatarpurchase
  if unregist then
    eventMgr:unRegister(registerName, callback, self)
  else
    eventMgr:register(registerName, callback, self)
  end
end

function ShopCustomSkinLibv2Ctrl:RegisterSimpleEvent(eventName, callback, unregist)
  local eventMgr = GetInst("eventMgr")
  local registerName = eventName
  if unregist then
    eventMgr:unRegister(registerName, callback, self)
  else
    eventMgr:register(registerName, callback, self)
  end
end

function ShopCustomSkinLibv2Ctrl:ReqCfg()
  taskService:CreateTaskSendMsg(TaskType.avatarpurchase)
  taskService:SetGetTaskCfg()
  taskService:SendTaskMsg()
end

function ShopCustomSkinLibv2Ctrl:OnSkinBuyFinish(eventName, msg)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:OnSkinBuyFinish")
  if msg.isAvatarGroup then
    if getglobal("ShopCustomSkinSave"):IsShown() then
      GetInst("UIManager"):Close("ShopCustomSkinSave")
    end
    self:SaveSkin()
  end
  if msg.partIds and next(msg.partIds) then
    DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:OnSkinBuyFinish partids:", table.tostring(msg.partIds))
    for key, ModelID in pairs(msg.partIds) do
      if self.tryGainSkinPartRecordData and self.tryGainSkinPartRecordData[ModelID] then
        standReportEvent("22", "SHOP_AVATAR_SHOP", "Avatar", "success", self.tryGainSkinPartRecordData[ModelID])
      else
        DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:OnSkinBuyFinish self.tryGainSkinPartRecordData[ModelID] not find", ModelID)
      end
    end
  end
end

function ShopCustomSkinLibv2Ctrl:OnGetTaskStatus(eventName, msg)
  self.model:SetTaskStatus(msg.data)
  for key, value in pairs(msg.data) do
    if value.task_status ~= TaskStatueTreasureEnum.TaskRewardReceived then
      local condition = self.model:getTaskCondionById(value.task_id)
      local progress = self.model:getTaskProgressById(value.task_id)
      if tonumber(progress) >= tonumber(condition) and tonumber(progress) ~= 0 then
        self:ReqGetGift(value.task_id)
      end
    end
  end
  self:FreshListView()
end

function ShopCustomSkinLibv2Ctrl:OnGetTaskCfg(eventName, msg)
  self.model:SetTaskCfg(msg.data)
  self:FreshListView()
end

function ShopCustomSkinLibv2Ctrl:ReqGetGift(taskId)
  taskService:CreateTaskSendMsg(TaskType.avatarpurchase)
  taskService:SetReceiveGift(taskId)
  taskService:SendTaskMsg()
end

function ShopCustomSkinLibv2Ctrl:OnGetReceiveGifts()
  taskService:RefreshTaskStatus(TaskType.avatarpurchase)
  self:FreshListView()
end

function ShopCustomSkinLibv2Ctrl:GetCustomSkinPartDesc(partDef)
  local gameVersion = LuaInterface:getCltVersion()
  local Desc = ""
  if partDef then
    if partDef.Desc and partDef.Desc ~= "" then
      Desc = GetS(tonumber(partDef.Desc))
    else
      local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
      if itemDef then
        Desc = itemDef.Desc
      end
    end
  end
  return Desc
end

function ShopCustomSkinLibv2Ctrl:SkinPartShowDetails(isShow, partDef, targetNode)
  print("ShopCustomSkinLibv2Ctrl:SkinPartShowDetails isShow:", isShow)
  if isShow then
    local btn_worldpos = targetNode:localToGlobal({0, 0})
    print("Custom btn_worldpos", btn_worldpos)
    if partDef then
      local partName = ""
      if partDef.AstringID ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
        if itemDef then
          partName = itemDef.Name
        end
      end
      local Name = partName
      local Desc = self:GetCustomSkinPartDesc(partDef)
      local bShowIcon = true
      if partDef.Tag and partDef.Tag == 6 or partDef.Tag == 7 or partDef.Tag == 8 or partDef.CostType == self.define.costType.advert then
        bShowIcon = false
      end
      local btn_worldpos = targetNode:localToGlobal({0, 0})
      local startPos = {x = 770, y = 265}
      local offset = {}
      offset.x = btn_worldpos.x - startPos.x
      offset.y = btn_worldpos.y - startPos.y
      print("ShopCustomSkinLibv2Ctrl ShowAvatarTipsFrameEx btn_worldpos:", btn_worldpos.x, btn_worldpos.y)
      print("ShopCustomSkinLibv2Ctrl ShowAvatarTipsFrameEx offset:", offset.x, offset.y)
      ShowAvatarTipsFrameEx(offset, Name, partDef.CostType, partDef.Num, Desc, partDef.ownedTime, partDef.BeginTime, partDef.EndTime, bShowIcon, offset)
    end
  else
    getglobal("AvatarTipsFrame"):Hide()
  end
end

function ShopCustomSkinLibv2Ctrl:UpdateSearchRedPoint()
  local notShow = GetInst("ShopConfig"):CommonCheckRedPointCanShowKeyBylogin(self.ShopCustomSkinLibv2SearchRedPointKey)
  print("ShopCustomSkinLibv2Ctrl:UpdateSearchRedPoint notShow:", notShow)
  self.view:ShowSearchRedPoint(not notShow)
end

function ShopCustomSkinLibv2Ctrl:CheckTryOnBindSkinInfo()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local skip_id = 0
  local bg_url = ""
  local name_bg = ""
  for key, value in pairs(tryOnSkinParts) do
    if value.Background and value.Background ~= "" then
      bg_url = value.Background
    end
    if AvatarDefCsv and AvatarDefCsv.get and value.ModelID then
      local def = AvatarDefCsv:get(value.ModelID)
      if def then
        skip_id = def.relateSkin
        name_bg = def.nameIcon
      end
    end
  end
  self.view:RefreshBindSkinView(skip_id, name_bg)
  self.view:RefreshAvatarBg(bg_url)
end

function ShopCustomSkinLibv2Ctrl:BindSkinDetailBtnClicked()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  for key, value in pairs(tryOnSkinParts) do
    if AvatarDefCsv and AvatarDefCsv.get then
      local def = AvatarDefCsv:get(value.ModelID)
      if def then
        g_jump_ui_switch[36](tonumber(def.relateSkin))
        standReportEvent("2202", "SHOP_AVATAR_SHOP", "SkinCustomize", "click", {
          standby1 = value.ModelID or 0
        })
        break
      end
    end
  end
end

function ShopCustomSkinLibv2Ctrl:JumpWithModelID(ModelID)
  if ModelID then
    self:ClearSkinPart()
    local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(ModelID)
    self.view:TryOnSkinPart(customSkinDef)
    self.model:SetTryOnSkinPart(true, customSkinDef.Part, customSkinDef.ModelID)
    self:CheckTryOnBindSkinInfo()
    local curPartType = self.model:GetCurPartType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local index = 0
    for key, value in pairs(skinPartTypeDefs or {}) do
      if value.ModelID == ModelID then
        index = key
        break
      end
    end
    self.view:ScrollPartListView(index)
  end
end

function ShopCustomSkinLibv2Ctrl:SkinPartJumpBtnClicked(obj, context)
  local partIndex = obj:getCustomData()
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  self:ReportUseSkinPartClickEvent(partIndex, true, skinPartDef)
  if skinPartDef and skinPartDef.SkipType and skinPartDef.SkipID then
    g_jump_ui_switch[skinPartDef.SkipType](skinPartDef.SkipID)
  end
end

function ShopCustomSkinLibv2Ctrl:RefreshTodayTotalADPlayTimes(finishCall)
  local cfg = GetInst("ShopDataManager"):GetADPlayTimesConfig()
  if not cfg or self.model:IsPCMode() then
    self.view:SetTodayTotalADPlayTimes(nil)
    return
  end
  GetInst("ShopDataManager"):GetAvatarADGainPlayCount(function(adPlayData, avatarCountList)
    local totalCount = adPlayData and adPlayData.total or cfg.adslimit
    local avatarCountList = adPlayData and adPlayData.list or {}
    self.view:SetTodayTotalADPlayTimes(totalCount, cfg.adslimit)
    if finishCall then
      finishCall()
    end
    if cfg and cfg.avts and #cfg.avts > 0 then
      self.enableCycleUpdateAvatarRemainTime = true
    end
  end, true)
end

function ShopCustomSkinLibv2Ctrl:StartAdPlayWait()
  local timeCount = 0
  local maxTime = 3
  print("AdPlayWait StartAdPlayWait:")
  self:StopAdPlayWait()
  self.adPlayStatus = self.enum_ADPlayStatus.Playing
  self.AdPlayWait = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function()
    timeCount = timeCount + 1
    print("AdPlayWait  Scheduler timeCount:", timeCount, maxTime)
    if timeCount >= maxTime then
      self:StopAdPlayWait()
      self.adPlayStatus = self.enum_ADPlayStatus.Idle
    end
  end, 1, maxTime + 1, 1)
end

function ShopCustomSkinLibv2Ctrl:StopAdPlayWait()
  print("AdPlayWait StopAdPlayWait:", gDebugTraceback())
  if self.AdPlayWait then
    GetInst("MiniUIScheduler"):unreg(self.AdPlayWait)
    self.AdPlayWait = nil
  end
end

function ShopCustomSkinLibv2Ctrl:CheckOldFrameIsShow()
  local frameName = {
    "ShopFriendGiftBestowalTitleFrame",
    "ShopCustomSkinSave"
  }
  for index, value in ipairs(frameName) do
    if getglobal(value) and getglobal(value):IsShown() then
      return false
    end
  end
  return true
end

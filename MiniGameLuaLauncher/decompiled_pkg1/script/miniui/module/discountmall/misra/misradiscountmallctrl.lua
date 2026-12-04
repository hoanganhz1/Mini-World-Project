local MisraDiscountMallCtrl = Class("MisraDiscountMallCtrl", ClassList.UIBaseCtrl)

function MisraDiscountMallCtrl:Create(param)
  return ClassList.MisraDiscountMallCtrl.new(param)
end

function MisraDiscountMallCtrl:Init(param)
  self.super:Init(param)
  self.define.first = false
  self.define.shopId = 5
  self.define.skinMax = 6
  self.define.modelView = {
    actorRotateAngle = 155,
    actorScale = 1,
    cameraWidthFov = 35,
    cameraLookAt = {
      0,
      220,
      -1000,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      40,
      -260
    },
    soundPath = "sounds/skin/%s.ogg"
  }
  self.define.boxType = {
    [1] = 1,
    [2] = 0,
    [3] = 1,
    [4] = 0,
    [5] = 1,
    [6] = 0
  }
  self.define.boxAnimName = {
    [0] = {
      [0] = "dakai_Hui_You",
      [1] = "dakai_lv_You",
      [2] = "dakai_Lan_You",
      [3] = "dakai_zi_You",
      [4] = "dakai_Huang_You"
    },
    [1] = {
      [0] = "dakai_Hui_Zuo",
      [1] = "dakai_Lv_Zuo",
      [2] = "dakai_Lan_Zuo",
      [3] = "dakai_zi_Zuo",
      [4] = "dakai_Huang_Zuo"
    }
  }
  self.define.discountQuality = {
    [0] = {max = 20},
    [1] = {max = 40},
    [2] = {max = 70},
    [3] = {max = 90},
    [4] = {max = 100}
  }
  self:InitEvent()
end

function MisraDiscountMallCtrl:InitEvent()
  self.get_discountmall_records_event = nil
  self.fresh_discountmall_record_event = nil
  self.get_discountmall_config_event = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, "get_discountmall_records")
  self.get_discountmall_records_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "get_discountmall_records", function(context)
    self:InitModel(context)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "fresh_discountmall_record")
  self.fresh_discountmall_record_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "fresh_discountmall_record", function(context)
    local param = context:GetParamData()
    local index = param.index
    local id = param.id
    local dataMgr = GetInst("DiscountMallDataManager")
    local data = dataMgr:getDiscountMallData()
    local groupData = data.msl_data.card_group_list
    local cardData = groupData[id].group_list[index]
    local goodsConfig = dataMgr:getMisraDiscountGoodsByGoodsId(cardData.skin_id)
    if goodsConfig then
      local price = goodsConfig.goods_price - math.floor(cardData.discount / 100 * goodsConfig.goods_price)
      local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
      self:StandReport("MALL_PAGE", "OpenBox", "success", {
        act_id = actid,
        extra_id = id,
        extra_id_type = "groupid",
        slot = index,
        standby1 = cardData.skin_id,
        standby2 = cardData.quality,
        standby3 = cardData.discount,
        standby4 = price
      })
    end
    self.view:ShowModelItem(cardData, index)
    local isAllOpen = true
    local groupNum = GetInst("DiscountMallDataManager"):getMisraDiscountGroupNum()
    for i = 1, self.define.skinMax do
      local data = groupData[id].group_list[i]
      if data and data.skin_id == 0 then
        isAllOpen = false
      end
    end
    self.view:setBtnState(isAllOpen, data.msl_data.index ~= -1)
    if data.msl_data.index ~= -1 then
      self:SetAgainBtnState(false)
    else
      self:SetAgainBtnState(isAllOpen and id == #groupData)
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "get_discountmall_config")
  self.get_discountmall_config_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "get_discountmall_config", function(context)
    local dataMgr = GetInst("DiscountMallDataManager")
    local conf = dataMgr:getMisraDiscountLuaguage()
    if conf then
      if get_game_lang() == gb_enumLang.LANGUAGE_ARA then
      else
        self.view.widgets.title:setAutoSize(0)
        self.view.widgets.title:setSize(329, 141)
      end
      self.view.widgets.title:setText(GenerateUBBStr(conf.name))
    end
    self:ShowTimer()
  end)
end

function MisraDiscountMallCtrl:SetAgainBtnState(isVisable)
  if not isVisable then
    MiniLog("SetAgainBtnState", gDebugTraceback())
  end
  local isAllOpen = true
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local groupIndex = self.model:getCurGroupIndex()
  local groupData = data.msl_data.card_group_list
  for i = 1, self.define.skinMax do
    local data = groupData[groupIndex].group_list[i]
    if data and data.skin_id == 0 then
      isAllOpen = false
    end
  end
  if not isAllOpen then
    isVisable = false
  end
  local BuyInfoCanNextGroup = self:GetBuyInfoCanNextGroup()
  if not BuyInfoCanNextGroup then
    isVisable = false
  end
  self.view:setAgainBtnVisible(isVisable)
  if isVisable then
    local dataMgr = GetInst("DiscountMallDataManager")
    local groupMax = dataMgr:getMisraDiscountGroupMax() or 0
    local curGroup = self.model:getCurGroupIndex()
    local conSumeConfig = dataMgr:getMisraDiscountGroupConsumeByGroupId(curGroup + 1)
    if conSumeConfig then
      local haveAdvert = false
      local haveCost = false
      if conSumeConfig.ad_id and conSumeConfig.ad_id ~= 0 and not GetClientInfo():isPC() then
        haveAdvert = true
      end
      if conSumeConfig.currency_num and conSumeConfig.currency_num ~= 0 then
        haveCost = true
      end
      if haveAdvert and haveCost then
        self.view:setIsAdvert(self.view.widgets.advert_isAdevert, true)
        self.view:setIsAdvert(self.view.widgets.again_isAdvert, false)
        self.view:setIsFree(self.view.widgets.again_isFree, false)
        self.view:setAgainCost(conSumeConfig.currency_num)
        self.view:setCostCounts(true)
      else
        self.view:setIsAdvert(self.view.widgets.again_isAdvert, haveAdvert)
        self.view:setIsFree(self.view.widgets.again_isFree, not haveCost)
        self.view:setAgainCost(conSumeConfig.currency_num)
        self.view:setCostCounts(false)
      end
      self.view:setAdvertBtnVisible(haveAdvert)
    end
    if groupMax <= curGroup then
      local str = GetS(55681)
      self.view:setIsFree(self.view.widgets.again_isFree, true)
      self.view:setAgainText(self.view.widgets.again_title, str)
      self.view:setAgainText(self.view.widgets.advert_title, str)
      self.view:setCostCounts(false)
    else
      local str = GetS(55680) .. "(%d/%d)"
      local formatstr = string.format(str, curGroup, groupMax)
      self.view:setAgainText(self.view.widgets.again_title, formatstr)
      self.view:setAgainText(self.view.widgets.advert_title, formatstr)
    end
  else
    self.view:setAdvertBtnVisible(false)
  end
end

function MisraDiscountMallCtrl:GetBuyInfoCanNextGroup()
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local allGroupData = data.msl_data.card_group_list
  for _, groupData in ipairs(allGroupData) do
    for _, data in ipairs(groupData.group_list) do
      if data.is_buy then
        return false
      end
    end
  end
  return true
end

function MisraDiscountMallCtrl:RemoveEvent()
  if self.get_discountmall_records_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "get_discountmall_records", self.get_discountmall_records_event)
    self.get_discountmall_records_event = nil
  end
  if self.fresh_discountmall_record_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "fresh_discountmall_record", self.fresh_discountmall_record_event)
    self.fresh_discountmall_record_event = nil
  end
  if self.get_discountmall_config_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "get_discountmall_config", self.get_discountmall_config_event)
    self.get_discountmall_config_event = nil
  end
end

function MisraDiscountMallCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    self:ShowTimer()
  end, 1, -1, nil, false)
end

function MisraDiscountMallCtrl:ShowTimer()
  local isLocal, startTime, endTime = GetInst("DiscountMallDataManager"):getMisraDiscountMallTime()
  if startTime and endTime then
    local curTime
    if isLocal == 1 then
      curTime = getServerTime() + GameZoneCsv:getTimeZone(get_game_country()) * 60
    else
      curTime = getServerTime() or os.time()
    end
    local day, hour, minute = GetDayTime(endTime - curTime)
    self.view:ShowTimer(GenerateUBBStr(GetS(612, day, hour, minute)))
    local d = GetS(55676)
    local h = GetS(55677)
    local m = GetS(55678)
    local tm, timer
    if day or 1 < hour then
      tm = day .. " " .. d .. hour .. " " .. h
      timer = GetS(55675, tm)
    end
    if day == 0 and hour < 1 and 0 < minute then
      tm = hour .. " " .. h .. minute .. " " .. m
      timer = GetS(55675, tm)
    end
    if day == 0 and hour == 0 and minute <= 1 then
      timer = GetS(55679)
    end
    self.view:ShowTimer(GenerateUBBStr(timer))
  end
end

function MisraDiscountMallCtrl:unRegisterScheduler()
  if self.schedHandler then
    GetInst("MiniUIScheduler"):unreg(self.schedHandler)
    self.schedHandler = nil
  end
end

function MisraDiscountMallCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
end

function MisraDiscountMallCtrl:RegEvent()
end

function MisraDiscountMallCtrl:UnRegEvent()
end

function MisraDiscountMallCtrl:Refresh()
  self.super:Refresh()
  self:registerScheduler()
  GetInst("DiscountMallDataManager"):clearDiscountMallData()
  GetInst("DiscountMallInterface"):ReqDisCountMallConfig()
end

function MisraDiscountMallCtrl:InitModel(context)
  local param = context:GetParamData()
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local conf = dataMgr:getMisraDiscountLuaguage()
  if conf then
    if get_game_lang() == gb_enumLang.LANGUAGE_ARA then
    else
      self.view.widgets.title:setAutoSize(0)
      self.view.widgets.title:setSize(329, 141)
    end
    self.view.widgets.title:setText(GenerateUBBStr(conf.name))
  end
  local groupData = data.msl_data.card_group_list
  self.view:setMainView(groupData and next(groupData))
  if param.getRecord then
    self:PlayStartEffect()
  end
  if groupData and next(groupData) then
    local length = #groupData
    local index = length
    if data.msl_data.index ~= -1 then
      index = data.msl_data.index + 1
    end
    self.model:setCurGroupIndex(index)
    local cardData = groupData[index].group_list
    local isAllOpen = true
    local isOpen = false
    if param.allOpen then
      self.view:ResetAllOpenIndex()
    end
    if param.allOpen then
      self.view.widgets.all_screen:setVisible(true)
    end
    for i = 1, self.define.skinMax do
      local data = cardData[i]
      if data and data.skin_id == 0 then
        isAllOpen = false
      else
        isOpen = true
      end
      self.view:ShowModelItem(data, i, param.buyItem, param.allOpen)
    end
    if not isOpen and #groupData <= 1 and not getkv("misradiscount_first_view_show") then
      self.view:ShowFinger(1)
      setkv("misradiscount_first_view_show", true)
    end
    if param.allOpen then
      self.view:CloseAllOpenAllScreen()
    end
    local hasBuy = data.msl_data.index ~= -1
    self.view:setBtnState(isAllOpen, hasBuy)
    self.view:setBuyTipsVisible(hasBuy)
    self:SetAgainBtnState(isAllOpen and index == #groupData)
    self:CheckLeftRightBtnState(groupData, index, hasBuy)
  end
end

function MisraDiscountMallCtrl:Btn_changeGroupClick(obj, context, index)
  self.model:setCurGroupIndex(index)
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local groupData = data.msl_data.card_group_list
  local cardData = groupData[index].group_list
  local isAllOpen = true
  if cardData then
    for i = 1, self.define.skinMax do
      local data = cardData[i]
      if data and data.skin_id == 0 then
        isAllOpen = false
      end
      self.view:ShowModelItem(data, i)
    end
  end
  self:PlayStartEffect()
  self.view:setBtnState(isAllOpen, data.msl_data.index ~= -1)
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  self:StandReport("MAIN_PAGE", "ViewOtherGroup", "click", {
    act_id = actid,
    extra_id = index,
    extra_id_type = "groupid"
  })
  self.view:HideFinger()
  self:CheckLeftRightBtnState(groupData, index, data.msl_data.index ~= -1)
  if data.msl_data.index ~= -1 then
    self:SetAgainBtnState(false)
  else
    self:SetAgainBtnState(isAllOpen and index == #groupData)
  end
end

function MisraDiscountMallCtrl:CheckLeftRightBtnState(groupData, index, isBuy)
  if isBuy then
    self.view:SetLeftBtnVisible(false)
    self.view:SetRightBtnVisible(false)
  else
    local leftVisible = 1 < index and 1 < #groupData
    if leftVisible and not getkv("misradiscount_first_leftbtn_show") then
      self.view:ShowFinger(2)
      setkv("misradiscount_first_leftbtn_show", true)
    end
    self.view:SetLeftBtnVisible(leftVisible)
    self.view:SetRightBtnVisible(index < #groupData)
  end
end

function MisraDiscountMallCtrl:Reset()
  self.super:Reset()
  self:RemoveEvent()
  self:unRegisterScheduler()
  self:UnRegEvent()
end

function MisraDiscountMallCtrl:PlayRoleSkinSound(soundPath)
  if self.roleSkinSoundThread then
    return
  end
  GetMusicManager():PlayBGMSound2D2DControl(soundPath, 1, false)
  GetMusicManager():SetMusicPause(true)
  self:CheckRoleSkinSoundPlaying(function()
    self:StopRoleSkinSound()
  end)
end

function MisraDiscountMallCtrl:StopRoleSkinSound()
  GetMusicManager():PlayBGMSound2D2DControl("", 1, false)
  GetMusicManager():SetMusicPause(false)
  if self.roleSkinSoundThread then
    threadpool:kick(self.roleSkinSoundThread)
    self.roleSkinSoundThread = nil
  end
end

function MisraDiscountMallCtrl:CheckRoleSkinSoundPlaying(finishCall)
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

function MisraDiscountMallCtrl:DetachAllActorBody()
  for index = 1, self.define.skinMax do
    self.view:DetachActorBody(index)
  end
end

function MisraDiscountMallCtrl:Btn_boxClick(obj, context, index)
  self.view:HideFinger()
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local groupIndex = self.model:getCurGroupIndex()
  local cardData = data.msl_data.card_group_list[groupIndex].group_list
  if cardData[index].skin_id == 0 then
    self.view:HideBoxByIndex(index)
    GetInst("DiscountMallInterface"):randomDiscount(false, groupIndex, index)
  end
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  self:StandReport("MALL_PAGE", "OpenBox", "click", {
    act_id = actid,
    extra_id = groupIndex,
    extra_id_type = "groupid",
    slot = index,
    standby1 = cardData[index].discount,
    standby2 = cardData[index].quality
  })
end

function MisraDiscountMallCtrl:Btn_modelClick(obj, context, index)
  local data = GetInst("DiscountMallDataManager"):getDiscountMallData()
  local groupIndex = self.model:getCurGroupIndex()
  local cardData = data.msl_data.card_group_list[groupIndex].group_list
  if cardData[index].skin_id ~= 0 then
    local itemDef = ItemDefCsv:get(cardData[index].skin_id)
    local skinId = itemDef.ShowId
    local shopId = GetInst("DiscountMallDataManager"):getMisraDiscountShopId()
    local buyInfo = {
      group_id = groupIndex,
      group_index = index,
      shop_id = shopId
    }
    GetInst("UIManager"):Open("ShopSkinDisplay", {
      skinId = skinId,
      tabType = 2,
      from = "MisraDiscountMall",
      buyInfo = buyInfo
    })
    ShopJumpTabView()
    GetInst("UIManager"):Close("Shop")
  end
  self.view:HideFinger()
end

function MisraDiscountMallCtrl:Btn_buyClick(obj, context, index)
  local function callback(btnname, callbackData)
    if btnname == "left" then
      callbackData.standby4 = nil
      
      self:StandReport("BUY_POP_UP", "Cancel", "click", callbackData)
    end
    if btnname == "right" then
      callbackData.standby4 = nil
      self:StandReport("BUY_POP_UP", "Confirm", "click", callbackData)
      local groupIndex = self.model:getCurGroupIndex()
      GetInst("DiscountMallInterface"):buyDiscountGoods(groupIndex, index, callbackData)
    end
  end
  
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local groupIndex = self.model:getCurGroupIndex()
  local cardData = data.msl_data.card_group_list[groupIndex].group_list
  local goodsConfig = dataMgr:getMisraDiscountGoodsByGoodsId(cardData[index].skin_id)
  local price = goodsConfig.goods_price - math.floor(cardData[index].discount / 100 * goodsConfig.goods_price)
  local cointType = dataMgr:getMisraDiscountCostType()
  local cost = ""
  if cointType.id == 10000 then
    cost = price .. GetS(55125)
  elseif cointType.id == 10002 then
    cost = price .. GetS(55131)
  elseif cointType.id == 10009 then
    cost = price .. GetS(23042)
  end
  local hasNum = 0
  local needNum = price
  local itemDef = ItemDefCsv:get(cardData[index].skin_id)
  local skinId = itemDef.ShowId
  local skinDef = RoleSkinCsv:get(skinId)
  local str = GetS(55683, cost, skinDef.Name)
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  local reportData = {
    act_id = actid,
    extra_id = groupIndex,
    extra_id_type = "groupid",
    standby1 = cardData[index].skin_id,
    standby2 = cardData[index].discount,
    standby3 = price,
    standby4 = #data.msl_data.card_group_list
  }
  self:StandReport("MALL_PAGE", "Buy", "click", reportData)
  if cointType.id == E_TokenMallCoinId.MiniCoin then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum > hasNum then
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      
      local function invokeRecharge(btnName, cost)
        NotEnoughMiniCoinCharge(btnName, cost)
        local apiId = GetClientInfo():getApiId()
        if apiId == 999 or btnName ~= "right" or GetClientInfo():isPC() then
        end
      end
      
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, invokeRecharge, cost, 1)
      return
    end
  elseif cointType.id == E_TokenMallCoinId.MiniBean then
    local state = CheckMiniBean(needNum)
    if state == 0 then
      ShowGameTips(GetS(4775), 3)
      getglobal("BeanConvertFrame"):Show()
      return
    end
  end
  StoreMsgBox(5, str .. GetS(55684), GetS(55682), -4, price, price, nil, callback, reportData)
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  self:StandReport("BUY_POP_UP", "-", "view", {
    act_id = actid,
    extra_id = groupIndex,
    extra_id_type = "groupid"
  })
end

function MisraDiscountMallCtrl:Btn_useClick(obj, context, index)
  local data = GetInst("DiscountMallDataManager"):getDiscountMallData()
  local groupIndex = self.model:getCurGroupIndex()
  local cardData = data.msl_data.card_group_list[groupIndex].group_list
  local itemDef = ItemDefCsv:get(cardData[index].skin_id)
  local skinId = itemDef.ShowId
  local skinDef = RoleSkinCsv:get(skinId)
  if threadpool.running then
    self:UseSkin(skinDef)
  else
    local isCallFnc = false
    threadpool:work(function()
      if not isCallFnc then
        isCallFnc = true
        self:UseSkin(skinDef)
      end
    end)
  end
end

function MisraDiscountMallCtrl:UseSkin(skinDef)
  local isUsed = false
  local curUseSkinId = AccountManager:getRoleSkinModel()
  isUsed = curUseSkinId == skinDef.ID
  
  local function resetHeadIcon()
    local headPath = getkv("head_pic_cache")
    if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
      SetMiniLobbyRoleInfoIcon(headPath)
      HeadCtrl:UseNewHead(1, headPath)
    else
      local index = GetHeadIconIndex()
      SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
      ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
      t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
      HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
    end
  end
  
  local function use(skinDef, skinId)
    if ClientCurGame and ClientCurGame:isInGame() then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
      end
      UpdataActionShow()
    end
    local tips = 0
    if skinId == 0 then
      tips = 614
      ShowGameTips(GetS(tips))
    else
      tips = 615
      ShowGameTipsWithoutFilter(GetS(tips, skinDef.Name))
    end
    local data = GetInst("DiscountMallDataManager"):getDiscountMallData()
    local groupData = data.msl_data.card_group_list
    if groupData and next(groupData) then
      local index = self.model:getCurGroupIndex()
      local cardData = groupData[index].group_list
      for i = 1, self.define.skinMax do
        local data = cardData[i]
        if data and data.skin_id ~= 0 then
          local itemDef = ItemDefCsv:get(data.skin_id)
          if itemDef then
            self.view:setBuyBtnText(i, skinId == itemDef.ShowId)
          end
        end
      end
    end
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
      if skinId == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(1)
      elseif skinDef.HeadFrames then
        GetInst("ShopService"):UseChangeSkinHeadFrame(skinDef.HeadFrames)
      end
    else
      resetHeadIcon()
    end
  end
  
  if isUsed then
    if AccountManager:useRoleSkinModel(0) then
      use(skinDef, 0)
    end
  elseif AccountManager:useRoleSkinModel(skinDef.ID) then
    use(skinDef, skinDef.ID)
  else
    ShowGameTips(GetS(3865))
  end
end

function MisraDiscountMallCtrl:Btn_startClick()
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  if data and next(data) then
    local groupData = data.msl_data.card_group_list
    if groupData and next(groupData) then
      self.view:setMainView(true)
    else
      local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
      self:StandReport("MAIN_PAGE", "Invitation", "click", {act_id = actid})
      GetInst("DiscountMallInterface"):addDiscountGroup()
    end
  end
  self:PlayStartEffect()
end

function MisraDiscountMallCtrl:Btn_closeClick(obj, context)
  if GetInst("MiniUIManager"):IsShown("MisraDiscountMallAutoGen") then
    GetInst("MiniUIManager"):CloseUI("MisraDiscountMallAutoGen")
  end
end

function MisraDiscountMallCtrl:Btn_infoClick(obj, context)
  local conf = GetInst("DiscountMallDataManager"):getMisraDiscountLuaguage()
  local str = ""
  if conf then
    str = conf.description
  end
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = DefMgr:getStringDef(41072),
    textContent = GenerateUBBStr(str)
  })
end

function MisraDiscountMallCtrl:Btn_advertClick(obj, context)
  local dataMgr = GetInst("DiscountMallDataManager")
  local groupMax = dataMgr:getMisraDiscountGroupMax() or 0
  local curGroup = self.model:getCurGroupIndex()
  if groupMax <= curGroup then
    ShowGameTips(GetS(55681))
    return
  end
  local conSumeConfig = dataMgr:getMisraDiscountGroupConsumeByGroupId(curGroup + 1)
  if conSumeConfig then
    local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
    self:StandReport("MALL_PAGE", "SwitchGroup", "click", {
      act_id = actid,
      extra_id = curGroup,
      extra_id_type = "groupid",
      standby1 = 1,
      standby2 = conSumeConfig.currency_num
    })
    if conSumeConfig.ad_id and conSumeConfig.ad_id ~= 0 and not GetClientInfo():isPC() then
      self:PlayAdvert(conSumeConfig.ad_id)
    end
  end
end

function MisraDiscountMallCtrl:Btn_againClick(obj, context)
  local dataMgr = GetInst("DiscountMallDataManager")
  local groupMax = dataMgr:getMisraDiscountGroupMax() or 0
  local curGroup = self.model:getCurGroupIndex()
  if groupMax <= curGroup then
    ShowGameTips(GetS(55681))
    return
  end
  local conSumeConfig = dataMgr:getMisraDiscountGroupConsumeByGroupId(curGroup + 1)
  if conSumeConfig then
    local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
    self:StandReport("MALL_PAGE", "SwitchGroup", "click", {
      act_id = actid,
      extra_id = curGroup,
      extra_id_type = "groupid",
      standby1 = conSumeConfig.currency_id == E_TokenMallCoinId.MiniCoin and 2 or 3,
      standby2 = conSumeConfig.currency_num
    })
    local hasNum = 0
    local needNum = conSumeConfig.currency_num
    if conSumeConfig.currency_id == E_TokenMallCoinId.MiniCoin then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      if needNum > hasNum then
        local lackNum = needNum - hasNum
        local cost, buyNum = GetPayRealCost(lackNum)
        local text = GetS(453, cost, buyNum)
        
        local function invokeRecharge(btnName, cost)
          NotEnoughMiniCoinCharge(btnName, cost)
          local apiId = GetClientInfo():getApiId()
          if apiId == 999 or btnName ~= "right" or GetClientInfo():isPC() then
          end
        end
        
        StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, invokeRecharge, cost)
        return
      end
    elseif conSumeConfig.currency_id == E_TokenMallCoinId.MiniBean then
      local state = CheckMiniBean(needNum)
      if state == 0 then
        ShowGameTips(GetS(4775), 3)
        getglobal("BeanConvertFrame"):Show()
        return
      end
      hasNum = AccountManager:getAccountData():getMiniBean()
    end
    GetInst("DiscountMallInterface"):addDiscountGroup()
  end
end

function MisraDiscountMallCtrl:Btn_shareClick(obj, context)
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local groupId = self.model:getCurGroupIndex()
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  self:StandReport("MALL_PAGE", "ActivityShare", "click", {
    act_id = actid,
    extra_id = groupId,
    extra_id_type = "groupid"
  })
  self:ReqSnap()
end

function MisraDiscountMallCtrl:ReqSnap()
  SnapshotForShare:requestSaveSnapshot(1)
  local filepath = "SnapshotForShare" .. ".png"
  local svrtime = AccountManager:getSvrTime()
  filepath = "SnapshotForShare" .. svrtime .. ".png"
  local sharePath = filepath
  if not GetClientInfo():isPC() or Android:IsAndroidChannel() then
    sharePath = "data/" .. filepath
    filepath = "./data/" .. filepath
  end
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  threadpool:work(function()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        if SnapshotForShare:saveSnapshot(filepath) then
          ShareToDynamic:SetPicName(filepath)
          t_share_data.imgPath = filepath
          self:DealSnapEnd(sharePath)
          break
        end
        Log("saveSnapshot err")
        break
      end
      threadpool:wait(0.1)
      i = i + 1
    end
  end)
end

function MisraDiscountMallCtrl:DealSnapEnd(sharePath)
  local miniUIManager = GetInst("MiniUIManager")
  local shareData = ns_version and ns_version.misrashop_shareinfo_config
  shareData.showPic = sharePath
  shareData.picture = nil
  local cfg = CanViewActivity:GetCfgById(1082)
  local act_id = CanViewActivity:GetCfgJumpUrl(cfg)
  local sceneID = "93"
  miniUIManager:OpenUI("commonShare", "miniui/miniworld/commonShare", "MiniUICommonShareAutoGen", {
    shareScene = "WorldCup",
    shareData = shareData,
    reportSceneId = sceneID,
    act_id = act_id
  })
end

function MisraDiscountMallCtrl:Btn_allopenClick(obj, context)
  local groupId = self.model:getCurGroupIndex()
  GetInst("DiscountMallInterface"):randomDiscount(true, groupId)
  self.view:HideFinger()
  local dataMgr = GetInst("DiscountMallDataManager")
  local data = dataMgr:getDiscountMallData()
  local cardData = data.msl_data.card_group_list[groupId].group_list
  local standby = ""
  for key, value in ipairs(cardData) do
    if value.skin_id == 0 then
      standby = standby .. value.discount
      if key ~= #cardData then
        standby = standby .. ","
      end
    end
  end
  local actid = tostring(1092) .. dataMgr:getMisraDiscountShopId()
  self:StandReport("MALL_PAGE", "OpenAll", "click", {
    act_id = actid,
    extra_id = groupId,
    extra_id_type = "groupid",
    standby1 = standby
  })
end

function MisraDiscountMallCtrl:StandReport(cID, oID, event, eventTb)
  standReportEvent(93, cID, oID, event, eventTb)
end

function MisraDiscountMallCtrl:PlayAdvert(adPosition)
  local function OnPlayAd()
    local ad_platform_id = 0
    
    local function adPlaySuccess()
      if not IsAdUseNewLogic(adPosition) then
        local adPlatform = {platform_id = ad_platform_id}
        local code, result = AccountManager:ad_finish(adPosition, adPlatform)
      end
      GetInst("DiscountMallInterface"):addDiscountGroup(true)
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
  
  local isLoaded = false
  if IsAdUseNewLogic(adPosition) then
    isLoaded = ad_data_new.getAdLoadStatus(adPosition)
  else
    isLoaded = t_ad_data.getAdLoadStatus(adPosition)
  end
  if isLoaded then
    OnPlayAd()
  else
    ShowGameTips(GetS(4977))
  end
end

function MisraDiscountMallCtrl:PlayStartEffect()
  local start = 0
  if not self.define.first then
    start = 13
    self.define.first = true
  end
  self.view.widgets.all_screen:setVisible(true)
  self.view.widgets.start_effect:setVisible(true)
  self.view.widgets.start_effect:setPlaySettings(start, -1, 1, -1, function()
    self.view.widgets.start_effect:setVisible(false)
    self.view.widgets.all_screen:setVisible(false)
  end)
  self.view.widgets.start_effect:setPlaying(true)
end

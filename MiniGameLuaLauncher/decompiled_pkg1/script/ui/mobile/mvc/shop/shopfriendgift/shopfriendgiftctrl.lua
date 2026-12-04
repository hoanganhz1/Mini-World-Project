local ShopFriendGiftCtrl = Class("ShopFriendGiftCtrl", ClassList.UIBaseCtrl)

local function MakeUrl(server)
  local builder = {
    url = server,
    authparams = nil,
    addpath = function(self, _path)
      self.url = self.url .. _path
      return self
    end,
    addparam = function(self, name, value, url_escape)
      if value == nil then
        return self
      end
      value = url_escape and gFunc_urlEscape(value) or value
      local param = tostring(name) .. "=" .. value
      if self.authparams then
        self.authparams = self.authparams .. "&" .. param
      else
        self.authparams = param
      end
      return self
    end,
    finish = function(self)
      if self.authparams then
        self.url = self.url .. "&" .. self.authparams .. "&" .. http_getS1()
      end
      return self.url
    end
  }
  return builder
end

function ShopFriendGiftCtrl:Create(param)
  return ClassList.ShopFriendGiftCtrl.new(param)
end

function ShopFriendGiftCtrl:Init(param)
  self.define.FrameType = {
    INIT = 0,
    BESTOWAL = 1,
    BLESSINGTIPS = 2,
    WANTGIFT = 3,
    WANTGIFTTIPS = 4
  }
  self.define.CostType = {coin = 2}
  self.define.CostName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.CostID = {coin = 10002, bean = 10000}
  self.define.UIConfig = {
    [self.define.FrameType.BESTOWAL] = {
      Title = GetS(30151),
      Type = self.define.FrameType.BESTOWAL
    },
    [self.define.FrameType.BLESSINGTIPS] = {
      Title = GetS(30158),
      Type = self.define.FrameType.BLESSINGTIPS,
      Tips = {
        [1] = GetS(30161),
        [2] = GetS(30162),
        [3] = GetS(30163)
      }
    },
    [self.define.FrameType.WANTGIFT] = {
      Title = GetS(30185),
      Type = self.define.FrameType.BESTOWAL
    },
    [self.define.FrameType.WANTGIFTTIPS] = {
      Title = GetS(30188),
      Type = self.define.FrameType.BLESSINGTIPS,
      Tips = {
        [1] = 30189,
        [2] = 30190,
        [3] = 30191,
        [4] = 30192
      }
    }
  }
  self.define.ActorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -700,
      0,
      100,
      0
    },
    actorPosition = {
      0,
      0,
      0
    },
    actorScale = 1.2,
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg",
    customBodyID = 4001
  }
  self.define.GiftLimit = {BeFriendCountTime = 5, HomeTreeLive = 2}
  self.define.TipsStr = {
    SendOK = 30167,
    MiniNum = 4714,
    NotFound = 30153,
    MiniCoinLack = 30166,
    PurchaseConfirm = 3802,
    TotalPrices = 30052,
    SkinCen = 3801,
    CustomCen = 9254,
    FriendTimeLack = 30156,
    HomeTreeLiveLack = 30157,
    From = 30159,
    HadGiveAwaySkin = 30261,
    SendMailOK = 30262
  }
  self.define.enterType = {mail = 1}
  self.define.wantSkinPirce = 0
  self.define.RequestDemandSkinCode = {
    OK = 0,
    DEMAND_LIMIT_DAILY = -13,
    DEMAND_SAMEUIN_ERROR = -14,
    DEMAND_MONEY_LIMIT_MOUTH = -15,
    DEMAND_REFUSE_SENDMAIL = -16
  }
  self.define.ShareFriendPayCode = {
    OK = 0,
    DEMAND_LIMIT_DAILY = -13,
    DEMAND_MONEY_LIMIT_MOUTH = -15
  }
  self.define.ShareFriendPayUrl = {
    wechat = "http://notice.pay.mini1.cn:802/bi_agent_CommonWechatOfficeGamepc.php?type=wechat&out_trade_no=%s&fee=%s&ip=0&sign=%s&goods_id=%d&goods_name=%s",
    alipay = "http://notice.pay.mini1.cn:802/alipayfacepc/f2fpay/qrpay_pc.php?out_trade_no=%s&total_amount=%.2f&sign=%s&goods_id=%d&goods_name=%s"
  }
end

function ShopFriendGiftCtrl:Start()
end

function ShopFriendGiftCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam then
    self.model:SetGiftData(incomingParam.Data)
    self.model:SetFrameType(incomingParam.frameType)
    self.model:SetGiftType(incomingParam.giftType)
    self.define.buyConfig = incomingParam.buyConfig
    self.define.groupCfg = incomingParam.groupCfg
  end
  self:registerEvent()
  self.model:SetBlessingTipsIndex(1)
  UpMyFriendsBrief()
  local frienUin = self.model:GetSendTargetFriendUin()
  local frameType = self.model:GetFrameType()
  local giftType = self.model:GetGiftType()
  local giftData = self.model:GetGiftData()
  self.model:SetByKey("itemNum", 1)
  local skininfo
  if frameType == self.define.FrameType.BESTOWAL then
    if frienUin and 0 < frienUin then
      local targetList = UinGetMyFriendsBrief(frienUin)
      if targetList then
        self.model:SetMyFriendsBrief({targetList})
      end
    else
      self.model:SetMyFriendsBrief(GetMyFriendsBrief())
    end
    local gInfo
    if g_enum_comm.FriendGiftType.SKIN == giftType then
      gInfo = GetInst("ShopDataManager"):GetSkinDefById(giftData.ID)
      skininfo = giftData.ID
      if gInfo then
        self.define.wantSkinPirce = gInfo.Price[2]
      end
    else
      gInfo = giftData
      if giftData and giftData.ID then
        skininfo = giftData.ID
      elseif giftData and giftData.PartModleList and next(giftData.PartModleList) then
        skininfo = giftData.PartModleList[1]
        for i = 2, #giftData.PartModleList do
          skininfo = skininfo .. "," .. giftData.PartModleList[i]
        end
      end
    end
    print("ShopFriendGiftCtrl:Refresh", gInfo)
    if gInfo then
      self:CreateSkinBody(giftType, gInfo)
      self.view:SetActorbody(giftType, gInfo, self.model.actor)
    end
    local friendinfoTab = self.model:GetMyFriendsBrief()
    local friendnum = 0
    if friendinfoTab and next(friendinfoTab) then
      friendnum = #friendinfoTab
    end
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "-", "view", {
      standby1 = skininfo,
      standby2 = friendnum,
      standby3 = 0
    })
  elseif frameType == self.define.FrameType.BLESSINGTIPS then
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "WeChatAsk", "view")
  elseif frameType == self.define.FrameType.WANTGIFT then
    self.model:SetMyFriendsBrief(GetMyFriendsBrief())
    local gInfo
    if g_enum_comm.FriendGiftType.SKIN == giftType then
      gInfo = GetInst("ShopDataManager"):GetSkinDefById(giftData.ID)
      skininfo = giftData.ID
      if gInfo then
        self.define.wantSkinPirce = gInfo.Price[2]
      end
    else
      gInfo = giftData
      if giftData and giftData.ID then
        skininfo = giftData.ID
      elseif giftData and giftData.PartModleList and next(giftData.PartModleList) then
        skininfo = giftData.PartModleList[1]
        for i = 2, #giftData.PartModleList do
          skininfo = skininfo .. "," .. giftData.PartModleList[i]
        end
      end
    end
    print("ShopFriendGiftCtrl:Refresh", gInfo)
    if gInfo then
      self:CreateSkinBody(giftType, gInfo)
      self.view:SetActorbody(giftType, gInfo, self.model.actor)
    end
    local friendinfoTab = self.model:GetMyFriendsBrief()
    local friendnum = 0
    if friendinfoTab and next(friendinfoTab) then
      friendnum = #friendinfoTab
    end
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "-", "view", {
      standby1 = skininfo,
      standby2 = friendnum,
      standby3 = 1
    })
  elseif frameType == self.define.FrameType.WANTGIFTTIPS then
  else
    return
  end
  local data = self.model:GetIncomingParam()
  if data and data.fromType == "PrizeGift" then
    local newList = self:sortFriendList(self.model:GetMyFriendsBrief())
    self.model:SetMyFriendsBrief(newList)
    self.model:SetByKey("itemNum", data.buyNum)
  end
  if frameType == self.define.FrameType.BESTOWAL then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "view", {standby2 = 0})
  elseif frameType == self.define.FrameType.WANTGIFT then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "view", {standby2 = 1})
  end
  standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "Close", "view")
  local hasfriend = 0 < #self.model:GetMyFriendsBrief()
  self.view:HideWechatWant()
  self.view:Refresh(frameType, giftData.ID, hasfriend)
end

function ShopFriendGiftCtrl:registerEvent()
  if self.define.groupCfg then
    local groupId = self.define.groupCfg.id
    convertTokenMallService:SetRegisterInfo(groupId, self)
    convertTokenMallService:RegisterEvent(EnumGameEvent.ConvertService_GetGivenInfo, self.OnGetGivenInfo)
    convertTokenMallService:RegisterEvent(EnumGameEvent.ConvertTokenMall_OnGetConvert, self.OnReqConvertCallBack)
  end
end

function ShopFriendGiftCtrl:unRegisterEvent()
  if self.define.groupCfg then
    local groupId = self.define.groupCfg.id
    convertTokenMallService:SetRegisterInfo(groupId, self)
    convertTokenMallService:UnRegisterEvent(EnumGameEvent.ConvertService_GetGivenInfo)
    convertTokenMallService:UnRegisterEvent(EnumGameEvent.ConvertTokenMall_OnGetConvert, self.OnReqConvertCallBack)
  end
end

function ShopFriendGiftCtrl:OnGetGivenInfo(eventName, data)
  HideNoTransparentLoadLoop()
  if data and data.code == ErrorCode.OK then
    local giftData = self.model:GetGiftData()
    local id = self.model:GetMyFriendsIndex()
    local mfb = self.model:GetMyFriendsBrief()[id]
    if self:CheckHasGift(mfb.uin, giftData.ID, data) then
      ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.HadGiveAwaySkin, mfb.name))
      return
    end
    local blessTipIndex = self.model:GetBlessingTipsIndex()
    self.model:SetFrameType(self.define.FrameType.BLESSINGTIPS)
    self.view:UpdateBlessingTipsList(blessTipIndex)
    local hasfriend = #self.model:GetMyFriendsBrief() > 0
    self.view:Refresh(self.define.FrameType.BLESSINGTIPS, giftData.ID, hasfriend, mfb.uin)
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "click", {
      slot = id,
      standby1 = mfb.uin,
      standby2 = 0
    })
  end
end

function ShopFriendGiftCtrl:CheckHasGift(uin, giftId, data)
  for i, v in ipairs(data.data) do
    local hasGiftUin = v.giveUin
    local hasGiftInfo = string.split(v.items, ",")
    local hasGiftItem
    if hasGiftInfo and hasGiftInfo[2] then
      local itemInfo = ItemDefCsv:get(tonumber(hasGiftInfo[2]))
      if itemInfo then
        hasGiftItem = itemInfo.ShowId
      end
    end
    if tonumber(uin) == tonumber(hasGiftUin) and hasGiftItem and tonumber(hasGiftItem) == tonumber(giftId) then
      return true
    end
  end
  return false
end

function ShopFriendGiftCtrl:OnReqConvertCallBack(eventName, param)
  if convertTokenMallMgr.waitType == convert_mall_wait_type.gift then
    local msg = GetS(30262, convertTokenMallMgr.sendFriendName)
    MessageBox(4, msg, nil, nil, true)
  end
end

function ShopFriendGiftCtrl:SetCheckType(ct)
end

function ShopFriendGiftCtrl:BestowalCloseBtnClicked()
  self.view:Close(self.model.actor)
  self:ReleaseShopSkinBody()
  self.model:ResetData()
  GetInst("UIManager"):Close("ShopFriendGift")
  standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "Close", "click")
end

function ShopFriendGiftCtrl:BestowalSendBtnClicked()
  local id = this:GetParentFrame():GetClientID() + 1
  print("ShopFriendGiftCtrl:BestowalSendBtnClicked", id)
  self.model:SetMyFriendsIndex(id)
  local mfb = self.model:GetMyFriendsBrief()[id]
  print("ShopFriendGiftCtrl:BestowalSendBtnClicked1", mfb)
  if self:SendBtnClickedByConvertToken() then
    return
  end
  local giftData = self.model:GetGiftData()
  local blessTipIndex = self.model:GetBlessingTipsIndex()
  local frameType = self.model:GetFrameType()
  if frameType == self.define.FrameType.BESTOWAL then
    local giftType = self.model:GetGiftType()
    if g_enum_comm.FriendGiftType.SKIN == giftType and giftData.ID then
      GetInst("ShopService"):ReqCheckGiveAwaySkin(mfb.uin, giftData.ID, function(ret)
        print("merci ret ", ret)
        HideNoTransparentLoadLoop()
        if ret and ret.ret == ErrorCode.OK then
          self.model:SetFrameType(self.define.FrameType.BLESSINGTIPS)
          self.view:UpdateBlessingTipsList(blessTipIndex)
          local hasfriend = #self.model:GetMyFriendsBrief() > 0
          self.view:Refresh(self.define.FrameType.BLESSINGTIPS, giftData.ID, hasfriend, mfb.uin)
          standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "click", {
            slot = id,
            standby1 = mfb.uin,
            standby2 = 0
          })
        else
          ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.HadGiveAwaySkin, mfb.name))
        end
      end)
    else
      self.model:SetFrameType(self.define.FrameType.BLESSINGTIPS)
      self.view:UpdateBlessingTipsList(blessTipIndex)
      local hasfriend = #self.model:GetMyFriendsBrief() > 0
      self.view:Refresh(self.define.FrameType.BLESSINGTIPS, giftData.ID, hasfriend, mfb.uin)
      standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "click", {
        slot = id,
        standby1 = mfb.uin,
        standby2 = 0
      })
    end
  elseif frameType == self.define.FrameType.WANTGIFT then
    local friend_limit_days = ns_shop_config2 and ns_shop_config2.demand_skin_conf and ns_shop_config2.demand_skin_conf.friend_days_limit or 0
    if mfb and mfb.mark and AccountManager:getSvrTime() - mfb.mark < friend_limit_days * 24 * 60 * 60 or not mfb.mark then
      ShowGameTipsWithoutFilter(GetS(30187, friend_limit_days))
      return
    end
    self.model:SetFrameType(self.define.FrameType.WANTGIFTTIPS)
    self.view:UpdateBlessingTipsList(blessTipIndex)
    local hasfriend = #self.model:GetMyFriendsBrief() > 0
    self.view:Refresh(self.define.FrameType.WANTGIFTTIPS, giftData.ID, hasfriend, mfb.uin)
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "click", {
      slot = id,
      standby1 = mfb.uin,
      standby2 = 1
    })
  end
end

function ShopFriendGiftCtrl:SendBtnClickedByConvertToken()
  if self.define.buyConfig then
    local blessingTips_fin = self.model:GetMyFriendsIndex()
    local blessingTips_uin = self.model:GetMyFriendsBrief()[blessingTips_fin].uin or 0
    convertTokenMallMgr:CheckGiftInfo(blessingTips_uin, self.define.groupCfg.id)
    return true
  end
  return false
end

function ShopFriendGiftCtrl:BlessingTipsCloseBtnClicked(isclickClose)
  local tipsFramType = 0
  local frameType = self.model:GetFrameType()
  if frameType == self.define.FrameType.BLESSINGTIPS then
    self.model:SetFrameType(self.define.FrameType.BESTOWAL)
    tipsFramType = 0
  elseif frameType == self.define.FrameType.WANTGIFTTIPS then
    self.model:SetFrameType(self.define.FrameType.WANTGIFT)
    tipsFramType = 1
  end
  self.view.BlessingTips:Hide()
  if isclickClose and isclickClose == 1 then
    local fin = self.model:GetMyFriendsIndex()
    local uin = self.model:GetMyFriendsBrief()[fin].uin or 0
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Cancel", "click", {standby1 = uin, standby2 = tipsFramType})
  elseif isclickClose and isclickClose == 0 then
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Close", "click", {standby1 = tipsFramType})
  end
end

function ShopFriendGiftCtrl:BlessingTipsConfirmBtnClicked()
  local giftType = self.model:GetGiftType()
  local blessingTips_fin = self.model:GetMyFriendsIndex()
  local blessingTips_uin = self.model:GetMyFriendsBrief()[blessingTips_fin].uin or 0
  self:BlessingTipsCloseBtnClicked()
  if self.define.buyConfig then
    local bti = self.model:GetBlessingTipsIndex()
    local btis = self.define.UIConfig[self.define.FrameType.BLESSINGTIPS].Tips[bti]
    local friendname = self.model:GetMyFriendsBrief()[blessingTips_fin].name or ""
    convertTokenMallMgr:GiftToUser(self.define.buyConfig, self.define.groupCfg, blessingTips_uin, btis, friendname)
    return
  end
  if g_enum_comm.FriendGiftType.SKIN == giftType then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(self.model:GetGiftData().ID)
    print("ShopFriendGiftCtrl:BlessingTipsConfirmBtnClicked1", skinDef)
    if skinDef then
      local needNum = skinDef.Price[2]
      local costType = skinDef.MoneyType[2]
      local costId = skinDef.ItemID[2]
      local hasNum = 0
      local costName = ""
      print("ShopFriendGiftCtrl:BlessingTipsConfirmBtnClicked2", costType)
      if costType == 2 then
        hasNum = AccountManager:getAccountData():getMiniCoin()
        costName = self.define.CostName.coin
        costId = self.define.CostID.coin
      else
        standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
          standby1 = blessingTips_uin,
          standby2 = 0,
          standby3 = 0
        })
        return
      end
      print("ShopFriendGiftCtrl:BlessingTipsConfirmBtnClicked3", hasNum, needNum)
      if needNum <= hasNum then
        local tips = GetS(611)
        local skinName = skinDef.Name .. "(" .. tips .. ")"
        local content = GetS(self.define.TipsStr.SkinCen, costName, needNum, skinName)
        
        local function callback(btnName)
          if "right" == btnName then
            self:SendFriendGift()
          end
        end
        
        StoreMsgBox(5, content, GetS(self.define.TipsStr.PurchaseConfirm), -4, needNum, needNum, costId, callback)
      else
        ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.MiniCoinLack), 5)
        standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
          standby1 = blessingTips_uin,
          standby2 = 0,
          standby3 = 0
        })
        return
      end
    end
  elseif g_enum_comm.FriendGiftType.CUSTOM_SKIN == giftType then
    local giftData = self.model:GetGiftData()
    local needNum = 0
    for k, v in pairs(giftData.PartModleList) do
      local modelDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
      if modelDef then
        needNum = needNum + modelDef.Num
      end
    end
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      local costCoin, costBean = GetInst("UIManager"):GetCtrl("Shop"):GetCustomSkinTotalCost(giftData.PartModleList)
      local content = ""
      local lineNum = 0
      local CostCoinSum = 0
      for i = 1, #giftData.PartModleList do
        local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(giftData.PartModleList[i])
        if partDef then
          local costTypeDef = self.define.CostType
          local partName = GetInst("UIManager"):GetCtrl("Shop"):GetCustomSkinPartName(partDef)
          if partDef.CostType == costTypeDef.coin then
            content = content .. GetS(self.define.TipsStr.CustomCen, partName, self.define.CostName.coin, partDef.Num)
            lineNum = lineNum + 1
            CostCoinSum = CostCoinSum + partDef.Num
          end
        end
      end
      local amountTxt = ""
      if 0 < CostCoinSum then
        amountTxt = GetS(self.define.TipsStr.TotalPrices)
        if 0 < CostCoinSum then
          amountTxt = amountTxt .. "#c038e06" .. self.define.CostName.coin .. "x" .. CostCoinSum .. "#n"
          lineNum = lineNum + 1
        end
        amountTxt = amountTxt .. "#r"
      end
      content = amountTxt .. content
      content = GetS(9249, content)
      getglobal("AvatarStoreMsgboxFrameChenDi1"):SetHeight(42 * lineNum + 280)
      local hasCoin = AccountManager:getAccountData():getMiniCoin()
      if CostCoinSum <= hasCoin then
        local function callback(btnName)
          if "right" == btnName then
            self:SendFriendGift()
          end
        end
        
        AvatarStoreMsgBox(6, content, GetS(self.define.TipsStr.PurchaseConfirm), -4, 0, 0, self.define.CostID.coin, callback, nil, 38 * lineNum + 70)
      else
        ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.MiniCoinLack), 5)
        standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
          standby1 = blessingTips_uin,
          standby2 = 0,
          standby3 = 0
        })
        return
      end
    else
      ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.MiniCoinLack), 5)
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
        standby1 = blessingTips_uin,
        standby2 = 0,
        standby3 = 0
      })
      return
    end
  elseif g_enum_comm.FriendGiftType.ITEM_SHOP == giftType or g_enum_comm.FriendGiftType.LOTTERT_GIFT == giftType then
    local itemDef = ItemDefCsv:get(self.model:GetGiftData().ID)
    if itemDef then
      local needNum = self.model:GetGiftData().COST
      local costId = self.define.CostID.coin
      local costName = self.define.CostName.coin
      local sendNum = self.model:GetByKey("itemNum")
      needNum = needNum * sendNum
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if needNum <= hasNum then
        local tips = GetS(611)
        local itemName = itemDef.Name .. "(" .. tips .. ")" .. "x" .. sendNum
        local content = GetS(self.define.TipsStr.SkinCen, costName, needNum, itemName)
        
        local function callback(btnName)
          if "right" == btnName then
            self:SendFriendGift()
          end
        end
        
        StoreMsgBox(5, content, GetS(self.define.TipsStr.PurchaseConfirm), -4, needNum, needNum, costId, callback)
      else
        ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.MiniCoinLack), 5)
        standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
          standby1 = blessingTips_uin,
          standby2 = 0,
          standby3 = 0
        })
        return
      end
    end
  end
  standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
    standby1 = blessingTips_uin,
    standby2 = 0,
    standby3 = 1
  })
end

function ShopFriendGiftCtrl:BlessingTipsSelectListBtnClicked()
  local id = this:GetClientID()
  self.model:SetBlessingTipsIndex(id)
  ShopFriendGiftCtrl.view:UpdateBlessingTipsList(id)
  local tipsText = getglobal("ShopFriendGiftBlessingTipsSelectList" .. id .. "Text"):GetText()
  local tipsFramType = 0
  local frameType = self.model:GetFrameType()
  if frameType == self.define.FrameType.BLESSINGTIPS then
    tipsFramType = 0
  elseif frameType == self.define.FrameType.WANTGIFTTIPS then
    tipsFramType = 1
  end
  standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Options", "click", {
    slot = id,
    standby1 = tipsText,
    standby2 = tipsFramType
  })
end

function ShopFriendGiftCtrl:SearchBtnClicked()
  local frameType = self.model:GetFrameType()
  if frameType == self.define.FrameType.BESTOWAL then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "click", {standby2 = 0})
  elseif frameType == self.define.FrameType.WANTGIFT then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "click", {standby2 = 1})
  end
  local frienUin = self.model:GetSendTargetFriendUin()
  if frienUin and 0 < frienUin then
    print("ShopFriendGiftCtrl:SearchBtnClicked have target friend, uin = ", frienUin)
    return
  end
  local seaText = self.view.SearchEdit:GetText()
  if 0 < string.len(seaText) then
    local temp = {}
    local info
    if tonumber(seaText) then
      info = UinGetMyFriendsBrief(tonumber(seaText))
      if not info then
        info = NickNameGetMyFriendsBrief(seaText)
      end
    else
      info = NickNameGetMyFriendsBrief(seaText)
    end
    if info then
      table.insert(temp, info)
    else
      ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.NotFound))
    end
    self.model:SetMyFriendsBrief(temp)
  else
    UpMyFriendsBrief()
    self.model:SetMyFriendsBrief(GetMyFriendsBrief())
  end
  if frameType == self.define.FrameType.BESTOWAL then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "search", {standby1 = seaText, standby2 = 0})
  elseif frameType == self.define.FrameType.WANTGIFT then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "SearchButton", "search", {standby1 = seaText, standby2 = 1})
  end
  self.view:InitFriendListData()
end

function ShopFriendGiftCtrl:ShopGiftFriendTemplateBtnClicked()
  local index = this:GetClientID()
end

function ShopFriendGiftCtrl:SendFriendGift()
  local code = -1
  local fin = self.model:GetMyFriendsIndex()
  local mfb = self.model:GetMyFriendsBrief()
  print("ShopFriendGiftCtrl:SendFriendGift2", fin, mfb)
  local uin = self.model:GetMyFriendsBrief()[fin].uin
  local friendname = self.model:GetMyFriendsBrief()[fin].name or ""
  local giftData = self.model:GetGiftData()
  local giftType = self.model:GetGiftType()
  local bti = self.model:GetBlessingTipsIndex()
  local btis = self.define.UIConfig[self.define.FrameType.BLESSINGTIPS].Tips[bti]
  local itemIDlist = {}
  local msg
  if g_enum_comm.FriendGiftType.SKIN == giftType then
    local skinID = giftData.ID
    local itemID = ItemUseSkinDefTools:getItemIDBySkinID(skinID, 6)
    table.insert(itemIDlist, itemID)
    print("ShopFriendGiftCtrl:SendFriendGift4", uin, itemIDlist, btis)
    local sendType = 0
    local incomingParam = self.model:GetIncomingParam()
    if incomingParam and incomingParam.enterType and incomingParam.enterType == self.define.enterType.mail then
      sendType = 1
    end
    code, msg = AccountManager:send_skin_present(uin, itemIDlist, btis, sendType)
    if code == 0 and incomingParam and incomingParam.enterType and incomingParam.enterType == self.define.enterType.mail then
      local title = ns_http.func.url_encode(GetS(30200))
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinID)
      local skinName = ""
      if skinDef then
        skinName = skinDef.Name or ""
      end
      local content = ns_http.func.url_encode(GetS(30199, friendname, skinName))
      GetInst("ShopService"):SendWantGiftReq(skinID, uin, self.define.wantSkinPirce, title, content, 1, 0, function(ret)
        if ret and ret[1] and ret[1].ret == ErrorCode.OK then
          local mailid = incomingParam.mailid or 0
          GetInst("ShopService"):AddWantGiftMailID(mailid)
        end
      end)
    end
    if code == 0 then
      GetInst("ShopService"):RecordGiveAwaySkin(uin, skinID)
      local msg = GetS(self.define.TipsStr.SendMailOK, friendname)
      MessageBox(4, msg, nil, nil, true)
    end
  elseif g_enum_comm.FriendGiftType.CUSTOM_SKIN == giftType then
    local modelID = giftData.PartModleList
    for i = 1, #modelID do
      local itemID = ItemUseSkinDefTools:getItemIDByAvtModelID(modelID[i], 6)
      table.insert(itemIDlist, itemID)
    end
    code, msg = AccountManager:send_avatar_present(uin, itemIDlist, btis)
    if code == 0 then
      ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.SendOK))
    end
  elseif g_enum_comm.FriendGiftType.ITEM_SHOP == giftType then
    print("ShopFriendGiftCtrl:SendFriendGift7", uin, itemIDlist, btis)
    local num = self.model:GetByKey("itemNum")
    itemIDlist[giftData.ID] = num
    code, msg = AccountManager:send_item_present(uin, itemIDlist, btis)
    if code == 0 then
      ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.SendOK))
    end
  elseif g_enum_comm.FriendGiftType.LOTTERT_GIFT == giftType then
    GetInst("ShopService"):ReqGiftPresent(giftData.giftID, uin, giftData.num, btis, function(data)
      ShowGameTips(GetS(self.define.TipsStr.SendOK))
    end)
  end
  print("ShopFriendGiftCtrl:SendFriendGift5", code, msg)
end

function ShopFriendGiftCtrl:CreateSkinBody(skinType, skinInfo)
  if not skinType or not skinInfo then
    return
  end
  local enumMType = g_enum_comm.FriendGiftType
  if skinType == enumMType.SKIN then
    local skinID = skinInfo.ID
    local skinCosDef = AccountManager:get_skincostdef()
    local modelType = 0
    self.model.actor = nil
    if skinCosDef and skinCosDef[skinID] and skinCosDef[skinID][3] and skinCosDef[skinID][3].ClearType and skinCosDef[skinID][3].PreUnLockSkin and 3 == skinCosDef[skinID][3].ClearType then
      self.model.actor = UIActorBodyManager:getHorseBodyWithoutCache(skinCosDef[skinID][3].PreUnLockSkin)
    elseif RoleSkinCsv:get(skinID) then
      self.model.actor = UIActorBodyManager:getSkinBodyWithoutCache(skinID)
    end
  elseif skinType == enumMType.CUSTOM_SKIN then
    self.model.actor = UIActorBodyManager:getAvatarBody(self.define.ActorView.customBodyID, false)
    local miniCoin = 0
    for k, v in pairs(skinInfo.PartModleList) do
      local modelDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
      if modelDef then
        self.model.actor:addAvatarPartModel(modelDef.ModelID, modelDef.Part)
        miniCoin = miniCoin + modelDef.Num
      end
    end
  end
end

function ShopFriendGiftCtrl:ReleaseShopSkinBody()
  if not self.model.actor then
    return
  end
  local gtype = self.model:GetGiftType()
  local enumMType = g_enum_comm.FriendGiftType
  if gtype == enumMType.SKIN then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.model.actor)
  elseif gtype == enumMType.CUSTOM_SKIN then
    UIActorBodyManager:releaseAvatarBody(self.define.ActorView.customBodyID)
  end
  return
end

function ShopFriendGiftCtrl:ShopGiftFriendExhibitionBarClicked()
  local value = (this:GetValue() + 100) / 2
  local num = math.ceil(value / 5)
  if num < 1 then
    num = 1
  end
  if 20 < num then
    num = 20
  end
  local giftData = self.model:GetGiftData()
  if g_enum_comm.FriendGiftType.LOTTERT_GIFT == self.model:GetGiftType() then
    num = 1
  end
  if self.view and giftData.COST then
    self.view:UpdateBarSelectNum(num, num * giftData.COST)
    self.model:SetByKey("itemNum", num)
  end
end

function ShopFriendGiftCtrl:sortFriendList(friendData)
  local canRet = {}
  local notRet = {}
  if friendData then
    local curTime = AccountManager:getSvrTime()
    for k, v in ipairs(friendData) do
      local addTime = GetAddFriendTime(v.uin)
      if addTime and math.floor((curTime - addTime) / 86400) > 5 then
        canRet[#canRet + 1] = v
      else
        notRet[#notRet + 1] = v
      end
    end
  end
  for k, v in ipairs(notRet) do
    canRet[#canRet + 1] = v
  end
  return canRet
end

function ShopFriendGiftBestowalFriendListBox_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  local index = idx + 1
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ShopGiftFriendBtn" .. uiidx, "ShopGiftFriendTemplate", "ShopFriendGiftBestowalFriendListBox")
  else
    cell:Show()
  end
  ShopFriendGiftCtrl.view:UpdateFriendList(cell, ShopFriendGiftCtrl.model:GetMyFriendsBrief()[index])
  local frameType = ShopFriendGiftCtrl.model:GetFrameType()
  if frameType == ShopFriendGiftCtrl.define.FrameType.BESTOWAL then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "view", {
      slot = index,
      standby1 = ShopFriendGiftCtrl.model:GetMyFriendsBrief()[index].uin,
      standby2 = 0
    })
  elseif frameType == ShopFriendGiftCtrl.define.FrameType.WANTGIFT then
    standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "GiveOrAsk1", "view", {
      slot = index,
      standby1 = ShopFriendGiftCtrl.model:GetMyFriendsBrief()[index].uin,
      standby2 = 1
    })
  end
  return cell
end

function ShopFriendGiftBestowalFriendListBox_numberOfCellsInTableView(tableview)
  return #ShopFriendGiftCtrl.model:GetMyFriendsBrief()
end

function ShopFriendGiftBestowalFriendListBox_tableCellSizeForIndex(tableview, idx)
  return 0, 5, 592, 89
end

function ShopFriendGiftBestowalFriendListBox_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function ShopFriendGiftCtrl:WantGiftBtnClicked()
  local skinid = self.model:GetGiftData().ID or 0
  self:ReqWantGift(skinid)
end

function ShopFriendGiftCtrl:ReqWantGift(skinID)
  local url = g_http_common .. "/miniw/business?act=demand_skin&friend_uin=%d&skinid=%d&title=%s&content=%s&ctx=%s&" .. http_getS1(true)
  local friendIndex = self.model:GetMyFriendsIndex()
  local friendInfo = self.model:GetMyFriendsBrief()[friendIndex]
  local friendUin = 0
  local friendName = ""
  if friendInfo then
    friendUin = friendInfo.uin
    friendName = friendInfo.name
  end
  local uin = AccountManager:getUin()
  local tipsIndex = self.model:GetBlessingTipsIndex()
  local tipsText = getglobal("ShopFriendGiftBlessingTipsSelectList" .. tipsIndex .. "Text"):GetText()
  local sendMailContent = GetS(30198, friendName, tipsText)
  local mailconent = ns_http.func.url_encode(sendMailContent)
  local mailtitle = ns_http.func.url_encode(GetS(30185))
  local jsonExtendData = {}
  jsonExtendData.friendname = friendName
  jsonExtendData.frienduin = friendUin
  jsonExtendData.skinid = skinID
  jsonExtendData.wantuin = uin
  jsonExtendData.sendname = AccountManager:getNickName()
  jsonExtendData.skinprice = self.define.wantSkinPirce
  local jsonStr = JSON:encode(jsonExtendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local ctx = ns_http.func.url_encode(base64_encode_jsonStr)
  url = string.format(url, friendUin, skinID, mailtitle, mailconent, ctx)
  
  local function rspWantGift(ret)
    ShowLoadLoopFrame(false)
    if ret and ret[1] and (ret[1].ret == self.define.RequestDemandSkinCode.OK or ret[1].ret == self.define.RequestDemandSkinCode.DEMAND_REFUSE_SENDMAIL) then
      self.view:ShowWantGiftSuccessFrame(true, friendName)
      self.view.BlessingTips:Hide()
      self.model:SetFrameType(self.define.FrameType.WANTGIFT)
    elseif ret and ret[1] then
      if ret[1].ret == self.define.RequestDemandSkinCode.DEMAND_LIMIT_DAILY then
        local demand_limit = ns_shop_config2 and ns_shop_config2.demand_skin_conf and ns_shop_config2.demand_skin_conf.demand_limit or 0
        ShowGameTipsWithoutFilter(GetS(30289, demand_limit))
      elseif ret[1].ret == self.define.RequestDemandSkinCode.DEMAND_SAMEUIN_ERROR then
        local demand_same_limit = ns_shop_config2 and ns_shop_config2.demand_skin_conf and ns_shop_config2.demand_skin_conf.demand_same_friend_limit or 0
        ShowGameTipsWithoutFilter(GetS(30290, demand_same_limit))
      elseif ret[1].ret == self.define.RequestDemandSkinCode.DEMAND_MONEY_LIMIT_MOUTH then
        ShowGameTipsWithoutFilter(GetS(30292))
      elseif not TipsByHttpTimeCheckError(ret[1].ret) then
        ShowGameTips(GetS(30195), 3)
      end
    else
      ShowGameTips(GetS(30195), 3)
    end
    if ret and ret[1] and (ret[1].ret == self.define.RequestDemandSkinCode.OK or ret[1].ret == self.define.RequestDemandSkinCode.DEMAND_REFUSE_SENDMAIL) then
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
        standby1 = friendUin,
        standby2 = 1,
        standby3 = 1
      })
    else
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
        standby1 = friendUin,
        standby2 = 1,
        standby3 = 0
      })
    end
  end
  
  ShowLoadLoopFrame(true, "file:ShopFriendGiftCtrl --func:ReqWantGift")
  threadpool:work(function()
    ns_http.func.rpc(url, rspWantGift, nil, nil, true)
  end)
end

function ShopFriendGiftCtrl:WantGiftMessageBox_OkClick()
  self.view:ShowWantGiftSuccessFrame(false)
end

function ShopFriendGiftCtrl:GotoShopFriendGift(skinid, wantuin)
  self.model:SetGiftType(g_enum_comm.FriendGiftType.SKIN)
  local data = {ID = skinid}
  self.model:SetGiftData(data)
  self.model:SetFrameType(self.define.FrameType.BESTOWAL)
  self.model:SetSendTargetFriendUin(wantuin)
  self:Refresh()
end

function ShopFriendGiftCtrl:Reset()
  self.define.wantSkinPirce = 0
  self.model:SetIncomingParam(nil)
  self:unRegisterEvent()
end

function ShopFriendGiftCtrl:BestowalWechatWant_OnClick()
  local giftData = self.model:GetGiftData()
  standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "WeChatAsk", "click", {
    standby1 = giftData.ID,
    standby2 = 1
  })
  self:WechatWant_OnClick()
end

function ShopFriendGiftCtrl:BlessingTipsWechatWant_OnClick()
  standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "WeChatAsk", "click")
  self:WechatWant_OnClick()
end

function ShopFriendGiftCtrl:WechatWant_OnClick()
  local giftData = self.model:GetGiftData()
  GetInst("UIManager"):Open("ShopAskForGift", {
    skinId = giftData.ID
  })
end

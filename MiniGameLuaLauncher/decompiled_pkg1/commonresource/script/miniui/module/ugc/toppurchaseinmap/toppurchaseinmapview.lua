local TopPurchaseInMapView = Class("TopPurchaseInMapView", ClassList.UIBaseView)

function TopPurchaseInMapView:Create(param)
  return ClassList.TopPurchaseInMapView.new(param)
end

function TopPurchaseInMapView:Init()
end

function TopPurchaseInMapView:RefreshUI(data, recommend, fromid)
  self.fromid = fromid
  if data.modelInfo then
    self:SetSkinShopInfo(data, recommend)
    self:SetShopTagForSkin(data)
    self:UpdateBtnsForSkin(data)
  elseif data.ItemID then
    self.m_buyBtn2:setVisible(false)
    self:SetShopInfo(data, recommend)
    self:SetShopTag(data)
    self:UpdateBtns(data)
  elseif data.id then
    self:SetStudioShopInfo(data, recommend)
    self:SetShopTagForStudio(data)
    self:UpdateBtnsForStudio(data)
  end
  self:SetTimeTxt(self.define.timeOut)
  self:SetControllerIndex(1)
end

function TopPurchaseInMapView:SetShopInfo(data, recommend)
  local ctrl = self.m_buyBtn:getController("c1")
  ctrl:setSelectedIndex(0)
  local id = data.ItemID
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  local descStr = ""
  if itemDef == nil then
    local tex = MiniuiGetItemIconTexture(0)
    self.m_icon:setTexture(tex)
    self.m_name:setText(GetS(23002))
    self.m_desc:setColor({
      r = 224,
      g = 220,
      b = 202
    })
    descStr = GenerateUBBStr(GetS(23002))
  else
    MiniuiSetItemIcon(id, self.m_icon)
    self.m_name:setText(itemDef.Name)
    self.m_desc:setColor({
      r = 228,
      g = 218,
      b = 207
    })
    if recommend and type(recommend) == "string" and recommend ~= "" then
      descStr = GenerateUBBStr(recommend)
    else
      local desc = ParseItemDescString(data.Desc)
      descStr = GenerateUBBStr(desc)
    end
  end
  self.m_desc:setText(descStr)
  self.m_costTxt:setText(data.CostNum)
end

function TopPurchaseInMapView:SetSkinShopInfo(data, recommend)
  local ctrl = self.m_buyBtn:getController("c1")
  ctrl:setSelectedIndex(1)
  ctrl = self.m_buyBtn2:getController("c1")
  ctrl:setSelectedIndex(1)
  local descStr = data.desc
  if recommend and recommend ~= "" then
    descStr = recommend
  end
  GetInst("UGCCommon"):RefItemIcon(self.m_icon, 34, data.modelInfo.modelID)
  self.m_name:setText(data.name)
  self.m_desc:setText(descStr)
end

function TopPurchaseInMapView:SetShopTagForSkin(data)
  self.m_disCostTxt:setVisible(false)
  self.m_disCostTxt:setText("   ")
  self.m_disCostLine:setVisible(false)
  self.m_disCostTxt2:setText("   ")
  self.m_disCostTxt2:setVisible(false)
  self.m_disCostLine2:setVisible(false)
  local SALE_TYPE = {
    NONE = 1,
    HOT = 2,
    NEW = 3,
    RECOMMEND = 4,
    HOTSELL = 5,
    TIME_LIMIT = 6,
    DISCOUNT = 7
  }
  self.m_tag:setVisible(true)
  self.m_tagName:setText("")
  self.m_actDesc:setText("")
  if data.sale_type == SALE_TYPE.NONE then
    self.m_tag:setVisible(false)
    self.m_tagName:setText("")
  elseif data.sale_type == SALE_TYPE.HOT then
    self.m_tagName:setText(GetS(21670))
    self.m_tag:setIcon("ui://c_shop/frame_hot")
  elseif data.sale_type == SALE_TYPE.NEW then
    self.m_tagName:setText(GetS(21671))
    self.m_tag:setIcon("ui://c_shop/frame_new")
  elseif data.sale_type == SALE_TYPE.RECOMMEND then
    self.m_tagName:setText(GetS(21629))
    self.m_tag:setIcon("ui://c_shop/frame_commend")
  elseif data.sale_type == SALE_TYPE.HOTSELL then
    self.m_tagName:setText(GetS(21630))
    self.m_tag:setIcon("ui://c_shop/frame_rage")
  elseif data.sale_type == SALE_TYPE.TIME_LIMIT then
    local _, leftday = GetInst("NewDeveloperStoreSkinDataHelper"):GetTimeLimitProductLeftTime(data)
    if 0 < leftday then
      local str = GetS(23186, leftday)
      self.m_tagName:setText(str)
      self.m_tag:setIcon("ui://c_shop/frame_time")
    else
      self.m_tag:setVisible(false)
      self.m_tagName:setText("")
    end
  elseif data.sale_type == SALE_TYPE.DISCOUNT then
    if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(data) then
      self.m_tag:setIcon("ui://c_shop/frame_sale")
      local _, leftday = GetInst("NewDeveloperStoreSkinDataHelper"):GetTimeLimitProductLeftTime(data)
      if 0 < leftday then
        self.m_disCostTxt:setText(data.prize_)
        self.m_disCostTxt:setVisible(true)
        self.m_disCostLine:setVisible(true)
        local str = GetS(23188, leftday)
        self.m_tagName:setText(str)
      else
        self.m_disCostTxt:setText("   ")
        self.m_disCostTxt:setVisible(false)
        self.m_disCostLine:setVisible(false)
        local str = GetS(23187)
        self.m_tagName:setText(str)
      end
    else
      self.m_tag:setVisible(false)
      self.m_tagName:setText("")
    end
  end
end

function TopPurchaseInMapView:SetShopTag(data)
  self.m_disCostTxt:setVisible(false)
  self.m_disCostLine:setVisible(false)
  if data.Tag > g_DeveloperConfig.Developer.TagType.None then
    self.m_tag:setVisible(true)
    local actDescStr = ""
    if data.Tag == g_DeveloperConfig.Developer.TagType.Hot then
      self.m_tagName:setText(GetS(21670))
      self.m_tag:setIcon("ui://c_shop/frame_hot")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.New then
      self.m_tagName:setText(GetS(21671))
      self.m_tag:setIcon("ui://c_shop/frame_new")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Recommend then
      self.m_tagName:setText(GetS(21629))
      self.m_tag:setIcon("ui://c_shop/frame_commend")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Popular then
      self.m_tagName:setText(GetS(21630))
      self.m_tag:setIcon("ui://c_shop/frame_rage")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
      data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
      local str = ""
      if data.PropCurTime <= 0 then
        str = GetS(23185)
      else
        str = GetS(23186, data.PropCurTime)
      end
      self.m_tagName:setText(str)
      self.m_tag:setIcon("ui://c_shop/frame_time")
      if data.LimitTimeSaleNum and 0 < data.LimitTimeSaleNum then
        local mapId = G_GetFromMapid()
        local stock = GetInst("DevelopStoreDataManager"):GetStoreSkuItemStock(mapId, data.ItemID)
        actDescStr = string.format("%s#cFFE326%s#n%s", GetS(23191), stock, GetS(23190))
      end
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Discount then
      if data.LimitStart ~= data.LimitEnd then
        data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
        local str = ""
        if data.PropCurTime <= 0 then
          str = GetS(23187)
        else
          str = GetS(23188, data.PropCurTime)
          self.m_costTxt:setText(data.DiscountCostNum)
          self.m_disCostTxt:setText(data.CostNum)
          self.m_disCostTxt:setVisible(true)
          self.m_disCostLine:setVisible(true)
        end
        self.m_tagName:setText(str)
      else
        self.m_tagName:setText(GetS(23187))
      end
      self.m_tag:setIcon("ui://c_shop/frame_sale")
    end
    if data.LimitBuyNum and 0 < data.LimitBuyNum then
      actDescStr = actDescStr .. string.format(" %s#cFFE326%s#n%s", GetS(23189), data.LimitBuyNum, GetS(23190))
    end
    self.m_actDesc:setText(GenerateUBBStr(actDescStr))
  else
    self.m_tag:setVisible(false)
    self.m_tagName:setText("")
    self.m_actDesc:setText("")
  end
end

function TopPurchaseInMapView:UpdateBtns(data)
  local miniPointSwitch = 0
  if ns_minidian_config and ns_minidian_config.MiniPointDataGuard then
    miniPointSwitch = ns_minidian_config.MiniPointDataGuard
  end
  if data.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_coin")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_bean")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon10009")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_coin")
  end
  self.m_buyBtn:setVisible(true)
  self.m_miniPointBtn:setVisible(false)
  if data.ADExchange == 1 and t_ad_data.canShow(101) then
    if GetClientInfo():isPC() then
      self.m_adBtn:setVisible(false)
      self.m_buyBtn:setPosition(145, 136)
    else
      self.m_adBtn:setVisible(true)
      self.m_adBtn:setPosition(27, 136)
      self.m_buyBtn:setPosition(261, 136)
    end
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    self.m_buyBtn:setPosition(261, 136)
    self.m_adBtn:setVisible(false)
    self.m_miniPointBtn:setVisible(true)
  else
    self.m_adBtn:setVisible(false)
    self.m_buyBtn:setPosition(145, 136)
  end
  if GetClientInfo():isPC() then
    self.m_adBtnIcon:setVisible(false)
    self.m_picY:setVisible(true)
    self.m_txtY:setVisible(true)
    self.m_picN:setVisible(true)
    self.m_txtN:setVisible(true)
    self.m_picMiniN:setVisible(true)
    self.m_txtMiniN:setVisible(true)
  end
  if miniPointSwitch == 1 then
    self.m_miniPointBtn:setVisible(false)
    self.m_adBtn:setVisible(true)
    if data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      self.m_buyBtn:setVisible(false)
      self.m_adBtn:setPosition(145, 136)
    elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      self.m_adBtn:setVisible(true)
      self.m_adBtn:setPosition(27, 136)
      self.m_buyBtn:setPosition(261, 136)
    end
  end
  if self.m_buyBtn:isVisible() then
    self:StandReportEvent("FAST_PURCHASE_POPUP", "PurchaseButton", "view")
  end
  if self.m_adBtn:isVisible() then
    self:StandReportEvent("FAST_PURCHASE_POPUP", "AdPurchaseButton", "view")
  end
end

function TopPurchaseInMapView:UpdateBtnsForSkin(data)
  self.m_adBtn:setVisible(false)
  self.m_miniPointBtn:setVisible(false)
  local showbtn = {}
  if data.currency_type_client == g_DeveloperConfig.Developer.CurrencyType.Money then
    table.insert(showbtn, self.m_buyBtn)
    self.m_buyBtn:setVisible(true)
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_coin")
    self.m_costTxt:setText(data.sale_type ~= 7 and data.prize_ or data.prize_discount)
    self.m_buyBtntitle:setText(GetS(23215))
  elseif data.currency_type_client == g_DeveloperConfig.Developer.CurrencyType.Coin then
    table.insert(showbtn, self.m_buyBtn)
    self.m_buyBtn:setVisible(true)
    self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_bean")
    self.m_costTxt:setText(data.sale_type ~= 7 and data.prize_ or data.prize_discount)
    self.m_buyBtntitle:setText(GetS(23215))
  else
    self.m_buyBtn:setVisible(false)
  end
  if data.valid_day > 0 and data.currency_type2_client == g_DeveloperConfig.Developer.CurrencyType.Money then
    table.insert(showbtn, self.m_buyBtn2)
    self.m_buyBtn2:setVisible(true)
    self.m_buyBtnIcon2:setIcon("ui://common/common_icon0/icon_coin")
    self.m_costTxt2:setText(data.prize2_)
    self.m_buyBtntitle2:setText(GetS(23214, data.valid_day))
  elseif data.valid_day > 0 and data.currency_type2_client == g_DeveloperConfig.Developer.CurrencyType.Coin then
    table.insert(showbtn, self.m_buyBtn2)
    self.m_buyBtn2:setVisible(true)
    self.m_buyBtnIcon2:setIcon("ui://common/common_icon0/icon_bean")
    self.m_costTxt2:setText(data.prize2_)
    self.m_buyBtntitle2:setText(GetS(23214, data.valid_day))
  else
    self.m_buyBtn2:setVisible(false)
  end
  if #showbtn == 1 then
    showbtn[1]:setPosition(145, 130)
  else
    showbtn[1]:setPosition(261, 130)
    showbtn[2]:setPosition(27, 130)
  end
end

function TopPurchaseInMapView:SetTimeTxt(time)
  if self and self.m_time then
    if time <= 0 then
      self.m_time:setText("(0s)")
    else
      self.m_time:setText(string.format("(%ds)", time))
    end
  end
end

function TopPurchaseInMapView:StandReportEvent(cID, oID, event)
  local sceneID = ""
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    sceneID = "1003"
  else
    sceneID = "1001"
  end
  local eventTb = {}
  if self.fromid then
    eventTb.standby1 = self.fromid
  end
  eventTb.cid = tostring(G_GetFromMapid())
  eventTb.standby3 = 101
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function TopPurchaseInMapView:SetControllerIndex(index)
  self.m_controller:setSelectedIndex(index)
end

function TopPurchaseInMapView:SetStudioShopInfo(data, recommend)
  local ctrl = self.m_buyBtn:getController("c1")
  ctrl:setSelectedIndex(1)
  ctrl = self.m_buyBtn2:getController("c1")
  ctrl:setSelectedIndex(1)
  local descStr = data.txt
  if recommend and recommend ~= "" then
    descStr = recommend
  end
  self.m_name:setText(data.name)
  self.m_desc:setText(descStr)
end

function TopPurchaseInMapView:SetShopTagForStudio(data)
  self.m_disCostTxt:setVisible(false)
  self.m_disCostTxt:setText("   ")
  self.m_disCostLine:setVisible(false)
  self.m_disCostTxt2:setText("   ")
  self.m_disCostTxt2:setVisible(false)
  self.m_disCostLine2:setVisible(false)
  local SALE_TYPE = {
    NONE = 1,
    HOT = 2,
    NEW = 3,
    RECOMMEND = 4,
    HOTSELL = 5,
    TIME_LIMIT = 6,
    DISCOUNT = 7
  }
  self.m_tag:setVisible(false)
  self.m_tagName:setText("")
  self.m_actDesc:setText("")
end

function TopPurchaseInMapView:UpdateBtnsForStudio(data)
  self.m_adBtn:setVisible(false)
  self.m_miniPointBtn:setVisible(false)
  local showbtn = {}
  table.insert(showbtn, self.m_buyBtn)
  self.m_buyBtn:setVisible(true)
  self.m_buyBtnIcon:setIcon("ui://common/common_icon0/icon_coin")
  if data.goodsNum ~= nil then
    local count = data.price * data.goodsNum
    self.m_costTxt:setText(count)
  else
    self.m_costTxt:setText(data.price)
  end
  self.m_buyBtntitle:setText(GetS(23215))
  self.m_buyBtn2:setVisible(false)
  if #showbtn == 1 then
    showbtn[1]:setPosition(145, 130)
  else
    showbtn[1]:setPosition(261, 130)
    showbtn[2]:setPosition(27, 130)
  end
end

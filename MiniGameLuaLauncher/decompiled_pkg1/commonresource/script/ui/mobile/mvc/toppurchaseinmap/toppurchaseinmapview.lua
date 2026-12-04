local TopPurchaseInMapView = Class("TopPurchaseInMapView", ClassList.UIBaseView)

function TopPurchaseInMapView:Create(param)
  return ClassList.TopPurchaseInMapView.new(param)
end

function TopPurchaseInMapView:Init()
  self.m_name = self:GetChild("Name", self.root)
  self.m_icon = self:GetChild("Icon", self.root)
  self.m_tag = self:GetChild("Tag", self.root)
  self.m_tagName = self:GetChild("TagName", self.root)
  self.m_time = self:GetChild("Time", self.root)
  self.m_desc = self:GetChild("Desc", self.root)
  self.m_adBtn = self:GetChild("ADBtn", self.root)
  self.m_adBtnIcon = self:GetChild("ADBtnIcon", self.root)
  self.m_miniPointBtn = self:GetChild("MiniPointBtn", self.root)
  self.m_miniPointTxt = self:GetChild("MiniPointBtnName", self.root)
  self.m_buyBtn = self:GetChild("BuyBtn", self.root)
  self.m_buyBtnIcon = self:GetChild("BuyBtnIcon", self.root)
  self.m_costTxt = self:GetChild("BuyBtnName", self.root)
  self.m_picY = self:GetChild("BuyBtnKeyPic", self.root)
  self.m_txtY = self:GetChild("BuyBtnKeyY", self.root)
  self.m_picN = self:GetChild("ADBtnKeyPic", self.root)
  self.m_txtN = self:GetChild("ADBtnKeyN", self.root)
  self.m_picMiniN = self:GetChild("MiniPointBtnKeyPic", self.root)
  self.m_txtMiniN = self:GetChild("MiniPointBtnKeyN", self.root)
end

function TopPurchaseInMapView:RefreshUI(data, recommend, fromid)
  if not data or not data.ItemID then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  self.fromid = fromid
  self:SetShopInfo(data, recommend)
  self:SetShopTag(data)
  self:UpdateBtns(data)
  self:SetTimeTxt(self.define.timeOut)
  self:StandReportEvent("FAST_PURCHASE_POPUP", "-", "view")
  self:StandReportEvent("FAST_PURCHASE_POPUP", "Close", "view")
end

function TopPurchaseInMapView:SetShopInfo(data, recommend)
  local id = data.ItemID
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if itemDef == nil then
    SetItemIcon(self.m_icon, 0)
    self.m_name:SetText(GetS(23002))
    self.m_desc:SetText(GetS(23002), 224, 220, 202)
  else
    SetItemIcon(self.m_icon, id)
    self.m_name:SetText(itemDef.Name)
    if recommend and recommend ~= "" then
      self.m_desc:SetText(recommend, 228, 218, 207)
    else
      self.m_desc:SetText(data.Desc, 228, 218, 207)
    end
  end
  self.m_costTxt:SetText(data.CostNum)
end

function TopPurchaseInMapView:SetShopTag(data)
  if data.Tag > g_DeveloperConfig.Developer.TagType.None then
    self.m_tag:Show()
    if data.Tag == g_DeveloperConfig.Developer.TagType.Hot then
      self.m_tagName:SetText(GetS(21670))
      self.m_tag:SetTexUV("label_shop_set_hot")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.New then
      self.m_tagName:SetText(GetS(21671))
      self.m_tag:SetTexUV("label_shop_set_new")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Recommend then
      self.m_tagName:SetText(GetS(21629))
      self.m_tag:SetTexUV("label_shop_set_commend")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Popular then
      self.m_tagName:SetText(GetS(21630))
      self.m_tag:SetTexUV("label_shop_set_rage")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
      data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
      local str = ""
      if data.PropCurTime <= 0 then
        str = GetS(21631)
      else
        str = GetS(21610, data.PropCurTime)
      end
      self.m_tagName:SetText(str)
      self.m_tag:SetTexUV("label_shop_set_time")
    elseif data.Tag == g_DeveloperConfig.Developer.TagType.Discount then
      if data.LimitStart ~= data.LimitEnd then
        data.PropCurTime = data.LimitEnd - utils.ts2day(getServerNow())
        local str = ""
        if data.PropCurTime <= 0 then
          str = GetS(21632)
        else
          str = GetS(21610, data.PropCurTime)
          self.m_costTxt:SetText(data.DiscountCostNum)
        end
        self.m_tagName:SetText(str)
      else
        self.m_tagName:SetText(GetS(21632))
      end
      self.m_tag:SetTexUV("label_shop_set_sale")
    end
  else
    self.m_tag:Hide()
    self.m_tagName:SetText("")
  end
end

function TopPurchaseInMapView:UpdateBtns(data)
  local miniPointSwitch = 0
  if ns_minidian_config and ns_minidian_config.MiniPointDataGuard then
    miniPointSwitch = ns_minidian_config.MiniPointDataGuard
  end
  if data.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
    self.m_buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    self.m_buyBtnIcon:SetTexUV("icon_coin")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    self.m_buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    self.m_buyBtnIcon:SetTexUV("icon_bean")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    self.m_buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    self.m_buyBtnIcon:SetTexUV("icon10009")
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    self.m_buyBtnIcon:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    self.m_buyBtnIcon:SetTexUV("icon_coin")
    self.m_miniPointTxt:SetText(data.MiniPoint)
  end
  self.m_buyBtn:Show()
  self.m_miniPointBtn:Hide()
  if data.ADExchange == 1 and t_ad_data.canShow(101) then
    if GetClientInfo():isPC() then
      self.m_adBtn:Hide()
      self.m_buyBtn:SetPoint("bottom", self.define.uiName, "bottom", 0, -16)
    else
      self.m_adBtn:Show()
      self.m_adBtn:SetPoint("bottomleft", self.define.uiName, "bottomleft", 25, -16)
      self.m_buyBtn:SetPoint("bottomright", self.define.uiName, "bottomright", -25, -16)
    end
  elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    self.m_buyBtn:SetPoint("bottomright", self.define.uiName, "bottomright", -25, -16)
    self.m_adBtn:Hide()
    self.m_miniPointBtn:Show()
  else
    self.m_adBtn:Hide()
    self.m_buyBtn:SetPoint("bottom", self.define.uiName, "bottom", 0, -16)
  end
  if GetClientInfo():isPC() then
    self.m_adBtnIcon:Hide()
    self.m_picY:Show()
    self.m_txtY:Show()
    self.m_picN:Show()
    self.m_txtN:Show()
    self.m_picMiniN:Show()
    self.m_txtMiniN:Show()
  end
  if miniPointSwitch == 1 then
    self.m_miniPointBtn:Hide()
    self.m_adBtn:Show()
    if data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      self.m_buyBtn:Hide()
      self.m_adBtn:SetPoint("bottom", self.define.uiName, "bottom", 0, -16)
    elseif data.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
      self.m_adBtn:Show()
      self.m_adBtn:SetPoint("bottomleft", self.define.uiName, "bottomleft", 25, -16)
      self.m_buyBtn:SetPoint("bottomright", self.define.uiName, "bottomright", -25, -16)
    end
  end
  if self.m_buyBtn:IsShown() then
    self:StandReportEvent("FAST_PURCHASE_POPUP", "PurchaseButton", "view")
  end
  if self.m_adBtn:IsShown() then
    self:StandReportEvent("FAST_PURCHASE_POPUP", "AdPurchaseButton", "view")
  end
end

function TopPurchaseInMapView:SetTimeTxt(time)
  if time <= 0 then
    self.m_time:SetText("(0s)")
  else
    self.m_time:SetText(string.format("(%ds)", time))
  end
end

function TopPurchaseInMapView:StandReportEvent(cID, oID, event)
  local eventTb = {}
  if self.fromid then
    eventTb.standby1 = self.fromid
  end
  eventTb.cid = tostring(G_GetFromMapid())
  eventTb.standby3 = 101
  standReportEvent("1003", cID, oID, event, eventTb)
end

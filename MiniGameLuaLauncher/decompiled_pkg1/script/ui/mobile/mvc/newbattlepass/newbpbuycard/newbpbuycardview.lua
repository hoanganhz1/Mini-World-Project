local NewBPBuyCardView = Class("NewBPBuyCardView", ClassList.UIBaseView)

function NewBPBuyCardView:Create(param)
  return ClassList.NewBPBuyCardView.new(param)
end

function NewBPBuyCardView:Init(param)
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
  self.NewBPBuyCardTitleText = getglobal("NewBPBuyCardTitleName")
  self.NewBPBuyCardTitle = getglobal("NewBPBuyCardTitle")
  self.BuyCard = getglobal("NewBPBuyCardBuyCard")
  self.BuyCardLevel = getglobal("NewBPBuyCardBuyCardLevel")
  self.LeftRoleTexture = getglobal("NewBPBuyCardLeftRoleRole")
  self.RightRoleTexture = getglobal("NewBPBuyCardRightRoleRole")
  self.BuyCardChildren = self:GetSubPanelChildren(self.BuyCard)
  self.BuyCardLevelChildren = self:GetSubPanelChildren(self.BuyCardLevel)
  self.BuyCardBtn = getglobal("NewBPBuyCardBuyCardBtn")
  self.BuyCardBtnPrice = self:GetChild("PriceText", self.BuyCardBtn)
  self.BuyCardBtnPrice2 = self:GetChild("PriceText2", self.BuyCardBtn)
  self.BuyCardBtnIcon = self:GetChild("Icon", self.BuyCardBtn)
  self.CardLevelBtn = getglobal("NewBPBuyCardBuyCardLevelBtn")
  self.CardLevelBtnPrice = self:GetChild("PriceText", self.CardLevelBtn)
  self.CardLevelBtnOrig = self:GetChild("OrigText", self.CardLevelBtn)
  self.CardLevelBtnOrigLine = self:GetChild("OrigLine", self.CardLevelBtn)
  self.DisBg = self:GetChild("DisBg", self.CardLevelBtn)
  self.CardLevelBtnDisText1 = self:GetChild("DisText1", self.CardLevelBtn)
  self.CardLevelBtnDisText2 = self:GetChild("DisText2", self.CardLevelBtn)
  self.CardLevelBtnPrice2 = self:GetChild("PriceText2", self.CardLevelBtn)
  self.CardLevelBtnIcon = self:GetChild("Icon", self.CardLevelBtn)
  self.AskForCardBtn = getglobal("NewBPBuyCardAskForCardBtn")
  self.AskForCardLevelBtn = getglobal("NewBPBuyCardAskForCardLevelBtn")
  self.BuyCardTitleText = self:GetChild("TitleName", self.BuyCard)
  self.BuyCardLevelTitleText = self:GetChild("TitleName", self.BuyCardLevel)
  self.BuyCardTitle = self:GetChild("Title", self.BuyCard)
  self.BuyCardLevelTitle = self:GetChild("Title", self.BuyCardLevel)
  self.LeftGetDesc = getglobal("NewBPBuyCardLeftGetDesc")
  self.RightGetDesc = getglobal("NewBPBuyCardRightGetDesc")
  self:SetButtonText()
end

function NewBPBuyCardView:GetSubPanelChildren(parent)
  local children = {
    Bg = self:GetChild("Bg", parent),
    Title = self:GetChild("Title", parent),
    Content = self:GetChild("Content", parent),
    ContentLock = self:GetChild("ContentLock", parent),
    ContentText = self:GetChild("ContentText", parent),
    ContentTextTip = self:GetChild("ContentTextTip", parent),
    AwardTitle = self:GetChild("AwardTitle", parent),
    TitleText = self:GetChild("TitleText", parent),
    AwardLevelTitle = self:GetChild("AwardLevelTitle", parent),
    TitleLevelIcon = self:GetChild("TitleLevelIcon", parent),
    TitleLevelText = self:GetChild("TitleLevelText", parent),
    TitleLevel = self:GetChild("TitleLevel", parent),
    AwardItem1 = self:GetChild("AwardItem1", parent),
    AwardItem2 = self:GetChild("AwardItem2", parent),
    AwardItem3 = self:GetChild("AwardItem3", parent),
    AwardItem4 = self:GetChild("AwardItem4", parent)
  }
  return children
end

function NewBPBuyCardView:setTextSize(text, string)
  text:SetText(string)
  local width = text:GetTextExtentWidth(string)
  local height = text:GetTextExtentHeight(string)
  text:SetSize(width, height)
end

function NewBPBuyCardView:Refresh()
  self:RefreshAskForMenu()
end

function NewBPBuyCardView:SetLeftRoleTexture(name)
  if not name or name == "" then
    return
  end
  self.LeftRoleTexture:SetTexture("ui/mobile/texture0/bigtex/" .. name .. ".png")
end

function NewBPBuyCardView:SetRightRoleTexture(name)
  if not name or name == "" then
    return
  end
  self.RightRoleTexture:SetTexture("ui/mobile/texture0/bigtex/" .. name .. ".png")
end

function NewBPBuyCardView:SetViewText(cfg)
  local function formatData(str, call)
    local tDatas = {}
    
    if str then
      tDatas = string.split(str, ",")
    end
    call(tDatas)
  end
  
  if GetNewBpABResult() then
    formatData(cfg.New_BuyCardText, function(tIds)
      self:SetBuyCardPanel(tIds, true)
    end)
    formatData(cfg.New_BuyExpText, function(tIds)
      self:SetBuyCardLevelPanel(tIds, true)
    end)
  else
    formatData(cfg.BuyCardText, function(tIds)
      self:SetBuyCardPanel(tIds)
    end)
    formatData(cfg.BuyExpText, function(tIds)
      self:SetBuyCardLevelPanel(tIds)
    end)
  end
end

function NewBPBuyCardView:SetButtonText()
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  self.NewBPBuyCardTitle:Hide()
  self.NewBPBuyCardTitleText:Show()
  self.NewBPBuyCardTitleText:SetText(GetS(70062))
  self.BuyCardTitle:Hide()
  self.BuyCardLevelTitle:Hide()
  self.BuyCardTitleText:Show()
  self.BuyCardLevelTitleText:Show()
  self.BuyCardTitleText:SetText(GetS(50355))
  self.BuyCardLevelTitleText:SetText(GetS(50356))
  self.CardLevelBtnOrigLine:Hide()
  self.DisBg:Hide()
  self.LeftGetDesc:SetText(GetS(55512))
  local bpDataMgr = GetInst("NewBattlePassDataManager")
  local curLevel = bpDataMgr:GetBPPlayerCurLevel()
  local rewardData = bpDataMgr:GetCurSeasonBPConfReward_New() or bpDataMgr:GetCurSeasonBPConfReward()
  local data, lv, state = GetShouldShowModel(rewardData, true, curLevel)
  self.RightGetDesc:SetText(GetS(55513, lv))
  if GetInst("NewBattlePassPay"):EnableCashBuy() then
    self.BuyCardBtnPrice:Show()
    self.BuyCardBtnPrice2:Hide()
    self.BuyCardBtnIcon:Hide()
    self.CardLevelBtnPrice:Show()
    self.CardLevelBtnOrig:Show()
    self.CardLevelBtnDisText1:Show()
    self.CardLevelBtnDisText2:Show()
    self.CardLevelBtnPrice2:Hide()
    self.CardLevelBtnIcon:Hide()
    local gpCost = self:GetLocalPayNumber()
    if GetClientInfo():getApiId() >= 300 then
      if GetClientInfo():getApiId() == 307 and GetHuaweiLoginFlag() then
        local prices = GetHuaweiPricesInfo()
        if prices then
          self.BuyCardBtnPrice:SetText(prices[9])
        end
      elseif GetClientInfo():getApiId() == 336 then
        local rate = vivoGetCurrencyRate()
        local code = vivoGetCurrencyCode()
        self.BuyCardBtnPrice:SetText(code .. 18 * rate)
      elseif IsUseGooglePlayGoods() and self.define.GPCommodityInfoUsable then
        self.BuyCardBtnPrice:SetText(gpCost.minicoin_9)
      else
        self.BuyCardBtnPrice:SetText(DefMgr:getStringDef(70407))
      end
    else
      self.BuyCardBtnPrice:SetText(DefMgr:getStringDef(70407))
    end
    local bcardtitle = getglobal("NewBPBuyCardBuyCardTitle")
    local bcardleveltitle = getglobal("NewBPBuyCardBuyCardLevelTitle")
    self.CardLevelBtnPrice:SetText(GetS(50356))
    self.CardLevelBtnPrice:SetPoint("center", self.CardLevelBtn:GetName(), "center", 0, 0)
    local enableCashBuy = GetInst("NewBattlePassPay"):EnableCashBuy()
    if enableCashBuy then
      self.CardLevelBtn:SetGray(true)
      self.CardLevelBtn:Disable()
    end
  else
    self.BuyCardBtnPrice:Hide()
    self.BuyCardBtnPrice2:Show()
    self.BuyCardBtnIcon:Show()
    self.CardLevelBtnPrice:Hide()
    self.CardLevelBtnOrig:Hide()
    self.CardLevelBtnOrigLine:Hide()
    self.DisBg:Hide()
    self.CardLevelBtnDisText1:Hide()
    self.CardLevelBtnDisText2:Hide()
    self.CardLevelBtnPrice2:Show()
    self.CardLevelBtnIcon:Show()
    local priceCfg = ns_shop_config2.battle_pass_sell.price
    local basePrice = priceCfg and priceCfg[self.bpCardIndex.BASE_BP_CARD] or 0
    local lvupPackagePrice = priceCfg and priceCfg[self.bpCardIndex.BP_AND_LEVEL_UP] or 0
    self.BuyCardBtnPrice2:SetText(tostring(basePrice))
    self.CardLevelBtnPrice2:SetText(tostring(lvupPackagePrice))
  end
end

function NewBPBuyCardView:SetBuyCardPanel(tIds)
  local childrenDic = self.BuyCardChildren
  childrenDic.Bg:SetTexture("ui/mobile/texture0/bigtex/board_frame_yellow.png")
  childrenDic.Title:SetSize(93, 33)
  childrenDic.Content:SetColor(163, 119, 0)
  childrenDic.ContentText:SetText(GetS(70400))
  childrenDic.ContentTextTip:SetText(GetS(70401))
  childrenDic.ContentText:SetPoint("top", childrenDic.Content:GetName(), "top", 0, 10)
  childrenDic.ContentTextTip:SetPoint("top", childrenDic.ContentText:GetName(), "bottom", 0, -7)
  self:setTextureXml(childrenDic.AwardTitle, "ui/mobile/texture0/battlepass.xml", "label_lin_yellow")
  self:setTextureXml(childrenDic.AwardLevelTitle, "ui/mobile/texture0/battlepass.xml", "label_lin_yellow")
  childrenDic.AwardLevelTitle:Hide()
  childrenDic.TitleLevelIcon:Hide()
  childrenDic.TitleLevelText:Hide()
  childrenDic.TitleLevel:Hide()
  self:setTextSize(childrenDic.TitleText, DefMgr:getStringDef(70402))
  for i = 1, 4 do
    if tIds[i] then
      if GetNewBpABResult() then
        childrenDic["AwardItem" .. i]:SetText("#c8B6003" .. tIds[i])
      else
        childrenDic["AwardItem" .. i]:SetText("#c8B6003" .. DefMgr:getStringDef(tIds[i]))
      end
    else
      childrenDic["AwardItem" .. i]:SetText("")
    end
  end
  self:SetLockAnimation(childrenDic.ContentLock)
end

function NewBPBuyCardView:SetBuyCardLevelPanel(tIds, notUseDef)
  local childrenDic = self.BuyCardLevelChildren
  childrenDic.Bg:SetTexture("ui/mobile/texture0/bigtex/board_frame_red.png")
  childrenDic.Title:SetSize(200, 33)
  childrenDic.Content:SetColor(163, 93, 74)
  childrenDic.ContentText:SetText(GetS(70400))
  childrenDic.ContentTextTip:SetText(GetS(70401))
  childrenDic.ContentText:SetPoint("top", childrenDic.Content:GetName(), "top", 0, 10)
  childrenDic.ContentTextTip:SetPoint("top", childrenDic.ContentText:GetName(), "bottom", 0, -7)
  self:setTextureXml(childrenDic.AwardTitle, "ui/mobile/texture0/battlepass.xml", "label_lin_red")
  self:setTextureXml(childrenDic.AwardLevelTitle, "ui/mobile/texture0/battlepass.xml", "label_lin_red")
  self:setTextSize(childrenDic.TitleText, DefMgr:getStringDef(70402))
  for i = 1, 4 do
    if tIds[i] then
      if notUseDef then
        childrenDic["AwardItem" .. i]:SetText("#c843924" .. tIds[i])
      else
        childrenDic["AwardItem" .. i]:SetText("#c843924" .. DefMgr:getStringDef(tIds[i]))
      end
    else
      childrenDic["AwardItem" .. i]:SetText("")
    end
  end
  self:setTextSize(childrenDic.TitleLevelText, "#cFFFFFF" .. DefMgr:getStringDef(70412) .. " " .. "#cFFF000" .. DefMgr:getStringDef(70413) .. " " .. DefMgr:getStringDef(479))
  childrenDic.TitleLevel:Hide()
  self:SetLockAnimation(childrenDic.ContentLock)
end

function NewBPBuyCardView:SetLockAnimation(lockUI)
  if lockUI then
    threadpool:work(function()
      local angle = 20
      local index = 1
      while true do
        angle = angle - 2
        if angle <= 0 then
          break
        end
        index = index + 1
        lockUI:SetAngle(index % 2 == 1 and -1 * angle or angle)
        threadpool:wait(0.05)
      end
      lockUI:SetTexUV("icon_lock_small_k")
      local width, heigh = 27, 29
      local value = 0
      while true do
        lockUI:SetColor(255, 255, 255, 255 * (1 - value))
        lockUI:SetSize(width * (1 + value), heigh * (1 + value))
        threadpool:wait(0.01)
        value = value + 0.1
        if 1 < value then
          break
        end
      end
    end)
    lockUI:SetAngle(0)
    lockUI:SetSize(27, 29)
    lockUI:SetColor(255, 255, 255, 255)
  end
end

function NewBPBuyCardView:setTextureXml(frame, xmlPath, uvName)
  frame:SetTextureHuiresXml(xmlPath)
  frame:SetTexUV(uvName)
end

function NewBPBuyCardView:RefreshAskForMenu()
  if if_show_BPCard_friendPay() then
    self.AskForCardBtn:Show()
    self.AskForCardLevelBtn:Show()
    standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "view", {standby1 = 18, standby2 = 0})
    standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "view", {standby1 = 68, standby2 = 1})
  else
    self.AskForCardBtn:Hide()
    self.AskForCardLevelBtn:Hide()
  end
end

function NewBPBuyCardView:GetLocalPayNumber()
  if not GetClientInfo():isAndroid() then
    return
  end
  local info = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("GetGoogleGoodsLocalPrice"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  local ok, info = pcall(JSON.decode, JSON, info)
  if not ok or info == nil or info == "" or info == "{}" then
    return nil
  end
  self.define.GPCommodityInfoUsable = true
  return info
end

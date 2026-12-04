local ShopAskForGiftCtrl = Class("ShopAskForGiftCtrl", ClassList.UIBaseCtrl)

function ShopAskForGiftCtrl:Create(param)
  return ClassList.ShopAskForGiftCtrl.new(param)
end

function ShopAskForGiftCtrl:Init(params)
  self.params = params
  self.define.shareType = {image = 1, url = 2}
  self.define.askForType = {
    unknown = 0,
    skin = 2,
    miniCoin = 1,
    bpCard = 3
  }
  self.define.BPCardType = {
    Card = 0,
    Card_LvPkg = 1,
    LvPkg = 2
  }
  self.define.RealNameCfgName = {
    [self.define.askForType.skin] = "Askfor_Skin",
    [self.define.askForType.miniCoin] = "Askfor_MiniCoin",
    [self.define.askForType.bpCard] = "Askfor_BP"
  }
  self.define.payCodeFile = "AskForPayQrTarget.png"
  self.define.web_key = "35773e6ce7c2aebd39a0ef70b84a93ae"
  self.interval = 3
  self.curTickTime = 0
end

function ShopAskForGiftCtrl:Start()
end

function ShopAskForGiftCtrl:Refresh()
  self.params = self.model:GetIncomingParam() or self.params
  if not self.params then
    return
  end
  self.model:RefreshParamsData(self.params)
  self.view:Refresh(self.params)
  if self.params.Cost and self.model:CheckHasTriggerRealNameLimit(self.params.Cost) then
    GetInst("UIManager"):Close("ShopAskForGift")
    return
  end
  if self.params.skinId then
    self.model:QueryAskForSkinLimit(function()
      self.model:ReqAskForSkinUrl(function(url)
        self:CreateQRCode(url)
      end)
    end)
    self.view:SetQRCodePayVisible(true)
    self.model:ReportMainPayViewData()
  elseif self.params.miniCoinList then
    self.view:SetMiniCoinPriceSelFrameVisible(true)
  elseif self.params.itemId then
    self.model:QueryAskForPBCardLimit(function()
      self.model:ReqMakeItemAskForUrl(function(url)
        self:CreateQRCode(url)
      end)
    end)
    self.bHasGetBPTips = getkv(self.params.code)
    self.view:SetQRCodePayVisible(true)
    self.model:ReportMainPayViewData()
  end
end

function ShopAskForGiftCtrl:CopyUrl_OnClick()
  self.shareType = self.define.shareType.url
  local errorTips = self.model:GetLimitErrorTips()
  if errorTips then
    ShowGameTipsWithoutFilter(errorTips)
    return
  end
  local url = self.model:GetAskForShareUrl()
  GetClientInfo():clickCopy(tostring(url))
  ShowGameTips(GetS(739))
  SetShareData("", url, " ", self.model:GetShareContent())
  if not GetClientInfo():isPC() then
    self.view:ShowShareChannelVisible(true)
    self.model:ReportShareWayView()
  end
  self.model:ReportCopyUrlClick()
end

function ShopAskForGiftCtrl:SaveImage_OnClick()
  self.shareType = self.define.shareType.image
  self.model:ReportSaveSnapShootClick()
  local errorTips = self.model:GetLimitErrorTips()
  if errorTips then
    ShowGameTipsWithoutFilter(errorTips)
    return
  end
  if not GetClientInfo():isPC() then
    self.model:ReportShareWayView()
  end
  self.view:TakeSnapshoot()
end

function ShopAskForGiftCtrl:WetchatPayAliPayClose_OnClick()
  self.view:SetQRCodePayVisible(false)
  GetInst("UIManager"):Close("ShopAskForGift")
  self.model:ReportMainPayCloseClick()
end

function ShopAskForGiftCtrl:WechatShare_OnClick()
  self:WeChat_Share()
  self.model:UdateAskForCount(self.shareType)
  self.model:ReportWeChatShareClickData()
  self.view:ShowShareChannelVisible(false)
  NewBattlePassEventOnTrigger("share")
end

function ShopAskForGiftCtrl:QQShare_OnClick()
  self:QQ_Share()
  self.model:UdateAskForCount(self.shareType)
  self.model:ReportQQShareClickData()
  self.view:ShowShareChannelVisible(false)
  NewBattlePassEventOnTrigger("share")
end

function ShopAskForGiftCtrl:ClearQRCode()
  if gFunc_isStdioFileExist(self.define.payCodeFile) then
    gFunc_deleteStdioFile(self.define.payCodeFile)
  end
  self.view:ClearQRCode()
end

function ShopAskForGiftCtrl:CreateQRCode(url)
  self:ClearQRCode()
  self.view:RefreshQRCode(url, self.define.payCodeFile)
end

function ShopAskForGiftCtrl:ShareTypClose_OnClick()
  self.view:ShowShareChannelVisible(false)
  self.model:ReportShareWayPanelCloseClick()
end

function ShopAskForGiftCtrl:SnapshootQRCode_OnShow()
  self.view:SnapshootQRCode_OnShow()
end

function ShopAskForGiftCtrl:ShopRechargeAskForPrice_OnClicked()
  local index = this:GetClientUserData(0)
  local miniCoinData = self.model:GetMiniCoinData(index)
  if miniCoinData.Cost and self.model:CheckHasTriggerRealNameLimit(miniCoinData.Cost) then
    GetInst("UIManager"):Close("ShopAskForGift")
    return
  end
  self:ClearQRCode()
  self.view:SetQRCodePayVisible(true)
  self.model:ReportMainPayViewData()
  self.model:QueryMiniCoinAskForLimit(function(errorTips)
    if errorTips then
      ShowGameTips(errorTips)
      self:ClearQRCode()
      return
    end
    self.model:ReqMakeMiniCoinAskForUrl(miniCoinData, function(url)
      self:CreateQRCode(url)
      self.view:RefreshMiniCoinAskFrame(miniCoinData)
      self.model:ReportMiniCoinSelectPanelView(miniCoinData)
    end)
  end)
  self.model:ReportPriceSelectClick(miniCoinData)
end

function ShopAskForGiftCtrl:MiniCoinPriceSelFrameClose_OnClick()
  self.view:SetMiniCoinPriceSelFrameVisible(false)
  GetInst("UIManager"):Close("ShopAskForGift")
end

function ShopAskForGiftCtrl:OnAskForShare(platformName)
  if isUseNewShare() then
    SdkManager:startMiniwShare(platformName, t_share_data.imgPath, t_share_data.url, t_share_data.title, t_share_data.text)
  else
    SdkManager:startOnlineShare(platformName, t_share_data.imgPath, t_share_data.url, t_share_data.title, t_share_data.text)
  end
end

function ShopAskForGiftCtrl:WeChat_Share()
  self:OnAskForShare("fx_wx")
end

function ShopAskForGiftCtrl:QQ_Share()
  self:OnAskForShare("fx_qq")
end

function ShopAskForGiftCtrl:OnUpdate()
  self.curTickTime = self.curTickTime + 0.3
  if self.curTickTime <= self.interval then
    return
  end
  self.curTickTime = 0
  if self.model:GetCurAskForType() ~= self.define.askForType.bpCard or self.bHasGetBPTips then
    return
  end
  self.model:QueryBPCard_Unlock(function(itemList)
    if 0 < #itemList then
      local bpCtrl = GetInst("UIManager"):GetCtrl("NewBattlePass")
      bpCtrl:Refresh()
      if GetNewBpABResult() then
        GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):init()
      end
      setkv(self.params.code, true)
      GetInst("UIManager"):Close("NewBPBuyCard")
      GetInst("UIManager"):Close("ShopAskForGift")
      self.bHasGetBPTips = true
    end
  end)
end

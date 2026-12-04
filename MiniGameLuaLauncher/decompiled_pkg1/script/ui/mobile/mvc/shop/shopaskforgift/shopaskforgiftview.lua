local ShopAskForGiftView = Class("ShopAskForGiftView", ClassList.UIBaseView)

function ShopAskForGiftView:Create(param)
  return ClassList.ShopAskForGiftView.new(param)
end

function ShopAskForGiftView:Init()
end

function ShopAskForGiftView:Refresh(params)
  self.shopAskForGiftFrame = getglobal("ShopAskForGift")
  self._QRCodeFrame = self:GetChild("QRCode", self.shopAskForGiftFrame)
  self._QRCodeFrame:setUpdateTime(3)
  self._ShareChannelFrame = self:GetChild("ShareChannel", self.shopAskForGiftFrame)
  self._QRCodeSnapshootFrame = self:GetChild("QRCodeSnapshoot", self.shopAskForGiftFrame)
  self._MiniCoinPriceSelFrame = self:GetChild("MiniCoinPriceSelFrame", self.shopAskForGiftFrame)
  self._QRCodeFrame:Hide()
  self._ShareChannelFrame:Hide()
  self._QRCodeSnapshootFrame:Hide()
  self._MiniCoinPriceSelFrame:Hide()
  if GetClientInfo():isPC() then
    self:GetChild("SaveImageBtn", self._QRCodeFrame):Hide()
  end
  self:ClearQRCode()
  if params then
    if params.skinId then
      self:InitAskForSkin(params.skinId)
    elseif params.miniCoinList then
      self:InitMiniCoinAskForSel(params.miniCoinList)
    elseif params.itemId then
      self:InitAskForItem(params)
    end
  end
end

function ShopAskForGiftView:SetQRCodePayVisible(bView)
  if bView then
    self._QRCodeFrame:Show()
  else
    self._QRCodeFrame:Hide()
  end
end

function ShopAskForGiftView:ShowShareChannelVisible(bView)
  if bView then
    self._ShareChannelFrame:Show()
  else
    self._ShareChannelFrame:Hide()
  end
end

function ShopAskForGiftView:RefreshMiniCoinAskFrame(miniCoinData)
  local str = GetS(30308) .. "#cFA7A0F" .. miniCoinData.Name
  str = str .. "(" .. miniCoinData.Cost .. GetS(454) .. ")"
  if miniCoinData.Desc ~= "" then
    str = str .. " #c4D7074" .. miniCoinData.Desc
  end
  local str2 = GetS(30316, miniCoinData.Num)
  self:SetTitleText(str, str2)
  local lbl_tips = self:GetChild("Tips2", self._QRCodeFrame)
  lbl_tips:Hide()
end

function ShopAskForGiftView:SetMiniCoinPriceSelFrameVisible(bView)
  if bView then
    self._MiniCoinPriceSelFrame:Show()
  else
    self._MiniCoinPriceSelFrame:Hide()
  end
end

function ShopAskForGiftView:SetTitleText(str, str2)
  local title = self:GetChild("TitleName", self._QRCodeFrame)
  if title then
    title:SetText(str)
  end
  local title2 = self:GetChild("TitleName", self._QRCodeSnapshootFrame)
  if title2 then
    title2:SetText(str2 or str)
  end
end

function ShopAskForGiftView:InitAskForSkin(skinID)
  local skinDef = DefMgr:getRoleSkinDef(skinID)
  if not skinDef then
    return
  end
  self:SetMiniLogoIcon("ui/roleicons/" .. skinDef.Head .. ".png")
  local str = GetS(30288, "#cFA7A0F" .. skinDef.Name .. "#n")
  self:SetTitleText(str)
  local lbl_tips = self:GetChild("Tips2", self._QRCodeFrame)
  lbl_tips:Show()
end

function ShopAskForGiftView:SetMiniLogoIcon(iconpath)
  local logo = self:GetChild("MiniBkg", self._QRCodeFrame)
  if logo then
    logo:SetTexture(iconpath)
  end
  local logo2 = self:GetChild("MiniBkg", self._QRCodeSnapshootFrame)
  if logo2 then
    logo2:SetTexture(iconpath)
  end
end

function ShopAskForGiftView:InitAskForItem(params)
  self:SetMiniLogoIcon("ui/iconpay.png")
  local str = GetS(30506, "#cFA7A0F" .. params.itemName .. "#n")
  local str2 = GetS(30507, "#cFA7A0F" .. params.itemName .. "#n")
  self:SetTitleText(str, str2)
  local lbl_tips = self:GetChild("Tips2", self._QRCodeFrame)
  lbl_tips:Hide()
end

function ShopAskForGiftView:InitMiniCoinAskForSel(miniCoinList)
  self:SetMiniLogoIcon("ui/iconpay.png")
  local MAX_MINICOIN_NUM = 5
  for index = 1, MAX_MINICOIN_NUM do
    local miniCoinData = miniCoinList[index]
    local cell = self:GetChild("Item" .. index, self._MiniCoinPriceSelFrame)
    local miniIcon = self:GetChild("Icon", cell)
    local lbl_name = self:GetChild("ItemName", cell)
    local lbl_cost = self:GetChild("Price", cell)
    local lbl_desc = self:GetChild("ExtraName", cell)
    cell:SetClientUserData(0, index)
    if miniCoinData then
      SetItemIcon(miniIcon, miniCoinData.IconId)
      lbl_name:SetText(miniCoinData.Name)
      lbl_cost:SetText(string.format("\194\165%.2f", miniCoinData.Cost) .. GetS(454))
      local desc = miniCoinData.Desc
      if desc == "" then
        lbl_name:SetAnchorOffset(7, 7)
      else
        desc = string.format("(%s)", desc)
        lbl_name:SetAnchorOffset(7, -7)
      end
      lbl_desc:SetText(desc)
      cell:Show()
    else
      cell:Hide()
    end
  end
end

function ShopAskForGiftView:CreateQRCode(icon, url, filename)
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) and icon then
    icon:ReleaseTexture(filename)
    icon:SetTexture(filename)
  end
end

function ShopAskForGiftView:TakeSnapshoot()
  self._QRCodeSnapshootFrame:Show()
  SnapshotForShare:requestSaveSnapshot()
  
  local function finish_func()
    if self.timerHandler then
      threadpool:kick(self.timerHandler)
      self.timerHandler = nil
    end
    self._QRCodeSnapshootFrame:Hide()
    self._ShareChannelFrame:Show()
  end
  
  local function tick_func()
    local svrtime = ""
    if IsAndroidBlockark() then
      svrtime = AccountManager:getSvrTime()
    end
    local fileName = "AskForPay_Snapshoot" .. svrtime .. ".png"
    if gFunc_isStdioFileExist(fileName) then
      gFunc_deleteStdioFile(fileName)
    end
    if SnapshotForShare:isSnapshotFinished() then
      SnapshotForShare:resetSnapshotState()
      self:SaveSnapshootAndShareData(fileName)
      finish_func()
    end
  end
  
  self.timerHandler = threadpool:timer(1000, 0.01, tick_func, finish_func)
end

function ShopAskForGiftView:SaveSnapshootAndShareData(filepath, callback_Failed, callback_ShareToQQ)
  local snapshotPath = GetClientInfo():getDataDir() .. filepath
  if SnapshotForShare:saveSnapshot(filepath) then
    ShareToDynamic:SetPicName(filepath)
    if not IsShouQChannel(GetClientInfo():getApiId()) then
      if IsAndroidBlockark() then
        SetShareData(snapshotPath, nil, t_share_data.title, t_share_data.text)
      else
        SetShareData(snapshotPath, nil, "", "")
      end
    else
      if callback_ShareToQQ then
        callback_ShareToQQ()
      end
      SdkManager:shareToQQ(snapshotPath, nil, nil, nil)
    end
    threadpool:delay(1, function()
      ShowGameTips(GetS(30286))
    end)
  else
    Log("ShareOnGetItem: saveSnapshot failed, path = " .. snapshotPath)
    if callback_Failed then
      callback_Failed()
    end
  end
end

function ShopAskForGiftView:ClearQRCode()
  local payQRCodeBkg1 = self:GetChild("PayBkg", self._QRCodeFrame)
  local payQRCodeBkg2 = self:GetChild("PayBkg", self._QRCodeSnapshootFrame)
  payQRCodeBkg1:SetTexture("ui/white.png")
  payQRCodeBkg2:SetTexture("ui/white.png")
end

function ShopAskForGiftView:RefreshQRCode(httpstr, fileName)
  self:ClearQRCode()
  local payQRCodeBkg1 = self:GetChild("PayBkg", self._QRCodeFrame)
  local payQRCodeBkg2 = self:GetChild("PayBkg", self._QRCodeSnapshootFrame)
  self:CreateQRCode(payQRCodeBkg1, httpstr, fileName)
  self:CreateQRCode(payQRCodeBkg2, httpstr, fileName)
end

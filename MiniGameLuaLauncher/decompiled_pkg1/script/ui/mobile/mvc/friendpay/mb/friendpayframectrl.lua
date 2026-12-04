local FriendPayFrameCtrl = Class("FriendPayFrameCtrl", ClassList.UIBaseCtrl)

function FriendPayFrameCtrl:Create(param)
  return ClassList.FriendPayFrameCtrl.new(param)
end

function FriendPayFrameCtrl:Init(param)
  self.maxShare = 3
end

function FriendPayFrameCtrl:Start()
  print("FriendPayFrameCtrl:Start")
end

function FriendPayFrameCtrl:Refresh()
  print("FriendPayFrameCtrl:Refresh")
  local minicoinid = self.model:GetIncomingParam().minicoinid
  local miniCoinTab = minicoinid and DefMgr:getMiniCoinDef(minicoinid)
  local num = miniCoinTab and miniCoinTab.Num
  local money = miniCoinTab and miniCoinTab.Cost
  if num and money then
    self.view:UpdateView(money, num)
  end
  self:showPlatformIcon()
end

function FriendPayFrameCtrl:CloseBtnOnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function FriendPayFrameCtrl:startShare(platformname, shareurl)
  repeat
    do break end -- pseudo-goto
    if IsAndroidBlockark() and IsProtectMode() then
      ShowGameTips(GetS(20211), 3)
      return
    end
  until true
  statisticsGameEvent(1900, "%s", platformname, "%s", "FriendPay", "%s", "")
  local title = GetS(9905) or "not found"
  local content = GetS(9906) or "not found"
  print("[share_friendpay] platform=" .. tostring(platformname) .. ", url=" .. tostring(shareurl) .. ", title=" .. tostring(title) .. ", content=" .. tostring(content))
  if isUseNewShare() then
    SdkManager:startMiniwShare(platformname, "", shareurl, title, content)
  else
    SdkManager:startOnlineShare(platformname, "", shareurl, title, content)
  end
end

function FriendPayFrameCtrl:OnClicked()
  local idx = this:GetClientID()
  local minicoinid = self.model:GetIncomingParam().minicoinid
  local miniCoinTab = minicoinid and DefMgr:getMiniCoinDef(minicoinid)
  local money = miniCoinTab and miniCoinTab.Cost
  local platformname = self.model:GetShareplatform(idx)
  print("<FriendPayFrameCtrl:OnClicked> platform=" .. tostring(platformname))
  MakePayUrl(money, function(url)
    if url then
      self:startShare(platformname, url)
    end
  end)
  self:CloseBtnOnClicked()
end

function FriendPayFrameCtrl:showPlatformIcon()
  local platformList = self.model:UpdateShareData()
  local size = #platformList
  local minshow = math.min(size, self.maxShare)
  for i = 1, minshow do
    getglobal("FriendPayFrame" .. i .. "Normal"):SetTexUV(platformList[i])
    getglobal("FriendPayFrame" .. i .. "PushedBG"):SetTexUV(platformList[i])
    getglobal("FriendPayFrame" .. i):Show()
  end
  for i = minshow + 1, self.maxShare do
    getglobal("FriendPayFrame" .. i):Hide()
  end
  ShareOnOptionMenuFrame_OnHide()
end

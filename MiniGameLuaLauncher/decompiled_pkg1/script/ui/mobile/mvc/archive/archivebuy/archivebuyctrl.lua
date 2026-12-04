local ArchiveBuyCtrl = Class("ArchiveBuyCtrl", ClassList.UIBaseCtrl)

function ArchiveBuyCtrl:Create(param)
  return ClassList.ArchiveBuyCtrl.new(param)
end

function ArchiveBuyCtrl:Init(param)
  self.enableEscapeClose = true
end

function ArchiveBuyCtrl:Start()
  self:AddGameEvent()
  local price = GetBuyArchivePrice()
  self.view.content1:SetText(GetS(32012, GetS(74), price, "1"), 55, 54, 49)
  self.view.content2:SetText(GetS(32015), 55, 54, 49)
  self.view.buyBtnTitle:SetText("x" .. price .. "  " .. GetS(32014))
end

function ArchiveBuyCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function ArchiveBuyCtrl:Refresh()
  local num = AccountManager:getAccountData():getMiniCoin()
  self.view.titleHasMiniNum:SetText("\195\151" .. num)
  local addtotal = 1
  local maxworld = CreateArchiveMaxNum()
  self.view.content3:SetText(GetS(32013, maxworld, "#c01C210" .. maxworld + addtotal), 55, 54, 49)
end

function ArchiveBuyCtrl:Reset()
end

function ArchiveBuyCtrl:HandleEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" and self.view.root:IsShown() then
    local num = AccountManager:getAccountData():getMiniCoin()
    self.view.titleHasMiniNum:SetText("\195\151" .. num)
  end
end

function ArchiveBuyCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveBuyCtrl:BuyBtn_OnClick()
  if IsNoArchiveLimitUser() then
    return
  end
  if IsNoArchiveLimitApiId() then
    return
  end
  self:CloseBtn_OnClick()
  local num = AccountManager:getAccountData():getMiniCoin()
  local price = GetBuyArchivePrice()
  if num < price then
    local preFrame
    if isEnableNewLobby and isEnableNewLobby() then
      preFrame = getglobal("lobbyMapArchiveList")
    else
      preFrame = getglobal("LobbyFrame")
    end
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    if preFrame:IsShown() then
      preFrame:Hide()
      ShopJumpTabView(shoptabDta.recharge, 3)
    else
      ShopJumpTabView(shoptabDta.recharge)
    end
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=unlockMapListCell"
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, function(...)
    self:RespBuyArchive(...)
  end, nil, nil, true)
end

function ArchiveBuyCtrl:RespBuyArchive(data)
  if data.ret == 0 then
    ShowGameTips(GetS(32019), 3)
    if type(data.data) == "number" then
      SetBoughtArchiveNum(data.data)
    end
    if isEnableNewLobby and isEnableNewLobby() then
      if IsUIFrameShown("lobbyMapArchiveList") then
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshBuyArchiveCount()
      end
    else
      UpdateLobbyFrameArchiveFrameRecordList()
    end
    if g_RememberOperateBeforeBuyArchive then
      g_RememberOperateBeforeBuyArchive()
      g_RememberOperateBeforeBuyArchive = nil
    end
  elseif data.ret == 1 then
    ShowGameTips(GetS(10), 3)
  elseif data.ret == 2 then
    ShowGameTips(GetS(709), 3)
  elseif data.ret and data.msg then
    print(string.format("RespBuyArchive: ret-%d, msg-%s", data.ret, data.msg))
  else
    print("RespBuyArchive: ", data)
  end
end

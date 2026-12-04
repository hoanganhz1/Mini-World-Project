local GameRewardWithShareCtrl = Class("GameRewardWithShareCtrl", ClassList.UIBaseCtrl)

function GameRewardWithShareCtrl:Create(param)
  return ClassList.GameRewardWithShareCtrl.new(param)
end

function GameRewardWithShareCtrl:Init(param)
end

function GameRewardWithShareCtrl:Start()
end

function GameRewardWithShareCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.view.widgets.icon:setTexture(MiniuiGetItemIconTexture(param.itemId))
  local itemDef = ItemDefCsv:get(param.itemId)
  self.view.widgets.itemName:setText(itemDef.Name)
  if param and param.showInActivityFrame then
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(5002)
  end
  standReportEvent("2105", "LOTTERY_RESULTS", "ShareButton", "view")
  standReportEvent("2105", "LOTTERY_RESULTS", "RemindButton", "view")
  local c1 = self.view.root:getController("c1")
  if GetInst("WeekendGiftDataMgr").registerStatus == 1 then
    c1:setSelectedIndex(1)
  else
    c1:setSelectedIndex(0)
  end
end

function GameRewardWithShareCtrl:Reset()
end

function GameRewardWithShareCtrl:FGUIHandleEvent(eventName)
end

function GameRewardWithShareCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("GameRewardWithShareAutoGen")
end

function GameRewardWithShareCtrl:BtnShareClick()
  standReportEvent("2105", "LOTTERY_RESULTS", "ShareButton", "click")
  SetShareScene("WeekendGift")
  local isPc = GetClientInfo():isPC() and 1 or 0
  if SdkManager:isShareEnabled() then
    if GetClientInfo():isPC() then
      local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0"
      if activity_home_help_server_time then
        temp_url = temp_url .. "&servertime=" .. activity_home_help_server_time
      end
      local long_url_ = url_addParams(temp_url)
      long_url_ = ns_http_sec.encodeS7Url(long_url_)
      GetClientInfo():clickCopy(long_url_)
      ShowGameTips(GetS(739), 3)
    else
      SetShareScene("WeekendGift")
      local para = {}
      para.shareType = MapShareType.WeekendGift
      para.imgPath = "ui/mobile/texture0/bigtex/bg_weekendgiftshare.png"
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_minilobby"
      })
      GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
    end
  else
    local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0"
    local long_url_ = url_addParams(temp_url)
    print("before encode:", long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    print("after encode:", long_url_)
    GetClientInfo():clickCopy(long_url_)
    ShowGameTips(GetS(739), 3)
  end
end

function GameRewardWithShareCtrl:BtnSetClick()
  standReportEvent("2105", "LOTTERY_RESULTS", "RemindButton", "click")
  if GetClientInfo():isPC() then
    ShowGameTips("\233\156\128\232\166\129\231\148\168\230\137\139\230\156\186\229\188\128\229\144\175\230\151\165\229\142\134\228\189\191\231\148\168\230\157\131\233\153\144\229\147\166")
    return
  end
  SdkManager:startToSubscribe()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToSubscribe"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function GameRewardWithShareCtrl:BtnShare1Click()
  self:BtnShareClick()
end

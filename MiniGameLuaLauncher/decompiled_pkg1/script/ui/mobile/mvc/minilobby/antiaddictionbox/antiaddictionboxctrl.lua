local AntiAddictionBoxCtrl = Class("AntiAddictionBoxCtrl", ClassList.UIBaseCtrl)

function AntiAddictionBoxCtrl:Create(param)
  return ClassList.AntiAddictionBoxCtrl.new(param)
end

function AntiAddictionBoxCtrl:Init(param)
  self.define.tips_msg = "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\239\188\140\229\145\168\229\133\173\239\188\140\229\145\168\230\151\16520:00-21:00\231\142\169\230\184\184\230\136\143"
  self.define.minicode_meg = "\230\131\179\230\142\162\231\180\162\230\155\180\229\164\154\229\136\155\233\128\160\231\154\132\229\165\165\231\167\152\239\188\140\229\143\175\228\187\165#L#cfa7a0f\229\137\141\229\190\128\227\128\138\232\191\183\228\189\160\231\188\150\231\168\139\227\128\139#n\239\188\140\231\153\190\230\172\190\231\165\158\231\167\152\229\156\176\229\155\190\239\188\140\228\187\187\228\189\160\229\136\155\228\189\156\230\148\185\231\188\150"
  self.define.minichat_meg = "\230\131\179\228\184\142\229\165\189\229\143\139\231\149\133\232\129\138\231\148\159\230\180\187\227\128\129\229\173\166\228\185\160\229\187\186\231\173\145\230\138\128\229\183\167\227\128\129\230\142\162\231\180\162\230\156\170\231\159\165\230\150\176\228\184\150\231\149\140\239\188\140\232\181\182\231\180\167#L#cfa7a0f\229\137\141\229\190\128\227\128\138\232\191\183\228\189\160\229\159\186\229\156\176\227\128\139#n\239\188\140\230\173\164\229\136\187\229\191\171\228\185\144\228\184\141\233\153\144\230\151\182\239\188\129"
  self.define.miniinfo_meg = "#L#cfa7a0f\231\130\185\229\135\187\230\159\165\231\156\139\230\136\145\231\154\132\229\174\158\229\144\141\230\179\168\229\134\140\228\191\161\230\129\175#n"
  self.define.minicode_meg_link_phone = ClientUrl:GetUrlString("HttpsMiniCourse", "activity?id=fangchenmi&fromType=1059")
  self.define.minicode_meg_link_windows = ClientUrl:GetUrlString("HttpsMiniXue", "")
  self.define.minichat_meg_link = ClientUrl:GetUrlString("HttpsSenAccess", "r/y")
  self.define.miniinfo_meg_link = ClientUrl:GetUrlString("HttpsMini1", "card/m/#/")
  self.define.time = 10
  self.coolTimerGid = 0
end

function AntiAddictionBoxCtrl:Start()
end

function AntiAddictionBoxCtrl:Refresh()
  self:ShowUI()
end

function AntiAddictionBoxCtrl:Reset()
end

function AntiAddictionBoxCtrl:ShowUI()
  standReportEvent("9917", "MINI_ANTIADDICTION", "-", "view")
  if ns_version then
    local limit_rule_login = ns_version.limit_rule_login or {}
    if ns_version.limit_rule_count_down ~= nil then
      self.define.time = ns_version.limit_rule_count_down
    end
    local tips_msg = limit_rule_login.tips_msg or self.define.tips_msg
    local anti_addiction_link = limit_rule_login.anti_addiction_link or {}
    local minicode_meg = anti_addiction_link.minicode_meg or self.define.minicode_meg
    local minichat_meg = anti_addiction_link.minichat_meg or self.define.minichat_meg
    if anti_addiction_link.minicode_meg_link_phone ~= nil then
      self.define.minicode_meg_link_phone = anti_addiction_link.minicode_meg_link_phone
    end
    if anti_addiction_link.minicode_meg_link_windows ~= nil then
      self.define.minicode_meg_link_windows = anti_addiction_link.minicode_meg_link_windows
    end
    if anti_addiction_link.minichat_meg_link ~= nil then
      self.define.minichat_meg_link = anti_addiction_link.minichat_meg_link
    end
    self.view:UpdateUI(tips_msg, minicode_meg, minichat_meg, self.define.miniinfo_meg)
    local anti_addiction_minicodeDeeplinlk_appid_no = anti_addiction_link.anti_addiction_minicodeDeeplinlk_appid_no or {}
    local isShowCode = self:CheckIsInShow(anti_addiction_minicodeDeeplinlk_appid_no)
    self.view:showLinkCode(isShowCode)
    local anti_addiction_minichatDeeplinkt_appid_no = anti_addiction_link.anti_addiction_minichatDeeplinkt_appid_no or {}
    local isShowChat = self:CheckIsInShow(anti_addiction_minichatDeeplinkt_appid_no)
    self.view:showLinkChat(isShowChat)
    local show_myRealName_information_appid_no = anti_addiction_link.show_myRealName_information_appid_no or {}
    local isShowInfo = self:CheckIsInShow(show_myRealName_information_appid_no)
    self.view:showLinkInfo(isShowInfo)
    if isShowCode then
      standReportEvent("9917", "MINI_ANTIADDICTION", "MinicodeLink", "view")
    end
    if isShowChat then
      standReportEvent("9917", "MINI_ANTIADDICTION", "MinichatLink", "view")
    end
    self.view:UpdateHeight()
  end
  self:coolTimeUpdate()
end

function AntiAddictionBoxCtrl:CheckIsInShow(list)
  local apiId = GetClientInfo():GetAppId()
  for k, v in pairs(list) do
    if v == apiId then
      return false
    end
  end
  return true
end

function AntiAddictionBoxCtrl:CallOtherApp(packageName)
  local installed = false
  repeat
    if GetClientInfo():isPC() or GetClientInfo():isApple() then
    else
    end
    break -- pseudo-goto
  until true
  return installed
end

function AntiAddictionBoxCtrl:CloseBtn_OnClick()
end

function AntiAddictionBoxCtrl:Desc_OnClick()
end

function AntiAddictionBoxCtrl:DescLinkCode_OnClick()
  local url = self.define.minicode_meg_link_phone
  if GetClientInfo():isPC() then
    url = self.define.minicode_meg_link_windows
  end
  if self:CallOtherApp() == false then
    open_http_link(url)
  end
  standReportEvent("9917", "MINI_ANTIADDICTION", "MinichatLink", "click")
end

function AntiAddictionBoxCtrl:DescLinkChat_OnClick()
  local url = self.define.minichat_meg_link
  if self:CallOtherApp() == false then
    open_http_link(url)
  end
  standReportEvent("9917", "MINI_ANTIADDICTION", "MinicodeLink", "click")
end

function AntiAddictionBoxCtrl:DescLinkInfo_OnClick()
  local url = self.define.miniinfo_meg_link
  if self:CallOtherApp() == false then
    open_http_link(url)
  end
  standReportEvent("9917", "MINI_ANTIADDICTION", "MinicodeLink", "click")
end

function AntiAddictionBoxCtrl:ConfirmBtn_OnClick()
  GetInst("UIManager"):Close("AntiAddictionBox")
end

function AntiAddictionBoxCtrl:OnLoad()
end

function AntiAddictionBoxCtrl:coolTimeUpdate()
  local time = self.define.time
  self.view:setCoolDownTime(time)
  self:closeCoolTimer()
  self.coolTimerGid = threadpool:timer(self.define.time, 1, function()
    time = time - 1
    self.view:setCoolDownTime(time)
    if time <= 0 then
      self:closeCoolTimer()
    end
  end, nil)
end

function AntiAddictionBoxCtrl:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function OpenAntiAddictionBox()
  GetInst("UIManager"):Open("AntiAddictionBox")
end

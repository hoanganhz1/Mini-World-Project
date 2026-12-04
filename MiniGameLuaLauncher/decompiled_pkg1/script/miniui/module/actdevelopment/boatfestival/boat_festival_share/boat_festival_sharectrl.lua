local boat_festival_shareCtrl = Class("boat_festival_shareCtrl", ClassList.UIBaseCtrl)
local n_SHARE_CODE_INVALID = 7000101
local n_SHARE_CODE_EXPIRE = 7000102
local n_SHARE_CODE_SELF_LIMIT = 7000103
local n_SHARE_CODE_EXCESS = 7000104
local n_SHARE_CODE_REPEATED = 7000105
local n_PARAM_ERR = 6000002

function boat_festival_shareCtrl:Create(param)
  return ClassList.boat_festival_shareCtrl.new(param)
end

function boat_festival_shareCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_shareCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function boat_festival_shareCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
end

function boat_festival_shareCtrl:RefreshView()
  local param = self.model:GetIncomingParam()
  param = param or {c_index = 0}
  local tpPopupController = self.view.root:getController("c1")
  tpPopupController:setSelectedIndex(param.c_index or 0)
  if param.c_index == 0 then
    self.view.widgets.useMsgInput:setText(param.code or "")
    standReportEvent("9812", "BOAT_FESTIVAL_SECRET_USE_POPUP", "-", "view")
  elseif param.c_index == 1 then
    self.view.widgets.detailMsgText:setText(param.code)
    standReportEvent("9931", "BOAT_FESTIVAL_POPUP_TOP", "-", "view")
  elseif param.c_index == 2 then
    self:ReqShareCode()
    standReportEvent("9812", "BOAT_FESTIVAL_SECRET_SHARE_POPUP", "-", "view")
  elseif param.c_index == 3 then
    self:RefreshAwardView(param.datas)
  end
end

function boat_festival_shareCtrl:ReqShareCode()
  GetInst("BoatFestivalService"):ReqBoatFestivalShareCode(nil, function(msg)
    if not tolua.isnull(self.view.widgets.shareMsgText) then
      self.view.widgets.shareMsgText:setText(msg.code)
      GetInst("BoatFestivalManager"):SetShareCode(msg.code)
    end
  end)
end

function boat_festival_shareCtrl:RefreshAwardView(awarddatas)
end

function boat_festival_shareCtrl:Reset()
  self.super:Reset()
end

function boat_festival_shareCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_shareCtrl:UseBtn_defineClick(obj, context)
  local clipInfo = self.view.widgets.useMsgInput:getText()
  local add_friend = 0
  if self.view.widgets.useBtn_check:isSelected() then
    add_friend = 1
    standReportEvent("9812", "BOAT_FESTIVAL_SECRET_USE_POPUP", "OkButton", "click", {standby1 = 0})
  else
    standReportEvent("9812", "BOAT_FESTIVAL_SECRET_USE_POPUP", "OkButton", "click", {standby1 = 1})
  end
  local share_code = ""
  local prefix_str = GetInst("BoatFestivalManager"):GetShareCodePrefix()
  if prefix_str and clipInfo and clipInfo ~= "" then
    local s, q = string.find(clipInfo, prefix_str)
    if s and q then
      local clipInfos = string.split(clipInfo, prefix_str)
      if clipInfos[2] and 0 < string.len(clipInfos[2]) then
        share_code = clipInfos[2]
      end
    else
      share_code = clipInfo
    end
  end
  if share_code == "" then
    ShowGameTipsWithoutFilter(GetS(103115))
    return
  end
  GetInst("BoatFestivalService"):ExchangeBoatFestivalShareCode({code = share_code, add_friend = add_friend}, function(rec)
    if rec.ret == 0 then
      self:closeView()
      if GetInst("MiniUIManager"):GetCtrl("boat_festival_main") then
        GetInst("MiniUIManager"):GetCtrl("boat_festival_main"):getServerData()
      end
      local itemId = 12945
      GetInst("BoatFestivalManager"):OpenRewardView(itemId, rec.msg.award_num)
    elseif rec.ret == n_SHARE_CODE_EXPIRE or rec.ret == n_SHARE_CODE_INVALID or rec.ret == n_SHARE_CODE_REPEATED or rec.ret == n_PARAM_ERR or rec.ret == n_SHARE_CODE_EXCESS then
      self:closeView()
      GetInst("BoatFestivalManager"):OpenShareView({c_index = 3, code = ""})
    elseif rec.ret == n_SHARE_CODE_SELF_LIMIT then
      ShowGameTipsWithoutFilter(GetS(103116))
    else
      ShowGameTipsWithoutFilter(rec.msg)
    end
  end)
end

function boat_festival_shareCtrl:UseBtn_checkClick(obj, context)
  standReportEvent("9812", "BOAT_FESTIVAL_SECRET_USE_POPUP", "CheckButton", "click")
end

function boat_festival_shareCtrl:DetailBtn_detailClick(obj, context)
  local code = self.view.widgets.detailMsgText:getText()
  self:closeView()
  if not GetInst("MiniUIManager"):GetUI("boat_festival_mainAutoGen") then
    GetInst("BoatFestivalManager"):OpenMainView()
    GetInst("BoatFestivalManager"):OpenShareView({c_index = 0, code = code})
  else
    GetInst("BoatFestivalManager"):OpenShareView({c_index = 0, code = code})
  end
  standReportEvent("9931", "BOAT_FESTIVAL_POPUP_TOP", "DetailsButton", "click")
end

function boat_festival_shareCtrl:openWeixin()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openWechat"):setSignature("()V"):build():invokeStatic()
    end)
  elseif GetClientInfo():isApple() then
    local imgPath = ""
    local url = ""
    local title = ""
    local text = ""
    SdkManager:startOnlineShare(NewShareMainButtonType.FxWx, imgPath, url, title, text)
  end
end

function boat_festival_shareCtrl:ShareBtn_share_weixinClick(obj, context)
  local share_str = GetInst("BoatFestivalManager"):GetShareCodePrefix()
  local code = self.view.widgets.shareMsgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(102714))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxWx) then
          self:openWeixin()
          ShowGameTipsWithoutFilter(GetS(103108))
        else
          ShowGameTipsWithoutFilter(GetS(103110))
        end
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(103115))
  end
  standReportEvent("9812", "BOAT_FESTIVAL_SECRET_SHARE_POPUP", "WechatButton", "click")
end

function boat_festival_shareCtrl:openQq()
  if GetClientInfo() and GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openQQ"):setSignature("()V"):build():invokeStatic()
    end)
  elseif GetClientInfo() and GetClientInfo():isApple() then
    local imgPath = ""
    local url = ""
    local title = ""
    local text = ""
    SdkManager:startOnlineShare(NewShareMainButtonType.FxQQ, imgPath, url, title, text)
  end
end

function boat_festival_shareCtrl:ShareBtn_share_qqClick(obj, context)
  local share_str = GetInst("BoatFestivalManager"):GetShareCodePrefix()
  local code = self.view.widgets.shareMsgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(103114))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxQQ) then
          self:openQq()
          ShowGameTipsWithoutFilter(GetS(103109))
        else
          ShowGameTipsWithoutFilter(GetS(103111))
        end
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(103115))
  end
  standReportEvent("9812", "BOAT_FESTIVAL_SECRET_SHARE_POPUP", "QqButton", "click")
end

function boat_festival_shareCtrl:FailBtn_comebackClick(obj, context)
  self:closeView()
end

function boat_festival_shareCtrl:FailBtn_shareClick(obj, context)
  local sharecode = GetInst("BoatFestivalManager"):GetShareCode()
  self:closeView()
  GetInst("BoatFestivalManager"):OpenShareView({c_index = 2, code = sharecode})
end

function boat_festival_shareCtrl:ShareBtn_inputClick(obj, context)
  local share_str = GetInst("BoatFestivalManager"):GetShareCodePrefix()
  local code = self.view.widgets.shareMsgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    GetClientInfo():clickCopy(codeStr)
    ShowGameTipsWithoutFilter(GetS(103114))
  else
    ShowGameTipsWithoutFilter(GetS(103115))
  end
end

function boat_festival_shareCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("boat_festival_shareAutoGen", true)
end

function boat_festival_shareCtrl:UseBtn_closeClick(obj, context)
  self:closeView()
end

function boat_festival_shareCtrl:DetailBtn_closeClick(obj, context)
  self:closeView()
end

function boat_festival_shareCtrl:ShareBtn_closeClick(obj, context)
  self:closeView()
end

function boat_festival_shareCtrl:FailBtn_closeClick(obj, context)
  self:closeView()
end

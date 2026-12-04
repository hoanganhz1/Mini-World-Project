local main_sharepasswordCtrl = Class("main_sharepasswordCtrl", ClassList.UIBaseCtrl)

function main_sharepasswordCtrl:Create(param)
  return ClassList.main_sharepasswordCtrl.new(param)
end

function main_sharepasswordCtrl:Init(param)
  self.super:Init(param)
end

function main_sharepasswordCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("TangDynastyDataManager"):ReqCodeStatus(function(ret)
    if ret and ret.ret == 0 then
      self:OnShareCodeCallback(ret)
    end
  end, {
    mission_type = "tang_people"
  })
  local param = self.model:GetIncomingParam()
  local c_index = param.c_index or 0
  if c_index == 0 then
    standReportEvent("9922", "MINI_POPUP_TOP", "ReturnPopup", "view")
  else
    standReportEvent("9806", "TANG_USE_POPUP", "UsePopup", "view")
  end
  local sc_index = param.sc_index or 0
  local c_index = param.c_index or 0
  if c_index == 1 and sc_index ~= 1 then
    standReportEvent("9806", "TANG_SHARE_POPUP", "SharePopup", "view")
  end
end

function main_sharepasswordCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
  local param = self.model:GetIncomingParam()
  local sc_index = param.sc_index or 0
  local c_index = param.c_index or 0
  if c_index == 1 and sc_index == 1 then
    standReportEvent("9806", "WEALTH_SHARE_POPUP", "SharePopup", "view")
  end
end

function main_sharepasswordCtrl:Reset()
  self.super:Reset()
end

function main_sharepasswordCtrl:FGUIHandleEvent(eventName)
end

function main_sharepasswordCtrl:DetailFrameClosebtnClick()
  self:Close()
end

function main_sharepasswordCtrl:DetailLookDetailClick()
  local code = self.view.widgets.detailMsgText:getText()
  GetInst("MiniUIManager"):CloseUI("main_sharepasswordAutoGen")
  global_jump_ui(65)
  threadpool:work(function()
    while not GetInst("MiniUIManager"):GetCtrl("main_mlbxtr") do
      if true then
        threadpool:wait(0.5)
      else
        break
      end
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/activity_chinesenewyear"
    })
    GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {c_index = 2, code = code})
    GetInst("MiniUIManager"):PopupUI("main_sharepasswordAutoGen")
  end)
  standReportEvent("9922", "MINI_POPUP_TOP", "DetailsButton", "click")
end

function main_sharepasswordCtrl:RefreshView()
  local param = self.model:GetIncomingParam()
  self.c_index = param.c_index or 0
  if self.c_index == 1 then
    local _trans = self.view.root:getChild("share"):getTransition("popup")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  end
  self.view.widgets.pageCtrl:setSelectedIndex(self.c_index)
  if self.c_index == 0 then
    self.view.widgets.detailMsgText:setText(param.code)
  elseif self.c_index == 1 then
    local sc_index = param.sc_index or 0
    self.view.widgets.shareCtrl:setSelectedIndex(sc_index)
    if sc_index == 0 then
      GetInst("TangDynastyDataManager"):ReqCodeStatus(function(ret)
        self.view.widgets.shareMsgText:setText(ret.msg.code)
      end)
    else
      self.view.widgets.shareMsgText:setText(param.code)
    end
  elseif self.c_index == 2 then
    self.view.widgets.passwordMsgInput:setText(param.code)
  end
  local tex = MiniuiGetItemIconTexture(12934)
  self.view.widgets.successPriceLoader:setTexture(tex)
end

function main_sharepasswordCtrl:OnShareCodeCallback(ret)
  local param = self.model:GetIncomingParam()
  local sc_index = param.sc_index or 0
  if self.c_index == 1 and sc_index == 1 then
    return
  end
  if ret and ret.msg and ret.msg.code then
    self.view.widgets.shareMsgText:setText(ret.msg.code)
  end
end

function main_sharepasswordCtrl:openWeixin()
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

function main_sharepasswordCtrl:openQq()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("openQQ"):setSignature("()V"):build():invokeStatic()
    end)
  elseif GetClientInfo():isApple() then
    local imgPath = ""
    local url = ""
    local title = ""
    local text = ""
    SdkManager:startOnlineShare(NewShareMainButtonType.FxQQ, imgPath, url, title, text)
  end
end

function main_sharepasswordCtrl:share_weixinBtnClick(obj, context)
  local param = self.model:GetIncomingParam()
  local share_str = GetInst("TangDynastyDataManager"):GetShareText()
  if param.sc_index == 1 then
    share_str = GetInst("ActivityMoneyGodManager"):GetMoneyGodShareCodePrefix()
    standReportEvent("9806", "WEALTH_SHARE_POPUP", "WechatButton", "click")
  else
    standReportEvent("9806", "TANG_SHARE_POPUP", "WechatButton", "click")
  end
  local code = self.view.widgets.shareMsgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(739))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxWx) then
          threadpool:work(function()
            ShowGameTipsWithoutFilter(GetS(102098))
            threadpool:wait(1)
            self:openWeixin()
          end)
        else
          ShowGameTipsWithoutFilter(GetS(102100))
        end
      end
    end
  end
end

function main_sharepasswordCtrl:share_qqBtnClick(obj, context)
  local param = self.model:GetIncomingParam()
  local share_str = GetInst("TangDynastyDataManager"):GetShareText()
  if param.sc_index == 1 then
    share_str = GetInst("ActivityMoneyGodManager"):GetMoneyGodShareCodePrefix()
    standReportEvent("9806", "WEALTH_SHARE_POPUP", "QqButton", "click")
  else
    standReportEvent("9806", "TANG_SHARE_POPUP", "QqButton", "click")
  end
  local code = self.view.widgets.shareMsgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo() then
      if GetClientInfo():isPC() then
        GetClientInfo():clickCopy(codeStr)
        ShowGameTipsWithoutFilter(GetS(739))
      elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
        GetClientInfo():clickCopy(codeStr)
        if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxQQ) then
          threadpool:work(function()
            ShowGameTipsWithoutFilter(GetS(102099))
            threadpool:wait(1)
            self:openQq()
          end)
        else
          ShowGameTipsWithoutFilter(GetS(102101))
        end
      end
    end
  end
end

function main_sharepasswordCtrl:ShareFrameClosebtnClick()
  self:Close()
end

function main_sharepasswordCtrl:ShareOpenWXClick()
  self:share_weixinBtnClick()
end

function main_sharepasswordCtrl:ShareOpenqqClick()
  self:share_qqBtnClick()
end

function main_sharepasswordCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("main_sharepasswordAutoGen")
end

function main_sharepasswordCtrl:PasswordFrameClosebtnClick()
  self:Close()
end

function main_sharepasswordCtrl:PasswordConfirmBtnClick()
  local code = self.view.widgets.passwordMsgInput:getText()
  local succ, resultCode = GetInst("TangDynastyDataManager"):ContainPrefix(code)
  if not succ then
    return
  end
  local splitCode = string.split(code, ":")
  code = splitCode[2] or code
  code = string.gsub(code, "\r\n", "")
  code = string.gsub(code, "\n", "")
  GetInst("TangDynastyDataManager"):ReqCodeExchange(function(retstr)
    local ret = safe_string2table(retstr)
    if not ret then
      return
    end
    if ret.ret == 0 then
      self.view.widgets.pageCtrl:setSelectedIndex(4)
      GetInst("TangDynastyService"):UpdateTaskStatus(function()
        if GetInst("MiniUIManager"):GetCtrl("main_mlbxtr") then
          GetInst("MiniUIManager"):GetCtrl("main_mlbxtr"):Refresh()
        end
      end)
    elseif ret.ret == 7000102 then
      self.view.widgets.pageCtrl:setSelectedIndex(3)
    elseif ret.ret == 7000104 or ret.ret == 7000105 then
      self.view.widgets.pageCtrl:setSelectedIndex(3)
    else
      self:ShowMsg(ret)
    end
  end, {
    code = code,
    mission_type = "tang_people"
  })
end

function main_sharepasswordCtrl:ShowMsg(ret)
  if ret.ret == 7000101 then
    ShowGameTipsWithoutFilter(GetS(102076))
  elseif ret.ret == 7000102 then
    ShowGameTipsWithoutFilter(GetS(102077))
  elseif ret.ret == 7000103 then
    ShowGameTipsWithoutFilter(GetS(102078))
  elseif ret.ret == 7000104 then
    ShowGameTipsWithoutFilter(GetS(102079))
  elseif ret.ret == 7000105 then
    ShowGameTipsWithoutFilter(GetS(102080))
  elseif ret.msg == "code invalid" then
    ShowGameTipsWithoutFilter(GetS(102076))
  end
end

function main_sharepasswordCtrl:LavalidationFrameClosebtnClick()
  self:Close()
end

function main_sharepasswordCtrl:LavalidationConfirmBtnClick()
  self.view.widgets.pageCtrl:setSelectedIndex(2)
  self.c_index = 2
  self.view.widgets.passwordMsgInput:setText("")
end

function main_sharepasswordCtrl:LavalidationShareBtnClick()
  self.view.widgets.pageCtrl:setSelectedIndex(1)
  self.c_index = 1
  GetInst("TangDynastyDataManager"):ReqCodeStatus(function(ret)
    if ret and ret.ret == 0 then
      self:OnShareCodeCallback(ret)
    end
  end)
end

function main_sharepasswordCtrl:SuccessFrameClosebtnClick()
  self:Close()
end

function main_sharepasswordCtrl:SuccessShareBtnClick()
  self.view.widgets.pageCtrl:setSelectedIndex(1)
  GetInst("TangDynastyDataManager"):ReqCodeStatus(function(ret)
    if ret and ret.ret == 0 then
      self:OnShareCodeCallback(ret)
    end
  end)
end

function main_sharepasswordCtrl:SuccessConfirmBtnClick()
  self:Close()
end

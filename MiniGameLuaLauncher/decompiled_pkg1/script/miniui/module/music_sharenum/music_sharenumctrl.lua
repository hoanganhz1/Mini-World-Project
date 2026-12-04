local music_sharenumCtrl = Class("music_sharenumCtrl", ClassList.UIBaseCtrl)
local n_CONCERT_CODE_INVALID = 200
local n_CONCERT_CODE_EXPIRE = 201
local n_CONCERT_CODE_SELF_LIMIT = 203
local n_CONCERT_CODE_EXCESS = 204
local n_CONCERT_CODE_REPEATED = 205

function music_sharenumCtrl:Create(param)
  return ClassList.music_sharenumCtrl.new(param)
end

function music_sharenumCtrl:Init(param)
end

function music_sharenumCtrl:Start()
  local param = self.model:GetIncomingParam()
  self.c_index = param.c_index
  GetInst("MusicNumShareManager"):requestConcertCodeStatus(function(rec)
    self:onConcertCodeCallBack(rec)
  end)
  self:refreshView()
end

function music_sharenumCtrl:refreshView()
  local param = self.model:GetIncomingParam()
  self.controller = self.view.root:getController("c2")
  self.controller:setSelectedIndex(self.c_index or 0)
  if self.c_index == 0 then
    self.view.widgets.carnival_msgText:setText(param.code)
    standReportEvent("9902", "MINI_POPUP_TOP", "Returnpopup", "view")
  elseif self.c_index == 1 then
    standReportEvent("9805", "FESTIVAL_SHARE_POPUP", "Sharepopup", "view")
    GetInst("MusicNumShareManager"):requestConcertCodeStatus(function(rec)
      self:onConcertCodeCallBack(rec)
    end)
  elseif self.c_index == 2 then
    self.view.widgets.password_msgTextInput:setText(param.code)
    self.view.widgets.password_msgText:setText(param.code)
    self.view.widgets.password_msgText:setVisible(false)
    self.view.widgets.password_msgTextInput:setVisible(true)
    standReportEvent("9805", "FESTIVAL_USE_POPUP", "Usepopup", "view")
  end
end

function music_sharenumCtrl:Refresh()
end

function music_sharenumCtrl:Reset()
end

function music_sharenumCtrl:onConcertCodeCallBack(rec)
  if rec and rec.ret and rec.ret == 0 and rec.msg then
    self.view.widgets.share_msgText:setText(rec.msg.code)
  end
end

function music_sharenumCtrl:FGUIHandleEvent(eventName)
end

function music_sharenumCtrl:carnival_lookDetailClick(obj, context)
  local code = self.view.widgets.carnival_msgText:getText()
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/MusicFestival",
    "miniui/miniworld/c_musicfestival"
  })
  GetInst("MiniUIManager"):OpenUI("MiNiMusicFestival", "miniui/miniworld/MusicFestival", "MiNiMusicFestivalAutoGen")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_music_popup"
  })
  GetInst("MiniUIManager"):OpenUI("music_sharenum", "miniui/miniworld/music_popup", "music_sharenumAutoGen", {c_index = 2, code = code})
  GetInst("MiniUIManager"):PopupUI("music_sharenumAutoGen")
  standReportEvent("9902", "MINI_POPUP_TOP", "Detailsbutton", "click")
end

function music_sharenumCtrl:carnival_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

function music_sharenumCtrl:share_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

function music_sharenumCtrl:openWeixin()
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

function music_sharenumCtrl:openQq()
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

function music_sharenumCtrl:share_weixinBtnClick(obj, context)
  local share_str = GetInst("MiNiMusicFestivalDataMgr"):GetYingyueJiaNianHuaMissionText()
  local code = self.view.widgets.share_msgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo():isPC() then
      GetClientInfo():clickCopy(codeStr)
      ShowGameTipsWithoutFilter(GetS(739))
    elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
      GetClientInfo():clickCopy(codeStr)
      if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxWx) then
        self:openWeixin()
      else
        ShowGameTipsWithoutFilter(GetS(101403))
      end
    end
    standReportEvent("9805", "FESTIVAL_SHARE_POPUP", "Wechatbutton", "click")
  end
end

function music_sharenumCtrl:share_qqBtnClick(obj, context)
  local share_str = GetInst("MiNiMusicFestivalDataMgr"):GetYingyueJiaNianHuaMissionText()
  local code = self.view.widgets.share_msgText:getText()
  if code and code ~= "" then
    local codeStr = share_str .. tostring(code)
    if GetClientInfo():isPC() then
      GetClientInfo():clickCopy(codeStr)
      ShowGameTipsWithoutFilter(GetS(739))
    elseif GetClientInfo():isAndroid() or GetClientInfo():isApple() then
      GetClientInfo():clickCopy(codeStr)
      if GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxQQ) then
        self:openQq()
      else
        ShowGameTipsWithoutFilter(GetS(101404))
      end
    end
    standReportEvent("9805", "FESTIVAL_SHARE_POPUP", "Qqbutton", "click")
  end
end

function music_sharenumCtrl:share_copyCodeBtnClick(obj, context)
  local share_str = GetInst("MiNiMusicFestivalDataMgr"):GetYingyueJiaNianHuaMissionText()
  local code = GetInst("MusicNumShareManager"):getConcertCode()
  if code then
    local codeStr = share_str .. tostring(code)
    GetClientInfo():clickCopy(codeStr)
    ShowGameTipsWithoutFilter("\229\183\178\229\164\141\229\136\182\230\136\144\229\138\159\239\188\140\229\191\171\229\142\187\229\136\134\228\186\171\229\144\167")
  end
end

function music_sharenumCtrl:password_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

function music_sharenumCtrl:refreshShareSucView()
  self.view.widgets.success_countTxt:setText("")
end

function music_sharenumCtrl:password_comfirmBtnClick(obj, context)
  local s1 = http_getS1()
  local gid = gen_gid()
  local url = string.format("%sminiw/mission?act=concert_code_exchange&%s", g_http_root, s1)
  local code = self.view.widgets.password_msgText:getText()
  if self.view.widgets.password_msgText:isVisible() then
    code = self.view.widgets.password_msgText:getText()
  else
    code = self.view.widgets.password_msgTextInput:getText()
    local share_str = GetInst("MiNiMusicFestivalDataMgr"):GetYingyueJiaNianHuaMissionText()
    local s, q = string.find(code, share_str)
    if s and q then
      code = string.split(code, share_str)[2]
    end
  end
  if not code or code == "" then
    ShowGameTipsWithoutFilter(GetS(101405))
    return
  end
  url = url .. string.format("&code=%s", code)
  ns_http.func.rpc(url, function(rec)
    threadpool:notify(gid, ErrorCode.OK, rec)
    if rec and rec.ret then
      if rec.ret == 0 then
        self.controller:setSelectedIndex(4)
        self:refreshShareSucView()
        local ctrl = GetInst("MiniUIManager"):GetCtrl("MiNiMusicFestival")
        if ctrl and GetInst("MiNiMusicFestivalService") then
          GetInst("MiNiMusicFestivalService"):UpdateTaskStatus(function()
            ctrl:RefreshMusic()
            ctrl:RefreshNum()
          end)
        end
      elseif rec.ret == n_CONCERT_CODE_INVALID then
        ShowGameTipsWithoutFilter("\229\175\134\231\160\129\233\148\153\232\175\175\239\188\140\232\175\183\232\190\147\229\133\165\230\173\163\231\161\174\231\154\132\233\159\179\228\185\144\229\175\134\231\160\129")
      elseif rec.ret == n_CONCERT_CODE_EXPIRE or rec.ret == n_CONCERT_CODE_EXCESS or rec.ret == n_CONCERT_CODE_REPEATED then
        self.c_index = 3
        self.controller:setSelectedIndex(3)
        self:refreshView()
      elseif rec.ret == n_CONCERT_CODE_SELF_LIMIT then
        ShowGameTipsWithoutFilter("\228\184\141\232\131\189\228\189\191\231\148\168\232\135\170\229\183\177\231\154\132\233\159\179\228\185\144\229\175\134\231\160\129\229\147\166")
      else
        ShowGameTipsWithoutFilter(rec.msg)
      end
    end
  end, nil, nil, true)
  threadpool:wait(gid, 3)
  standReportEvent("9805", "FESTIVAL_USE_POPUP", "Okbutton", "click")
end

function music_sharenumCtrl:lavalidation_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

function music_sharenumCtrl:lavalidation_confirmBtnClick(obj, context)
  self.c_index = 2
  self.controller:setSelectedIndex(2)
  self.view.widgets.password_msgTextInput:setVisible(true)
  self.view.widgets.password_msgText:setVisible(false)
  self.view.widgets.password_msgTextInput:setText("")
  self.view.widgets.password_msgText:setText("")
end

function music_sharenumCtrl:lavalidation_shareBtnClick(obj, context)
  self.c_index = 1
  self.controller:setSelectedIndex(1)
  standReportEvent("9805", "FESTIVAL_SHARE_POPUP", "Sharepopup", "view")
  GetInst("MusicNumShareManager"):requestConcertCodeStatus(function(rec)
    self:onConcertCodeCallBack(rec)
  end)
end

function music_sharenumCtrl:success_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

function music_sharenumCtrl:success_shareBtnClick(obj, context)
  self.controller:setSelectedIndex(1)
  standReportEvent("9805", "FESTIVAL_SHARE_POPUP", "Sharepopup", "view")
  GetInst("MusicNumShareManager"):requestConcertCodeStatus(function(rec)
    self:onConcertCodeCallBack(rec)
  end)
end

function music_sharenumCtrl:success_comfirmBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("music_sharenumAutoGen")
end

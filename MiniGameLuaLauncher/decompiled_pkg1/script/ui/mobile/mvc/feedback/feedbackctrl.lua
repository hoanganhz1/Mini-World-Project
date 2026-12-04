local FeedbackCtrl = Class("FeedbackCtrl", ClassList.UIBaseCtrl)

function FeedbackCtrl:Create(param)
  return ClassList.FeedbackCtrl.new(param)
end

function FeedbackCtrl:Init(param)
  self.define.FeedbackList = GetInst("FeedbackManager"):GetFeedBackList()
  self.define.tickType = {
    NORMAL = 1,
    TRIGGER = 8,
    RECHARGE = 9,
    BUGQUST = 10
  }
  self.enableEscapeClose = true
end

function FeedbackCtrl:Start()
  self.view:InitEntry(self.define.FeedbackList)
  self.view:UpdateContent(self.define.tickType.NORMAL)
end

function FeedbackCtrl:Refresh()
  self.view:UpdateTickBtn(self.define.FeedbackList)
  self.view:UpdateContent()
  self.model:SetByKey("selectTick", 0)
end

function FeedbackCtrl:OnShow()
end

function FeedbackCtrl:Close()
  self:HideFeedback()
end

function FeedbackCtrl:ConfirmOnClicked()
  self:HideFeedback()
end

function FeedbackCtrl:HideFeedback()
  GetInst("UIManager"):Close("Feedback")
end

function FeedbackCtrl:TickBtnOnClick()
  local id = this:GetClientID()
  self.view:UpdateTickBtn(self.define.FeedbackList, id)
  self.view:UpdateContent(id)
  self.model:SetByKey("selectTick", id)
end

function FeedbackCtrl:ConfirmBtnOnClick()
  local tickType = self.model:GetByKey("selectTick")
  if tickType == 0 then
    ShowGameTips(GetS(35816), 3)
    return
  end
  local content = getglobal("FeedbackContextEdit"):GetText()
  local list = self.define.FeedbackList
  if content == "" or string.len(content) < 10 or list[tickType].content and list[tickType].content == content then
    ShowGameTips(GetS(35817), 3)
    return
  end
  local uin = AccountManager:getUin()
  local id = tickType
  local msg = JSON:encode(content)
  local mailqq = getglobal("FeedbackEmailEdit"):GetText()
  local platform = GetClientInfo():getPlatform() or "nil"
  local device = GetClientInfo():getDeviceID() or "nil"
  local ip = AccountManager:get_outer_ip_and_delay() or "nil"
  local apiID = GetClientInfo():GetAppId() or "nil"
  local lang = get_game_lang() or "nil"
  local country = get_game_country() or "nil"
  local params = "&id=" .. id .. "&msg=" .. msg .. "&mailqq=" .. mailqq .. "&platform=" .. platform .. "&device=" .. device .. "&ip=" .. ip
  
  local function callback(ret)
    print("sdasda", ret)
    self:RepFeedback(ret)
  end
  
  ShowLoadLoopFrame(true, "file:feedback -- func:ConfirmBtnOnClick")
  local url = g_http_root_map .. "miniw/profile/?act=player_feedback&" .. params .. "&" .. http_getS1Map()
  print("url=", url)
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function FeedbackCtrl:RepFeedback(ret)
  print("ret=", ret)
  ShowLoadLoopFrame(false)
  if ret and ret.ret and ret.ret == 0 then
    MessageBox(4, GetS(35819))
    AccountManager:addFeedBack()
    GetInst("UIManager"):Close("Feedback")
  else
    MessageBox(4, GetS(35818))
  end
end

function FeedbackCtrl:FeedBack_OnFocusGained()
  getglobal("FeedbackContextEditHint"):Hide()
end

function FeedbackCtrl:FeedBack_OnTabPressed()
end

function FeedbackCtrl:FeedBackEmail_OnFocusGained()
  getglobal("FeedbackEmailEditHint"):Hide()
end

local function CreateFriendPay(_path)
  local _server = ClientUrl:GetUrl("FriendPay").url
  
  local builder = {
    url = _server .. _path,
    authparams = nil,
    addparam = function(self, name, value, url_escape)
      if value == nil then
        return self
      end
      value = url_escape and gFunc_urlEscape(value) or value
      local param = tostring(name) .. "=" .. value
      if self.authparams then
        self.authparams = self.authparams .. "&" .. param
      else
        self.authparams = param
      end
      return self
    end,
    finish = function(self)
      if self.authparams then
        self.url = self.url .. "?" .. self.authparams
      end
      return self.url
    end
  }
  return builder
end

local function MakeReqPayUrl(money)
  local nickname = AccountManager:getNickName()
  local avatarUrl = HeadCtrl.headUrl
  local uin = AccountManager:getUin() or get_default_uin()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local ostime = os.time()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local headidx = GetHeadIconIndex()
  local url = CreateFriendPay("api/getUrlAdder"):addparam("money_amount", money):addparam("nickname", nickname, true):addparam("avatarUrl", avatarUrl):addparam("uin", uin):addparam("s2t", pure_s2t_):addparam("auth", md5):addparam("time", ostime):addparam("headIndex", headidx and tostring(headidx)):finish()
  print("[MakePayUrl_1] money=" .. tostring(money) .. ", url=" .. tostring(url))
  return url
end

function MakePayUrl(money, funcCallback)
  local requrl = MakeReqPayUrl(money)
  local func = funcCallback or function()
  end
  
  local function RespFriendPayUrl(retstr)
    local ret, data = pcall(JSON.decode, JSON, retstr)
    if not ret or type(data) ~= "table" then
      print("[MakePayUrl_error] retstr=" .. tostring(retstr) .. ", error=" .. tostring(data))
      func()
      return
    end
    if data.msg == "Success" then
      local url = data.data and data.data.url
      print("[MakePayUrl_2] url=" .. tostring(url))
      func(url)
      return
    end
    if data.msg == "Overspending_error" or data.msg == "Overnumber_error" then
      ShowGameTips(GetS(9904))
    elseif type(data.msg) == "string" then
      ShowGameTips("Error Code:" .. tostring(data.msg))
    end
    print("[MakePayUrl_error] errorcode=" .. tostring(data.msg))
    func()
  end
  
  ns_http.func.rpc_string_raw(requrl, RespFriendPayUrl)
end

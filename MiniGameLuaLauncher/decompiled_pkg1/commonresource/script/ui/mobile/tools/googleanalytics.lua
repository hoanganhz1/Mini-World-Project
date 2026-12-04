_G.GoogleAnalytics = {
  URL = "https://www.google-analytics.com/collect",
  HTTP_VERSION = 1,
  TID = "UA-100701708-2",
  CID = 153732679,
  PostType = {EVENT = "event", PAGEVIEW = "pageview"},
  Categories = {
    [411] = "pc411"
  },
  Actions = {
    CREATE_ROLE = "create_role",
    ENTER_NOVICE_MAP = "enter_novice_map",
    GAME_PASSED_TIME = "game_passed_time",
    LOGIN = "game_client_login"
  },
  APPLIED_API_ID_LIST = {
    [411] = true
  }
}

function GoogleAnalytics:CreatePostBuilder()
  local GoogleAnalyticsPostBuilder = {
    googleAnalytics = self,
    category = nil,
    action = nil,
    label = nil,
    value = 0
  }
  
  function GoogleAnalyticsPostBuilder:SetCategory(category)
    self.category = category
    return self
  end
  
  function GoogleAnalyticsPostBuilder:SetAction(action)
    self.action = action
    return self
  end
  
  function GoogleAnalyticsPostBuilder:SetLabel(label)
    self.label = label
    return self
  end
  
  function GoogleAnalyticsPostBuilder:SetValue(value)
    self.value = value
    return self
  end
  
  function GoogleAnalyticsPostBuilder:Post()
    return self.googleAnalytics:Post(self.category, self.action, self.label, self.value)
  end
  
  return GoogleAnalyticsPostBuilder
end

function GoogleAnalytics:Post(category, action, label, value)
  local apiId = GetClientInfo():GetAppId()
  local bMatched = self.APPLIED_API_ID_LIST[apiId]
  if not bMatched then
    return
  end
  local url = self.URL
  local requestUrl = url .. "?"
  local type = self.PostType.EVENT
  local requestEntity = {
    v = self.HTTP_VERSION,
    tid = self.TID,
    cid = self.CID,
    t = type,
    ec = category or self.Categories[apiId],
    ea = action or prefix,
    el = label,
    ev = value or 0,
    z = os.clock() * 1000
  }
  for k, v in pairs(requestEntity) do
    requestUrl = requestUrl .. k .. "=" .. v .. "&"
  end
  local json = JSON:encode(requestEntity)
  requestUrl = string.sub(requestUrl, 0, string.len(requestUrl) - 1)
  print("GooglAnalytics:Post(): after requestUrl = " .. tostring(requestUrl))
  ns_http.func.rpc(requestUrl)
  return self
end

local cmgr = ClientUrl
local ClientUrl = SandboxClass:Class("ClientUrl")

function ClientUrl:constructor()
  self._mgr = ClientUrl
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
end

function ClientUrl:splitUrlList(str)
  local strList = utils.split(str, "\n")
  local urls = {}
  for i = 1, #strList, 3 do
    local urlinfo = {
      url = strList[i],
      port = tonumber(strList[i + 1]),
      isHttps = strList[i + 2] == "1"
    }
    urls[#urls + 1] = urlinfo
  end
  return urls
end

function ClientUrl:GetUrl(key)
  local urlInfo = cmgr:GetUrl(key)
  return urlInfo
end

function ClientUrl:GetNextUrl(key)
  local urlInfo = cmgr:GetNextUrl(key)
  return urlInfo
end

function ClientUrl:GetUrlString(key, suffix)
  suffix = suffix or ""
  local url = cmgr:GetUrlString(key, suffix)
  return url
end

function ClientUrl:GetNextUrlString(key, suffix)
  suffix = suffix or ""
  local url = cmgr:GetNextUrlString(key, suffix)
  return url
end

function ClientUrl:GetUrlList(key)
  local str = cmgr:GetUrlListToLua(key)
  return self:splitUrlList(str)
end

function ClientUrl:GetRandomUrlList(key)
  local str = cmgr:GetUrlListToLua(key)
  local urls = self:splitUrlList(str)
  for i = #urls, 1, -1 do
    local idx = math.random(i)
    urls[i], urls[idx] = urls[idx], urls[i]
  end
  return urls
end

function ClientUrl:UrlToString(urlinfo, suffix)
  suffix = suffix or ""
  if #urlinfo.url == 0 then
    return ""
  end
  if urlinfo.port == 0 then
    return urlinfo.url + suffix
  elseif urlinfo.isHttps then
    return string.format("https://%s:%d/%s", urlinfo.url, urlinfo.port, suffix)
  else
    return string.format("http://%s:%d/%s", urlinfo.url, urlinfo.port, suffix)
  end
end

_G.ClientUrl = ClientUrl:new()

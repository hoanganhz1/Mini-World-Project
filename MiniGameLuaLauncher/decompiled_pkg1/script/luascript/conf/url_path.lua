UrlPath = {}

function UrlPath:GetPath(urlInfoTable, extPath)
  if urlInfoTable and urlInfoTable.path then
    if extPath then
      return urlInfoTable.path .. extPath
    end
    return urlInfoTable.path
  end
  return ""
end

function UrlPath:GetServerUrl(urlInfoTable)
  if urlInfoTable and urlInfoTable.serverListKey then
    return ClientUrl:GetUrlString(urlInfoTable.serverListKey)
  else
    return ""
  end
end

function UrlPath:GetAddress(urlInfoTable, extPath)
  local url = self:GetServerUrl(urlInfoTable)
  local path = self:GetPath(urlInfoTable)
  if extPath then
    path = path .. extPath
  end
  return string.format("%s%s", url, path)
end

function UrlPath:GetAddressByServerUrl(serverUrl, urlInfoTable)
  local path = self:GetPath(urlInfoTable)
  return string.format("%s%s", serverUrl, path)
end

function UrlPath:GetAddressByPath(path, urlInfoTable)
  local url = self:GetServerUrl(urlInfoTable)
  return string.format("%s%s", url, path)
end

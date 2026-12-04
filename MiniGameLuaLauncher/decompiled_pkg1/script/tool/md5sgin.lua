local Md5Sgin = Class("Md5Sgin")

function Md5Sgin:GetInst()
  if not _G.Md5Sgin then
    _G.Md5Sgin = ClassList.Md5Sgin.instance()
  end
  return _G.Md5Sgin
end

function Md5Sgin:SetUrlEncode(urlEncode)
  self.urlEncode = urlEncode
end

function Md5Sgin:GetMd5ByStringParam(allParam, key, post_, mini_auth, mini_payload)
  local otherInfoIndex = string.find(allParam, "?")
  if otherInfoIndex then
    allParam = string.sub(allParam, otherInfoIndex + 1)
  end
  local paramTable = string.split(allParam, "&")
  local parseTable = {}
  for i, v in pairs(paramTable) do
    local otherInfoIndex = string.find(v, "=")
    if otherInfoIndex then
      local paramValue = string.sub(v, otherInfoIndex + 1)
      local paramKey = string.sub(v, 1, otherInfoIndex - 1)
      if self.urlEncode then
        table.insert(parseTable, {
          key = paramKey,
          value = url_encode(paramValue)
        })
      else
        table.insert(parseTable, {key = paramKey, value = paramValue})
      end
    end
  end
  return self:getMd5(parseTable, key, post_, mini_auth, mini_payload)
end

function Md5Sgin:GetMd5ByTableParam(tableParam, key, post_, mini_auth, mini_payload)
  local parseTable = {}
  for i, v in pairs(tableParam) do
    table.insert(parseTable, {key = i, value = v})
  end
  return self:getMd5(parseTable, key, post_, mini_auth, mini_payload)
end

function Md5Sgin:getMd5(parseTable, key, post_, mini_auth, mini_payload)
  table.sort(parseTable, function(paramA, paramB)
    local length = math.min(string.len(paramA.key), string.len(paramB.key))
    for i = 1, length do
      local aByte = string.byte(paramA.key, i)
      local bByte = string.byte(paramB.key, i)
      if aByte ~= bByte then
        return aByte < bByte
      end
    end
    return string.len(paramA.key) < string.len(paramB.key)
  end)
  local paramStr = ""
  for i, v in ipairs(parseTable) do
    paramStr = string.format("%s&%s=%s", paramStr, v.key, v.value)
  end
  paramStr = string.sub(paramStr, 2)
  if post_ then
    paramStr = paramStr .. post_ .. key
  else
    paramStr = paramStr .. key
  end
  local auth = ""
  if mini_auth and mini_auth ~= "" then
    auth = auth .. mini_auth
  end
  if mini_payload and mini_payload ~= "" then
    auth = auth .. mini_payload
  end
  if auth ~= "" then
    paramStr = auth .. paramStr
  end
  print("md5 info str is ", paramStr)
  return gFunc_getmd5(paramStr)
end

Md5Sgin:GetInst()

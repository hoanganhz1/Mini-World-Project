local AIFileManager = ClassEx("AIFileManager")
local instance

function AIFileManager:GetInst()
  if instance == nil then
    instance = ClassList.AIFileManager.instance()
  end
  return instance
end

function AIFileManager:Init(param)
  self.bEncrypt = true
  self.encryptHead = "a0817i"
  self.headLen = string.len(self.encryptHead)
end

function AIFileManager:SaveFile(filename, contant)
  if not contant or contant == "" then
    return false
  end
  if self.bEncrypt then
    contant = self:Encrypt(contant)
    if not contant then
      return false
    end
    contant = self.encryptHead .. contant
  end
  GetInst("UgcFileSystem"):SaveFile(filename, contant)
  return true
end

function AIFileManager:ReadFile(filename)
  local contant = GetInst("UgcFileSystem"):ReadFile(filename)
  if not contant or contant == "" then
    return nil
  end
  if self:IsEncrypted(contant) then
    contant = string.sub(contant, self.headLen + 1, -1)
    contant = self:Decrypt(contant)
    if not contant then
      return nil
    end
  end
  return contant
end

function AIFileManager:LoadReadFile(filename)
  local contant = gFunc_readPakgAndWritePatTxtFile(filename)
  if not contant or contant == "" then
    return nil
  end
  if self:IsEncrypted(contant) then
    contant = string.sub(contant, self.headLen + 1, -1)
    contant = self:Decrypt(contant)
    if not contant then
      return nil
    end
  end
  return contant
end

function AIFileManager:Encrypt(contant)
  local ok, encryptStr = pcall(xxtea.encrypt, contant, string.len(contant), "b64")
  if ok then
    return encryptStr
  end
  return nil
end

function AIFileManager:Decrypt(contant)
  local ok, str = pcall(xxtea.decrypt, contant, string.len(contant), "b64")
  if ok then
    return str
  end
  return nil
end

function AIFileManager:IsEncrypted(contant)
  if string.len(contant) < self.headLen then
    return false
  end
  local head = string.sub(contant, 1, self.headLen)
  if head and head == self.encryptHead then
    return true
  end
  return false
end

function AIFileManager:SerializeToTable(data)
  if not data then
    return nil
  end
  if "table" == type(data) then
    local temp = {}
    if data.SerializeMembers then
      local len = #data.SerializeMembers
      if 0 < len then
        for i = 1, len do
          local key = data.SerializeMembers[i]
          temp[key] = self:SerializeToTable(data[key])
        end
      else
      end
    elseif data.SerializeMemberIdxs then
      local len = #data.SerializeMemberIdxs
      if 0 < len then
        for i = 1, len do
          local key = data.SerializeMemberIdxs[i]
          temp[i] = self:SerializeToTable(data[key])
        end
      end
    else
      for k, v in pairs(data) do
        if not v then
          if type(v) == "boolean" then
            temp[k] = false
          else
            temp[k] = nil
          end
        else
          temp[k] = self:SerializeToTable(v)
        end
      end
    end
    return temp
  else
    return data
  end
  return nil
end

function AIFileManager:SerializeToJson(data)
  local luaTable = self:SerializeToTable(data)
  local json = JSON:encode(luaTable)
  return json
end

function AIFileManager:UnSerializeJsonToTable(json)
  local luaTable = json2table(json)
  return luaTable
end

function AIFileManager:UnSerializeFileToTable(filename)
  local json = self:ReadFile(filename)
  if not json or json == "" then
    return nil
  end
  local luaTable = json2table(json)
  return luaTable
end

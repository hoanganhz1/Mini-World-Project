local UgcBluePrintListDesc = ClassEx("UgcBluePrintListDesc")
local instance

function UgcBluePrintListDesc:GetInst()
  if instance == nil then
    instance = ClassList.UgcBluePrintListDesc.instance()
  end
  return instance
end

function UgcBluePrintListDesc:Init()
  self.descDB = {
    [CustomBluePrint] = {},
    [ResBluePrint] = {}
  }
end

function UgcBluePrintListDesc:ToTable(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return
  end
  local descList = {}
  self:CopyMember(self.descDB[libType], descList)
  return descList
end

function UgcBluePrintListDesc:ToJson(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return
  end
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable(libType))
end

function UgcBluePrintListDesc:CopyMember(src, desc)
  for id, brief in pairs(src) do
    desc[id] = UgcDeepCopy(brief)
  end
end

function UgcBluePrintListDesc:InitFromTable(libType, descList)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return
  end
  self.descDB[libType] = {}
  self:CopyMember(descList, self.descDB[libType])
end

function UgcBluePrintListDesc:Load(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  if not GetInst("UgcFileSystem"):IsFileExisted(self:GetFilePath(libType)) then
    return false
  end
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetFilePath(libType))
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  self:InitFromTable(libType, info)
  return true
end

function UgcBluePrintListDesc:Save(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return
  end
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable(libType))
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(self:GetFilePath(libType), json)
  end
end

function UgcBluePrintListDesc:GetFilePath(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return ""
  end
  local dir = GetInst("UgcBluePrintService"):GetFileDir(libType)
  return string.format("%sblueprintDesc.DB", dir)
end

function UgcBluePrintListDesc:Clear(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return
  end
  self.descDB[libType] = {}
end

function UgcBluePrintListDesc:GenBluePrintDesc(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  self.descDB[libType] = {}
  if UGCBluePrintMgrIns then
    local num = UGCBluePrintMgrIns:GetBluePrintNums(libType)
    for index = 0, num - 1 do
      local blueprint = UGCBluePrintMgrIns:GetBluePrint(libType, index)
      if blueprint then
        table.insert(self.descDB[libType], {
          name = blueprint:GetName(),
          key = blueprint:GetKey()
        })
      end
    end
  end
  return true
end

function UgcBluePrintListDesc:AddBluePrint(libType, key, name)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  if not key or not name then
    return false
  end
  table.insert(self.descDB[libType], {name = name, key = key})
  return true
end

function UgcBluePrintListDesc:DeleteBluePrint(libType, idx)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  if not self.descDB[libType][idx] then
    return false
  end
  table.remove(self.descDB[libType], idx)
  return true
end

function UgcBluePrintListDesc:RenameBluePrint(libType, idx, newName)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  if not newName then
    return false
  end
  if not self.descDB[libType][idx] then
    return false
  end
  self.descDB[libType][idx].name = newName
  return true
end

function UgcBluePrintListDesc:CopyBluePrint(fromType, idx, toType)
  if not fromType or type(fromType) ~= "number" or not self.descDB[fromType] then
    return false
  end
  if not toType or type(toType) ~= "number" or not self.descDB[toType] then
    return false
  end
  if not idx or type(idx) ~= "number" or not self.descDB[fromType][idx] then
    print("blueprint CopyBluePrintDesc error ", fromType, idx, toType)
    return false
  end
  local desc = UgcDeepCopy(self.descDB[fromType][idx])
  table.insert(self.descDB[toType], desc)
  return true
end

function UgcBluePrintListDesc:GetBluePrintDescDB(libType)
  if not libType or type(libType) ~= "number" or not self.descDB[libType] then
    return false
  end
  return self.descDB[libType]
end

function UgcBluePrintListDesc:IsBluePrintAuthor(desc)
  if not (desc and desc.key) or type(desc.key) ~= "string" then
    return false
  end
  local strTable = string.split(desc.key, "_")
  if not strTable or type(strTable) ~= "table" or #strTable < 3 then
    return false
  end
  local strUin = string.gsub(tostring(strTable[1]), "bp", "") or ""
  local uin = tonumber(strUin)
  local mapConv = AccountManager:getUin() == AccountManager:GetUinFromWorldToolsInfoFile(UGCGetInst("UGCMgr"):GetCurOwid())
  if uin ~= AccountManager:getUin() and not mapConv then
    return false
  end
  return true
end

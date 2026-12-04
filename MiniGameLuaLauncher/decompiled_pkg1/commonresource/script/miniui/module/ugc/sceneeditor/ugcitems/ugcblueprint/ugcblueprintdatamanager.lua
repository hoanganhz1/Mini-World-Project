local UgcBluePrintDataManager = Class("UgcBluePrintDataManager")
local instance

function UgcBluePrintDataManager:GetInst()
  if instance == nil then
    instance = ClassList.UgcBluePrintDataManager.instance()
  end
  return instance
end

function UgcBluePrintDataManager:Init()
  CustomBluePrint = 0
  OfficialBluePrint = 1
  ResBluePrint = 2
end

function UgcBluePrintDataManager:LoadCustomBluePrint()
  UGCBluePrintMgrIns:Release(CustomBluePrint)
  UGCBluePrintMgrIns:LoadBluePrint(CustomBluePrint)
  UGCBluePrintMgrIns:SortBluePrints(CustomBluePrint)
end

function UgcBluePrintDataManager:EnterWorld()
  local needSave = false
  GetInst("UgcBluePrintListDesc"):Clear(ResBluePrint)
  GetInst("UgcBluePrintListDesc"):Load(ResBluePrint)
  local blueprintDB = GetInst("UgcBluePrintListDesc"):GetBluePrintDescDB(ResBluePrint)
  if blueprintDB and #blueprintDB == 0 then
    UGCBluePrintMgrIns:LoadBluePrint(ResBluePrint)
    needSave = true
  else
    for index, desc in ipairs(blueprintDB or {}) do
      if GetInst("UgcBluePrintListDesc"):IsBluePrintAuthor(desc) then
        local blueprint = UGCBluePrintMgrIns:GetOrNewBluePrint(ResBluePrint, desc.key)
        if blueprint then
          blueprint:SetName(desc.name)
        end
      end
    end
  end
  local listData = GetInst("UgcBluePrintService"):GetUploadList()
  local num = #listData
  for i = 0, num - 1 do
    local blueprint = UGCBluePrintMgrIns:GetOrNewBluePrint(ResBluePrint, listData[i + 1].localId)
    if blueprint then
      blueprint:SetName(listData[i + 1].name)
    end
  end
  UGCBluePrintMgrIns:SortBluePrints(ResBluePrint)
  GetInst("UgcBluePrintListDesc"):GenBluePrintDesc(ResBluePrint)
  if needSave then
    GetInst("UgcBluePrintListDesc"):Save(ResBluePrint)
  end
  if AccountManager:getMultiPlayer() ~= 2 then
    needSave = false
    GetInst("UgcBluePrintListDesc"):Clear(CustomBluePrint)
    GetInst("UgcBluePrintListDesc"):Load(CustomBluePrint)
    local blueprintDB = GetInst("UgcBluePrintListDesc"):GetBluePrintDescDB(CustomBluePrint)
    if blueprintDB and #blueprintDB == 0 then
      UGCBluePrintMgrIns:LoadBluePrint(CustomBluePrint)
      needSave = true
    else
      for index, desc in ipairs(blueprintDB or {}) do
        if GetInst("UgcBluePrintListDesc"):IsBluePrintAuthor(desc) then
          local blueprint = UGCBluePrintMgrIns:GetOrNewBluePrint(CustomBluePrint, desc.key)
          if blueprint then
            blueprint:SetName(desc.name)
          end
        end
      end
    end
    UGCBluePrintMgrIns:SortBluePrints(CustomBluePrint)
    GetInst("UgcBluePrintListDesc"):GenBluePrintDesc(CustomBluePrint)
    if needSave then
      GetInst("UgcBluePrintListDesc"):Save(CustomBluePrint)
    end
  end
  local officelistData = GetInst("UgcBluePrintService"):GetOfficeList()
  num = #officelistData
  UGCBluePrintMgrIns:InitCloudBluePrint(OfficialBluePrint, #officelistData)
  for i = 0, num - 1 do
    local info = UGCBluePrintMgrIns:GetBluePrint(OfficialBluePrint, i)
    if info then
      local name = officelistData[i + 1].name
      if name and name ~= "" then
        info:SetName(officelistData[i + 1].name)
      end
      info:SetKey(officelistData[i + 1].id)
    end
  end
  if 0 < num then
    local blueprint = UGCBluePrintMgrIns:GetBluePrint(OfficialBluePrint, 0)
    if blueprint then
      local oldName = blueprint:GetName()
      if UGCBluePrintMgrIns:LoadCloudBluePrint(OfficialBluePrint, blueprint:GetKey()) then
        UGCBluePrintMgrIns:SetFirstSelectBluePrint()
      end
      blueprint:SetName(oldName)
    end
  end
end

function UgcBluePrintDataManager:QuitWorld()
end

function UgcBluePrintDataManager:GetInfoById(localId, bpType)
  local num = UGCBluePrintMgrIns:GetBluePrintNums(bpType)
  for i = 1, num do
    local info = UGCBluePrintMgrIns:GetBluePrint(bpType, i - 1)
    if info:GetKey() == localId then
      return info, i
    end
  end
end

function UgcBluePrintDataManager:GetInfoFromMapById(localId)
  return self:GetInfoById(localId, CustomBluePrint)
end

function UgcBluePrintDataManager:GetInfoFromOfficeById(localId)
  return self:GetInfoById(localId, OfficialBluePrint)
end

function UgcBluePrintDataManager:GetInfoFromResById(localId)
  return self:GetInfoById(localId, ResBluePrint)
end

function UgcBluePrintDataManager:GetBluePrintNums(bpType)
  return UGCBluePrintMgrIns:GetBluePrintNums(bpType)
end

function UgcBluePrintDataManager:GetMapBluePrintCount()
  return self:GetBluePrintNums(CustomBluePrint)
end

function UgcBluePrintDataManager:GetOfficeBluePrintCount()
  return self:GetBluePrintNums(OfficialBluePrint)
end

function UgcBluePrintDataManager:GetResFromResById()
  return self:GetBluePrintNums(ResBluePrint)
end

function UgcBluePrintDataManager:BluePrintMaxCount()
  return 256
end

function UgcBluePrintDataManager:GetBluePrintById(resLib, localId)
  if resLib == 2 then
    return self:GetInfoById(localId, ResBluePrint)
  else
    return self:GetInfoById(localId, CustomBluePrint)
  end
end

function UgcBluePrintDataManager:pickUpVox()
  local rootPath = "/data/ugcres"
  gFunc_makeStdioDir(rootPath)
  local target = rootPath .. "/bluePrint.vox"
  if gFunc_isStdioFileExist(target) then
    gFunc_deleteStdioFile(target)
  end
  local ret, chooseFileName = GetClientInfo():showFilePicker(target, "", "*.vox", "\230\148\175\230\140\129\230\160\188\229\188\143(*.vbox);\000*.vbox;\000\000")
  print("showFilePicker", ret, chooseFileName)
  if ret then
    UGCBluePrintMgrIns:ConvertVox2Vbp(target, "")
    self:LoadCustomBluePrint()
    ShowGameTips("\229\175\188\229\133\165\229\174\140\230\136\144")
  end
end

function UgcBluePrintDataManager:CreateOfficeBluePrint()
  local rootPath = "/data/ugcres/vox"
  local baseFile = rootPath .. "/fileList.lua"
  local outputFile = rootPath .. "/outPut.txt"
  ShowGameTips("\229\188\128\229\167\139\229\175\188\229\133\165\230\150\135\228\187\182:" .. rootPath)
  if not gFunc_isStdioDirExist(rootPath) then
    print("root path not find")
    return
  end
  if gFunc_isStdioFileExist(baseFile) then
    local content = ScriptSupportSetting:readFile(baseFile, true)
    local ret = StrToTable(content)
    if ret then
      local nameMap = {}
      local setTime = 0
      for file, name in pairs(ret or {}) do
        local path = rootPath .. "/" .. file
        if gFunc_isStdioFileExist(path) then
          local outNames = UGCBluePrintMgrIns:ConvertVox2Vbp(path, name, setTime)
          outNames = string.split(outNames, ";") or {}
          for _, oneName in pairs(outNames) do
            local pos = string.find(oneName, "|")
            if pos then
              local blueLocalId = string.sub(oneName, 0, pos - 1)
              nameMap[blueLocalId .. ""] = string.sub(oneName, pos + 1)
            end
          end
          if 0 < #outNames then
            setTime = setTime + #outNames
          else
            setTime = setTime + 1
          end
        end
      end
      local content = ScriptSupportCtrl:tableToJson(nameMap) or ""
      ScriptSupportSetting:writeFile(outputFile, content, true)
      ShowGameTips("\229\175\188\229\133\165\230\150\135\228\187\182\230\136\144\229\138\159")
    else
      ShowGameTips("\229\164\177\232\180\165:" .. (ret or ""))
      print("CreateOfficeBluePrint fail!", ret)
    end
  end
end

function UgcBluePrintDataManager:SetGloaderActorBody(gloader, blueprint)
  if blueprint and gloader then
    local texture = blueprint:GetTexture()
    if texture then
      gloader:setTexture(texture)
      return
    end
    local dim = blueprint:GetDim()
    local sizeX = dim.x + 1
    local sizeY = dim.y + 1
    local sizeZ = dim.z + 1
    sizeY = 1 < sizeY and sizeY or 2
    local PI = 3.141592653589793
    local angle = 45
    local lookAt = {
      x = 0,
      y = sizeY * 10 * 0.15,
      z = 0
    }
    local eyePos = {
      x = 0,
      y = sizeY * 10 * 0.5,
      z = 0
    }
    local tangent = math.tan(angle / 180 * PI)
    local len = math.abs(lookAt.y - eyePos.y) / tangent
    if sizeX > sizeZ then
      eyePos.x = -len
    else
      eyePos.z = -len
    end
    local tmp = {
      x = eyePos.x - lookAt.x,
      y = eyePos.y - lookAt.y,
      z = eyePos.z - lookAt.z
    }
    local dis = math.sqrt(tmp.x * tmp.x + tmp.y * tmp.y + tmp.z * tmp.z)
    local normal = {
      x = tmp.x / dis,
      y = tmp.y / dis,
      z = tmp.z / dis
    }
    local offset = 150
    eyePos = {
      x = lookAt.x + normal.x * (dis + offset),
      y = lookAt.y + normal.y * (dis + offset),
      z = lookAt.z + normal.z * (dis + offset)
    }
    local texture = UGCBluePrintMgrIns:genBluePrintTexture(blueprint, 20, eyePos.x, eyePos.y, eyePos.z, lookAt.x, lookAt.y, lookAt.z)
    if texture then
      gloader:setTexture(texture)
    end
  end
end

function UgcBluePrintDataManager:SetGloaderShowBluePrint(gloader, lib, localId)
  if not gloader then
    return
  end
  gloader:setCustomData(localId)
  gloader:setURL("ui://clear")
  GetInst("UgcBluePrintService"):DownBluePrint(lib, localId, function(value, id)
    if value == 0 then
      if tolua.isnull(gloader) then
        return
      end
      local key = gloader:getCustomData()
      if key ~= nil and tostring(key) == tostring(id) and UGCBluePrintMgrIns then
        local blueprint = UGCBluePrintMgrIns:LoadCloudBluePrint(lib, key)
        if lib == OfficialBluePrint then
          local info = GetInst("UgcBluePrintService"):GetOfficeInfo(id)
          if info and info.name ~= "" then
            blueprint:SetName(info.name)
          end
          local imgPath = GetInst("UgcBluePrintService"):GetOfficeImgPathById(id)
          if imgPath and gFunc_isStdioFileExist(imgPath) then
            gloader:setURL(imgPath)
            return
          end
        end
        self:SetGloaderActorBody(gloader, blueprint)
      end
    else
      print("SetGloaderShowBluePrint down error!", localId, value)
    end
  end)
end

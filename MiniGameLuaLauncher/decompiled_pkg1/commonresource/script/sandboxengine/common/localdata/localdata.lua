local CJson = require("cjson")
local LocalData = ClassEx("LocalData")
local DESC_SUFFIX = "_desc_"
local BAK_SUFFIX = "_bak_"

local function errorLog(...)
  local lineNum = debug.getinfo(2).currentline
  print("LocalData ERROR:", "line", lineNum, ...)
end

LocalData.__private = {}
local __private = LocalData.__private
local msgpack = loadwwwcache("MessagePack")
msgpack.set_number("float")
msgpack.set_array("without_hole")
LocalData.s_SerializeFlags = {
  messagePack = {
    todo = function(t)
      local ok, msg = pcall(msgpack.pack, msgpack, t)
      if ok then
        return msg
      else
        errorLog("table to msgpack failed")
      end
    end,
    undo = function(str)
      local ok, t = pcall(msgpack.unpack, msgpack, str)
      if ok and type(t) == "table" then
        return t
      else
        errorLog("msgpack to table failed ", str)
      end
    end
  },
  json = {
    todo = function(t)
      local ok, json = pcall(CJson.encode, t)
      if ok then
        return json
      else
        errorLog("table to json failed")
      end
    end,
    undo = function(str)
      local ok, t = pcall(CJson.decode, str)
      if ok and type(t) == "table" then
        return t
      else
        errorLog("json to table failed ", str)
      end
    end
  }
}
LocalData.s_EncryptFlag = {
  xxtea = {
    todo = function(str)
      local ok, encryptStr = pcall(xxtea.encrypt, str, string.len(str))
      if ok then
        return encryptStr
      else
        errorLog("xxtea todo failed ", str)
      end
    end,
    undo = function(encryptStr)
      local ok, str = pcall(xxtea.decrypt, encryptStr, string.len(encryptStr))
      if ok and str and str ~= "" then
        return str
      else
        errorLog("xxtea undo failed ", str)
      end
    end
  },
  xxtea_64 = {
    todo = function(str)
      local ok, encryptStr = pcall(xxtea.encrypt, str, string.len(str), "b64")
      if ok then
        return encryptStr
      else
        errorLog("xxtea_64 todo failed ", str)
      end
    end,
    undo = function(encryptStr)
      local ok, str = pcall(xxtea.decrypt, encryptStr, string.len(encryptStr), "b64")
      if ok and str and str ~= "" then
        return str
      else
        errorLog("xxtea_64 undo failed ", str)
      end
    end
  },
  xxtea_zip_64 = {
    todo = function(str)
      local ok, encryptStr = pcall(xxtea.encrypt_zip, str, string.len(str), "b64")
      if ok then
        return encryptStr
      else
        errorLog("encrypt_zip todo failed ", str)
      end
    end,
    undo = function(encryptStr)
      local ok, str = pcall(xxtea.decrypt_unzip, encryptStr, string.len(encryptStr), "b64")
      if ok and str and str ~= "" then
        return str
      else
        errorLog("decrypt_unzip undo failed ", str)
      end
    end
  },
  none = {
    todo = function(str)
      return str
    end,
    undo = function(encryptStr)
      return encryptStr
    end
  }
}
LocalData.s_CompressFlag = {
  none = {
    todo = function(str)
      return str
    end,
    undo = function(str)
      return str
    end
  }
}

function LocalData:Ctor(pRelativeFilePath)
  self.m_flushDataFlag = false
  self.m_flushDecsFlag = false
  self.m_rePath = pRelativeFilePath
  self.m_fileHandle = nil
  self.m_tickIntervalLeast = 1
  self.m_tickCounter = 0
  self.m_isNeedClearDataByVer = true
  self.m_preventionDataLossFlag = false
  
  function self.m_onChangeCallBack()
  end
  
  self.m_onManualCallBacks = {}
  self.m_dataChunk = {}
  __private.makeDataChunkMeta(self)
  __private.load(self)
end

function LocalData:Dtor()
  self:Save()
  if self.m_lockInst then
    self.m_lockInst:delete()
    self.m_lockInst = nil
  end
  self.m_onChangeCallBack = nil
  self.m_onManualCallBacks = nil
end

function LocalData:Init(pRelativeFilePath)
  self:Ctor(pRelativeFilePath)
end

function LocalData:GetDataChunk()
  return self.m_dataChunk
end

function LocalData:setDataChangeCallBack(pFunc)
  self.m_onChangeCallBack = pFunc()
end

function LocalData:RegDataChangeManualCallBack(pFunc)
  table.insert(self.m_onManualCallBacks, pFunc)
end

function LocalData:UnRegDataChangeManualCallBack(pFunc)
  for k, func in pairs(self.m_onManualCallBacks) do
    if pFunc == func then
      table.remove(self.m_onManualCallBacks, k)
    end
  end
end

function LocalData:NotifyDataChange(...)
  for k, func in pairs(self.m_onManualCallBacks) do
    func(...)
  end
end

function LocalData:SetVersion(pVersion, pIsNeedClearChunk)
  pVersion = tostring(pVersion) or "0"
  if self.m_data.version ~= pVersion then
    self.m_data.version = pVersion
    if pIsNeedClearChunk then
      self.m_flushDataFlag = true
      __private.clearDataChunk(self)
    end
    self.m_flushDescFlag = true
    if self.m_tickIntervalLeast == 0 then
      self:Save()
    end
  end
  return self
end

function LocalData:GetVersion()
  return self.m_data.version
end

function LocalData:SetSerializeFlag(pFlag)
  if not LocalData.s_SerializeFlags[pFlag] then
    errorLog("not support this flag:", pFlag)
    return self
  end
  if self.m_data.serializeFlag ~= pFlag then
    self.m_data.serializeFlag = pFlag
    self.m_flushDataFlag = true
    self.m_flushDescFlag = true
    if self.m_tickIntervalLeast == 0 then
      self:Save()
    end
  end
  return self
end

function LocalData:GetSerializeFlag()
  return self.m_data.serializeFlag
end

function LocalData:SetEncryptFlag(pFlag)
  if not LocalData.s_EncryptFlag[pFlag] then
    errorLog("not support this flag:", pFlag)
    return self
  end
  if self.m_data.encrypFlag ~= pFlag then
    self.m_data.encrypFlag = pFlag
    self.m_flushDataFlag = true
    self.m_flushDescFlag = true
    if self.m_tickIntervalLeast == 0 then
      self:Save()
    end
  end
  return self
end

function LocalData:GetEncryptFlag()
  return self.m_data.encrypFlag
end

function LocalData:SetPreventionDataLossFlag(pFlag)
  if pFlag ~= self.m_preventionDataLossFlag then
    self.m_preventionDataLossFlag = pFlag
    self.m_flushDataFlag = true
    self.m_flushDescFlag = true
    if not self.m_preventionDataLossFlag then
      gFunc_deleteStdioFile(self.m_rePath .. BAK_SUFFIX)
      gFunc_deleteStdioFile(self.m_rePath .. DESC_SUFFIX .. BAK_SUFFIX)
    end
  end
  return self
end

function LocalData:GetPreventionDataLossFlag()
  return self.m_flushDataFlag
end

function LocalData:SetCompressFlag(pFlag)
  if pFlag ~= self.m_data.compressFlag then
    self.m_data.compressFlag = pFlag
    self.m_flushDataFlag = true
    self.m_flushDescFlag = true
    if self.m_tickIntervalLeast == 0 then
      self:Save()
    end
  end
end

function LocalData:GetCompressFlag()
  return self.m_data.compressFlag
end

function LocalData:SetTickInterval(pInterval)
  self.m_tickIntervalLeast = pInterval
  return self
end

function LocalData:OnTick()
  self.m_tickCounter = self.m_tickCounter + 1
  if self.m_tickCounter >= self.m_tickIntervalLeast then
    self.m_tickCounter = 0
    self:Save()
  end
end

function LocalData:Save(pForce)
  if pForce then
    __private.saveData(self)
    __private.saveDesc(self)
  else
    if self.m_flushDataFlag then
      __private.saveData(self)
    end
    if self.m_flushDescFlag then
      __private.saveDesc(self)
    end
  end
  self.m_flushDataFlag = false
  self.m_flushDescFlag = false
end

function __private:loadDesc()
  local function file2DescData()
    local filePath = self.m_rePath .. DESC_SUFFIX
    
    local filePathBak = self.m_rePath .. DESC_SUFFIX .. BAK_SUFFIX
    local isOriFileExist = gFunc_isFileExist(self.m_rePath .. DESC_SUFFIX)
    local isBakExist = gFunc_isFileExist(self.m_rePath .. DESC_SUFFIX .. BAK_SUFFIX)
    
    local function ToDataByFile(pPath, pNeedSyncFile)
      local content = __private.readFile(self, pPath)
      if content then
        local ok, t = pcall(CJson.decode, content)
        if ok then
          self.m_data = t
          if pNeedSyncFile then
            __private.writeFile(self, pNeedSyncFile, content)
          end
          return true
        else
          errorLog("json to table failed ", pPath)
        end
      end
      return false
    end
    
    if not isBakExist then
      self.m_preventionDataLossFlag = false
      if ToDataByFile(filePath) then
        return true
      else
        __private.fillDescDefaultConfig(self)
        return false
      end
    end
    if isBakExist then
      self.m_preventionDataLossFlag = true
      local firstOk = ToDataByFile(filePath, filePathBak)
      local secondOk = false
      if firstOk then
        return true
      else
        secondOk = ToDataByFile(filePathBak, filePath)
        if secondOk then
          return true
        else
          __private.fillDescDefaultConfig(self)
          return false
        end
      end
    end
  end
  
  return file2DescData()
end

function __private:loadData(pIsLoadDescOk)
  if not pIsLoadDescOk then
    __private.initChunKData(self, {})
    return
  end
  
  local function unCompress(str)
    local inst = LocalData.s_CompressFlag[self.m_data.compressFlag]
    if inst then
      return inst.undo(str)
    else
      errorLog("unCompress failed ", self.m_data.compressFlag)
    end
  end
  
  local function unEncrypt(str)
    local inst = LocalData.s_EncryptFlag[self.m_data.encrypFlag]
    if inst then
      return inst.undo(str)
    else
      errorLog("unEncrypt failed ", self.m_data.encrypFlag)
    end
  end
  
  local function unSerialize(str)
    local inst = LocalData.s_SerializeFlags[self.m_data.serializeFlag]
    if inst then
      return inst.undo(str)
    else
      errorLog("unSerialize failed ", self.m_data.serializeFlag)
    end
  end
  
  local function keepSortExe(str)
    local funcs = {
      unCompress,
      unEncrypt,
      unSerialize
    }
    local lastResult = str
    for k, v in pairs(funcs) do
      lastResult = v(lastResult)
      if not lastResult then
        return false
      end
      if k == #funcs then
        return lastResult
      end
    end
  end
  
  local function file2ChunkData()
    local filePath = self.m_rePath
    local filePathBak = self.m_rePath .. BAK_SUFFIX
    local isBakExist = gFunc_isFileExist(self.m_rePath .. BAK_SUFFIX)
    local isOriFileExist = gFunc_isFileExist(self.m_rePath)
    
    local function ToDataByFile(pPath, pNeedSyncFile)
      local content = __private.readFile(self, pPath)
      if content then
        local t = keepSortExe(content)
        if t then
          __private.initChunKData(self, t)
          if pNeedSyncFile then
            __private.writeFile(self, pNeedSyncFile, content)
          end
          return true
        else
          errorLog("json to table failed ", pPath)
        end
      end
      return false
    end
    
    if isBakExist or ToDataByFile(filePath) then
    else
      __private.initChunKData(self, {})
    end
    if isBakExist then
      local firstOk = ToDataByFile(filePath, filePathBak)
      local secondOk = false
      if not firstOk then
        secondOk = ToDataByFile(filePathBak, filePath)
        if not secondOk then
          __private.initChunKData(self, {})
        end
      end
    end
  end
  
  file2ChunkData()
end

function __private:load()
  __private.ensureFolderExist(self, self.m_rePath)
  local __isLoadDescOk = __private.loadDesc(self)
  __private.loadData(self, __isLoadDescOk)
end

function __private:saveDesc()
  local ok, json = pcall(CJson.encode, self.m_data)
  if not ok then
    errorLog("DescData2json failed ", self.m_data)
  end
  if json and json ~= "" then
    local filePath = self.m_rePath .. DESC_SUFFIX
    __private.writeFile(self, filePath, json)
    if self.m_preventionDataLossFlag then
      local filePathBak = self.m_rePath .. DESC_SUFFIX .. BAK_SUFFIX
      __private.writeFile(self, filePathBak, json)
    end
  end
end

function __private:saveData()
  local function serialize(t)
    local inst = LocalData.s_SerializeFlags[self.m_data.serializeFlag]
    
    if inst then
      return inst.todo(t)
    else
      errorLog("serialize failed ", self.m_dataChunk)
    end
    return "{}"
  end
  
  local function encrypt(str)
    local inst = LocalData.s_EncryptFlag[self.m_data.encrypFlag]
    if inst then
      return inst.todo(str)
    else
      errorLog("encrypt failed ", self.m_data.encrypFlag)
    end
    return str
  end
  
  local function compress(str)
    local inst = LocalData.s_CompressFlag[self.m_data.compressFlag]
    if inst then
      return inst.todo(str)
    else
      errorLog("unCompress failed ", self.m_data.compressFlag)
    end
    return str
  end
  
  local function keepSortExe(t)
    local funcs = {
      serialize,
      encrypt,
      compress
    }
    local lastResult = t
    for k, v in pairs(funcs) do
      lastResult = v(lastResult)
      if not lastResult then
        return false
      end
      if k == #funcs then
        return lastResult
      end
    end
  end
  
  local strResult = keepSortExe(getmetatable(self.m_dataChunk).__realData__)
  if strResult and strResult ~= "" then
    local filePath = self.m_rePath
    __private.writeFile(self, filePath, strResult)
    if self.m_preventionDataLossFlag then
      local filePathBak = self.m_rePath .. BAK_SUFFIX
      __private.writeFile(self, filePathBak, strResult)
    end
  end
end

function __private:fillDescDefaultConfig()
  self.m_data = self.m_data or {}
  self.m_data.version = self.m_data.version or "0"
  self.m_data.serializeFlag = self.m_data.serializeFlag or "json"
  self.m_data.encrypFlag = self.m_data.encrypFlag or "none"
  self.m_data.compressFlag = self.m_data.compressFlag or "none"
  self.m_flushDescFlag = true
end

function __private:makeDataChunkMeta()
  local realData = {}
  local mt = {
    __newindex = function(t, key, value)
      local oriValue = rawget(realData, key)
      if oriValue ~= value then
        rawset(realData, key, value)
        self.m_flushDataFlag = true
        if self.m_tickIntervalLeast == 0 then
          self:Save()
        end
        if type(self.m_onChangeCallBack) == "function" then
          self.m_onChangeCallBack()
        end
      end
    end,
    __index = function(t, key)
      if key == "__REAL_DATA__" then
        return realData
      else
        return realData[key]
      end
    end,
    __realData__ = realData
  }
  setmetatable(self.m_dataChunk, mt)
end

function __private:clearDataChunk()
  __private.initChunKData(self, {})
end

function __private:initChunKData(newData)
  local mt = getmetatable(self.m_dataChunk)
  for k, v in pairs(mt.__realData__) do
    if k == "__index" or k == "__newindex" then
    else
      mt.__realData__[k] = nil
    end
  end
  for k, v in pairs(newData) do
    mt.__realData__[k] = v
  end
end

function __private:ensureFolderExist(pReFilePath)
  local dest_filename = string.match(pReFilePath, "([^/]*)$")
  local tmpFolderName = string.sub(pReFilePath, 1, pReFilePath:len() - dest_filename:len())
  if not gFunc_isStdioDirExist(tmpFolderName) then
    gFunc_makeStdioDir(tmpFolderName)
  end
end

function __private:writeFile(pFilepath, pContent)
  pFilepath = LuaInterface:getStdioRoot() .. pFilepath
  local filedata = io.open(pFilepath, "w")
  if filedata then
    filedata:write(pContent)
    filedata:close()
    return true
  end
  return false
end

function __private:readFile(pFilepath)
  pFilepath = LuaInterface:getStdioRoot() .. pFilepath
  local filedata = io.open(pFilepath, "r")
  if filedata then
    local content = filedata:read("*a")
    filedata:close()
    return content
  end
end

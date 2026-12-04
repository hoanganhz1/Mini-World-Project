local CleanCacheModel = Class("CleanCacheModel", ClassList.MiniUICommonNodeClass)

local function _DebugLog(...)
  if GetClientInfo():isPC() then
    print("CleanCacheModel", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("CleanCacheModel", ...)
  else
    print("CleanCacheModel", ...)
  end
end

function CleanCacheModel:onLoad()
  self.data = {}
end

function CleanCacheModel:init(param)
  self.data.incomingParam = param
  self.data.skinAvatar = {
    space = 0,
    fileList = {},
    files = {}
  }
  self.data.map = {
    space = 0,
    fileList = {},
    files = {}
  }
  self.data.cache = {
    space = 0,
    fileList = {},
    files = {}
  }
end

function CleanCacheModel:getIncomingParam()
  return self.data.incomingParam
end

function CleanCacheModel:getTotalSpace()
  return self.data.map.space + self.data.cache.space + self.data.skinAvatar.space
end

function CleanCacheModel:getMapSpace()
  return self.data.map.space
end

function CleanCacheModel:getCacheSpace()
  return self.data.cache.space
end

function CleanCacheModel:getSkinAvatarSpace()
  return self.data.skinAvatar.space
end

function CleanCacheModel:cleanXFile(subdata)
  subdata.space = 0
  if next(subdata.fileList) then
    subdata.fileList = {}
  end
  if next(subdata.files) then
    subdata.files = {}
  end
end

function CleanCacheModel:addXFile(subdata, filePath, fileSize)
  if filePath and fileSize and not subdata.files[filePath] then
    table.insert(subdata.fileList, {filePath = filePath, fileSize = fileSize})
    subdata.files[filePath] = fileSize
    subdata.space = subdata.space + fileSize
  end
end

function CleanCacheModel:getXFileList(subdata)
  return subdata.fileList
end

function CleanCacheModel:removeXFileAtIndex(subdata, idx)
  local fileInfo = subdata.fileList[idx]
  if fileInfo then
    table.remove(subdata.fileList, idx)
    subdata.files[fileInfo.filePath] = nil
    subdata.space = subdata.space - fileInfo.fileSize
    return fileInfo
  end
end

function CleanCacheModel:cleanSkinAvatarFile()
  self:cleanXFile(self.data.skinAvatar)
end

function CleanCacheModel:addSkinAvatarFile(filePath, fileSize)
  self:addXFile(self.data.skinAvatar, filePath, fileSize)
end

function CleanCacheModel:getSkinAvatarFileList()
  return self:getXFileList(self.data.skinAvatar)
end

function CleanCacheModel:removeSkinAvatarFileAtIndex(idx)
  return self:removeXFileAtIndex(self.data.skinAvatar, idx)
end

function CleanCacheModel:cleanCacheFile()
  self:cleanXFile(self.data.cache)
end

function CleanCacheModel:addCacheFile(filePath, fileSize)
  self:addXFile(self.data.cache, filePath, fileSize)
end

function CleanCacheModel:getCacheFileList()
  return self:getXFileList(self.data.cache)
end

function CleanCacheModel:removeCacheFileAtIndex(idx)
  return self:removeXFileAtIndex(self.data.cache, idx)
end

function CleanCacheModel:cleanMapFile()
  self:cleanXFile(self.data.map)
end

function CleanCacheModel:addMapFile(filePath, fileSize)
  self:addXFile(self.data.map, filePath, fileSize)
end

function CleanCacheModel:getMapFileList()
  return self:getXFileList(self.data.map)
end

return CleanCacheModel

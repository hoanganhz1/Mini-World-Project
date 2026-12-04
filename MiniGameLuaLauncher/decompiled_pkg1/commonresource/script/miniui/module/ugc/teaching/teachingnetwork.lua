local TeachingNetwork = Class("TeachingNetwork")
local instance

function TeachingNetwork:GetInst()
  if instance == nil then
    instance = ClassList.TeachingNetwork.instance()
  end
  return instance
end

function TeachingNetwork:Init()
  self.dirpath = "data/http/photo/Teaching/"
  if not gFunc_isStdioDirExist(self.dirpath) then
    gFunc_makeStdioDir(self.dirpath)
  end
end

function TeachingNetwork:ClearUp()
end

function TeachingNetwork:DownloadImg(url, callback)
  if not url or type(url) ~= "string" or string.len(url) < 4 then
    if callback then
      callback(nil)
    end
    return
  end
  local formatStr = string.sub(url, #url - 3, -1)
  if formatStr ~= ".png" and formatStr ~= ".jpg" then
    if callback then
      callback(nil)
    end
    return
  end
  if not gFunc_isStdioDirExist(self.dirpath) then
    gFunc_makeStdioDir(self.dirpath)
  end
  local cachepath = self.dirpath .. self:UrlToName(url)
  print("TeachingNetwork:DownIcoSet cachepath :", cachepath)
  if gFunc_isStdioFileExist(cachepath) then
    if callback then
      callback(cachepath)
    end
    return
  end
  local cachetemppath = cachepath .. "_"
  
  local function downend()
    if gFunc_isStdioFileExist(cachetemppath) then
      gFunc_renameStdioPath(cachetemppath, cachepath)
      if gFunc_isStdioFileExist(cachepath) then
        if callback then
          callback(cachepath)
        end
        return
      end
    end
    if callback then
      callback(nil)
    end
  end
  
  ns_http.func.downloadPng(url, cachetemppath, nil, nil, downend)
end

function TeachingNetwork:DownloadFile(url, callback)
  if not gFunc_isStdioDirExist(self.dirpath) then
    gFunc_makeStdioDir(self.dirpath)
  end
  local cachepath = self.dirpath .. self:UrlToName(url)
  print("TeachingNetwork:DownIcoSet cachepath :", cachepath)
  if gFunc_isStdioFileExist(cachepath) then
    if callback then
      callback(cachepath)
    end
    return
  end
  local cachetemppath = cachepath .. "_"
  
  local function downend()
    if gFunc_isStdioFileExist(cachetemppath) then
      gFunc_renameStdioPath(cachetemppath, cachepath)
      if gFunc_isStdioFileExist(cachepath) then
        if callback then
          callback(cachepath)
        end
        return
      end
    end
    if callback then
      callback(nil)
    end
  end
  
  ns_http.func.downloadFile(url, cachetemppath, nil, downend, nil, nil)
end

function TeachingNetwork:UrlToName(url)
  local ret = url
  local index, pos = string.find(ret, "//", 1, true)
  if index and pos then
    ret = string.sub(ret, pos + 1, -1)
  end
  index, pos = string.find(ret, "/", 1, true)
  if index and pos then
    ret = string.sub(ret, pos + 1, -1)
  end
  ret = string.gsub(ret, "/", "_")
  ret = string.gsub(ret, "/", "_")
  return ret
end

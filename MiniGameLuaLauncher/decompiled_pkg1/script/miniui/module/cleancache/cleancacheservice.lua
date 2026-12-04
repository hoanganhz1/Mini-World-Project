local CleanCacheService = Class("CleanCacheService")

local function _isEmptyStr(str)
  return str == nil or str == ""
end

local instance

function CleanCacheService:GetInst()
  if instance == nil then
    instance = ClassList.CleanCacheService.instance()
    instance:_initService()
  end
  return instance
end

function CleanCacheService:_initService()
  self._ignoreFilePaths = {}
end

function CleanCacheService:checkIsOpened()
  local result, status = false, false
  if ns_version == nil or next(ns_version) == nil then
    return result, status
  end
  status = true
  local cleanup_cache = ns_version and ns_version.cleanup_cache
  if cleanup_cache then
    if cleanup_cache.button_open == 0 then
      result = false
    elseif cleanup_cache.button_open == 2 then
      result = true
    elseif cleanup_cache.button_open == 1 then
      result = check_apiid_ver_conditions(cleanup_cache)
    end
  end
  return result, status
end

function CleanCacheService:PopupCleanCacheDlg(param)
  if self:checkIsOpened() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/Clean_up_cache"
    })
    GetInst("MiniUIManager"):OpenUI("Comp_clean", "miniui/miniworld/Clean_up_cache", "CleanCacheMain", param)
  else
    ShowGameTips(GetS(3479), 3)
  end
end

function CleanCacheService:ClearIgnoreFilePaths()
  if next(self._ignoreFilePaths) ~= nil then
    self._ignoreFilePaths = {}
  end
end

function CleanCacheService:addIgnoreFilePath(filePath)
  if not _isEmptyStr(filePath) then
    self._ignoreFilePaths[filePath] = true
  end
end

function CleanCacheService:removeIgnoreFilePath(filePath)
  if not _isEmptyStr(filePath) then
    self._ignoreFilePaths[filePath] = nil
  end
end

function CleanCacheService:isFilePathIgnored(filePath)
  if not _isEmptyStr(filePath) then
    return self._ignoreFilePaths[filePath]
  end
end

return CleanCacheService

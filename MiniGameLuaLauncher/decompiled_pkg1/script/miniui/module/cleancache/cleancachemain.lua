local CleanCacheMain = Class("CleanCacheMain", ClassList.MiniUICommonNodeClass)

local function _DebugLog(...)
  if GetClientInfo():isPC() then
    print("CleanCacheMain", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("CleanCacheMain", ...)
  else
    print("CleanCacheMain", ...)
  end
end

local function _isEmptyStr(str)
  return str == nil or str == ""
end

local _MAIN_STATUS = {
  NOOP = 1,
  CALC_SPACE = 2,
  CLEAN_SPACE = 3
}
local _CALC_RESULT = {
  NORESULT = 1,
  SUCCESS = 2,
  FAILED = 3
}

local function formatReportSpaceNum(num)
  return string.format("%.1f", num / 1048576)
end

local function _scanDir(path, maxPath)
  local native = OWorldUtils:ScanDir(path, maxPath or 0)
  local dirs = {}
  for i = 0, native:getDirNum() - 1 do
    table.insert(dirs, native:getDirPath(i))
  end
  local files = {}
  for i = 0, native:getFileNum() - 1 do
    table.insert(files, native:getFilePath(i))
  end
  native:release()
  native = nil
  return {dirs = dirs, files = files}
end

local function _scanMapDirs(mapType)
  local result, native = {}, OWorldUtils:GetMapDirList(mapType)
  for i = 0, native:getDirNum() - 1 do
    table.insert(result, native:getDirPath(i))
  end
  native:release()
  native = nil
  return result
end

local function _deleteDir(path)
  OWorldUtils:DeleteCacheDir(path)
end

local function _deleteFile(path)
  OWorldUtils:DeleteCacheFile(path)
end

local function newPauseCounter(num, timeout)
  num = num and math.max(num, 1) or 1
  timeout = timeout and math.max(timeout, 0) or 0
  local counter = 0
  return function()
    counter = counter + 1
    if counter >= num then
      counter = 0
      threadpool:wait(timeout)
    end
  end
end

function CleanCacheMain:onLoad()
  _DebugLog("CleanCacheMain:onLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(getglobal("GameSetFrame"):GetFrameLevel() + 1)
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.CleanCacheModel.new()
  self.view = ClassList.CleanCacheView.new()
  self.view.model = self.model
  self.view.rootNode = self.rootNode
  self.model:onLoad()
  self.view:onLoad()
  self:registerEventCallbacks()
  self._mainStatus = _MAIN_STATUS.NOOP
  self._calcStartTime = os.time()
  self._calcResult = _CALC_RESULT.NORESULT
end

function CleanCacheMain:init(param)
  _DebugLog("CleanCacheMain:init")
  if self._mainStatus == _MAIN_STATUS.NOOP then
    if param then
      standReportEvent("2902", "cache_clean_popup", "start_loading", "active", {
        standby2 = param.standby2
      })
    end
    self._bClosed = false
    self.model:init(param)
    self.view:setTotalSpace(self.model:getTotalSpace())
    self.view:setCacheSpace(self.model:getCacheSpace())
    self.view:setSkinAvatarSpace(self.model:getSkinAvatarSpace())
    self.view:setMapSpace(self.model:getMapSpace())
    self._calcResult = _CALC_RESULT.NORESULT
    self._calcStartTime = os.time()
    self:_calcSpaceStatistics()
  end
end

function CleanCacheMain:_canDeleteFile(filePath)
  if _isEmptyStr(filePath) then
    return false
  end
  if GetInst("CleanCacheService"):isFilePathIgnored(filePath) then
    return false
  end
  if string.match(filePath, ".*%.tmp$") then
    return false
  end
  if string.match(filePath, "custommodel") then
    return false
  end
  return true
end

function CleanCacheMain:onRemove()
  if self._calcResult == _CALC_RESULT.NORESULT then
    self._calcResult = _CALC_RESULT.FAILED
  end
  if self._calcResult == _CALC_RESULT.FAILED then
    standReportEvent("2902", "cache_clean_popup", "start_loading", "failed", {
      standby2 = self._bManualClose and 1 or 2,
      standby3 = os.time() - self._calcStartTime
    })
  end
  self._bClosed = true
  self._disableAction = true
end

function CleanCacheMain:_onClickClose()
  _DebugLog("CleanCacheMain:_onClickClose")
  self._bManualClose = true
  GetInst("MiniUIManager"):CloseUI("CleanCacheMsgBox")
  GetInst("MiniUIManager"):CloseUI("CleanCacheMain", true)
end

function CleanCacheMain:clickHandler(obj, func, bCannotDisable)
  return function(...)
    if bCannotDisable then
      if self._bClosed then
        return
      end
      return func(obj, ...)
    else
      if self._disableAction or self._bClosed then
        return
      end
      return func(obj, ...)
    end
  end
end

function CleanCacheMain:registerEventCallbacks()
  _DebugLog("CleanCacheMain:registerEventCallbacks")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bkg_mask, UIEventType_Click, self:clickHandler(self, self._onClickClose, true))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cleanCache, UIEventType_Click, self:clickHandler(self, self._onClickCleanCache))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cleanSkinAvatar, UIEventType_Click, self:clickHandler(self, self._onClickCleanSkinAvatar))
end

function CleanCacheMain:popupMsgBox(clean_type, callback, str_space)
  _DebugLog("CleanCacheMain:popupMsgBox", clean_type, str_space)
  local standby2 = str_space
  local standby1
  local CleanCacheMsgBox = ClassList.CleanCacheMsgBox
  if clean_type == CleanCacheMsgBox.CLEAN_TYPE.CACHE then
    standby1 = 1
  elseif clean_type == CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR then
    standby1 = 2
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/Clean_up_cache"
  })
  GetInst("MiniUIManager"):OpenUI("Comp_ani", "miniui/miniworld/Clean_up_cache", "CleanCacheMsgBox", {
    clean_type = clean_type,
    callback = self:cleanHandler(callback, standby1, standby2),
    standby1 = standby1,
    standby2 = standby2,
    frameLevel = self.rootNode:GetFrameLevel()
  })
end

function CleanCacheMain:cleanHandler(func, standby1, standby2)
  return function(msgBox)
    threadpool:work(function()
      self._mainStatus = _MAIN_STATUS.CLEAN_SPACE
      self._disableAction = true
      msgBox:showWaitingBox()
      local clean_start_time = os.time()
      local errMsg
      local status, bSuccess = pcall(func, msgBox)
      if not status then
        errMsg, bSuccess = bSuccess, false
        _DebugLog(errMsg)
      end
      if bSuccess then
        standReportEvent("2902", "cache_clean_popup", "Cache_clear", "success", {
          standby1 = standby1,
          standby2 = standby2,
          standby3 = os.time() - clean_start_time
        })
      else
        standReportEvent("2902", "cache_clean_popup", "Cache_clear", "failed", {
          standby1 = 1,
          standby2 = str_space,
          standby3 = os.time() - clean_start_time
        })
      end
      msgBox:showFinishBox()
      threadpool:wait(2)
      self._mainStatus = _MAIN_STATUS.NOOP
      self._disableAction = false
      GetInst("MiniUIManager"):CloseUI("CleanCacheMsgBox")
      msgBox = nil
      if not status then
        error(errMsg or "")
      end
    end)
  end
end

function CleanCacheMain:_calcX(configList, filePathHandler)
  local pauseCounter = newPauseCounter(10)
  for _, config in ipairs(configList) do
    local not_recursion = config.not_recursion
    local pattern = config.pattern
    local dir = config.dir
    if dir and dir ~= "" then
      if dir:sub(#dir) == "/" then
        dir = dir:sub(1, #dir - 1)
      end
      if dir == "data" then
        not_recursion = true
      end
      local files = _scanDir(dir, not_recursion and 1 or 0).files
      for _, filePath in ipairs(files) do
        if self._bClosed then
          return
        end
        if self:_canDeleteFile(filePath) and (not pattern or pattern(filePath)) then
          filePathHandler(filePath)
          pauseCounter()
        end
      end
    end
  end
end

function CleanCacheMain:_onClickCleanCache()
  _DebugLog("_onClickCleanCache")
  standReportEvent("2902", "cache_clean_popup", "Cache_clear", "click", {
    standby1 = 1,
    standby2 = formatReportSpaceNum(self.model:getCacheSpace())
  })
  self:_cleanCacheSpace()
end

function CleanCacheMain:_cleanCacheSpace()
  _DebugLog("CleanCacheMain:_cleanCacheSpace")
  if self._mainStatus == _MAIN_STATUS.NOOP then
    local CleanCacheMsgBox = ClassList.CleanCacheMsgBox
    self:popupMsgBox(CleanCacheMsgBox.CLEAN_TYPE.CACHE, function(msgBox)
      local pauseCounter = newPauseCounter(10)
      for i = #self.model:getCacheFileList(), 1, -1 do
        if self._bClosed then
          return false
        end
        local fileInfo = self.model:removeCacheFileAtIndex(i)
        if self:_canDeleteFile(fileInfo.filePath) then
          _deleteFile(fileInfo.filePath)
        end
        self.view:setCacheSpace(self.model:getCacheSpace())
        self.view:setTotalSpace(self.model:getTotalSpace())
        pauseCounter()
      end
      return true
    end, formatReportSpaceNum(self.model:getCacheSpace()))
  end
end

function CleanCacheMain:_calcCacheSpace()
  _DebugLog("CleanCacheMain:_calcCacheSpace")
  if self._bClosed then
    return
  end
  local patterns = {
    maPattern = function(filePath)
      return not string.match(filePath, ".*%.lua$")
    end,
    wwwPattern = (function()
      local www_dir = LuaInterface and LuaInterface.geturl and LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/" or ""
      return function(filePath)
        return not string.find(filePath, www_dir, 1, true)
      end
    end)(),
    photoPattern = function(filePath)
      return string.match(filePath, ".*%.png_?$") or string.match(filePath, ".*%.jpg_?$")
    end
  }
  local configList = {
    {
      dir = "data/www",
      pattern = patterns.wwwPattern
    },
    {
      dir = "data/http/ma",
      pattern = patterns.maPattern
    },
    {
      dir = "data/http/photo",
      pattern = patterns.photoPattern
    },
    {
      dir = "data/arcamera"
    },
    {
      dir = "data/current"
    },
    {
      dir = "data/custommodel"
    },
    {
      dir = "data/custommodel_equip"
    },
    {
      dir = "data/custommotion"
    },
    {
      dir = "data/custompic"
    },
    {
      dir = "data/customui"
    },
    {
      dir = "data/w88888888"
    },
    {
      dir = "data/http/customaudio"
    },
    {
      dir = "data/http/custommodels"
    },
    {
      dir = "data/http/custompic"
    },
    {
      dir = "data/http/customui"
    },
    {
      dir = "data/http/haedAvatar"
    },
    {
      dir = "data/http/intros"
    },
    {
      dir = "data/http/loading"
    },
    {
      dir = "data/http/modelcache"
    },
    {
      dir = "data/http/mods"
    },
    {
      dir = "data/http/qqmusic"
    },
    {
      dir = "data/http/thumbs"
    },
    {
      dir = "data/http/thumbs_room"
    },
    {
      dir = "data/http/update"
    },
    {
      dir = "data/http/UploadHeadIcon"
    },
    {
      dir = "data/http/weapon"
    }
  }
  self:_calcX(configList, function(filePath)
    local fileSize = OWorldUtils:GetFileSize(filePath)
    self.model:addCacheFile(filePath, fileSize)
    self.view:setCacheSpace(self.model:getCacheSpace())
    self.view:setTotalSpace(self.model:getTotalSpace())
  end)
end

function CleanCacheMain:_onClickCleanSkinAvatar()
  _DebugLog("_onClickCleanSkinAvatar")
  standReportEvent("2902", "cache_clean_popup", "Cache_clear", "click", {
    standby1 = 2,
    standby2 = formatReportSpaceNum(self.model:getSkinAvatarSpace())
  })
  self:_cleanSkinAvatarSpace()
end

function CleanCacheMain:_cleanSkinAvatarSpace()
  _DebugLog("CleanCacheMain:_cleanSkinAvatarSpace")
  if self._mainStatus == _MAIN_STATUS.NOOP then
    local CleanCacheMsgBox = ClassList.CleanCacheMsgBox
    self:popupMsgBox(CleanCacheMsgBox.CLEAN_TYPE.SKINAVATAR, function(msgBox)
      local pauseCounter = newPauseCounter(10)
      for i = #self.model:getSkinAvatarFileList(), 1, -1 do
        if self._bClosed then
          OWorldUtils:ClearMainDataFileStatus()
          return false
        end
        local fileInfo = self.model:removeSkinAvatarFileAtIndex(i)
        if self:_canDeleteFile(fileInfo.filePath) then
          _deleteFile(fileInfo.filePath)
        end
        self.view:setSkinAvatarSpace(self.model:getSkinAvatarSpace())
        self.view:setTotalSpace(self.model:getTotalSpace())
        pauseCounter()
      end
      OWorldUtils:ClearMainDataFileStatus()
      return true
    end, formatReportSpaceNum(self.model:getSkinAvatarSpace()))
  end
end

function CleanCacheMain:_calcSkinAvatarSpace()
  _DebugLog("CleanCacheMain:_calcSkinAvatarSpace")
  if self._bClosed then
    return
  end
  local configList = {
    {
      dir = "data/http/skins"
    },
    {
      dir = "data/http/productions"
    },
    {
      dir = "data/http/skinDetails"
    },
    {dir = "maindata"},
    {
      dir = "asset_cache"
    }
  }
  self:_calcX(configList, function(filePath)
    local fileSize = OWorldUtils:GetFileSize(filePath)
    self.model:addSkinAvatarFile(filePath, fileSize)
    self.view:setSkinAvatarSpace(self.model:getSkinAvatarSpace())
    self.view:setTotalSpace(self.model:getTotalSpace())
  end)
end

function CleanCacheMain:_calcMapSpace()
  _DebugLog("CleanCacheMain:_calcMapSpace")
  if self._bClosed then
    return
  end
  local MapTypes = {
    OWorldUtils.MapTypeNormal,
    OWorldUtils.MapTypeHomeGarden,
    OWorldUtils.MapTypeHomeGardenCustomize
  }
  local mapRootDirPattern = (function()
    local omitPaths = {
      w0 = true,
      ["w-1"] = true,
      w99999 = true,
      w999999 = true,
      w9999900 = true,
      w9999901 = true,
      w9999998 = true,
      w9999999 = true
    }
    return function(filePath)
      if filePath then
        local owid = tonumber(string.match(filePath, "w(%d+)/?$"))
        return owid and not omitPaths[owid]
      end
    end
  end)()
  local configList = {}
  for _, mapType in pairs(MapTypes) do
    local mapDirs = _scanMapDirs(mapType)
    for _, dir in pairs(mapDirs) do
      if mapRootDirPattern(dir) then
        table.insert(configList, {dir = dir})
      end
    end
  end
  self:_calcX(configList, function(filePath)
    local fileSize = OWorldUtils:GetFileSize(filePath)
    self.model:addMapFile(filePath, fileSize)
    self.view:setMapSpace(self.model:getMapSpace())
    self.view:setTotalSpace(self.model:getTotalSpace())
  end)
end

function CleanCacheMain:_calcSpaceStatistics()
  _DebugLog("CleanCacheMain:_calcSpaceStatistics")
  if self._mainStatus ~= _MAIN_STATUS.NOOP then
    return
  end
  threadpool:work(function()
    if self._bClosed then
      return
    end
    self._mainStatus = _MAIN_STATUS.CALC_SPACE
    self._disableAction = true
    self.view:showWaiting(true)
    self.model:cleanSkinAvatarFile()
    self.model:cleanCacheFile()
    self.model:cleanMapFile()
    self.view:setCacheSpace(0)
    self.view:setSkinAvatarSpace(0)
    self.view:setMapSpace(0)
    self.view:setTotalSpace(0)
    local status, errMsg = pcall(function()
      self:_calcCacheSpace()
      self:_calcSkinAvatarSpace()
      self:_calcMapSpace()
    end)
    if not status then
      _DebugLog("\231\187\159\232\174\161\231\169\186\233\151\180\233\148\153\232\175\175", errMsg)
    end
    self._mainStatus = _MAIN_STATUS.NOOP
    self._disableAction = false
    if self._calcResult == _CALC_RESULT.NORESULT then
      self._calcResult = _CALC_RESULT.SUCCESS
      standReportEvent("2902", "cache_clean_popup", "start_loading", "success", {
        standby1 = {
          cache = formatReportSpaceNum(self.model:getCacheSpace()),
          avatar = formatReportSpaceNum(self.model:getSkinAvatarSpace()),
          map = formatReportSpaceNum(self.model:getMapSpace()),
          all = formatReportSpaceNum(self.model:getTotalSpace())
        },
        standby3 = os.time() - self._calcStartTime
      })
    end
    if not self._bClosed then
      self.view:showWaiting(false)
    end
    if not status then
      error(errMsg or "")
    end
  end)
end

return CleanCacheMain

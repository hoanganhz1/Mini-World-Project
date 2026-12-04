local CleanCacheMgr = Class("CleanCacheMgr")
local instance
local checkTime = 300
local firstCheckTime = 300
local triggerSize = 1000
local testEnter = false

function CleanCacheMgr:GetInst()
  if instance == nil then
    instance = ClassList.CleanCacheMgr.instance()
  end
  return instance
end

function CleanCacheMgr:Init()
  self.noticeTimes = 0
  self.isnotice = false
  self.lastCheckTime = 0
  self.isFirst = true
  self.showOnce = false
  self:RegisterEvent()
end

function CleanCacheMgr:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  if eventMgr then
    eventMgr:register(EnumGameEvent.MiniLobby_OnShowPushTask, self.OnShowPushTask, self)
    eventMgr:register(EnumGameEvent.MiniLobby_OnUpdate, self.CheckTime, self)
    eventMgr:register(EnumGameEvent.MiniLobby_OnHide, self.ShowOnce, self)
  end
end

function CleanCacheMgr:ShowOnce()
  self.showOnce = false
end

function CleanCacheMgr:OnShowPushTask()
  self:CheckTime()
  if testEnter then
    self:NoSpace()
  end
end

function CleanCacheMgr:CheckTime()
  local result, status = GetInst("CleanCacheService"):checkIsOpened()
  if not (not self.isnotice and result) or not status then
    return
  end
  if self.showOnce then
    return
  end
  local time = os.time()
  local isCheck = false
  if self.isFirst then
    if self.lastCheckTime == 0 then
      self.lastCheckTime = time
    end
    if time - self.lastCheckTime > firstCheckTime then
      isCheck = true
      self.isFirst = false
      self.lastCheckTime = time
    end
  elseif time - self.lastCheckTime > checkTime then
    isCheck = true
    self.lastCheckTime = time
  end
  if isCheck then
    self:CheckSpace()
  end
end

function CleanCacheMgr:CheckSpace()
  local deviceInfo = MINIW__GetDeviceStorageInfo()
  if deviceInfo then
    local t_info = JSON:decode(deviceInfo)
    if t_info and next(t_info) then
      g_ASLog("------------ClenCacheMgr get info success !")
      g_ASLog(deviceInfo)
      local avaliabRom = tonumber(t_info.SDTotalRemain) / 1048576
      if not (avaliabRom <= 0) and avaliabRom < triggerSize then
        self:NoSpace()
      end
      if not GetClientInfo():isPC() then
        local totalRom = tonumber(t_info.SDTotal) / 1048576
        local totalRam = tonumber(t_info.RamTotal) / 1048576
        local avaliableRam = tonumber(t_info.AvailableRam) / 1048576
        standReportEvent("2902", "cache_detect", "auto", "active", {
          standby1 = totalRom .. "#" .. avaliabRom,
          standby2 = totalRam .. "#" .. avaliableRam
        })
      end
    else
      g_ASLog("MINIW__GetDeviceStorageInfo to json failed " .. deviceInfo)
    end
  else
    g_ASLog("MINIW__GetDeviceStorageInfo no info")
  end
end

function CleanCacheMgr:NoSpace()
  local type = {
    lBtnText = GetS(7302),
    rBtnText = GetS(13049),
    closeHide = true
  }
  
  local function leftClick()
    self.noticeTimes = self.noticeTimes + 1
    standReportEvent("2902", "cache_remind_popup", "cancel", "click", {
      standby1 = self.isnotice and 2 or 1
    })
  end
  
  local function rightClick()
    standReportEvent("2902", "cache_remind_popup", "go_clear", "click", {
      standby1 = self.isnotice and 2 or 1
    })
    GetInst("CleanCacheService"):PopupCleanCacheDlg({standby2 = 3})
  end
  
  local function noticeCallBack(isNotice)
    self.isnotice = isNotice
  end
  
  if not self.isnotice then
    standReportEvent("2902", "cache_remind_popup", "popup", "view")
    MessageBoxFrame3:Open(type, GetS(55120), GetS(55121), GetS(55122), leftClick, rightClick, true, self.noticeTimes >= 2, noticeCallBack)
    self.showOnce = true
    if self.noticeTimes >= 2 then
      self.isnotice = true
    end
  end
end

CleanCacheMgr:GetInst()

local NewComeBackFrameCtrl = Class("NewComeBackFrameCtrl", ClassList.UIBaseCtrl)

function NewComeBackFrameCtrl:Create(param)
  return ClassList.NewComeBackFrameCtrl.new(param)
end

function NewComeBackFrameCtrl:Init(param)
  self.map_num = 3
  self.enableEscapeClose = true
end

function NewComeBackFrameCtrl:NewComeBackFrame_OnShow()
  standReportEvent("9914", "RETURN_POPUP", "-", "view")
  selectId = 1
  for i = 1, 3 do
    local Tick2 = getglobal("NewComeBackFrameBtn" .. i .. "Tick")
    if i == selectId then
      Tick2:Show()
    else
      Tick2:Hide()
    end
  end
  self.view:RequestMapList()
end

function NewComeBackFrameCtrl:NewComeBackFrame_OnHide()
  for i = 1, self.map_num do
    self:RemoveThreadDelay(i)
    self.model:SetDownloadTime(i, 0)
  end
end

function NewComeBackFrameCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Open("NewComeBackEntrance")
  GetInst("UIManager"):Close(self.define.uiName)
end

selectId = 1

function NewComeBackFrameCtrl:EnterRoomBtn_OnClick()
  statisticsGameEventNew(1308, get_game_lang())
  local maps = self.view.maps
  print("NewComeBackFrameCtrl:EnterRoomBtn_OnClick", maps, selectId)
  if type(maps) == "table" and #maps >= selectId and selectId > 0 then
    local map = self.view.maps[selectId]
    mapId = map.map_type or map.owid
    RoomFrame_SetQuickMatchReportInfo("9914", "RETURN_POPUP", "GoButton")
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapId, true)
    standReportEvent(9914, "RETURN_POPUP", "GoButton", "click", {standby1 = mapId})
    GetInst("UIManager"):Close(self.define.uiName)
    if getglobal("NewComeBackEntrance") and getglobal("NewComeBackEntrance"):IsShown() then
      getglobal("NewComeBackEntrance"):Hide()
    end
  else
    ShowGameTips(GetTextByID(50166, "\229\189\147\229\137\141\231\189\145\231\187\156\229\188\130\229\184\184\239\188\140\230\151\160\230\179\149\229\138\160\229\133\165\229\156\176\229\155\190\239\188\140\229\143\175\228\187\165\229\137\141\229\190\128\232\129\148\230\156\186\229\164\167\229\142\133\229\134\141\230\172\161\229\176\157\232\175\149"))
  end
end

function NewComeBackFrameCtrl:DownloadAlbumPic(map, filePath)
  local function downloadFinish()
    ShowGameTips("download success")
  end
  
  ns_http.func.downloadPng(map.thumbnail, filePath, nil, nil, downloadFinish)
end

function NewComeBackFrameCtrl:SwitchTabBtn_OnClicked()
  local Tick = getglobal("NewComeBackFrameBtn" .. selectId .. "Tick")
  Tick:Hide()
  selectId = this:GetClientID()
  local Tick2 = getglobal("NewComeBackFrameBtn" .. selectId .. "Tick")
  Tick2:Show()
  if selectId == 1 then
  elseif selectId == 2 then
  elseif selectId == 3 then
  end
end

function NewComeBackFrameCtrl:RemoveThreadDelay(index)
  local thread_timer_id = self.model:GetThreadDelayID(index)
  if thread_timer_id and 0 < thread_timer_id then
    threadpool:kick(thread_timer_id)
    self.model:SetThreadDelayID(index, 0)
  end
end

function NewComeBackFrameCtrl:IsFileExist(path)
  if gFunc_isStdioFileExist(path) then
    return true
  end
  return false
end

function NewComeBackFrameCtrl:HttpDownLoad(index, url, filePath, failed_callback, sucess_callback)
  local download_times = self.model:GetDownloadTime(index)
  download_times = download_times + 1
  self.model:SetDownloadTime(index, download_times)
  
  local function download_callback(data, val)
    if self:IsFileExist(filePath) then
      sucess_callback(data, val)
    elseif download_times <= 3 then
      self:RemoveThreadDelay(index)
      local gid = threadpool:delay(0.5, function()
        HttpDownLoad(index, url, filePath, failed_callback, sucess_callback)
      end)
      self.model:SetThreadDelayID(index, gid)
    else
      self:RemoveThreadDelay(index)
    end
  end
  
  ns_http.func.downloadPng(url, filePath, nil, nil, download_callback)
end

function NewComeBackFrameCtrl:RequestMapList()
  local gameLabel = 1
  self.maps = {}
  local gameLabelList = {
    7,
    4,
    10
  }
  for i = 1, self.map_num do
    gameLabel = gameLabelList[i]
    local maps = GetInst("RoomService"):GetRoomMaps(gameLabel)
    if maps and next(maps) then
      table.insert(self.maps, maps[1])
    end
  end
  if #self.maps < self.map_num then
    local env = get_game_env()
    local mapIds = {
      10012388184862,
      10003396629949,
      10004042547651
    }
    if env == 1 then
      mapIds = {
        10012388184862,
        10003396629949,
        10004042547651
      }
    end
    gameLabel = 1
    local maps = GetInst("RoomService"):GetRoomMaps(gameLabel)
    for i = 1, self.map_num do
      if not self.maps[i] then
        self.maps[i] = maps[i]
      end
    end
    standReportEvent("9914", "RETURN_POPUP", "-", "view", {standby1 = 0})
  else
    standReportEvent("9914", "RETURN_POPUP", "-", "view", {standby1 = 1})
  end
  for i = 1, self.map_num do
    local map = self.maps[i]
    local index = i
    if map then
      self.view:refreshMapInfo(index, map)
      local dir = "data/http/comeBack/"
      if not gFunc_isStdioDirExist(dir) then
        gFunc_makeStdioDir(dir)
      end
      local savePath = dir .. tostring(map.map_type)
      local pngFormat = ".png"
      local filePath = savePath .. pngFormat
      if self:IsFileExist(filePath) then
        self.view:refreshMapTexture(index, filePath)
      else
        local function sucess_callback(data, val)
          self.view:refreshMapTexture(index, filePath)
          
          if val == 0 and data and data.savePath then
            self.view:refreshMapTexture(index, filePath)
          end
        end
        
        self:HttpDownLoad(i, map.thumbnail, filePath, nil, sucess_callback)
      end
    end
  end
  self.view:resetTick()
end

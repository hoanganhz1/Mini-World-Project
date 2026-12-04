local createWorldTempleteCtrl = Class("createWorldTempleteCtrl", ClassList.UIBaseCtrl)
local isShow = false

function createWorldTempleteCtrl:Create(param)
  return ClassList.createWorldTempleteCtrl.new(param)
end

function createWorldTempleteCtrl:Start()
end

function createWorldTempleteCtrl:Refresh()
  isShow = true
  GetCreateWorldData().UgcEnterRule = false
  getglobal("WorldRuleBox"):Hide()
  getglobal("CreateWorldRuleFrameReset"):Hide()
  getglobal("CreateWorldRuleFrameCreateBtn"):Hide()
  getglobal("CreateWorldRuleFrameCreateBtn"):Hide()
  getglobal("createWorldTempleteCreateBtn2"):Show()
  self.view:refreshTabButton(self.model.data.tabCfg)
  self:templeteBtnClick(1)
  self.model:InitMapData(function()
    self.view:refreshTabButton(self.model.data.tabCfg)
    self:templeteBtnClick(1)
  end)
  local switch = UGCGetInst("UGCRemoteConfig"):GetCreateWolrdNewModelSwitch()
  if not switch then
    getglobal("createWorldTempleteOldCreate"):Hide()
  else
    getglobal("createWorldTempleteOldCreate"):Show()
  end
end

function createWorldTempleteCtrl:Reset()
  isShow = false
  if GetCreateWorldData().UgcEnterRule then
    print("createWorldTempleteCtrl enterWorldRule not deal")
    return
  end
  ResetFromCreateWorldTemplete()
  GetCreateWorldData().UgcEnterRule = false
  CreateWorldFrameReset()
  GetInst("UIManager"):Close("createWorldTempDetail")
end

function createWorldTempleteCtrl:RefreshList()
  local list = self.model:GetDataList()
  self:ItemClick(1)
  self.view:InitTableView(#list)
end

function createWorldTempleteCtrl:templeteBtnClick(btnId)
  btnId = btnId or this:GetClientID()
  self.view:updateTabButtonStatus(btnId)
  self.model:SetMode(btnId)
  self:RefreshList()
end

function createWorldTempleteCtrl:setBtnClick()
  local btnId = this:GetClientID()
  local curIdx = self.model:GetSelectIdx()
  local data = self.model:GetDataByShowIdx(curIdx)
  self:enterWorldRule(data)
end

function createWorldTempleteCtrl:enterWorldRule(data)
  GetCreateWorldData().UgcEnterRule = true
  getglobal("CreateWorldRuleFrameCloseBtn"):SetSize(48, 44)
  getglobal("CreateWorldRuleFrameCloseBtnNormal"):SetTexUV("btn_return")
  getglobal("CreateWorldRuleFrameCloseBtnPushedBG"):SetTexUV("btn_return")
  if data.worldParam == 1 then
    getglobal("WorldRuleBox"):Show()
    getglobal("CreateWorldRuleFrameReset"):Show()
    getglobal("CreateWorldRuleFrameCreateBtn"):Show()
    getglobal("createWorldTempleteCreateBtn2"):Hide()
  else
    GetInst("UIManager"):Open("createWorldTempDetail", {data = data})
  end
  self.view.root:Hide()
end

function createWorldTempleteCtrl:leaveWorldRule()
  GetCreateWorldData().UgcEnterRule = false
  getglobal("CreateWorldRuleFrameCloseBtn"):SetSize(36, 46)
  getglobal("CreateWorldRuleFrameCloseBtnNormal"):SetTexUV("btn_close")
  getglobal("CreateWorldRuleFrameCloseBtnPushedBG"):SetTexUV("btn_close")
  getglobal("WorldRuleBox"):Hide()
  getglobal("CreateWorldRuleFrameReset"):Hide()
  getglobal("CreateWorldRuleFrameCreateBtn"):Hide()
  getglobal("createWorldTempleteCreateBtn2"):Show()
  GetInst("UIManager"):Close("createWorldTempDetail")
  self.view.root:Show()
end

function createWorldTempleteCtrl:IsArchiveNumValid()
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if CanShowNotEnoughArchiveWithOperate(nil) then
      return false
    end
    local text = GetS(10)
    MessageBox(4, text)
    GetInst("MessageBoxFrameMgr"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
    return false
  end
  return true
end

function createWorldTempleteCtrl:reportEvent(owid)
  local curIdx = self.model:GetSelectIdx()
  local data = self.model:GetDataByShowIdx(curIdx)
  if not data then
    return
  end
  local StartCreateClickParam = {
    cid = tostring(owid or 0),
    standby1 = "" .. (self.model:GetMode() or 1),
    standby2 = "" .. data.worldParam
  }
  local mapHttpInfo = self.model:GetCurrentMapInfo()
  if mapHttpInfo then
    StartCreateClickParam.standby2 = tostring(mapHttpInfo.owid)
  end
  standReportEvent("402", "MINI_CREATEWORLD_EXPERTCREATE", "StartCreate", "click", StartCreateClickParam)
end

function createWorldTempleteCtrl:CreateMap2(downloadEnd)
  if not downloadEnd and self.touchTime and os.time() - self.touchTime <= 1 then
    return
  end
  self.touchTime = os.time()
  local data = self.model:GetDataByShowIdx(self.model:GetSelectIdx())
  local mapHttpInfo = data and data.mapHttpInfo
  if not mapHttpInfo then
    if not downloadEnd then
      ClearTempleteterrainData()
      if data then
        GetInst("UGCCommon"):SetCreateWorldTempleteID(data.templeteId)
        GetInst("UGCCommon"):SetCreateWorldParam(data.worldParam)
      end
      GetInst("UIManager"):Close("createWorldTempDetail")
      GetInst("ReportGameDataManager"):NewGameLoadParam("402", "MINI_CREATEWORLD__DEVELOPERMODE_1", "ExpertCreate")
      CreateWorldRuleFrameCreateNewUGCBtn_OnClick(true, function(owid)
        self:reportEvent(owid)
      end)
    end
    return
  end
  if self.model.data.switch and mapHttpInfo.temptype ~= 3 then
    ShowGameTips("tempType ~= 3")
  end
  if not self:DownloadMap(mapHttpInfo) then
    return
  end
  local worldDesc = self.model:GetWorldDescById(mapHttpInfo.owid)
  if not worldDesc then
    return
  end
  if worldDesc.TempType ~= 3 then
    return
  end
  
  local function RespUseTempMap(wid, wid2, ts, sign)
    ClearTempleteterrainData()
    GetInst("UIManager"):Close("createWorldTempDetail")
    if data then
      GetInst("UGCCommon"):SetCreateWorldTempleteID(data.templeteId)
    end
    if not WorldArchiveMgr or not WorldArchiveMgr.requestCreateWorldByDevTemp then
      return
    end
    local mapIndex = GetInst("SimpleLocalData"):GetTempNameIndexByOwid(mapHttpInfo.owid)
    local mapNewName = data.mapName
    local result = WorldArchiveMgr:requestCreateWorldByDevTemp(wid, wid2, mapNewName, ts, sign)
    if not AccountManager.requestEnterWorld then
      return
    end
    GetInst("ReportGameDataManager"):NewGameLoadParam("402", "MINI_CREATEWORLD__DEVELOPERMODE_1", "ExpertCreate")
    if result == 0 and AccountManager:requestEnterWorld(wid2 or 0) then
      self:reportEvent(wid2 or 0)
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
      self:statisticsUseDevTempResult(wid2)
    end
  end
  
  ReqUseTempMap(worldDesc.fromowid, mapHttpInfo.owid, RespUseTempMap)
end

function createWorldTempleteCtrl:DownloadMap(mapHttpInfo)
  if not self:IsArchiveNumValid() then
    self.model:SetCurrentMapInfo(nil)
    return
  end
  local buttontype = CSOWorld:getDownloadDevTempWorldState(mapHttpInfo, 0, 0, false)
  self:StopDownloadTimer()
  if DOWNBTN_CONTINUE_DOWNLOAD == buttontype then
    CSOWorld:ContinueDownloadMap(mapHttpInfo)
    self:timerForDownloadMap()
  elseif DOWNBTN_PAUSE_DOWNLOAD == buttontype then
    self:timerForDownloadMap()
  elseif DOWNBTN_DOWNLOAD == buttontype then
    CSOWorld:DownloadMap(mapHttpInfo, false, false)
    self:timerForDownloadMap()
  elseif DOWNBTN_ENTERWORLD == buttontype then
    return true
  end
end

function createWorldTempleteCtrl:timerForDownloadMap()
  ShowNoTransparentLoadLoop()
  threadpool:delay(3, function()
    HideNoTransparentLoadLoop()
  end)
  self.downloadTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    local this = GetInst("UIManager"):GetCtrl("createWorldTemplete")
    if not this or not this.view.root:IsShown() then
      HideNoTransparentLoadLoop()
      return
    end
    local mapHttpInfo = this.model:GetCurrentMapInfo()
    if not mapHttpInfo then
      HideNoTransparentLoadLoop()
      this:StopDownloadTimer()
      return
    end
    local isStartGameVisible = false
    local buttontype, progress, isWaiting = CSOWorld:getDownloadDevTempWorldState(mapHttpInfo, 0, 0, false)
    if buttontype == DOWNBTN_ENTERWORLD then
      isStartGameVisible = true
      HideNoTransparentLoadLoop()
    else
    end
    this:RefreshBottomBtnVisible(isStartGameVisible, progress)
  end, 0.01, -1, 0, false)
end

function createWorldTempleteCtrl:StopDownloadTimer()
  if self.downloadTimer then
    GetInst("MiniUIScheduler"):unreg(self.downloadTimer)
    self.downloadTimer = nil
  end
  getglobal("createWorldTempleteCreateBtn2"):Show()
end

function createWorldTempleteCtrl:RefreshBottomBtnVisible(start, progressVal)
  if start then
    self:StopDownloadTimer()
    self:CreateMap2(true)
  end
end

function createWorldTempleteCtrl:RefreshBottomBtn()
  local btnStatus = 1
  local mapHttpInfo = self.model:GetCurrentMapInfo()
  if mapHttpInfo then
    local buttontype = CSOWorld:getDownloadDevTempWorldState(mapHttpInfo, 0, 0, false)
    if DOWNBTN_CONTINUE_DOWNLOAD == buttontype then
      btnStatus = 2
    elseif DOWNBTN_DOWNLOAD == buttontype then
      btnStatus = 2
    elseif DOWNBTN_PAUSE_DOWNLOAD == buttontype then
      btnStatus = 2
    else
      btnStatus = 1
    end
  end
  if btnStatus == 1 then
    ShowLoadLoopFrame(false, "timerForDownloadMap-2")
  end
end

function createWorldTempleteCtrl:statisticsUseDevTempResult(pNewOwid)
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pNewOwid)
  local _gid = 0
  local _pid = 0
  if worlddesc then
    _gid = worlddesc.pwid
    _pid = worlddesc.pwid
  end
end

function createWorldTempleteCtrl:ItemClick(index)
  self.model:SetSelectIdx(index)
  local data = self.model:GetDataByShowIdx(index)
  if not data then
    return
  end
  if data.worldParam ~= 0 then
    local setData = GetTempleteTerrData(data.worldParam)
    if setData then
      getglobal("WorldRuleBoxMapNameEdit"):SetText(setData.name or "")
      getglobal("WorldRuleBoxMapSizeLongEdit"):SetText(setData.long or "")
      getglobal("WorldRuleBoxMapSizeWidthEdit"):SetText(setData.width or "")
      SetMonsterStatus(1, setData.monster1)
      SetMonsterStatus(2, setData.monster2)
      for i = 1, 2 do
        local tick = getglobal("WorldRuleBoxMonster" .. i .. "Tick")
        if setData["monster" .. i] then
          tick:Show()
        else
          tick:Hide()
        end
      end
    end
  end
  if data.mapHttpInfo then
    self.model:SetCurrentMapInfo(data.mapHttpInfo)
  else
    self.model:SetCurrentMapInfo(nil)
  end
  local worldParam = data.worldParam
  if worldParam and worldParam ~= 0 then
    local tType = 1
    local index = 1
    if 2 <= worldParam and worldParam <= 5 then
      tType = 0
      index = 2
      CreateWorldRule_FlatTerrainCheckBtnState(worldParam - 1)
    elseif worldParam == 6 then
      tType = 4
      index = 3
    end
    SetWorldTerrain(tType, index)
  end
  self:RefreshBottomBtn()
  self:StopDownloadTimer()
end

function createWorldTempleteCtrl:TableViewItemClicked(tableView, index)
  local index = this:GetClientID()
  local data = self.model:GetDataByShowIdx(index + 1)
  self.view:SelectCell(this:GetName(), data)
  self:ItemClick(index + 1)
end

function createWorldTempleteCtrl:tableCellAtIndex(tableView, index)
  local data = self.model:GetDataByShowIdx(index + 1)
  local cell = self.view:UpdateTableViewCell(data, index, index + 1 == self.model:GetSelectIdx())
  local img = self.view:GetChild("Img", cell)
  local imgName = img:GetName()
  if data and data.imgUrl then
    local path = "ui/mobile/texture0/bigtex/" .. data.imgUrl
    img:SetTexture(path)
  elseif data and data.webUrl then
    local url_list = {
      data.webUrl
    }
    local cache_file_path = mapservice.downloadThumbnailRoot .. trimUrlFile(data.webUrl)
    img:SetTexture(mapservice.thumbnailDefaultTexture)
    DownloadThumbnail(url_list, cache_file_path, imgName, nil, nil, userdata)
  elseif data and not data.imgUrl and not data.webUrl and data.mapHttpInfo then
    local function DownloadThumbnailCallback(status, errcode, filepath, userdata)
      local newData = self.model:GetDataByShowIdx(index + 1)
      
      if not filepath then
        return
      end
      if not status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        return
      end
      local templete = GetInst("UIManager"):GetCtrl("createWorldTemplete")
      if not templete or not templete.view then
        return
      end
      img:SetTexture(filepath)
    end
    
    GetInst("NewMiniWorksService"):GetMapThumbnail(data.mapHttpInfo, nil, DownloadThumbnailCallback)
  elseif data and not data.imgUrl and not data.webUrl and not data.mapHttpInfo then
    local img = self.view:GetChild("Img", cell)
    img:SetTexture("ui/mobile/texture0/bigtex/RandomTerrain.png")
  end
  return cell
end

function createWorldTempleteCtrl:numberOfCellsInTableView(tableView)
  local datalist = self.model:GetDataList()
  local num = #(datalist or {})
  return num
end

function createWorldTemplete_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("createWorldTemplete"):tableCellAtIndex(tableView, index)
end

function createWorldTemplete_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("createWorldTemplete"):numberOfCellsInTableView(tableView)
end

function createWorldTemplete_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 4)
  return colidx * 254, 8, 212, 206
end

function createWorldTemplete_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResetFromCreateWorldTemplete()
  getglobal("WorldRuleBox"):Show()
  getglobal("CreateWorldRuleFrameReset"):Show()
  getglobal("CreateWorldRuleFrameCreateBtn"):Show()
  if getglobal("createWorldTempleteCreateBtn2") then
    getglobal("createWorldTempleteCreateBtn2"):Hide()
  end
  getglobal("CreateWorldRuleFrameCloseBtn"):SetSize(36, 46)
  getglobal("CreateWorldRuleFrameCloseBtnNormal"):SetTexUV("btn_close")
  getglobal("CreateWorldRuleFrameCloseBtnPushedBG"):SetTexUV("btn_close")
  GetInst("UIManager"):Close("createWorldTempDetail")
  getglobal("WorldRuleBoxMapNameEdit"):SetText("")
  ClearTempleteterrainData()
end

local templeteTerrainData = {
  [1] = {monster1 = true, monster2 = true},
  [2] = {monster1 = false, monster2 = false},
  [3] = {monster1 = false, monster2 = false},
  [4] = {monster1 = false, monster2 = false},
  [5] = {monster1 = false, monster2 = false},
  [6] = {monster1 = true, monster2 = true}
}

function GetTempleteTerrData(worldParam)
  return templeteTerrainData[worldParam] or {}
end

function ClearTempleteterrainData()
  templeteTerrainData[1] = {monster1 = true, monster2 = true}
  templeteTerrainData[2] = {monster1 = false, monster2 = false}
  templeteTerrainData[3] = {monster1 = false, monster2 = false}
  templeteTerrainData[4] = {monster1 = false, monster2 = false}
  templeteTerrainData[5] = {monster1 = false, monster2 = false}
  templeteTerrainData[6] = {monster1 = true, monster2 = true}
end

function SetTempleteTerrainData()
  if isShow then
    local setData = GetTempleteTerrData(1)
    if setData then
      setData.name = getglobal("WorldRuleBoxMapNameEdit"):GetText()
      setData.long = getglobal("WorldRuleBoxMapSizeLongEdit"):GetText()
      setData.width = getglobal("WorldRuleBoxMapSizeWidthEdit"):GetText()
      setData.monster1 = getglobal("WorldRuleBoxMonster1Tick"):IsShown()
      setData.monster2 = getglobal("WorldRuleBoxMonster2Tick"):IsShown()
    end
  end
end

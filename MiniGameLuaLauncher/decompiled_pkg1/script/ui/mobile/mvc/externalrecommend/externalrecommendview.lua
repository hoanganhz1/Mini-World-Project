local ExternalRecommendView = Class("ExternalRecommendView", ClassList.UIBaseView)

function ExternalRecommendView:Create(param)
  return ClassList.ExternalRecommendView.new(param)
end

local function getNormalFrameName(subfix)
  local prefix = "ExternalRecommend" .. "Normal"
  return prefix .. subfix
end

function ExternalRecommendView:Init()
  self.ReadyPlayBtnStatuEnum = {
    DOWNBTN_DOWNLOAD = 0,
    DOWNBTN_CONTINUE_DOWNLOAD = 1,
    DOWNBTN_PAUSE_DOWNLOAD = 2,
    DOWNBTN_ENTERWORLD = 3
  }
  self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.UnDownload
  self.thumbnail = getglobal(getNormalFrameName("Pic"))
  self.mapIcon = getglobal(getNormalFrameName("MapIcon"))
  self.mapType = getglobal(getNormalFrameName("MapType"))
  self.mapName = getglobal(getNormalFrameName("MapName"))
  self.authorName = getglobal(getNormalFrameName("Author"))
  self.downCounts = getglobal(getNormalFrameName("Down"))
  self.downIcon = getglobal(getNormalFrameName("DownIcon"))
  self.mapSize = getglobal(getNormalFrameName("MapSize"))
  self.progressBarBkg = getglobal(getNormalFrameName("ProgressBarBkg"))
  self.progressTex = getglobal(getNormalFrameName("ProgressTex"))
  self.readyPlayBtn = getglobal(getNormalFrameName("ReadyPlayBtn"))
  self.readyPlayBtn_txt = self:GetChild("Name1", self.readyPlayBtn)
  self.textTip = getglobal(getNormalFrameName("Tip"))
  self.textMapDownloading = getglobal(getNormalFrameName("MapDownloading"))
  self.textMapDownloadOK = getglobal(getNormalFrameName("MapDownloadOK"))
  self.textMapDownloadOKIcon = getglobal(getNormalFrameName("MapDownloadOKIcon"))
  self.normalFrame = getglobal("ExternalRecommendNormal")
  self.exceptFrame = getglobal("ExternalRecommendExcept")
  self.isClickDownload = false
end

function ExternalRecommendView:ShowFrameIsNormal(isNormal)
  if isNormal then
    self.normalFrame:Show()
    self.exceptFrame:Hide()
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "-", "view")
  else
    self.normalFrame:Hide()
    self.exceptFrame:Show()
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "-", "view")
  end
end

function ExternalRecommendView:CloseFrame()
  self.isClickDownload = false
end

function ExternalRecommendView:ReSetData()
  self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.UnDownload
  self.isClickDownload = false
  self.downCounts:SetText("9999\228\184\135")
  self.authorName:SetText("unknow")
  self.mapName:SetText("unknow")
  self.thumbnail:SetTexture("ui/login_bg.png")
  self.mapSize:SetText("0.00M")
  self.mapType:SetText("\230\156\170\231\159\165")
  self.progressBarBkg:Hide()
  self.progressTex:Hide()
  self.textTip:Hide()
  self.textMapDownloading:Hide()
  self.textMapDownloadOK:Hide()
  self.textMapDownloadOKIcon:Hide()
end

function ExternalRecommendView:UpdateExternalRecommend(map)
  if map then
    local download_num = map.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      self.downCounts:SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      self.downCounts:SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      self.downCounts:SetText(tostring(download_num))
    end
    local gameLabel = map.label
    SetRoomTag(self.mapIcon, self.mapType, gameLabel)
    if AccountManager:getUin() == map.author_uin then
      self.authorName:SetText(ReplaceFilterString(map.author_name))
    else
      self.authorName:SetText(ReplaceFilterString(map.author_name))
    end
    self.mapName:SetText(ReplaceFilterString(map.name))
    local size = map.size or 0
    self.mapSize:SetText(string.format("%0.2f", size / 1048576) .. "M")
    GetMapThumbnail(map, getNormalFrameName("Pic"))
    local state = GetMapDownloadBtnState(map)
    self:UpdateMapDownloadState(state)
  else
    self.downCounts:Hide()
    self.downIcon:Hide()
    self.mapType:Hide()
    self.mapName:SetText("")
  end
end

function ExternalRecommendView:UpdateMapDownloadState(state, isdownload_event)
  if state and state.progress then
    if state.progress > 0 and state.progress < 100 then
      self.progressBarBkg:Show()
      self.progressTex:Show()
      self.progressTex:SetWidth(563 * (state.progress / 100))
      self.textTip:Hide()
      self.textMapDownloading:Show()
      self.textMapDownloadOK:Hide()
      self.textMapDownloadOKIcon:Hide()
      if state.buttontype == 3 then
        self.readyPlayBtn_txt:SetText("\230\154\130\229\129\156")
        self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.DOWNBTN_PAUSE_DOWNLOAD
      elseif state.buttontype == 2 then
        self.readyPlayBtn_txt:SetText("\231\187\167\231\187\173\228\184\139\232\189\189")
        self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.DOWNBTN_CONTINUE_DOWNLOAD
      else
        self.readyPlayBtn_txt:SetText("\233\169\172\228\184\138\229\188\128\231\142\169")
      end
    elseif state.progress >= 100 then
      self.progressBarBkg:Show()
      self.progressTex:Show()
      self.progressTex:SetWidth(563 * (state.progress / 100))
      self.textTip:Hide()
      self.textMapDownloading:Hide()
      self.textMapDownloadOK:Show()
      self.textMapDownloadOKIcon:Show()
      self.readyPlayBtn_txt:SetText("\233\169\172\228\184\138\229\188\128\231\142\169")
      self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.DOWNBTN_ENTERWORLD
      if standreport_call_back then
        standreport_call_back("MapDownload", "map_continue")
      end
      local map = GetInst("UIManager"):GetCtrl("ExternalRecommend").model:GetCurrentMap()
      local param = GetInst("UIManager"):GetCtrl("ExternalRecommend").model:GetParam()
      if isdownload_event and self.isClickDownload and map and param and param.data and param.data.t_scheme then
        GetInst("ExternalRecommendMgr"):BindFromowidWithZBId(map.owid, param.data.t_scheme, map.share_version)
      end
    else
      self.progressBarBkg:Hide()
      self.progressTex:Hide()
      self.textTip:Show()
      self.textMapDownloading:Hide()
      self.textMapDownloadOK:Hide()
      self.textMapDownloadOKIcon:Hide()
      self.readyPlayBtn_txt:SetText("\228\184\139\232\189\189")
      self.ReadyPlayBtnStatu = self.ReadyPlayBtnStatuEnum.DOWNBTN_DOWNLOAD
    end
  end
end

function ExternalRecommendView:ConnectBtnOnClick(map)
  if map then
    if ClientCurGame and ClientCurGame:isInGame() then
      GoToMainMenu()
    end
    local param = GetInst("UIManager"):GetCtrl("ExternalRecommend").model:GetParam()
    if param and param.data and param.data.t_scheme then
      GetInst("ExternalRecommendMgr"):SetJumpRoomFrameInfo(true, param.data.t_scheme, map)
    end
    local owid = map.owid
    local ex = {
      mapwid = owid,
      filterMapwid = 0,
      filterHostId = 0,
      reportGameJoinParam = {
        sceneid = "33",
        cardid = "MINI_EXTERNAl_START_1",
        "ConnectButton"
      },
      useAiAPI = true,
      loadingType = 1,
      callback = function(success)
        if not success then
          ShowGameTips(GetS(35888))
        else
          local external_state, external_t_scheme, external_map = GetInst("ExternalRecommendMgr"):GetJumpRoomFrameInfo()
          if external_state and owid and external_t_scheme and tostring(external_t_scheme.zb_wid) == tostring(owid) then
            GetInst("ExternalRecommendMgr"):SetCurZBInfo(external_map.owid, external_t_scheme, external_map.share_version)
          end
        end
      end
    }
    GetInst("UIManager"):Open("RoomMatch", ex)
  end
end

local function standReportGameOpen(map)
  local standby1 = ""
  standby1 = tostring(isMapOwner(map))
  standby1 = standby1 .. "1"
  local gameMapMode
  if map and map.worldtype then
    standby1 = standby1 .. tostring(getMapWorldType(map))
    gameMapMode = getMapWorldType(map)
  elseif map.label == 2 then
    standby1 = standby1 .. "1"
    gameMapMode = 1
  elseif map.label == 3 then
    standby1 = standby1 .. "2"
    gameMapMode = 2
  else
    standby1 = standby1 .. "3"
    gameMapMode = 3
  end
  InsertStandReportGameOpenParamArg({
    cid = map.owid,
    standby1 = standby1,
    sceneid = "33",
    cardid = "MINI_EXTERNAl_START_1",
    compid = "GameStart"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("33", "MINI_EXTERNAl_START_1", "GameStart")
  GetInst("ReportGameDataManager"):SetGameMapOwn(isMapOwner(map))
  GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode)
  GetInst("ReportGameDataManager"):SetGameMapMode(gameMapMode)
end

function ExternalRecommendView:PlayGameBtnOnClick(standreport_call_back)
  local map = GetInst("UIManager"):GetCtrl("ExternalRecommend").model:GetCurrentMap()
  if not map then
    return
  end
  local tb = {
    cid = tostring(map.owid)
  }
  if self.ReadyPlayBtnStatu == self.ReadyPlayBtnStatuEnum.DOWNBTN_ENTERWORLD then
    if standreport_call_back then
      standreport_call_back("GameStart", "click", tb)
    end
    local cid = map and map.owid and tostring(map.owid) or "0"
    local hundredNum, tenNum, singleNum = 0, 1, 0
    if map and map.author_uin == AccountManager:getUin() then
      hundredNum = 1
    else
      hundredNum = 2
    end
    if ArchiveWorldDesc then
      repeat
        do break end -- pseudo-goto
        local gameLabel = ArchiveWorldDesc.gameLabel
        if gameLabel == 0 then
          gameLabel = GetLabel2Owtype(ArchiveWorldDesc.worldtype)
        end
        if gameLabel == 2 then
          singleNum = 1
        elseif gameLabel == 3 then
          singleNum = 2
        else
          singleNum = 3
        end
      until true
    end
    local verify = BreakLawMapControl:VerifyMapID(map.owid)
    if verify == 1 then
      ShowGameTips(GetS(10561), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3632), 3)
      return
    end
    local param = GetInst("UIManager"):GetCtrl("ExternalRecommend").model:GetParam()
    if ClientCurGame and ClientCurGame:isInGame() then
      local worldid = self:GetLocalIdByOwid(map)
      if 0 < worldid then
        EnterMainMenuInfo.ReLoadGame = {}
        EnterMainMenuInfo.ReLoadGame.owid = worldid
        HideUI2GoMainMenu()
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
        GetInst("UIManager"):GetCtrl("ExternalRecommend"):CloseFrame()
        standReportGameOpen(map)
        if param and param.data and param.data.t_scheme then
          GetInst("ExternalRecommendMgr"):SetCurZBInfo(map.owid, param.data.t_scheme, map.share_version)
        else
          print("\232\191\155\229\133\165\230\184\184\230\136\143\230\151\182t_scheme\233\148\153\232\175\175", param)
        end
      end
      return
    end
    standReportGameOpen(map)
    if param and param.data and param.data.t_scheme then
      GetInst("ExternalRecommendMgr"):SetCurZBInfo(map.owid, param.data.t_scheme, map.share_version)
    else
      print("\232\191\155\229\133\165\230\184\184\230\136\143\230\151\182t_scheme\233\148\153\232\175\175", param)
    end
    if EnterDownloadedMap(map) then
      if getglobal("MiniWorksFrame"):IsShown() then
        SetEnterMainMenuBy("MiniWork")
        if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
          EnterMainMenuInfo.CommendType = GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetCommendType()
        end
      elseif getglobal("PlayerExhibitionCenter"):IsShown() then
        SetEnterMainMenuBy("PlayerCenter")
      end
      GetInst("UIManager"):Close("CloudServerLobby")
      GetInst("UIManager"):Close("ComeBackEntrance")
      GetInst("UIManager"):GetCtrl("ExternalRecommend"):CloseFrame()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
    else
      GetInst("ExternalRecommendMgr"):ClearCurZBInfo()
    end
  elseif self.ReadyPlayBtnStatu == self.ReadyPlayBtnStatuEnum.DOWNBTN_PAUSE_DOWNLOAD then
    if standreport_call_back then
      standreport_call_back("MapDownload", "map_pause", tb)
    end
    StopDownloadMap(map)
  else
    if self.ReadyPlayBtnStatu == self.ReadyPlayBtnStatuEnum.DOWNBTN_DOWNLOAD then
      if standreport_call_back then
        standreport_call_back("MapDownload", "map_download", tb)
      end
    elseif standreport_call_back then
      standreport_call_back("MapDownload", "map_continue", tb)
    end
    local verify = BreakLawMapControl:VerifyMapID(map.owid)
    if verify == 1 then
      ShowGameTips(GetS(10559), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3632), 3)
      return
    end
    local download_fail = false
    local options = {}
    options.statisticsDownload = true
    if not DownloadMap(map, options) then
      download_fail = true
    end
    local supportlang = map.translate_supportlang or 0
    local sourcelang = map.translate_sourcelang or 0
    if 0 >= supportlang - math.pow(2, sourcelang) then
      supportlang = -1
    end
    self.isClickDownload = true
    MapDownloadReportMgr:TryReportMapDownload(map.owid, supportlang)
  end
end

function ExternalRecommendView:GetLocalIdByOwid(map)
  local worldtype = -1
  local worldid = -1
  local fromowid = -1
  local gameLabel = -1
  local supportlang = -1
  local srclang = -1
  local curlang = -1
  local worldInfo = {}
  for i = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
    local wdesc = AccountManager:getMyWorldList():getWorldDesc(i)
    if wdesc == nil then
      return
    end
    local from_http = wdesc.fromHttp
    local from_tdr = from_http == 0
    if (wdesc.worldid == map.owid or wdesc.fromowid == map.owid) and from_tdr == map.from_tdr then
      worldid = wdesc.worldid
      worldtype = wdesc.worldtype
      fromowid = wdesc.fromowid
      gameLabel = wdesc.gameLabel
      supportlang = wdesc.translate_supportlang
      srclang = wdesc.translate_sourcelang
      curlang = wdesc.translate_currentlang
      worldInfo = wdesc
      return worldid
    end
  end
  return worldid
end

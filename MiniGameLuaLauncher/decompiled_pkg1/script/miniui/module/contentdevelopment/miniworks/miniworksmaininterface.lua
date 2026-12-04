local NewMiniWorksInterFace = Class("NewMiniWorksInterFace")
local instance

function isEnableNewMiniWorksMain()
  return true
end

function isEnableOtherJoin()
  if ABTestMgr.IsABHitExpAccount("exp_ef_cloud_01") then
    return true
  end
  return false
end

function NewMiniWorksInterFace:GetInst()
  if instance == nil then
    instance = ClassList.NewMiniWorksInterFace.instance()
  end
  return instance
end

function NewMiniWorksInterFace:Init()
end

function NewMiniWorksInterFace:MapStatusBtnOnClick(status, owid, extraParams)
  if not owid then
    return
  end
  local map = mapservice.mapInfoCache[owid]
  if not map then
    return
  end
  map.display_rank = map.display_rank or 0
  local state = GetMapDownloadBtnState(map)
  if not state then
    return
  end
  local status = state.isWaiting and 5 or state.buttontype
  local verify = BreakLawMapControl:VerifyMapID(map.owid)
  if verify == 1 then
    ShowGameTips(GetS(10559), 3)
    return
  elseif verify == 2 then
    ShowGameTips(GetS(3632), 3)
    return
  end
  local isStartDownload = true
  if status == DOWNBTN_DOWNLOAD or status == DOWNBTN_CONTINUE_DOWNLOAD then
    if map.display_rank == 2 and mapservice.net_flow.wait and 0 < mapservice.net_flow.wait then
      MessageBox(20, GetS(1064), function(btn)
        if btn == "left" then
          SearchSelectRoomOWByUin(map.author_uin, map.owid, map)
        elseif btn == "right" then
          isStartDownload = DownloadMap(map, options)
        end
      end)
    else
      isStartDownload = DownloadMap(map, options)
    end
  elseif status == DOWNBTN_ENTERWORLD then
    InsertStandReportGameOpenParamArg({
      sceneid = "3",
      cardid = cardid,
      compid = "QuickStart"
    })
    setReportParamsCache("3", extraParams and extraParams.cardId or "", "QuickStart")
    GetInst("ReportGameDataManager"):NewGameLoadParam("3", cardid, "QuickStart")
    GetInst("ReportGameDataManager"):SetGameMapMode(map.worldtype)
    if EnterDownloadedMap(map) then
      SetEnterMainMenuBy("MiniWork")
      EnterMainMenuInfo.MiWorkCurLabel = GetCurLabel()
      UIFrameMgr:hideAllFrame()
      if GetInst("MiniUIManager"):GetCtrl("NewMiniworks") then
        GetInst("MiniUIManager"):GetCtrl("NewMiniworks"):CloseCurUI()
      end
      ShowLoadingFrame()
    else
      RemoveReportParams()
    end
  elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
    StopDownloadMap(map)
  end
  if isStartDownload then
    reportMapDownloadEvent(owid, "download_begin")
  end
  return isStartDownload
end

function NewMiniWorksInterFace:UpdateDownloadBtnStatus(node, owid, isDownLoadCallBack)
  if not owid then
    return
  end
  if not node then
    return
  end
  local data = mapservice.mapInfoCache[owid]
  local state = GetMapDownloadBtnState(data)
  if not state then
    return
  end
  local status = state.isWaiting and 5 or state.buttontype
  local progress = node:getChild("progress")
  progress:setValue(state.progress)
  if isDownLoadCallBack and HasUIFrame("MapTemplateCommend") and getglobal("MapTemplateCommend"):IsShown() then
    if status == DOWNBTN_ENTERWORLD then
      GetInst("UIManager"):GetCtrl("MapTemplateCommend"):UseMapTemplate(data.owid, data.share_version)
    else
      GetInst("UIManager"):GetCtrl("MapTemplateCommend"):UnlockLoadinglock(data.owid)
    end
  elseif isDownLoadCallBack and getglobal("MiniWorksMapTemplate"):IsShown() then
    if status == DOWNBTN_ENTERWORLD then
      GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate"):UseMapTemplate(data.owid, data.share_version)
    else
      GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate"):UnlockLoadinglock(data.owid)
    end
  end
end

function NewMiniWorksInterFace:getMapDownloadStatus(owid)
  if not owid then
    return
  end
  if not node then
    return
  end
  local data = mapservice.mapInfoCache[owid]
  local state = GetMapDownloadBtnState(data)
  return state
end

function NewMiniWorksInterFace:RspMainData()
  GetInst("MiniUIManager"):GetUI("NewMiniWorksMainAutoGen").ctrl:RspConfigCallBack()
end

function NewMiniWorksInterFace:LoadErrorRefresh()
  getglobal("NewMiniWorkMainLoadErrorFrame"):Hide()
  ShowMiniWorksMain(true)
end

function NewMiniWorksInterFace:ShowErrorFrame()
  ShowMiniWorksMain(false)
  getglobal("NewMiniWorkMainLoadErrorFrame"):Show()
end

local OnlineLobby = {CurDownloadMap = nil}

function NoneMapFrameTipsCloseBtn_OnClick()
  SetGuideStep(nil)
  HideNoneMapFrameTips()
end

function OpenNoneMapFrameTips()
  getglobal("NoneMapFrameTips"):Show()
end

function HideNoneMapFrameTips()
  getglobal("NoneMapFrameTips"):Hide()
end

function NoneMapFrameTipsDownloadBtn_OnClick()
  OnlineLobby.CurDownloadMap = nil
  local owid = AllRoomManager:GetHotRoomOwid(AllRoomManager.CurrentHotMapIndex)
  if not owid then
    HideNoneMapFrameTips()
    return
  end
  local map = mapservice.mapInfoCache[tonumber(owid)]
  if not map then
    HideNoneMapFrameTips()
    return
  end
  local state = DownloadMap(map)
  if not state then
    NoneMapFrameTipsCloseBtn_OnClick()
    return
  end
  OnlineLobby.CurDownloadMap = map
end

function UpdateNoneMapFrameDownload(downRes)
  map = OnlineLobby.CurDownloadMap
  if not map then
    return
  end
  local state = GetMapDownloadBtnState(map)
  if not state then
    return
  end
  local downframe = getglobal("NoneMapFrameTipsDownload")
  local text = getglobal("NoneMapFrameTipsDownloadProgressText")
  local progressbar = getglobal("NoneMapFrameTipsDownloadProgressBar")
  local cancelBtn = getglobal("NoneMapFrameTipsCancelBtn")
  local status = state.isWaiting and 5 or state.buttontype
  if status == DOWNBTN_CONTINUE_DOWNLOAD then
    cancelBtn:Hide()
    downframe:Show()
    text:SetText(state.progress .. "%")
    text:SetTextColor(55, 51, 51)
    progressbar:SetWidth(130 * (state.progress / 100))
  elseif status == DOWNBTN_PAUSE_DOWNLOAD then
    cancelBtn:Hide()
    downframe:Show()
    text:SetText(state.progress .. "%")
    text:SetTextColor(55, 51, 51)
    progressbar:SetWidth(130 * (state.progress / 100))
  elseif status == DOWNBTN_ENTERWORLD then
    downframe:Hide()
    cancelBtn:Show()
    HideNoneMapFrameTips()
    RoomFrameBottomFastEnterBtn_OnClick()
  else
    downframe:Show()
    cancelBtn:Hide()
    text:SetText(state.progress .. "%")
    text:SetTextColor(55, 51, 51)
    progressbar:SetWidth(0)
  end
  if downRes and -1 == downRes then
    NoneMapFrameTipsCloseBtn_OnClick()
    SetGameUIGuideStep(g_OverseaCusEnum.NewGuideStep.COMPLETE)
  end
end

function NoneMapFrameTipsOkBtn_OnClick()
  SetGuideStep(nil)
  HideNoneMapFrameTips()
end

function NoneMapFrameMain_OnShow()
  local downframe = getglobal("NoneMapFrameTipsDownload")
  downframe:Hide()
  local okBtn = getglobal("NoneMapFrameTipsOkBtn")
  okBtn:Show()
  getglobal("NoneMapFrameTipsTitleFrameName"):SetText(GetS(3443))
end

UseNewMiniWorksMain = true
MiniWorksFilterOpen = false

function MiniWorksCommendDetailList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):UpdateCellInfo(tableView, index)
end

function MiniWorksCommendDetailList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetCellCount()
end

function MiniWorksCommendDetailList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetCellSize(index)
end

function MiniWorksCommendDetailList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):RecycleCell(cell)
end

function MiniWorksFrameSearchList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):UpdateCellInfo(tableView, index)
end

function MiniWorksFrameSearchList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):GetCellCount()
end

function MiniWorksFrameSearchList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):GetCellSize(index)
end

function MiniWorksFrameSearchList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):RecycleCell(cell)
end

function getStringLength(inputstr, needLength)
  if not inputstr or type(inputstr) ~= "string" or #inputstr <= 0 then
    return nil
  end
  local length = 0
  local i, strlen, bDefault = 1, 0, false
  while true do
    local curByte = string.byte(inputstr, i)
    local byteCount = 1
    if 239 < curByte then
      byteCount = 4
    elseif 223 < curByte then
      byteCount = 3
    elseif 128 < curByte then
      byteCount = 2
    else
      byteCount = 1
    end
    if needLength < strlen + byteCount then
      bDefault = true
      break
    end
    strlen = strlen + byteCount
    i = i + byteCount
    length = length + 1
    if i > #inputstr then
      break
    end
  end
  return strlen, bDefault
end

function SetMiniWorksMainListMapItemInfo(itemtype, itemname, data, userdata)
  local title = getglobal(itemname .. "Title")
  local name = getglobal(itemname .. "Name")
  local size = getglobal(itemname .. "Size")
  local size1 = getglobal(itemname .. "Size1")
  local desc = getglobal(itemname .. "Desc")
  local authorIcon = getglobal(itemname .. "AuthorIcon")
  local jsjNumDesc = getglobal(itemname .. "JSJSize")
  if itemtype == 3 then
    authorIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
    authorIcon:SetTexUV("icon_thumb_white")
  else
    authorIcon:SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    authorIcon:SetTexUV("icon_friend_hall")
  end
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    local tagBkg = getglobal(itemname .. "TagBkg")
    local tagName = getglobal(itemname .. "TagName")
    local type = 0
    if userdata and userdata.owid then
      type = GetInst("MiniWorksService"):getMapType(userdata.owid)
    end
    if itemtype == 2 then
      if tagBkg and tagName then
        if type == 1 then
          tagBkg:Show()
          tagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
          tagBkg:SetTexUV("label_map_selection")
          tagName:Show()
          tagName:SetText(GetS(3843))
        elseif type == 2 then
          tagBkg:Show()
          tagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
          tagBkg:SetTexUV("label_map_hot")
          tagName:Show()
          tagName:SetText(GetS(191))
        else
          tagBkg:Hide()
          tagName:Hide()
        end
      end
    elseif tagBkg and tagName then
      tagBkg:Hide()
      tagName:Hide()
    end
  end
  local pic = getglobal(itemname .. "Pic")
  pic:SetTexture(mapservice.thumbnailDefaultTexture)
  pic:Hide()
  if not data then
    title:SetText(GetS("25214"))
    name:SetText("-")
    size:SetText("-")
    size1:SetText("-")
    desc:SetText("")
    jsjNumDesc:SetText("")
    return
  end
  local titletxt = data.name or ""
  local nametxt = data.author_name or ""
  local strlen, bDefault = getStringLength(titletxt, 30)
  if bDefault then
    titletxt = string.sub(titletxt, 1, strlen) .. "..."
  end
  strlen, bDefault = getStringLength(nametxt, 21)
  if bDefault then
    nametxt = string.sub(nametxt, 1, strlen) .. "..."
  end
  title:SetText(ReplaceFilterString(titletxt))
  name:SetText(ReplaceFilterString(nametxt))
  GetInst("MapKindMgr"):ShowKind(data.label, 1, 1, data.worldtype, getglobal(itemname .. "TypeName"), nil, nil)
  GetMapThumbnail(data, itemname .. "Pic", true)
  local modSize = (data.size or 0) / 1024 / 1024
  modSize = string.format("%.2f", modSize)
  size:SetText(modSize .. "M")
  if itemtype == 3 then
    local comments, nickname = GetS(178), ""
    if data.push_comments and type(data.push_comments) == "table" and next(data.push_comments) ~= nil and data.push_comments[1] then
      if data.push_comments[1].msg then
        comments = unescape(data.push_comments[1].msg)
      end
      if data.push_comments[1].nickname then
        nickname = unescape(data.push_comments[1].nickname)
      end
    end
    size:Hide()
    desc:SetText(ReplaceFilterString(comments))
    desc:Show()
    size1:SetText(nickname)
    size1:Show()
    name:SetText(GetS(25210, data.push_up3 or 0))
    name:Show()
    jsjNumDesc:SetText(modSize .. "M")
    jsjNumDesc:Show()
  else
    desc:Hide()
    size1:Hide()
    jsjNumDesc:Hide()
  end
  UpdateStatusBtn(itemname, data, userdata)
  local listitem = getglobal(itemname)
  listitem:Show()
end

local status_uv_name = {
  [1] = {
    name = "TemplateBkg9",
    strid = 3123
  },
  [2] = {
    name = "TemplateBkg21",
    strid = 3840
  },
  [3] = {
    name = "TemplateBkg84",
    strid = 25202
  },
  [4] = {
    name = "TemplateBkg15",
    strid = 520
  },
  [5] = {
    name = "TemplateBkg5",
    strid = 25203
  }
}

function UpdateStatusBtn(itemname, data, userdata)
  if not data then
    return
  end
  local state = GetMapDownloadBtnState(data)
  if not state then
    return
  end
  local btn = getglobal(itemname .. "StatusBtn")
  if not btn then
    return
  end
  local normal = getglobal(btn:GetName() .. "Normal")
  local pushed = getglobal(btn:GetName() .. "Pushed")
  local progressbar = getglobal(btn:GetName() .. "ProgressBar")
  local status = state.isWaiting and 5 or state.buttontype
  local statuscf = status_uv_name[status]
  normal:SetTextureTemplate(statuscf.name)
  pushed:SetTextureTemplate(statuscf.name)
  progressbar:Hide()
  local lab = getglobal(btn:GetName() .. "Text")
  local statusIcon = getglobal(btn:GetName() .. "StatusIcon")
  if status == DOWNBTN_CONTINUE_DOWNLOAD then
    lab:SetText(GetS(statuscf.strid) .. " " .. state.progress .. "%")
    lab:SetTextColor(55, 51, 51)
    statusIcon:Show()
    statusIcon:SetTexUV("icon_play")
    if not (userdata and userdata.from) or userdata.from == 1 then
    end
  elseif status == DOWNBTN_PAUSE_DOWNLOAD then
    lab:SetText(GetS(statuscf.strid) .. " " .. state.progress .. "%")
    lab:SetTextColor(54, 53, 53)
    statusIcon:Show()
    statusIcon:SetTexUV("icon_stop")
    progressbar:Show()
    progressbar:SetWidth(254 * (state.progress / 100))
    if not (userdata and userdata.from) or userdata.from == 1 then
    end
  elseif status == DOWNBTN_ENTERWORLD then
    lab:SetText(GetS(statuscf.strid))
    lab:SetTextColor(51, 55, 55)
    statusIcon:Hide()
    if userdata and userdata.from and userdata.from == 1 then
      local tb = {
        cid = userdata.cid,
        ctype = "1",
        slot = tostring(userdata.idx)
      }
      standReportEvent("3", reportWorksCardName[3 + userdata.type], "SinglePlayer", "view", tb)
    end
  else
    lab:SetText(GetS(statuscf.strid))
    lab:SetTextColor(55, 54, 51)
    statusIcon:Hide()
    if not (userdata and userdata.from) or userdata.from == 1 then
    end
  end
end

function UpdateDownloadBtnStatus(itemname, data, isDownLoadCallBack)
  if not data then
    return
  end
  local state = GetMapDownloadBtnState(data)
  if not state then
    return
  end
  local btn = getglobal(itemname .. "DownloadBtn")
  if not btn then
    return
  end
  local downPic = getglobal(btn:GetName() .. "DownPic")
  local size = getglobal(btn:GetName() .. "Size")
  downPic:Hide()
  size:Hide()
  local status = state.isWaiting and 5 or state.buttontype
  local statuscf = status_uv_name[status]
  local normal = getglobal(btn:GetName() .. "Normal")
  local pushed = getglobal(btn:GetName() .. "Pushed")
  normal:SetTextureTemplate(statuscf.name)
  pushed:SetTextureTemplate(statuscf.name)
  local statusIcon = getglobal(btn:GetName() .. "StatusIcon")
  local progressbar = getglobal(btn:GetName() .. "ProgressBar")
  local progressTxt = getglobal(btn:GetName() .. "ProgressTxt")
  statusIcon:Hide()
  progressbar:Hide()
  progressTxt:Hide()
  local Txt = getglobal(btn:GetName() .. "Text")
  Txt:Hide()
  local width = 126
  if status == DOWNBTN_DOWNLOAD then
    downPic:Show()
    size:Show()
  elseif status == DOWNBTN_CONTINUE_DOWNLOAD then
    progressTxt:SetText(state.progress .. "%")
    progressTxt:SetTextColor(55, 51, 51)
    progressTxt:Show()
    statusIcon:SetTexUV("icon_play")
    statusIcon:Show()
  elseif status == DOWNBTN_PAUSE_DOWNLOAD then
    progressTxt:SetText(state.progress .. "%")
    progressTxt:SetTextColor(54, 53, 53)
    progressTxt:Show()
    statusIcon:SetTexUV("icon_stop")
    statusIcon:Show()
    progressbar:SetWidth(width * (state.progress / 100))
    progressbar:Show()
  elseif status == DOWNBTN_ENTERWORLD then
    Txt:SetText(GetS(statuscf.strid))
    Txt:SetTextColor(51, 55, 55)
    Txt:Show()
    if isDownLoadCallBack and GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
      local exData = {
        cid = tostring(data.owid)
      }
      standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Download", "map_downloaded", exData)
    end
  else
    Txt:SetText(GetS(statuscf.strid))
    Txt:SetTextColor(55, 52, 51)
    Txt:Show()
  end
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

function MapStatusBtnOnClick(name, map, options, commendType)
  if not map then
    return
  end
  local btReportState = {
    "map_download",
    "map_continue",
    "map_pause"
  }
  map.display_rank = map.display_rank or 0
  options = options or {}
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
  HeadFrameCtrl:SaveFrameIdByUin(map.author_uin, map.author_frame_id)
  if status == DOWNBTN_DOWNLOAD or status == DOWNBTN_CONTINUE_DOWNLOAD then
    if options.enter == 1 then
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.clientId)
      }
      standReportEvent("3", reportWorksCardName[commendType], "MapDownload", btReportState[status], tb)
    elseif options.enter == 2 then
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.slot)
      }
      standReportEvent("3", reportWorksCardName[3 + commendType], "MapDownload", btReportState[status], tb)
    end
    if map.display_rank == 2 and mapservice.net_flow.wait and 0 < mapservice.net_flow.wait then
      MessageBox(20, GetS(1064), function(btn)
        if btn == "left" then
          SearchSelectRoomOWByUin(map.author_uin, map.owid, map)
        elseif btn == "right" then
          options.statisticsDownload = true
          isStartDownload = DownloadMap(map, options)
        end
      end)
    else
      options.statisticsDownload = true
      isStartDownload = DownloadMap(map, options)
    end
    local supportlang = map.translate_supportlang or 0
    local sourcelang = map.translate_sourcelang or 0
    if 0 >= supportlang - math.pow(2, sourcelang) then
      supportlang = -1
    end
    local realCommendType = commendType
    if options.enter and options.enter == 2 then
      realCommendType = realCommendType + 3
    end
    MapDownloadReportMgr:SetMiniWorkMainSubType(realCommendType)
    MapDownloadReportMgr:TryReportMapDownload(map.owid, supportlang)
  elseif status == DOWNBTN_ENTERWORLD then
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local hundredNum, tenNum, singleNum = 0, 1, 1
    hundredNum = isMapOwner(map)
    singleNum = getMapWorldType(map)
    local standby1 = hundredNum * 100 + tenNum * 10 + singleNum
    local openParam = {
      standby1 = tostring(standby1)
    }
    if name and string.find(name, "PopularRecommendListViewMap") then
      openParam.sceneid = "1003"
      openParam.cardid = "BACK_RECOMEND"
      openParam.compid = "map"
    elseif name and string.find(name, "RecommendMapFrameMapListMap") then
      openParam.sceneid = "21"
      openParam.cardid = "MAP_CONTENT"
      openParam.compid = "map"
    else
      openParam.sceneid = "3"
      openParam.compid = "SinglePlayer"
      if options.enter == 1 then
        openParam.cardid = reportWorksCardName[commendType]
      elseif options.enter == 2 then
        openParam.cardid = reportWorksCardName[3 + commendType]
      end
    end
    if options.enter == 1 then
      InsertStandReportGameOpenParamArg(openParam)
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.clientId)
      }
      standReportEvent("3", reportWorksCardName[commendType], "SinglePlayer", "click", tb)
    elseif options.enter == 2 then
      InsertStandReportGameOpenParamArg(openParam)
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.slot)
      }
      standReportEvent("3", reportWorksCardName[3 + commendType], "SinglePlayer", "click", tb)
    end
    GetInst("ReportGameDataManager"):NewGameLoadParam(openParam.sceneid, openParam.cardid, openParam.compid)
    if EnterDownloadedMap(map) then
      SetEnterMainMenuBy("MiniWork")
      if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() and commendType then
        EnterMainMenuInfo.CommendType = commendType
      end
      local cInterface = GetInst("CreationCenterInterface")
      if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
        cInterface:EnterGameCloseCreationCenterFrames()
      end
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
    end
  elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
    StopDownloadMap(map)
    if options.enter == 1 then
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.clientId)
      }
      standReportEvent("3", reportWorksCardName[commendType], "MapDownload", btReportState[status], tb)
    elseif options.enter == 2 then
      local tb = {
        cid = tostring(map.owid),
        slot = tostring(options.slot)
      }
      standReportEvent("3", reportWorksCardName[3 + commendType], "MapDownload", btReportState[status], tb)
    end
  end
  return isStartDownload
end

function ShowMapDetailInfoPanel(commendType, owid, entrance)
  local maps = mapservice.mapInfoCache
  local map = maps[owid]
  if not map then
    return
  end
  local verify = BreakLawMapControl:VerifyMapID(owid)
  if verify == 1 then
    ShowGameTips(GetS(10565), 3)
    return
  elseif verify == 2 then
    ShowGameTips(GetS(3636), 3)
    return
  end
  local def = GetInst("MiniWorksService"):GetDetailDef("mainCommend")
  local info, commentUin
  WorksArchiveMsgCheck.commendType = commendType
  if commendType == def.connoisseur then
    commentUin = map.push_comments[1] and map.push_comments[1].uin or nil
  else
    info = {fromUiLabel = 7, fromUiPart = nil}
  end
  ShowMiniWorksMapDetail(map, info, commentUin, nil, entrance)
end

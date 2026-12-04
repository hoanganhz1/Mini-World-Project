local CloudServerReportingSysCtrl = Class("CloudServerReportingSysCtrl", ClassList.UIBaseCtrl)

function CloudServerReportingSysCtrl:Create(param)
  return ClassList.CloudServerReportingSysCtrl.new(param)
end

function CloudServerReportingSysCtrl:Init(param)
  self.define.ReportCode = {}
  self.define.ReportCode.CloudServerRoomTID = 110
  self.define.ReportCode.CloudServerNoticeTID = 112
  self.define.ReportCode.ChatTID = 113
  self.define.ChatType = {}
  self.define.ChatType.FriendChat = 1
  self.define.ChatType.GroudChat = 2
  self.define.ChatType.OnlineChat = 3
  self.define.ChatType.CloudServerChat = 4
  self.define.ChatType.HomeLandChat = 5
  self.define.ReportDef = {
    {
      tid = self.define.ReportCode.CloudServerRoomTID,
      content = {
        {type = 1, stringid = 10531},
        {type = 2, stringid = 10532},
        {type = 3, stringid = 10571},
        {type = 4, stringid = 10700},
        {type = 5, stringid = 10701},
        {type = 6, stringid = 10702},
        {type = 7, stringid = 10703},
        {type = 8, stringid = 10704},
        {type = 9, stringid = 10705}
      }
    },
    {
      tid = self.define.ReportCode.ChatTID,
      content = {
        {type = 1, stringid = 10531},
        {type = 2, stringid = 10532},
        {type = 3, stringid = 10571},
        {type = 4, stringid = 10700},
        {type = 5, stringid = 10701},
        {type = 6, stringid = 10702},
        {type = 7, stringid = 10703},
        {type = 8, stringid = 10704}
      }
    },
    {
      tid = self.define.ReportCode.CloudServerNoticeTID,
      content = {
        {type = 1, stringid = 10531},
        {type = 2, stringid = 10532},
        {type = 3, stringid = 10571},
        {type = 4, stringid = 10700},
        {type = 5, stringid = 10701},
        {type = 6, stringid = 10702},
        {type = 7, stringid = 10703},
        {type = 8, stringid = 10704}
      }
    }
  }
end

function CloudServerReportingSysCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function CloudServerReportingSysCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  local param = self.model:GetIncomingParam() or {}
  local tid = param.tid or 0
  local opUin = param.opUin or 0
  local nickname = param.nickname or ""
  local wid = param.wid or 0
  local title = param.title or GetS(10517)
  local roomId = param.roomId
  local showScreenShot = param.showScreenShot or false
  local exitCleaning = param.exitCleaning or false
  local content = param.content or ""
  local chatType = param.chatType or 0
  local chatExt = param.chatExt or 0
  local chatTime = param.chatTime or 0
  if not roomId then
    local _, csroomid = getRoomUinAndRoomID(GetCurrentCSRoomId())
    roomId = csroomid or 1
  end
  local snapShotPath = self:GetSnapShotFileName()
  local oldTid = self.model:GetByKey("tid")
  if tid ~= oldTid then
    local oldId = self.model:GetCurReportType()
    if 0 < oldId then
      self.view:visibleBtnTick(oldId, false)
      self.model:SetCurReportType(0)
    end
    self.view:RefreshContextEditRef()
    self.model:SetByKey("hadSetSnapShot", false)
    self.view:ResetScreenShotImage()
    snapShotPath = ""
  end
  self.model:SetByKey("tid", tid)
  self.model:SetByKey("opUin", opUin)
  self.model:SetByKey("nickname", nickname)
  self.model:SetByKey("wid", wid)
  self.model:SetByKey("title", title)
  self.model:SetByKey("roomId", roomId)
  self.model:SetByKey("showScreenShot", showScreenShot)
  self.model:SetByKey("exitCleaning", exitCleaning)
  self.model:SetByKey("content", content)
  self.model:SetByKey("chatType", chatType)
  self.model:SetByKey("chatExt", chatExt)
  self.model:SetByKey("chatTime", chatTime)
  self.view:showReportingView(tid, title, showScreenShot, snapShotPath)
end

function CloudServerReportingSysCtrl:Reset()
  if self.model:GetByKey("exitCleaning") then
    self:CleanData()
  end
end

function CloudServerReportingSysCtrl:Context_OnFocusGained()
  self.view:Context_OnFocusGained()
end

function CloudServerReportingSysCtrl:Context_OnTabPressed()
  self.view:Context_OnFocusGained()
end

function CloudServerReportingSysCtrl:ReportTypeBtn_OnClicked()
  local id = this:GetClientID()
  local oldId = self.model:GetCurReportType()
  if id == oldId then
    return
  end
  self.model:SetCurReportType(id)
  self.view:visibleBtnTick(id, true)
  if 0 < oldId then
    self.view:visibleBtnTick(oldId, false)
  end
end

function CloudServerReportingSysCtrl:CancelBtn_OnClicked()
  self:CloseBtn_OnClicked()
end

function CloudServerReportingSysCtrl:CloseBtn_OnClicked()
  GetInst("UIManager"):Close("CloudServerReportingSys")
end

function CloudServerReportingSysCtrl:SendReporting(custom)
  local op_uin = self.model:GetByKey("opUin") or 0
  local tid = self.model:GetByKey("tid")
  local reportType = self.model:GetCurReportType()
  local msg = self.view:GetReportContentText() or ""
  local content = self.model:GetByKey("content")
  local chatTime = self.model:GetByKey("chatTime")
  local url = g_http_root_map .. "miniw/profile?act=player_report2" .. "&op_uin=" .. op_uin .. "&tid=" .. tid .. "&id=" .. reportType .. "&msg=" .. ns_http.func.url_encode(msg) .. "&chat_time=" .. chatTime .. "&" .. http_getS1Map()
  if custom and 0 < string.len(custom) then
    url = url .. custom
  end
  ns_http.func.rpc(url, function(ret)
    if ret then
      if ret.ret == 0 then
        GetInst("UIManager"):Close("CloudServerReportingSys")
        ShowGameTips(GetS(4745), 3)
      elseif ret.ret == 103 then
        ShowGameTips(GetS(10537), 3)
      elseif ret.ret then
        ShowGameTips(GetS(111301) .. "(" .. ret.ret .. ")", 3)
      else
        ShowGameTips(GetS(111301), 3)
      end
    else
      ShowGameTips(GetS(111301), 3)
    end
  end, nil, nil, true)
end

function CloudServerReportingSysCtrl:SubmitBtn_OnClicked()
  local reportType = self.model:GetCurReportType()
  if reportType <= 0 then
    ShowGameTips(GetS(10554))
    return
  end
  local tid = self.model:GetByKey("tid")
  if tid == self.define.ReportCode.CloudServerRoomTID then
    local hadSetSnapShot = self.model:GetByKey("hadSetSnapShot")
    local showScreenShot = self.model:GetByKey("showScreenShot") or false
    if hadSetSnapShot and showScreenShot and if_open_rent_server_room_report_thumb() then
      local filePath = self:GetSnapShotFileName()
      if gFunc_isFileExist(filePath) then
        local myuin = AccountManager:getUin()
        local upload_pre_url = g_http_report_pic .. "/miniw/report_thumb/?act=report_thumb_pre" .. addUploadNodeInfo() .. "&" .. http_getRealNameMobileSum() .. "&" .. http_getS1Map()
        ns_http.func.rpc(upload_pre_url, function(ret)
          if not ret or ret.ret ~= 0 then
            ShowGameTips(GetS(16123))
            return
          end
          ShowLoadLoopFrame(true, "file:CloudServerReportingSysCtrl -- func:SubmitBtn_OnClicked")
          local upload_url = ret.url
          local _, upload_ret, upload_token = asy_upload:upload_md5_file(filePath, upload_url)
          ShowLoadLoopFrame(false)
          if 200 == upload_ret then
            local upPrn = string_trim(string.sub(upload_token, 4))
            local _, _, _, node, dir = string.find(upPrn, "%a+=(.+)&%a+=(.+)&%a+=(.+)")
            local md5 = gFunc_getSmallFileMd5(filePath)
            local roomId = self.model:GetByKey("roomId") or 1
            local wid = self.model:GetByKey("wid") or 0
            local custom = "&node=" .. node .. "&dir=" .. dir .. "&md5=" .. md5 .. "&room_id=" .. roomId .. "&wid=" .. wid
            self:SendReporting(custom)
          else
            ShowGameTips(GetS(16123))
          end
        end)
      else
        local roomId = self.model:GetByKey("roomId") or 1
        local wid = self.model:GetByKey("wid") or 0
        local custom = "&room_id=" .. roomId .. "&wid=" .. wid
        self:SendReporting(custom)
      end
    else
      local roomId = self.model:GetByKey("roomId") or 1
      local wid = self.model:GetByKey("wid") or 0
      local custom = "&room_id=" .. roomId .. "&wid=" .. wid
      self:SendReporting(custom)
    end
  elseif tid == self.define.ReportCode.ChatTID then
    local content = self.model:GetByKey("content")
    local chatType = self.model:GetByKey("chatType")
    local custom = "&content=" .. ns_http.func.url_encode(content) .. "&chatType=" .. chatType
    if chatType == self.define.ChatType.GroudChat or chatType == self.define.ChatType.CloudServerChat then
      local chatExt = self.model:GetByKey("chatExt")
      custom = custom .. "&chatExt=" .. chatExt
    end
    self:SendReporting(custom)
  elseif tid == self.define.ReportCode.CloudServerNoticeTID then
    local roomId = self.model:GetByKey("roomId") or 1
    local wid = self.model:GetByKey("wid") or 0
    local custom = "&room_id=" .. roomId .. "&wid=" .. wid
    self:SendReporting(custom)
  end
end

function CloudServerReportingSysCtrl:HideZoomInTex_OnClicked()
  self.view:HideZoomInFrame()
end

function CloudServerReportingSysCtrl:ShotBtn_OnClicked()
  local hadSetSnapShot = self.model:GetByKey("hadSetSnapShot")
  if hadSetSnapShot then
    self.view:ShowZoomInFrame()
  else
    self:CameraBtn_OnClicked()
  end
end

function CloudServerReportingSysCtrl:CameraBtn_OnClicked()
  SnapshotForShare:requestSaveSnapshot(570, 300, false)
  self.saveSnap = true
end

function CloudServerReportingSysCtrl:GetSnapShotFileName()
  local dir = "data/snapshot_tmp/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  return dir .. "csw" .. (self.model:GetByKey("wid") or "0") .. "_screenShot.png"
end

function CloudServerReportingSysCtrl:ScreenShotUpdate()
  if not self.saveSnap then
    return
  end
  if not SnapshotForShare:isSnapshotFinished() then
    return
  end
  self.saveSnap = false
  local fileName = self:GetSnapShotFileName()
  if SnapshotForShare:saveSnapshot(fileName) then
    self.model:SetByKey("hadSetSnapShot", true)
    self.view:ShowScreenShot(fileName)
    ShowGameTips(GetS(9777))
  end
end

function CloudServerReportingSysCtrl:CleanData()
  self.model:Reset()
  self.view:Reset()
end

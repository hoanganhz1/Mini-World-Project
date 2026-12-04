local ReportCtrl = Class("ReportCtrl", ClassList.UIBaseCtrl)

function ReportCtrl:Create(param)
  return ClassList.ReportCtrl.new(param)
end

function ReportCtrl:Init(param)
  self.super:Init(param)
  self.viewType = {
    normal = 0,
    connect_room_voice = 1,
    playercenter_first = 2,
    playercenter_second = 3,
    cloud_server_room = 4,
    map_detail = 5
  }
  self.curType = nil
end

function ReportCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ReportCtrl:Refresh()
  self.super:Refresh()
  self.bNotifyVoice = false
  if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().player_center then
    self:OpenView(self.viewType.playercenter_first, {bRefresh = true})
  elseif GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().connect_room_voice then
    self:OpenView(self.viewType.connect_room_voice)
  elseif GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().cloud_server_room then
    self:OpenView(self.viewType.normal)
  elseif GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().map_detail then
    self:OpenView(self.viewType.map_detail, {bRefresh = true})
  else
    self:OpenView(self.viewType.normal)
  end
end

function ReportCtrl:Reset()
  self.super:Reset()
end

function ReportCtrl:FGUIHandleEvent(eventName)
end

function ReportCtrl:OpenView(toType, param)
  self.view.root:getController("c1"):setSelectedIndex(toType)
  self.curType = toType
  param = param or {}
  if toType == self.viewType.normal then
    self:OpenNormalView(param)
  elseif toType == self.viewType.connect_room_voice then
    self:OpenRoomVoiceView(param)
  elseif toType == self.viewType.playercenter_first then
    self:OpenPlayercenterFirstView(param)
  elseif toType == self.viewType.playercenter_second then
    self:OpenPlayercenterSecondView(param)
  elseif toType == self.viewType.cloud_server_room then
    self:OpenCloudServerRoomView(param)
  elseif toType == self.viewType.map_detail then
    self:OpenMapDetailView(param)
  end
end

function ReportCtrl:OpenNormalView(param)
  self.view:RefreshNormalCheckBtn()
end

function ReportCtrl:OpenRoomVoiceView(param)
  self.view:RefreshRoomVoiceCheckBtn()
  self.view:RefreshNormalCheckBtn()
end

function ReportCtrl:Btn_preClick()
  self:OpenView(self.viewType.playercenter_first)
end

function ReportCtrl:Btn_nextClick()
  self:OpenView(self.viewType.playercenter_second)
end

function ReportCtrl:OpenPlayercenterFirstView(param)
  if param.bRefresh then
    self.view:RefreshPlayerCenterFirstStepCheckBtn()
    self.view:RefreshNormalCheckBtn()
  end
end

function ReportCtrl:OpenPlayercenterSecondView(param)
end

function ReportCtrl:OpenCloudServerRoomView(param)
end

function ReportCtrl:OpenMapDetailView(param)
  if param.bRefresh then
    self.view:RefreshMapDetailTypeSelCheckBtn()
    self.view:SetMapDetailGetMapIdTipVisible(false)
  end
end

function ReportCtrl:Btn_takephoto_Click()
end

function ReportCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("ReportAutoGen", true)
end

function ReportCtrl:Btn_close02Click()
  self:Btn_closeClick()
end

function ReportCtrl:Btn_cancelClick()
  self:Btn_closeClick()
end

function ReportCtrl:Btn_GetMapIdTipClick()
  self.view:SetMapDetailGetMapIdTipVisible(true)
end

function ReportCtrl:Btn_GetMapIdCloseClick()
  self.view:SetMapDetailGetMapIdTipVisible(false)
end

function ReportCtrl:GetSelId(list)
  return self.view:GetSelId(list)
end

function ReportCtrl:GetNormalSelId()
  return self:GetSelId(self.view.normalCheckList)
end

function ReportCtrl:GetPlayerCenterSelId()
  return self:GetSelId(self.view.playercenterCheckList)
end

function ReportCtrl:GetRoomVoiceSelId()
  return self:GetSelId(self.view.voiceCheckList)
end

function ReportCtrl:GetMapDetailSelId()
  return self:GetSelId(self.view.mapDetailTypeSelCheckList)
end

function ReportCtrl:GetMapDetailAberrantBehaviorSelId()
  return self:GetSelId(self.view.mapDetailAberrantBehaviorTypeSelCheckList)
end

function ReportCtrl:GetMapDetailContentSelId()
  return self:GetSelId(self.view.mapDetailMapContentTypeSelCheckList)
end

function ReportCtrl:NotifyVoice()
  local data = GetInst("ReportManager"):GetReportData()
  if not IsRoomOwner() then
    if GYouMeVoiceMgr and GYouMeVoiceMgr.notifyVoiceInformToHost then
      GYouMeVoiceMgr:notifyVoiceInformToHost(data.op_uin)
    end
  elseif GYouMeVoiceMgr and GYouMeVoiceMgr.notifyVoiceInformToClient then
    GYouMeVoiceMgr:notifyVoiceInformToClient(data.op_uin)
  end
end

local VoiceInformPlayerList = {}

function InformFrameClearVoiceInformPlayerList()
  VoiceInformPlayerList = {}
end

function InformFrameRecordPlayerUin(uin)
  for k, v in pairs(VoiceInformPlayerList) do
    if v and v == uin then
      return
    end
  end
  table.insert(VoiceInformPlayerList, uin)
end

function InformFrameCheckViceInformPlayer(uin)
  for k, v in pairs(VoiceInformPlayerList) do
    if v and v == uin then
      return true
    end
  end
  return false
end

function InformFrameReportVoice(uin, voiceId, node, dir)
  if not GetInst("MiniUIManager"):IsShown("Report") then
    return
  end
  if uin and voiceId and node and dir then
    print("InformFrameReportVoice:voiceid=" .. voiceId .. "--uin=" .. uin .. "--node=" .. node .. "--dir=" .. dir)
    if voiceId ~= "" then
      local data = GetInst("ReportManager"):GetReportData()
      if data and data.op_uin == uin then
        data.voiceId = voiceId
        data.node = node
        data.dir = dir
        if GetInst("MiniUIManager"):GetCtrl("Report") then
          GetInst("MiniUIManager"):GetCtrl("Report"):SendReport()
        end
        InformFrameRecordPlayerUin(uin)
      end
    else
      if GetInst("MiniUIManager"):GetCtrl("Report") then
        GetInst("MiniUIManager"):GetCtrl("Report"):Btn_closeClick()
      end
      ShowGameTips(GetS(10726))
    end
  else
    if GetInst("MiniUIManager"):GetCtrl("Report") then
      GetInst("MiniUIManager"):GetCtrl("Report"):Btn_closeClick()
    end
    ShowGameTips(GetS(10726))
  end
end

function ReportCtrl:doUploadPic(callBack, index)
  local imgPathTbl = self.view:GetMapDetailSelImgPathTbl() or {}
  if #imgPathTbl == 0 then
    return
  end
  local imagePath = imgPathTbl[index]
  if not imagePath then
    return
  end
  
  local function faildCallBack()
    ShowLoadLoopFrame(false)
    ShowGameTips(GetS(140017))
    if callBack then
      callBack(false)
    end
  end
  
  local function uploadMd5FileCallback(ret, token)
    if ret == 200 and token and string.sub(token, 1, 3) == "ok:" then
      local sub_token = string.sub(token, 4)
      sub_token = string_trim(sub_token)
      print("[" .. sub_token .. "]")
      ns_http.func.take_photo_upload(imagePath, sub_token, function(ret)
        ShowLoadLoopFrame(false)
        if ret and string.sub(ret, 1, 3) == "ok:" then
          local fileMd5 = gFunc_getBigFileMd5(imagePath)
          self.cdnPath = string.sub(ret, 4)
          self.cdnPath = string.gsub(self.cdnPath, "\n", "")
          self.cdnFileTbl[index] = self.cdnPath
          if callBack then
            callBack(true)
          end
        end
      end)
    elseif token == "progress" then
    else
      faildCallBack()
    end
  end
  
  local function uploadMd5FilePreCallback(ret)
    if ret and string.sub(ret, 1, 3) == "ok:" then
      local upload_url = string.sub(ret, 4)
      upload_url = string_trim(upload_url)
      local result = ns_http.func.upload_md5_file(imagePath, upload_url, uploadMd5FileCallback)
      if result == 0 then
        faildCallBack()
      end
    elseif ret == "progress" then
    else
      faildCallBack()
    end
  end
  
  threadpool:work(function()
    if not gFunc_isStdioFileExist(imagePath) then
      threadpool:wait(2)
    end
    if gFunc_isStdioFileExist(imagePath) then
      ShowLoadLoopFrame(true, "func:ReportCtrl:doUploadPic")
      ns_http.func.upload_md5_file_pre(uploadMd5FilePreCallback)
    end
  end)
end

function ReportCtrl:Btn_okClick()
  if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().map_detail then
    if self:GetMapDetailSelId() == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().aberrant_behavior then
      if self:GetMapDetailAberrantBehaviorSelId() == 0 then
        ShowGameTips(GetS(10554))
        return
      end
    elseif self:GetMapDetailSelId() == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content and self:GetMapDetailContentSelId() == 0 then
      ShowGameTips(GetS(10554))
      return
    end
  elseif self:GetNormalSelId() == 0 then
    ShowGameTips(GetS(10554))
    return
  end
  if not self.bRemindClick then
    local comp = self.view.root:getChild("img_mask")
    if comp then
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      end
      self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
        self.bRemindClick = false
      end, 1, -1, nil, false)
    end
  end
  if self.bRemindClick then
    ShowGameTipsWithoutFilter(GetS(1110109))
    return
  end
  self.bRemindClick = true
  if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().connect_room_voice then
    if self:GetRoomVoiceSelId() == GetInst("ReportManager"):GetRoomVoiceSubSelTypeTbl().player_voice then
      if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
        local data = GetInst("ReportManager"):GetReportData()
        GetInst("TeamVocieManage"):TeamVociceReport(data.op_uin)
      elseif not self.bNotifyVoice then
        self.bNotifyVoice = true
        self:NotifyVoice()
        return
      end
    else
      self:SendReport()
    end
  elseif GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().map_detail then
    if self:GetMapDetailSelId() == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content and self:GetMapDetailContentSelId() == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy and 0 < #self.view:GetMapDetailSelImgPathTbl() then
      ShowGameTips(GetS(140016))
      if self.bUploading then
        return
      end
      self.cdnFileTbl = {}
      local index = 0
      self.bUploading = true
      local uploadFunc
      
      function uploadFunc()
        if index == #self.view:GetMapDetailSelImgPathTbl() then
          self.bUploading = false
          self:SendReport()
        else
          index = index + 1
          self:doUploadPic(function(bSuccess)
            if not GetInst("MiniUIManager"):IsShown("Report") then
              return
            end
            if bSuccess then
              uploadFunc()
            else
              self.bUploading = false
            end
          end, index)
        end
      end
      
      uploadFunc()
      return
    end
    self:SendReport()
  else
    self:SendReport()
  end
end

function ReportCtrl:SendReport()
  threadpool:work(function()
    local sendData = {}
    if self:GetNormalSelId() > 0 then
      sendData.selId1 = GetInst("ReportManager"):getReportIdByStringId(self.view:GetSelStringId(self.view.normalCheckList))
    end
    if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().player_center then
      sendData.playCenterSubType = self:GetPlayerCenterSelId()
    end
    if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().connect_room_voice then
      sendData.roomVoiceSubType = self:GetRoomVoiceSelId()
    end
    if GetInst("ReportManager"):GetCurTidType() == GetInst("ReportManager"):GetTidTypeTbl().map_detail then
      sendData.mapDetailSubType = self:GetMapDetailSelId()
      if sendData.mapDetailSubType == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().aberrant_behavior then
        sendData.selId1 = GetInst("ReportManager"):getReportIdByStringId(self.view:GetSelStringId(self.view.mapDetailAberrantBehaviorTypeSelCheckList))
      elseif sendData.mapDetailSubType == GetInst("ReportManager"):GetMapDetailSubSelTypeTbl().map_content then
        sendData.selId1 = GetInst("ReportManager"):getReportIdByStringId(self.view:GetSelStringId(self.view.mapDetailMapContentTypeSelCheckList))
        sendData.subSelId = self:GetMapDetailContentSelId()
        if self:GetMapDetailContentSelId() == GetInst("ReportManager"):GetMapDetailMapContentSubSelTypeTbl().map_copy then
          local input = self.view.root:getChildByPath("map_detail_input_id")
          sendData.proof_wid = input:getText()
          sendData.cdnFileTbl = self.cdnFileTbl
        end
      end
    end
    sendData.msg = self.view.root:getChildByPath("input_report"):getText()
    GetInst("ReportManager"):RequestSend(sendData, function()
      if not GetInst("MiniUIManager"):IsShown("Report") then
        return
      end
      self:Btn_closeClick()
    end)
  end)
end

return ReportCtrl

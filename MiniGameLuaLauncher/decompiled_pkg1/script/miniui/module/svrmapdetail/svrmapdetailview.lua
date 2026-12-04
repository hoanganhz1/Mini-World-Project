local SvrMapDetailView = Class("SvrMapDetailView", ClassList.UIBaseView)

local function DownloadIconPng(url, id, callfunc)
  local tmpPath = g_download_root .. "mapImage_" .. id .. trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "mapImage_" .. id .. trimUrlFile(url) .. "_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    ns_http.func.downloadPng(url, tmpPath, nil, nil, function()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      callfunc(szFilepath)
    end)
  else
    callfunc(szFilepath)
  end
end

function SvrMapDetailView:Create(param)
  return ClassList.SvrMapDetailView.new(param)
end

function SvrMapDetailView:Init(param)
  self.super:Init(param)
end

function SvrMapDetailView:InitView()
  self.widgets = self.widgets or {}
  self.widgets.loader_map:setURL("ui/snap_empty.png")
  self.widgets.lbl_limit_friendOnly:setText(GetS(55333))
  self.widgets.lbl_limit_whiteList:setText(GetS(55332))
  self.widgets.lbl_openTemplateDesc0:setText(GetS(55451))
  self.widgets.lbl_openTemplateDesc1:setText("")
  self.widgets.lbl_limit_friendOnly:setVisible(false)
  self.widgets.lbl_limit_whiteList:setVisible(false)
  self.widgets.btn_openTemplate:setVisible(false)
end

function SvrMapDetailView:GetMapNameRealWidth()
  local desc0OriginWidth = 94
  local desc0RealWidth = self.widgets.lbl_openTemplateDesc0:getWidth()
  local desc1ReadWidth = self.widgets.lbl_openTemplateDesc1:getWidth()
  if desc0OriginWidth < desc0RealWidth then
    desc1ReadWidth = desc1ReadWidth - (desc0RealWidth - desc0OriginWidth)
  end
  return desc1ReadWidth
end

function SvrMapDetailView:Refresh()
  local svrData = g_SvrMapHelper:GetCurSvrMapDetail()
  if not svrData then
    return
  end
  DownloadIconPng(svrData.thumbnail, svrData.svrID, function(szFilepath)
    if not MiniUI_SvrMapDetail.IsShown() then
      return
    end
    self.widgets.loader_map:setURL(szFilepath)
  end)
  self:setHeadIcon(self.widgets.loader_head, self.widgets.loader_headframe, svrData.ownerUin)
  self.widgets.lbl_playerNum:setText(string.format("%d/%d", svrData.playerCount, svrData.playerMax))
  local maxCharLen = 40
  local strMapName = maxCharLen >= Utf8StringLen(svrData.mapName) and svrData.mapName or Utf8StringSub(svrData.mapName, maxCharLen) .. "..."
  local strSvrName = maxCharLen >= Utf8StringLen(svrData.roomName) and svrData.roomName or Utf8StringSub(svrData.roomName, maxCharLen) .. "..."
  local strHostName = maxCharLen >= Utf8StringLen(svrData.RoomOwnerName) and svrData.RoomOwnerName or Utf8StringSub(svrData.RoomOwnerName, maxCharLen) .. "..."
  local strRoomDesc = Utf8StringLen(svrData.roomDesc) <= 300 and svrData.roomDesc or Utf8StringSub(svrData.roomDesc, 300) .. "..."
  self.widgets.lbl_svrName:setText(strSvrName)
  self.widgets.lbl_hostName:setText(strHostName)
  self.widgets.lbl_svrDesc:setText(strRoomDesc)
  self.widgets.lbl_openTemplateDesc1:setText(strMapName)
  self.widgets.lbl_openTemplateDesc1:setWidth(self:GetMapNameRealWidth())
  if svrData.auth then
    self.widgets.lbl_limit_friendOnly:setVisible(svrData.bAllowFriend)
    self.widgets.lbl_limit_whiteList:setVisible(svrData.bAllowWhiteList)
  end
  self.widgets.btn_openTemplate:setVisible(true)
  if not MiniUI_SvrMapComment.IsShown() then
    MiniUI_SvrMapComment.ShowUI(self.widgets.comp_comment, {
      page = 1,
      aligment = 1,
      ArchiveWorldDesc = g_SvrMapHelper:GetSvrWorldDesc()
    })
    GetInst("SvrCommentSystemInterface"):SetCurInput(self.widgets.comp_input)
    GetInst("SvrCommentSystemInterface"):initCommentInput(self.widgets.comp_input, function(text, mode, need, callbacl)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("SvrMapComment")
      if not ctrl then
        return
      end
      ctrl:AddComment(text, mode, callbacl, need)
    end)
    self.widgets.comp_input:setVisible(true)
  end
  standReportEvent(6605, "JOIN_SERVER_DETAIL", "-", "view", {
    cid = svrData.svrID
  })
end

function SvrMapDetailView:RegisterUIEvent(comp, event, callfunc)
  if not comp then
    return
  end
  local keydata = comp:getCustomData()
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(comp, keydata.eventKey)
  end
  comp:setCustomData({
    eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(comp, UIEventType_Click, function(obj, context)
      if callfunc then
        callfunc()
      end
    end)
  })
end

function SvrMapDetailView:setHeadIcon(head, headframe, uin)
  if not head then
    return
  end
  if uin == AccountManager:getUin() then
    HeadCtrl:SetPlayerHeadIcoByUin(head, uin)
    local frameID = t_exhibition and t_exhibition.playerinfo and t_exhibition.playerinfo.head_frame_id or 1
    headframe:setURL(PEC_GetHeadFrameName(frameID))
  else
    t_exhibition:GetPlayerProfileByUin(uin, function(ret)
      if not (ret and ret.ret) or ret.ret == 1 or not ret.profile then
        return
      end
      if not MiniUI_SvrMapDetail.IsShown() then
        return
      end
      HeadCtrl:SetPlayerHeadIcoByUin(head, uin, ret.profile.RoleInfo.Model or 2, ret.profile.RoleInfo.SkinID or 0)
      headframe:setURL(PEC_GetHeadFrameName(ret.profile.head_frame_id))
    end, nil)
  end
end

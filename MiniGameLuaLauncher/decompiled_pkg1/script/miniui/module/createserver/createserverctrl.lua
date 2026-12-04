local CreateServerCtrl = Class("CreateServerCtrl", ClassList.UIBaseCtrl)

function CreateServerCtrl:Create(param)
  return ClassList.CreateServerCtrl.new(param)
end

function CreateServerCtrl:Init(param)
  self.super:Init(param)
  self.define.controllers = {
    showmap = "showmaplist",
    showtips = "tips",
    peopelNum = "peopleNumCon",
    openPW = "openPassword",
    createroom_success = "issuccess"
  }
  self.define.serveramelenInByte = 45
  self.define.serverdesclenInByte = 300
  self.define.issuccessframe = false
end

function CreateServerCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServerCtrl:Refresh()
  self.super:Refresh()
  self.archiveList = self.view.widgets.maplistArchiveList
  self.model:SetArchiveListData()
  local archiveCount = self.model:GetArchiveCount()
  self.view:ShowArchiveList(archiveCount)
  self:DefaultMaplistArchiveListClickItem()
end

function CreateServerCtrl:Reset()
  self.super:Reset()
  self.define.issuccessframe = false
end

function CreateServerCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("CreateServerAutoGen", true)
  standReportEvent("6607", "CREATE_SERVER_ROOM", "Close", "click")
end

function CreateServerCtrl:TipsBtn_enterClick()
  GetInst("CreateServer_Server"):ReqServerRoomList(function(ret)
    if ret and ret.ret == 0 and ret.data and next(ret.data) then
      GetInst("CreateServerManager"):SetServerData(ret.data[1])
      local serverid = GetInst("CreateServerManager"):GetServerID()
      local wid = GetInst("CreateServerManager"):GetWorldID()
      standReportEvent("6607", "SERVER_CREATE_SUCCESS", "JoinRoom", "click", {cid = wid, standby1 = serverid})
      GetInst("CreateServerManager"):ReqEnterRoom()
    end
  end)
end

function CreateServerCtrl:TipsBtn_againcreateClick()
  self.view:ShowCreatServerFrame(false)
  standReportEvent("6607", "SERVER_CREATE_FAILED", "Recreate", "click")
end

function CreateServerCtrl:TipsBtn_closeClick()
  if self.define.issuccessframe then
    GetInst("MiniUIManager"):CloseUI("CreateServerAutoGen", true)
  else
    self.view:ShowCreatServerFrame(false)
  end
end

function CreateServerCtrl:DefaultMaplistArchiveListClickItem()
  local archiveCount = self.model:GetArchiveCount()
  if 0 < archiveCount then
    self.archiveList:setSelectedIndex(0)
    self:MaplistArchiveListClickItem()
    self.view:SetDefaultPlayerNum()
  end
end

function CreateServerCtrl:MaplistArchiveListClickItem()
  local selected = self.archiveList:getSelectedIndex()
  local archivewData = self.model:GetArchiveListData()
  local data = archivewData[selected + 1]
  if data then
    self.model:SetCurSelectedArchive(data)
    self.view:ShowArchiveInfo(data)
  end
end

function CreateServerCtrl:MaplistArchiveListItemRenderer(comp, idx, obj)
  local archiveCount = self.model:GetArchiveCount()
  if 0 < archiveCount then
    idx = idx + 1
    obj = tolua.cast(obj, "miniui.GComponent")
    local archivewData = self.model:GetArchiveListData()
    self.view:RefreshArchive(obj, archivewData[idx], idx)
  end
end

function CreateServerCtrl:BaseinfoPasswordcheckClick(obj, context)
  if not obj:isSelected() then
    self.view:CleartPassword()
  end
end

function CreateServerCtrl:BaseinfoBtn_showpasswordClick(obj, context)
  self.view:ShoworHidePassword(not obj:isSelected())
end

function CreateServerCtrl:Input_ServerName_TextChange(obj, context)
  local text = self.view.widgets.servername:getText()
  if #text > self.define.serveramelenInByte then
    local len = GetInst("CreateServerManager"):SubStringLength(text, self.define.serveramelenInByte)
    self.view.widgets.servername:setText(Utf8StringSub(text, len))
  end
end

function CreateServerCtrl:Input_ServerDesc_TextChange(obj, context)
  local text = self.view.widgets.serverdesc:getText()
  if #text > self.define.serverdesclenInByte then
    local len = GetInst("CreateServerManager"):SubStringLength(text, self.define.serverdesclenInByte)
    self.view.widgets.serverdesc:setText(Utf8StringSub(text, len))
  end
end

function CreateServerCtrl:Btn_createClick()
  local archiveCount = self.model:GetArchiveCount()
  if archiveCount == 0 then
    ShowGameTipsWithoutFilter(GetS(55444), 3)
    return
  end
  local servername = self.view:GetServerName()
  local serverdesc = self.view:GetServerDesc()
  local peopelnum = self.view:GetPeopleNum()
  local password = self.view:GetPassword()
  local auth_friend = self.view:GetFriendAuthority()
  local auth_white_list = self.view:GetWhiteListAuthority()
  local worldInfo = self.model:GetCurSelectedArchive()
  local cid = worldInfo.worldid or 0
  standReportEvent("6607", "CREATE_SERVER_ROOM", "CreateServer", "click", {cid = cid})
  if DefMgr:checkFilterString(servername) or DefMgr:checkFilterString(serverdesc) or FilterMgr.GetFilterScore(servername) or FilterMgr.GetFilterScore(serverdesc) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    return
  end
  MiniLog("merci info ", servername, serverdesc, peopelnum, password, auth_friend, auth_white_list)
  MiniLog("merci worldid ", worldInfo.worldid)
  MiniLog("merci worlworldnamedid ", worldInfo.worldname)
  MiniLog("merci _label ", worldInfo.gameLabel)
  MiniLog("merci worldtype ", worldInfo.worldtype)
  MiniLog("merci fromowid ", worldInfo.fromowid)
  local _worldid, _worldname, _label, _fromowid, _worldtype
  if worldInfo then
    _worldid = worldInfo.worldid
    _worldname = worldInfo.worldname
    _label = worldInfo.gameLabel
    if _label == 0 then
      _label = GetLabel2Owtype(worldInfo.worldtype)
    end
    _worldtype = worldInfo.worldtype
    _fromowid = worldInfo.fromowid
    if worldInfo.fromowid == 0 then
      _fromowid = worldInfo.worldid
    end
  end
  local param = {
    room_name = ns_http.func.url_encode(servername),
    room_memo = ns_http.func.url_encode(serverdesc),
    password = password,
    room_type = 1,
    auth_friend = auth_friend,
    auth_white_list = auth_white_list,
    room_player = peopelnum,
    worldid = _worldid,
    worldname = _worldname,
    label = _label,
    worldtype = _worldtype,
    maintain = 0,
    fromowid = _fromowid
  }
  ShowLoadLoopFrame2(true, "ReqCreateRoom")
  GetInst("CreateServer_Server"):ReqCreateRoom(param, function(ret)
    ShowLoadLoopFrame2(false)
    self.view:ShowCreatServerFrame(true)
    if ret and ret.ret == 0 then
      local _standby1 = AccountManager:getUin() .. "1000001"
      local _standby4 = 1
      if password == "" then
        _standby4 = 0
      end
      local _standby5 = 0
      if auth_friend == 1 and auth_white_list == 0 then
        _standby5 = 1
      elseif auth_friend == 0 and auth_white_list == 1 then
        _standby5 = 2
      elseif auth_friend == 1 and auth_white_list == 1 then
        _standby5 = 3
      end
      standReportEvent("6607", "CREATE_SERVER_ROOM", "CreateServer", "success", {
        standby1 = _standby1,
        standby2 = servername,
        standby3 = serverdesc,
        standby4 = _standby4,
        standby5 = _standby5
      })
      standReportEvent("6607", "SERVER_CREATE_SUCCESS", "-", "view")
      standReportEvent("6607", "SERVER_CREATE_SUCCESS", "JoinRoom", "view")
      self.define.issuccessframe = true
      self.view:ShowCreatServerFrameContent(true)
    else
      self.define.issuccessframe = false
      self.view:ShowCreatServerFrameContent(false)
      standReportEvent("6607", "SERVER_CREATE_FAILED", "-", "view")
    end
  end)
end

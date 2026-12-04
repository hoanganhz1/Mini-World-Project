local CreateServer_BaseSettingCtrl = Class("CreateServer_BaseSettingCtrl", ClassList.UIBaseCtrl)

function CreateServer_BaseSettingCtrl:Create(param)
  return ClassList.CreateServer_BaseSettingCtrl.new(param)
end

function CreateServer_BaseSettingCtrl:Init(param)
  self.super:Init(param)
  self.define.roomInfoType = {
    Name = "room_name",
    Desc = "room_memo",
    Password = "password",
    FriendPermit = "auth_friend",
    WhitelistPermit = "auth_white_list"
  }
  self.define.serveramelenInByte = 45
  self.define.serverdesclenInByte = 300
  self.define.auth_contorl = "button"
  self.define.pw_contorl = "openpw"
  self.define.auth_friend = 0
  self.define.auth_white_list = 0
end

function CreateServer_BaseSettingCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_BaseSettingCtrl:Refresh()
  self.super:Refresh()
  self.model:SetServerData()
  local serverData = self.model:GetServerData()
  self.view:ShowBaseInfo(serverData)
  standReportEvent("6606", "CREATE_SERVER_BASIS", "-", "view")
end

function CreateServer_BaseSettingCtrl:Reset()
  self.super:Reset()
  self.define.auth_friend = 0
  self.define.auth_white_list = 0
end

function CreateServer_BaseSettingCtrl:Btn_showpwClick(obj, context)
  self.view:ShoworHidePassword(not obj:isSelected())
end

function CreateServer_BaseSettingCtrl:CheckClick(obj, context)
  if not obj:isSelected() then
    self.view:CleartPassword()
  else
    local pw = self.model:GetServerPW()
    if pw ~= "" then
      self.view.widgets.input_password:setText(pw)
    end
  end
  local text = self.view:GetPassword()
  self.model:SetChangedVal(self.define.roomInfoType.Password, text)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:Input_Password_LostFocus(obj, context)
  local text = self.view:GetPassword()
  self.model:SetChangedVal(self.define.roomInfoType.Password, text)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:Input_ServerName_TextChange(obj, context)
  local text = self.view.widgets.servername:getText()
  if #text > self.define.serveramelenInByte then
    local len = GetInst("CreateServerManager"):SubStringLength(text, self.define.serveramelenInByte)
    self.view.widgets.servername:setText(Utf8StringSub(text, len))
  end
end

function CreateServer_BaseSettingCtrl:Input_ServerName_LostFocus(obj, context)
  local text = self.view.widgets.servername:getText()
  self.model:SetChangedVal(self.define.roomInfoType.Name, text)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:Input_ServerDesc_TextChange(obj, context)
  local text = self.view.widgets.serverdesc:getText()
  if #text > self.define.serverdesclenInByte then
    local len = GetInst("CreateServerManager"):SubStringLength(text, self.define.serverdesclenInByte)
    self.view.widgets.serverdesc:setText(Utf8StringSub(text, len))
  end
end

function CreateServer_BaseSettingCtrl:Input_ServerDesc_LostFocus(obj, context)
  local text = self.view.widgets.serverdesc:getText()
  self.model:SetChangedVal(self.define.roomInfoType.Desc, text)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:FriendcheckClick(obj, context)
  if obj:isSelected() then
    if self.model:GetAuth_friend() == 0 then
      self.view:SetFriendAuthority(1)
      self.define.auth_friend = 1
    else
      self.view:SetFriendAuthority(0)
      self.define.auth_friend = 0
    end
  elseif self.model:GetAuth_friend() == 0 then
    self.view:SetFriendAuthority(0)
    self.define.auth_friend = 0
  else
    self.view:SetFriendAuthority(1)
    self.define.auth_friend = 1
  end
  self.model:SetChangedVal(self.define.roomInfoType.FriendPermit, self.define.auth_friend)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:WhitelistcheckClick(obj, context)
  if obj:isSelected() then
    if self.model:GetAuth_WhiteList() == 0 then
      self.view:SetWhiteListAuthority(1)
      self.define.auth_white_list = 1
    else
      self.view:SetWhiteListAuthority(0)
      self.define.auth_white_list = 0
    end
  elseif self.model:GetAuth_WhiteList() == 0 then
    self.view:SetWhiteListAuthority(0)
    self.define.auth_white_list = 0
  else
    self.view:SetWhiteListAuthority(1)
    self.define.auth_white_list = 1
  end
  self.model:SetChangedVal(self.define.roomInfoType.WhitelistPermit, self.define.auth_white_list)
  local ischange = self:IsChanged()
  self.view:SetBtnSaveStatus(ischange)
end

function CreateServer_BaseSettingCtrl:Btn_saveClick(obj, context)
  local serverid = GetInst("CreateServerManager"):GetServerID()
  standReportEvent("6606", "CREATE_SERVER_BASIS", "SaveSetting", "click", {standby1 = serverid})
  local servername = self.view:GetServerName()
  local serverdesc = self.view:GetServerDesc()
  local password = self.view:GetPassword()
  local auth_friend = self.view:GetFriendAuthority()
  local auth_white_list = self.view:GetWhiteListAuthority()
  if DefMgr:checkFilterString(servername) or DefMgr:checkFilterString(serverdesc) or FilterMgr.GetFilterScore(servername) or FilterMgr.GetFilterScore(serverdesc) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    return
  end
  MiniLog("merci base ", servername, serverdesc, password, auth_friend, auth_white_list)
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  local param = self.model:GetChangedRoomInfo()
  local newparam = deep_copy_table(param)
  for key, value in pairs(newparam) do
    if key == self.define.roomInfoType.Name then
      newparam[key] = ns_http.func.url_encode(value)
    elseif key == self.define.roomInfoType.Desc then
      newparam[key] = ns_http.func.url_encode(value)
    end
  end
  ShowLoadLoopFrame2(true, "ReqSettingRoom")
  GetInst("CreateServer_Server"):ReqSettingRoom(roomId, newparam, function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret.ret == 0 then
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
      standReportEvent("6606", "CREATE_SERVER_BASIS", "SaveSetting", "success", {
        standby1 = serverid,
        standby2 = servername,
        standby3 = serverdesc,
        standby4 = _standby4,
        standby5 = _standby5
      })
      for k, v in pairs(param) do
        if k == self.define.roomInfoType.Name then
          GetInst("CreateServerManager"):SetServerName(v)
        elseif k == self.define.roomInfoType.Desc then
          GetInst("CreateServerManager"):SetServerDesc(v)
        elseif k == self.define.roomInfoType.Password then
          GetInst("CreateServerManager"):SetPassword(v)
        elseif k == self.define.roomInfoType.FriendPermit then
          GetInst("CreateServerManager"):SetAuthFriend(v)
        elseif k == self.define.roomInfoType.WhitelistPermit then
          GetInst("CreateServerManager"):SetAuthWhiteList(v)
        end
      end
      ShowGameTips(GetS(3940), 3)
      self.model:SetServerData()
      self.view:SetBtnSaveStatus(false)
    else
      ShowGameTips(GetS(3941), 3)
    end
  end)
end

function CreateServer_BaseSettingCtrl:IsChanged()
  local servername = self.view:GetServerName()
  local serverdesc = self.view:GetServerDesc()
  local password = self.view:GetPassword()
  local auth_friend = self.define.auth_friend
  local auth_white_list = self.define.auth_white_list
  if servername ~= self.model:GetServerName() then
    return true
  end
  if serverdesc ~= self.model:GetServerDesc() then
    return true
  end
  if password ~= self.model:GetServerPW() then
    return true
  end
  if auth_friend ~= self.model:GetAuth_friend() then
    return true
  end
  if auth_white_list ~= self.model:GetAuth_WhiteList() then
    return true
  end
  return false
end

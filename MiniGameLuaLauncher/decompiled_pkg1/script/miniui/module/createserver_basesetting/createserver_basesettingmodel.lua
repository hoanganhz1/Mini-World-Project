local CreateServer_BaseSettingModel = Class("CreateServer_BaseSettingModel", ClassList.UIBaseModel)

function CreateServer_BaseSettingModel:Create(param)
  return ClassList.CreateServer_BaseSettingModel.new(param)
end

function CreateServer_BaseSettingModel:Init(param)
  self.super:Init(param)
  self.data.curServerData = {
    servername = "",
    serverdesc = "",
    pw = "",
    auth_friend = 0,
    auth_white_list = 0
  }
  self.data.changed_roominfo = {}
end

function CreateServer_BaseSettingModel:SetServerData()
  local data = GetInst("CreateServerManager"):GetServerData()
  if data == nil then
    return
  end
  self.data.curServerData.servername = data.room_name or ""
  self.data.curServerData.serverdesc = data.room_memo or ""
  self.data.curServerData.pw = data.password or ""
  self.data.curServerData.auth_friend = data.auth and data.auth.af or 0
  self.data.curServerData.auth_white_list = data.auth and data.auth.awl or 0
end

function CreateServer_BaseSettingModel:GetServerData()
  return self.data.curServerData
end

function CreateServer_BaseSettingModel:GetServerName()
  return self.data.curServerData.servername
end

function CreateServer_BaseSettingModel:GetServerDesc()
  return self.data.curServerData.serverdesc
end

function CreateServer_BaseSettingModel:GetServerPW()
  return self.data.curServerData.pw
end

function CreateServer_BaseSettingModel:GetAuth_friend()
  return self.data.curServerData.auth_friend
end

function CreateServer_BaseSettingModel:GetAuth_WhiteList()
  return self.data.curServerData.auth_white_list
end

function CreateServer_BaseSettingModel:SetChangedVal(_type, val)
  if _type == self.define.roomInfoType.Name then
    if self:GetServerName() == val then
      self.data.changed_roominfo[_type] = nil
    else
      self.data.changed_roominfo[_type] = val
    end
  elseif _type == self.define.roomInfoType.Desc then
    if self:GetServerDesc() == val then
      self.data.changed_roominfo[_type] = nil
    else
      self.data.changed_roominfo[_type] = val
    end
  elseif _type == self.define.roomInfoType.Password then
    if self:GetServerPW() == val then
      self.data.changed_roominfo[_type] = nil
    else
      self.data.changed_roominfo[_type] = val
    end
  elseif _type == self.define.roomInfoType.FriendPermit then
    if self:GetAuth_friend() == val then
      self.data.changed_roominfo[_type] = nil
    else
      self.data.changed_roominfo[_type] = val
    end
  elseif _type == self.define.roomInfoType.WhitelistPermit then
    if self:GetAuth_WhiteList() == val then
      self.data.changed_roominfo[_type] = nil
    else
      self.data.changed_roominfo[_type] = val
    end
  end
end

function CreateServer_BaseSettingModel:GetChangedRoomInfo()
  return self.data.changed_roominfo
end

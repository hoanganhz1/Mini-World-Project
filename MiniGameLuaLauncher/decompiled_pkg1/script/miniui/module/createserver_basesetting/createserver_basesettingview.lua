local CreateServer_BaseSettingView = Class("CreateServer_BaseSettingView", ClassList.UIBaseView)

function CreateServer_BaseSettingView:Create(param)
  return ClassList.CreateServer_BaseSettingView.new(param)
end

function CreateServer_BaseSettingView:Init(param)
  self.super:Init(param)
end

function CreateServer_BaseSettingView:InitView()
  self.widgets.servername = self.root:getChild("inputname")
  self.widgets.serverdesc = self.root:getChild("inputdesc")
  self.widgets.input_password:setKeyboardType(9216)
  self.widgets.input_password:setPassword(true)
  self.widgets.input_password:setText("")
  self.pw_contorl = self.root:getController(self.define.pw_contorl)
  self.authfriend_contorl = self.widgets.friendcheck:getController(self.define.auth_contorl)
  self.authwhitelist_contorl = self.widgets.whitelistcheck:getController(self.define.auth_contorl)
end

function CreateServer_BaseSettingView:ShowBaseInfo(serverData)
  if serverData then
    self.widgets.servername:setText(serverData.servername)
    self.widgets.serverdesc:setText(serverData.serverdesc)
    self.widgets.input_password:setText(serverData.pw)
    if serverData.pw ~= "" then
      self.pw_contorl:setSelectedIndex(1)
    else
      self.pw_contorl:setSelectedIndex(0)
    end
    self:SetFriendAuthority(serverData.auth_friend)
    self:SetWhiteListAuthority(serverData.auth_white_list)
    self.define.auth_friend = serverData.auth_friend
    self.define.auth_white_list = serverData.auth_white_list
    self.widgets.btn_save:setGrayed(true)
    self.widgets.btn_save:setTouchable(false)
  end
end

function CreateServer_BaseSettingView:GetServerName()
  return self.widgets.servername:getText() or ""
end

function CreateServer_BaseSettingView:GetServerDesc()
  return self.widgets.serverdesc:getText() or ""
end

function CreateServer_BaseSettingView:GetPassword()
  return self.widgets.input_password:getText()
end

function CreateServer_BaseSettingView:CleartPassword()
  self.widgets.input_password:setText("")
end

function CreateServer_BaseSettingView:ShoworHidePassword(isshow)
  self.widgets.input_password:setPassword(isshow)
end

function CreateServer_BaseSettingView:SetBtnSaveStatus(ischanged)
  if ischanged then
    self.widgets.btn_save:setGrayed(false)
    self.widgets.btn_save:setTouchable(true)
  else
    self.widgets.btn_save:setGrayed(true)
    self.widgets.btn_save:setTouchable(false)
  end
end

function CreateServer_BaseSettingView:SetFriendAuthority(val)
  self.authfriend_contorl:setSelectedIndex(val)
end

function CreateServer_BaseSettingView:SetWhiteListAuthority(val)
  self.authwhitelist_contorl:setSelectedIndex(val)
end

function CreateServer_BaseSettingView:GetFriendAuthority()
  return self.widgets.friendcheck:isSelected() and 1 or 0
end

function CreateServer_BaseSettingView:GetWhiteListAuthority()
  return self.widgets.whitelistcheck:isSelected() and 1 or 0
end

function CreateServer_BaseSettingView:SetPwContorl(val)
  self.pw_contorl:setSelectedIndex(val)
end

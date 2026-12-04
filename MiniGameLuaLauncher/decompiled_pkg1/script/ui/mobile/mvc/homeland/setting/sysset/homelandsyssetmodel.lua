local HomeLandSysSetModel = Class("HomeLandSysSetModel", ClassList.UIBaseModel)
local Cfg = _G.HomeLandSysSetConfig

function HomeLandSysSetModel:Create(param)
  return ClassList.HomeLandSysSetModel.new(param)
end

function HomeLandSysSetModel:Init(param)
  self.data.curNavId = Cfg.NavId.Permission
  self.data.needRefreshView = false
  self.data.onlinePermission = {
    curOnlinePermission = Cfg.OnlinePermission.AllCanEnter
  }
  self.data.pwd = ""
  self.data.isHidePwd = false
  self.data.lastSaveData = {}
  local online_access = param and param.online_access
  if online_access then
    self:setServerOnlineAccess(online_access)
  end
end

function HomeLandSysSetModel:getNeedSendPreSaveData()
  local ret = {}
  ret.op_uin = AccountManager and AccountManager:getUin() or 0
  ret.online_access = self.data.onlinePermission.curOnlinePermission
  if ret.online_access == Cfg.OnlinePermission.Custom then
    ret.online_access = self.data.pwd
  end
  return ret
end

function HomeLandSysSetModel:getLastSaveData()
  if not self.data.lastSaveData.op_uin then
    self:setLastSaveData()
  end
  return self.data.lastSaveData
end

function HomeLandSysSetModel:setLastSaveData()
  local needSave = self:getNeedSendPreSaveData()
  local ret = {}
  ret.op_uin = AccountManager and AccountManager:getUin() or 0
  ret.online_access = self.data.onlinePermission.curOnlinePermission
  if ret.online_access == Cfg.OnlinePermission.Custom then
    ret.online_access = self.data.pwd
  end
  self.data.lastSaveData = ret
end

function HomeLandSysSetModel:isHidePwd()
  return self.data.isHidePwd
end

function HomeLandSysSetModel:setHidePwd(isHide)
  self.data.isHidePwd = isHide
end

function HomeLandSysSetModel:curPwd()
  return self.data.isHidePwd and string.gsub(self.data.pwd, ".", "*") or self.data.pwd
end

function HomeLandSysSetModel:setCurPwd(pwd)
  self.data.pwd = pwd
end

function HomeLandSysSetModel:curNavId()
  return self.data.curNavId
end

function HomeLandSysSetModel:setCurNavId(id)
  self.data.curNavId = id
end

function HomeLandSysSetModel:curOnlinePermission()
  return self.data.onlinePermission.curOnlinePermission
end

function HomeLandSysSetModel:setCurOnlinePermission(curOnlinePermission)
  if curOnlinePermission then
    self.data.onlinePermission.curOnlinePermission = curOnlinePermission
  end
end

function HomeLandSysSetModel:isNeedRefreshView()
  return self.data.needRefreshView
end

function HomeLandSysSetModel:setNeedRefreshView(need)
  self.data.needRefreshView = need
end

function HomeLandSysSetModel:setServerOnlineAccess(onlienAccess)
  local num = tonumber(onlienAccess)
  if type(onlienAccess) == "string" and string.len(onlienAccess) == Cfg.EditPwdMaxChar then
    self:setCurOnlinePermission(Cfg.OnlinePermission.Custom)
    self:setCurPwd(onlienAccess)
  elseif num == Cfg.OnlinePermission.AllCanEnter or num == Cfg.OnlinePermission.FriendCanEnter then
    self:setCurOnlinePermission(num)
  else
    self:my_print("param is error:", tostring(onlienAccess))
  end
end

function HomeLandSysSetModel:DoReset()
end

function HomeLandSysSetModel:DoUpdate()
end

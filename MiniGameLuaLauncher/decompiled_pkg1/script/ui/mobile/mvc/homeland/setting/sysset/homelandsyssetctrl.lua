local HomeLandSysSetCtrl = Class("HomeLandSysSetCtrl", ClassList.UIBaseCtrl)
local mnw = _G.mnw_my_global
local Cfg = _G.HomeLandSysSetConfig

function HomeLandSysSetCtrl:Create(param)
  local ctrl = mnw.interface:inherit({
    ClassList.HomeLandSysSetCtrl.new(param)
  })
  return ctrl
end

function HomeLandSysSetCtrl:Init(param)
end

function HomeLandSysSetCtrl:isExit()
  return not self.view or not self.view.root or not self.view.root:IsShown()
end

function HomeLandSysSetCtrl:Start()
  self.view:Start()
  self:ChangeTab(Cfg.NavId.Permission)
  self:my_print("HomeLandSysSetCtrl:Start", self.model:curOnlinePermission())
end

function HomeLandSysSetCtrl:Refresh(ignoreIncomingParam)
  if self:isExit() then
    return
  end
  local incomingParam = self.model:GetIncomingParam()
  if type(incomingParam) == "table" and not ignoreIncomingParam then
    local online_access = incomingParam.online_access
    if online_access then
      self.model:setServerOnlineAccess(online_access)
    end
  end
  local curNavId = self.model:curNavId()
  local curPermission = tonumber(self.model:curOnlinePermission())
  local data = {}
  data.curOnlinePermission = curPermission
  data.isHidePwd = self.model:isHidePwd()
  data.isHidePwdPanel = curPermission ~= Cfg.OnlinePermission.Custom
  data.pwdStr = self.model:curPwd()
  self.view:RefreshRightPanel(curNavId, data)
  self:my_print("HomeLandSysSetCtrl:Refresh:", curPermission, data)
end

function HomeLandSysSetCtrl:Reset()
  self.model:DoReset()
  self.view:DoReset()
end

function HomeLandSysSetCtrl:HandleEvent()
  self:my_print("HomeLandSysSetCtrl:HandleEvent ", tostring(arg1))
  if self:isExit() then
    return
  end
end

function HomeLandSysSetCtrl:CloseBtnClicked()
  self:my_print("HomeLandSysSetCtrl:CloseBtnClicked")
  GetInst("UIManager"):Close(self.define.uiName)
end

function HomeLandSysSetCtrl:NavBarClicked()
  self:my_print("HomeLandSysSetCtrl:NavBarClicked..")
  local clickId = this:GetClientID()
  if self.model:curNavId() ~= clickId then
    self.model:setCurNavId(clickId)
    self:ChangeTab(clickId)
  end
end

function HomeLandSysSetCtrl:PermissionSaveBtnClicked()
  self:my_print("HomeLandSysSetCtrl:PermissionSaveBtnClicked..")
  self.model:setLastSaveData()
  local sendData = self.model:getNeedSendPreSaveData()
  if self.model:curOnlinePermission() == Cfg.OnlinePermission.Custom and string.len(sendData.online_access) ~= Cfg.EditPwdMaxChar then
    ShowGameTipsWithoutFilter(GetS(1128), 3)
    return
  end
  GetInst("HomeLandService"):ReqSetHomeLandManorOperation(sendData)
end

function HomeLandSysSetCtrl:PermissionBtnClicked()
  self:my_print("HomeLandSysSetCtrl:PermissionBtnClicked..")
  local permissionId = this:GetClientID()
  self.model:setCurOnlinePermission(permissionId)
  self:Refresh(true)
end

function HomeLandSysSetCtrl:PwdEyeBtnClicked()
  self.model:setHidePwd(not self.model:isHidePwd())
  self.view:RefreshPermissionPwdView(self.model:isHidePwd(), self.model:curPwd())
end

function HomeLandSysSetCtrl:PermissionEditOnFocusLost()
  self:my_print("HomeLandSysSetCtrl:PermissionEditOnFocusLost..")
  self.model:setCurPwd(self.view:getCurEditText())
  self.view:RefreshPermissionPwdView(self.model:isHidePwd(), self.model:curPwd())
end

function HomeLandSysSetCtrl:PermissionEditOnEnterPressed()
  self:my_print("HomeLandSysSetCtrl:PermissionEditOnEnterPressed..")
  self.model:setCurPwd(self.view:getCurEditText())
  self.view:RefreshPermissionPwdView(self.model:isHidePwd(), self.model:curPwd())
end

function HomeLandSysSetCtrl:ChangeTab(id)
  self:my_print("HomeLandSysSetCtrl:ChangeTab:", id)
  self.view:ChangeTab(id)
  self:Refresh(true)
end

function HomeLandSysSetCtrl:Update()
  if self:isExit() then
    return
  end
end

function HomeLandSysSetCtrl:NavItemClicked()
  self:my_print("HomeLandSysSetCtrl:NavItemClicked")
  local clickId = this:GetClientID()
  if self.model:curNavId() ~= clickId then
    self.model:setCurNavId(clickId)
    self:ChangeTab(clickId)
  end
end

function HomeLandSysSetCtrl:ResqSetHomeLandManorOperation(ret, userdata)
  self:my_print("HomeLandSysSetCtrl:ResqSetHomeLandManorOperation", ret and ret.data)
  if ret and ret.data == "ok" then
    local lastSaveData = self.model:getLastSaveData()
    GetInst("HomeLandDataManager"):SetMasterOnLineAccess(lastSaveData.online_access)
    ShowGameTipsWithoutFilter(GetS(3940), 3)
    self:my_print("HomeLandSysSetCtrl:ResqSetHomeLandManorOperation", lastSaveData)
    ShowHomeLandLoading()
    threadpool:delay(1, function()
      GetInst("UIManager"):Close(self.define.uiName)
      EnterHomeLandInfo.step = HomeLandInterativeStep.RELOAD_OWN_HOME_LAND
      ExitHomeLandAndTurnToNextOperate()
    end)
  end
end

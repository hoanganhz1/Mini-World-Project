local CreateServer_ManagementCtrl = Class("CreateServer_ManagementCtrl", ClassList.UIBaseCtrl)

function CreateServer_ManagementCtrl:Create(param)
  return ClassList.CreateServer_ManagementCtrl.new(param)
end

function CreateServer_ManagementCtrl:Init(param)
  self.super:Init(param)
  self.define.tab_contr = "tab"
  self.define.tabIndex = {
    Info = 1,
    base = 2,
    player = 3,
    backup = 4,
    status = 5
  }
  self.define.curtabIndex = 0
end

function CreateServer_ManagementCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_ManagementCtrl:Refresh()
  self.super:Refresh()
  self.view:ShowSubFrame(self.define.tabIndex.Info)
  local serverid = GetInst("CreateServerManager"):GetServerID()
  local wid = GetInst("CreateServerManager"):GetWorldID()
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "-", "view", {cid = wid, standby1 = serverid})
end

function CreateServer_ManagementCtrl:Reset()
  self.super:Reset()
  self.view:closeAllPage()
  self.define.curtabIndex = 0
end

function CreateServer_ManagementCtrl:Btn_closeClick()
  GetInst("CreateServerManager"):InitData()
  GetInst("MiniUIManager"):CloseUI("CreateServer_ManagementAutoGen", true)
end

function CreateServer_ManagementCtrl:Btn_serverinfoClick()
  self.view:ShowSubFrame(self.define.tabIndex.Info)
  local serverid = GetInst("CreateServerManager"):GetServerID()
  local wid = GetInst("CreateServerManager"):GetWorldID()
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "DetailTab", "click", {cid = wid, standby1 = serverid})
end

function CreateServer_ManagementCtrl:Btn_basesettingClick()
  self.view:ShowSubFrame(self.define.tabIndex.base)
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "BasisSettingTab", "click")
end

function CreateServer_ManagementCtrl:Btn_playersettingClick()
  self.view:ShowSubFrame(self.define.tabIndex.player)
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "PlayerSettingTab", "click")
end

function CreateServer_ManagementCtrl:Btn_backupClick()
  self.view:ShowSubFrame(self.define.tabIndex.backup)
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "BackupTab", "click")
end

function CreateServer_ManagementCtrl:Btn_statusClick()
  self.view:ShowSubFrame(self.define.tabIndex.status)
  standReportEvent("6606", "CREATE_SERVER_CONTAINER", "StatusTab", "click")
end

local CreateServer_StatusCtrl = Class("CreateServer_StatusCtrl", ClassList.UIBaseCtrl)

function CreateServer_StatusCtrl:Create(param)
  return ClassList.CreateServer_StatusCtrl.new(param)
end

function CreateServer_StatusCtrl:Init(param)
  self.super:Init(param)
  self.define.roomInfoType = {RoomState = "stat", Maintain = "maintain"}
  self.define.maintain_contorl = "status"
  self.define.stat_contorl = "button"
  self.define.server_statusText = {
    GetS(9751),
    GetS(9753)
  }
end

function CreateServer_StatusCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_StatusCtrl:Refresh()
  self.super:Refresh()
  self.view:ShowStatusInfo()
  standReportEvent("6606", "CREATE_SERVER_STATUS", "-", "view")
end

function CreateServer_StatusCtrl:Reset()
  self.super:Reset()
end

function CreateServer_StatusCtrl:Btn_switchClick(obj, context)
  local data = GetInst("CreateServerManager"):GetServerData()
  if data.stat and data.stat == 0 then
    self.view:SetServerSwitch(0)
    standReportEvent("6606", "CREATE_SERVER_STATUS", "StatusSetting", "click", {button_start = 1})
    local param = {
      [self.define.roomInfoType.RoomState] = 1
    }
    self:ReqSetRoomStatus(param)
  elseif data.stat and data.stat == 1 then
    self.view:SetServerSwitch(1)
    standReportEvent("6606", "CREATE_SERVER_STATUS", "StatusSetting", "click", {button_start = 0})
    local data = GetInst("CreateServerManager"):GetServerData()
    local player_count = data and data.player_count or 0
    local text = GetS(9542, player_count)
    MessageBox(5, text, function(btn)
      if btn == "left" then
        local param = {
          [self.define.roomInfoType.RoomState] = 0
        }
        self:ReqSetRoomStatus(param)
      end
    end)
  end
end

function CreateServer_StatusCtrl:Check1Click(obj, context)
  standReportEvent("6606", "CREATE_SERVER_STATUS", "MaintenanceStatus", "click", {standby1 = 1})
  local stat = GetInst("CreateServerManager"):GetServerStat()
  if not stat then
    local data = GetInst("CreateServerManager"):GetServerData()
    if data.maintain and data.maintain == 0 then
      self.view:SetServerMaintain(0)
    end
    ShowGameTips(GetS(9607))
    return
  end
  local data = GetInst("CreateServerManager"):GetServerData()
  if data.maintain and data.maintain == 1 then
    self.view:SetServerMaintain(1)
    local param = {
      [self.define.roomInfoType.Maintain] = 0
    }
    self:ReqSetRoomStatus(param)
  end
end

function CreateServer_StatusCtrl:Check2Click(obj, context)
  standReportEvent("6606", "CREATE_SERVER_STATUS", "MaintenanceStatus", "click", {standby1 = 2})
  local stat = GetInst("CreateServerManager"):GetServerStat()
  if not stat then
    local data = GetInst("CreateServerManager"):GetServerData()
    if data.maintain and data.maintain == 1 then
      self.view:SetServerMaintain(1)
    end
    ShowGameTips(GetS(9607))
    return
  end
  local data = GetInst("CreateServerManager"):GetServerData()
  if data.maintain and data.maintain == 0 then
    self.view:SetServerMaintain(0)
    local data = GetInst("CreateServerManager"):GetServerData()
    local player_count = data and data.player_count or 0
    local text = GetS(9587, player_count)
    MessageBox(5, text, function(btn)
      if btn == "left" then
        local param = {
          [self.define.roomInfoType.Maintain] = 1
        }
        self:ReqSetRoomStatus(param)
      end
    end)
  end
end

function CreateServer_StatusCtrl:Btn_modifyClick(obj, context)
  local serverid = GetInst("CreateServerManager"):GetServerID()
  standReportEvent("6606", "CREATE_SERVER_STATUS", " Announcement", "click", {standby1 = serverid})
  local stat = GetInst("CreateServerManager"):GetServerStat()
  if not stat then
    ShowGameTips(GetS(9607))
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/createRoomNew"
  })
  
  local function refreshnotice(val)
    self.view.widgets.notice_content:setText(val)
    local serverid = GetInst("CreateServerManager"):GetServerID()
    standReportEvent("6606", "CREATE_SERVER_STATUS", " Announcement", "success", {standby1 = serverid, standby2 = val})
  end
  
  GetInst("MiniUIManager"):OpenUI("CreateServer_notice", "miniui/miniworld/Cloud_Server", "CreateServer_noticeAutoGen", {refreshnotice_func = refreshnotice})
end

function CreateServer_StatusCtrl:ReqSetRoomStatus(param)
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqSetRoomStatus")
  GetInst("CreateServer_Server"):ReqSettingRoom(roomId, param, function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret.ret == 0 then
      for k, v in pairs(param) do
        if k == self.define.roomInfoType.RoomState then
          GetInst("CreateServerManager"):SetServerStat(v)
          self.view:SetServerSwitch(v)
          GetInst("CreateServer_Server"):ReqServerRoomList(function(ret)
            if ret and ret.ret == 0 and ret.data and next(ret.data) then
              GetInst("CreateServerManager"):SetServerData(ret.data[1])
              self.view:ShowStatusInfo()
            end
          end)
        elseif k == self.define.roomInfoType.Maintain then
          GetInst("CreateServerManager"):SetMainTain(v)
          self.view:SetServerMaintain(v)
          self.view:ShowStatusInfo()
        end
      end
    else
      ShowGameTips(ret.ret)
    end
  end)
end

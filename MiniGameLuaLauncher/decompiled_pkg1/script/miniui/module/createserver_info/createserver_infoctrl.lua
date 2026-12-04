local CreateServer_InfoCtrl = Class("CreateServer_InfoCtrl", ClassList.UIBaseCtrl)

function CreateServer_InfoCtrl:Create(param)
  return ClassList.CreateServer_InfoCtrl.new(param)
end

function CreateServer_InfoCtrl:Init(param)
  self.super:Init(param)
  self.define.server_statusText = {
    GetS(9751),
    GetS(9753)
  }
end

function CreateServer_InfoCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_InfoCtrl:Refresh()
  self.super:Refresh()
  self.view:ShowServerInfo()
  standReportEvent("6606", "CREATE_SERVER_DETAIL", "-", "view")
end

function CreateServer_InfoCtrl:Reset()
  self.super:Reset()
end

function CreateServer_InfoCtrl:Btn_changetempleteClick()
  local serverid = GetInst("CreateServerManager"):GetServerID()
  standReportEvent("6606", "CREATE_SERVER_DETAIL", "ChangeMap", "click", {standby1 = serverid})
  standReportEvent("6607", "CREATE_SERVER_DETAIL", "ChangeMapPop", "view")
  MessageBox(71, GetS(55357), function(btn)
    if btn == "left" then
      self:ResetServer()
    else
      local ctrl = GetInst("MiniUIManager"):GetCtrl("CreateServer_Management")
      if ctrl then
        ctrl:Btn_backupClick()
        standReportEvent("6607", "CREATE_SERVER_DETAIL", "DownloadArchive", "click")
      end
    end
  end, nil, nil, nil, true)
end

function CreateServer_InfoCtrl:Btn_startgameClick()
  local wid = GetInst("CreateServerManager"):GetWorldID()
  standReportEvent("6606", "CREATE_SERVER_DETAIL", "StartGame", "click", {cid = wid})
  GetInst("CreateServerManager"):ReqEnterRoom()
end

function CreateServer_InfoCtrl:ResetServer()
  standReportEvent("6607", "CREATE_SERVER_DETAIL", "ResetServer", "click")
  threadpool:work(function()
    ShowLoadLoopFrame2(true, "ResetServer")
    local roomId = GetInst("CreateServerManager"):GetROOMID()
    GetInst("CreateServer_Server"):ReqCloseCloudServer(roomId, function(ret)
      ShowLoadLoopFrame2(false)
      if ret and ret.ret == 0 then
        self:ReqCleanupRoom()
      end
    end)
  end)
end

function CreateServer_InfoCtrl:ReqCleanupRoom()
  threadpool:work(function()
    ShowLoadLoopFrame2(true, "ReqCleanupRoom")
    local roomId = GetInst("CreateServerManager"):GetROOMID()
    GetInst("CreateServer_Server"):ReqCleanupRoom(roomId, function(ret)
      ShowLoadLoopFrame2(false)
      if ret and ret.ret == 0 then
        GetInst("MiniUIManager"):CloseUI("CreateServer_ManagementAutoGen")
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_common_big0",
          "miniui/miniworld/createRoomNew"
        })
        GetInst("MiniUIManager"):OpenUI("CreateServer", "miniui/miniworld/Cloud_Server", "CreateServerAutoGen")
      end
    end)
  end)
end

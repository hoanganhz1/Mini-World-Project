local CreateServer_DefaultCtrl = Class("CreateServer_DefaultCtrl", ClassList.UIBaseCtrl)

function CreateServer_DefaultCtrl:Create(param)
  return ClassList.CreateServer_DefaultCtrl.new(param)
end

function CreateServer_DefaultCtrl:Init(param)
  self.super:Init(param)
end

function CreateServer_DefaultCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_DefaultCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("6608", "NO_SERVER_CREATE", "-", "view")
end

function CreateServer_DefaultCtrl:Reset()
  self.super:Reset()
end

function CreateServer_DefaultCtrl:Btn_createserverClick()
  standReportEvent("6608", "NO_SERVER_CREATE", "CreateServer", "click")
  GetInst("MiniUIManager"):CloseUI("CreateServer_DefaultAutoGen")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_common_big0",
    "miniui/miniworld/createRoomNew"
  })
  GetInst("MiniUIManager"):OpenUI("CreateServer", "miniui/miniworld/Cloud_Server", "CreateServerAutoGen")
end

function CreateServer_DefaultCtrl:Btn_closeClick()
  standReportEvent("6608", "NO_SERVER_CREATE", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("CreateServer_DefaultAutoGen")
end

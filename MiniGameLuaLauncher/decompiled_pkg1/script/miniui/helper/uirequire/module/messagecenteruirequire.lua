local MessageCenterUIRequire = Class("MessageCenterUIRequire")

function MessageCenterUIRequire:Init()
end

function MessageCenterUIRequire:GetStartUpRequires()
  return nil
end

function MessageCenterUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/MessageCenter/MessageCenterDataMgr.lua",
    "miniui/module/MessageCenter/MessageCenterInterface.lua"
  }
  return list
end

function MessageCenterUIRequire:GetEnterLobbyRequires()
  return nil
end

function MessageCenterUIRequire:GetMapLoadingRequires()
  return nil
end

function MessageCenterUIRequire:GetUIModuleRequires()
  local list = {
    MessageCenter = "miniui/module/MessageCenter",
    MessageOption = "miniui/module/MessageCenter/MessageOption",
    Mail = "miniui/module/MessageCenter/Mail",
    MailTips = "miniui/module/MessageCenter/MailTips",
    MailDetail = "miniui/module/MessageCenter/MailDetail/MailDetail",
    CompMsgDetailFrame = "miniui/module/MessageCenter/Mail/CompMsgDetailFrame",
    CompSysMsgDetail = "miniui/module/MessageCenter/MessageDetail"
  }
  return list
end

function MessageCenterUIRequire:GetUIModuleExtraRequires()
  local list = {
    MessageCenter = {
      "miniui/module/MessageCenter/Message/MsgGroupCtrl.lua",
      "miniui/module/MessageCenter/Message/MsgGroupModel.lua",
      "miniui/module/MessageCenter/Message/MsgGroupView.lua",
      "miniui/module/MessageCenter/Message/MsgGroupAutoGen.lua"
    }
  }
  return list
end

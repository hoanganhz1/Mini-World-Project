_G.MiniUI_MessageCneter = {
  ShowUI = function()
    UIPackage:addPackage("miniui/miniworld/common")
    UIPackage:addPackage("miniui/miniworld/c_hpm_common")
    GetInst("MiniUIManager"):OpenUI("mainView", "miniui/miniworld/MessageCenter", "MessageCenterAutoGen", {})
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("MessageCenterAutoGen")
  end
}
_G.MiniUI_MsgDetailFrame = {
  ShowUI = function(msgType, param)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_minilobby",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("CompMsgDetailFrame", "miniui/miniworld/MessageCenter", "CompMsgDetailFrameAutoGen", {
      msgType = msgType,
      param = param,
      fullScreen = {Type = "Normal"}
    })
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("CompMsgDetailFrameAutoGen")
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("CompMsgDetailFrameAutoGen")
  end
}
_G.MiniUI_Mail = {
  ShowUI = function(rootNode)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_minilobby",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("Mail", "miniui/miniworld/MessageCenter", "MailAutoGen", {rootNode = rootNode})
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("MailAutoGen")
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("MailAutoGen")
  end
}
_G.MiniUI_MailDetail = {
  ShowUI = function(rootNode)
    GetInst("MiniUIManager"):OpenUI("MailDetail", "miniui/miniworld/MessageCenter", "MailDetailAutoGen", {rootNode = rootNode})
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("MailDetailAutoGen")
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("MailDetailAutoGen")
  end
}
_G.MiniUI_MailTips = {
  ShowUI = function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):OpenUI("MailTips", "miniui/miniworld/MessageCenter", "MailTipsAutoGen", {
      fullScreen = {Type = "IgnoreEdge"}
    })
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("MailTipsAutoGen")
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("MailTipsAutoGen")
  end
}
_G.MiniUI_SysMsgDetail = {
  ShowUI = function(param)
    GetInst("MiniUIManager"):OpenUI("CompSysMsgDetail", "miniui/miniworld/MessageCenter", "CompSysMsgDetailAutoGen", param)
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("CompSysMsgDetailAutoGen")
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("CompSysMsgDetailAutoGen")
  end
}

local ResPoolNameFolderCtrl = Class("ResPoolNameFolderCtrl", ClassList.UIBaseCtrl)

function ResPoolNameFolderCtrl:Create(param)
  return ClassList.ResPoolNameFolderCtrl.new(param)
end

function ResPoolNameFolderCtrl:Init(param)
  self.super:Init(param)
end

function ResPoolNameFolderCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResPoolNameFolderCtrl:Refresh()
  self.super:Refresh()
end

function ResPoolNameFolderCtrl:Reset()
  self.super:Reset()
end

function ResPoolNameFolderCtrl:FGUIHandleEvent(eventName)
end

function ResPoolNameFolderCtrl:FrameButton_closeClick()
  local callback = self.model.data.incomingParam.callBack
  if callback then
    callback()
  end
  self:close()
end

function ResPoolNameFolderCtrl:FrameButton_sureClick()
  local text = self.view:GetText()
  if not text or text == "" then
    ShowGameTips(GetS(100994))
    return
  end
  if FilterMgr.GetFilterScore(text) then
    ShowGameTips(GetS(121), 3)
    return
  end
  local callback = self.model.data.incomingParam.callBack
  if callback then
    callback(text)
  end
  self:close()
end

function ResPoolNameFolderCtrl:close()
  GetInst("MiniUIManager"):CloseUI("ResPoolNameFolderAutoGen")
end

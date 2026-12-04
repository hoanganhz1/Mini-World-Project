local WorkSpaceApplyJoinCtrl = Class("WorkSpaceApplyJoinCtrl", ClassList.UIBaseCtrl)

function WorkSpaceApplyJoinCtrl:Create(param)
  return ClassList.WorkSpaceApplyJoinCtrl.new(param)
end

function WorkSpaceApplyJoinCtrl:Init(param)
  self.define.key = "btnIsSel"
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceApplyJoinCtrl:Start()
end

function WorkSpaceApplyJoinCtrl:Refresh()
  self.model:SetByKey(self.define.key, false)
  self.view:UpdateBtnIsSel(false)
  self.view:UpdateView(self.model:GetWorkSpaceInfo())
  self.view:SetContentText("")
end

function WorkSpaceApplyJoinCtrl:CloseBtnClicked()
  self.interface:CloseOpenList()
end

function WorkSpaceApplyJoinCtrl:ClickOkBtn()
  local flg = self.model:GetByKey(self.define.key)
  if not flg then
    ShowGameTips(GetS(60097), 3)
    return
  end
  local reason = ReplaceFilterString(self.view:GetEditBoxText())
  if reason == "" then
    ShowGameTips(GetS(60076), 3)
    return
  end
  local ret = self.interface:OpenDialog(WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN, {
    workData = self.model:GetWorkSpaceInfo()
  })
  if ret == "ok" then
    local workSpaceId = self.model:GetIncomingParam().workSpaceId
    GetInst("WorkSpaceDataManager"):ReqApplyJoin(workSpaceId, reason)
  end
end

function WorkSpaceApplyJoinCtrl:ClickTickBtn()
  local flg = self.model:GetByKey(self.define.key)
  flg = not flg
  self.model:SetByKey(self.define.key, flg)
  self.view:UpdateBtnIsSel(flg)
end

function WorkSpaceApplyJoinCtrl:ClickAgreementBtn()
  local tmpUrl = ClientUrl:GetUrlString("HttpWorkSpace", "/activity/docs/operate_rule_V1_A20210520.html")
  SdkManager:BrowserShowWebpage(tmpUrl)
end

function WorkSpaceApplyJoinCtrl:Edit_OnFocusGained()
  self.view:OnFocusContenEdit()
end

function WorkSpaceApplyJoinCtrl:Edit_OnFocusLost()
  local text = self.view:GetEditBoxText()
  text = string.gsub(text, "\r\n\r\n\r\n\r\n", "\r\n")
  text = string.gsub(text, "\r\n\r\n\r\n", "\r\n")
  text = string.gsub(text, "\r\n\r\n", "\r\n")
  text = string.gsub(text, [[


]], "\n")
  text = string.gsub(text, "\r\r", "\r")
  local maxchar = 50
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  self.view:SetContentText(text_final)
end

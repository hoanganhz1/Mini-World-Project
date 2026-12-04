local WorkSpaceInviteCtrl = Class("WorkSpaceInviteCtrl", ClassList.UIBaseCtrl)

function WorkSpaceInviteCtrl:Create(param)
  return ClassList.WorkSpaceInviteCtrl.new(param)
end

function WorkSpaceInviteCtrl:Init(param)
end

function WorkSpaceInviteCtrl:Start()
end

function WorkSpaceInviteCtrl:Refresh()
  self.view:RefreshUI("", "", 50)
  SetSwitchBtnState("WorkSpaceSetAuthoritySwitch", 1)
end

function WorkSpaceInviteCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function WorkSpaceInviteCtrl:ClickOkBtn()
  local uin = self.view:GetInputUIN()
  local desc = self.view:GetInputContent()
  if nil == uin or nil == desc then
    ShowGameTips(GetS(759))
    return
  end
  if 0 == #uin then
    ShowGameTips(GetS(60046))
    return
  end
  GetInst("WorkSpaceDataManager"):InviteMember(uin, desc)
  self:CloseBtnClicked()
end

function WorkSpaceInviteCtrl:IDEdit_OnFocusGained()
  self.view:OnFocusIDEdit()
end

function WorkSpaceInviteCtrl:IDEdit_OnFocusLost()
  local text = getglobal("WorkSpaceInviteIDEdit"):GetText()
  local locktime = 20
  local time = 0
  while string.find(text, [[


]]) do
    text = string.gsub(text, [[


]], "\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\r") do
    text = string.gsub(text, "\r\r", "\r")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\n\r\n") do
    text = string.gsub(text, "\r\n\r\n", "\r\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  local maxchar = 50
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  self.view:SetIDText(text_final)
end

function WorkSpaceInviteCtrl:ContentEdit_OnFocusGained()
  self.view:OnFocusContenEdit()
end

function WorkSpaceInviteCtrl:ContentEdit_OnFocusLost()
  local text = ReplaceFilterString(getglobal("WorkSpaceInviteContentBoxContentEdit"):GetText())
  local locktime = 20
  local time = 0
  while string.find(text, [[


]]) do
    text = string.gsub(text, [[


]], "\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\r") do
    text = string.gsub(text, "\r\r", "\r")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\n\r\n") do
    text = string.gsub(text, "\r\n\r\n", "\r\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  local maxchar = 50
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  self.view:SetContentText(text_final)
end

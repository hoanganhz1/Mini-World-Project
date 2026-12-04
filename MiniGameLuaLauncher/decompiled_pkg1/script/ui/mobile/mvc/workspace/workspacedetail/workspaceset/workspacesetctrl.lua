local WorkSpaceSetCtrl = Class("WorkSpaceSetCtrl", ClassList.UIBaseCtrl)

function WorkSpaceSetCtrl:Create(param)
  return ClassList.WorkSpaceSetCtrl.new(param)
end

function WorkSpaceSetCtrl:Init(param)
end

function WorkSpaceSetCtrl:Start()
end

function WorkSpaceSetCtrl:Refresh()
  local workData = self.model:GetWorkSpaceInfo()
  if workData and workData.uin then
    local uin = workData.uin
    local name = workData.workName
    local avatar = workData.workIcon
    local desc = workData.intro
    local notice = workData.board
    local switch = workData.allow_join
    self.model:SetInfo(name, uin, avatar, desc, notice, switch)
    local desc_max = self.model:GetDescEditMaxChar()
    local notice_max = self.model:GetNoticeEditMaxChar()
    self.view:RefreshUI(name, uin, avatar, desc, desc_max, notice, notice_max)
    local status = switch
    self.view:SetSwitchStatus(status)
    SetSwitchBtnState("WorkSpaceSetAuthoritySwitch", status)
    self.view:UpdateHeadInfo(workData)
    local b_show = true
    if 1 == workData.vip then
      b_show = false
    end
    self.view:SetTipButtonVisible(b_show)
  end
end

function WorkSpaceSetCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function WorkSpaceSetCtrl:ClickOkBtn()
  local cfg = gTools_WorkSpaceHead:ReadWorkSpaceHeadCfg()
  local md5_name = ""
  local b_upload = true
  if cfg then
    md5_name = cfg.name
    b_upload = cfg.bup
  end
  if not b_upload then
    gTools_WorkSpaceHead:UploadHead(md5_name, gTools_WorkSpaceHead.handler(self, self.OnHeadUploaded))
  else
    local info = self.model:GetInfo()
    local name = self.view:GetEditName()
    local desc = self.view:GetEditDesc()
    local notice = self.view:GetEditNotice()
    local switch = self.view:GetSwitchStatus()
    if name == info.name and desc == info.desc and notice == info.notice and switch == info.switch then
      ShowGameTips(GetS(25799))
      return
    end
    if nil == name or nil == desc or nil == notice or nil == switch then
      ShowGameTips(GetS(759))
      return
    end
    if 0 == #name then
      ShowGameTips(GetS(60056))
      return
    end
    GetInst("WorkSpaceDataManager"):ChangeWorkSpaceInfo(name, desc, notice, switch, nil)
    self:CloseBtnClicked()
  end
end

function WorkSpaceSetCtrl:OnHeadUploaded(ret)
  local name = self.view:GetEditName()
  local desc = self.view:GetEditDesc()
  local notice = self.view:GetEditNotice()
  local switch = self.view:GetSwitchStatus()
  local head_json = JSON:encode(ret)
  local head_base64 = ns_http.func.base64_encode(head_json)
  GetInst("WorkSpaceDataManager"):ChangeWorkSpaceInfo(name, desc, notice, switch, head_base64)
  self:CloseBtnClicked()
end

function WorkSpaceSetCtrl:DescEdit_OnFocusGained()
  self.view:OnFocusDescEdit()
end

function WorkSpaceSetCtrl:DescEdit_OnFocusLost()
  local text = ReplaceFilterString(getglobal("WorkSpaceSetDescBoxDescEdit"):GetText())
  self.view:SetDescText(text)
end

function WorkSpaceSetCtrl:NoticeEdit_OnFocusGained()
  self.view:OnFocusNoticeEdit()
end

function WorkSpaceSetCtrl:NoticeEdit_OnFocusLost()
  local text = ReplaceFilterString(getglobal("WorkSpaceSetNoticeBoxNoticeEdit"):GetText())
  self.view:SetNoticeText(text)
end

function WorkSpaceSetCtrl:NameEdit_OnFocusGained()
end

function WorkSpaceSetCtrl:NameEdit_OnFocusLost()
end

function WorkSpaceSetCtrl:SwitchBtn_OnMouseUp()
  local status = self.view:GetSwitchStatus()
  if 1 == status then
    status = 0
  elseif 0 == status then
    status = 1
  else
    status = 1
  end
  self.view:SetSwitchStatus(status)
  SetSwitchBtnState("WorkSpaceSetAuthoritySwitch", status)
end

function WorkSpaceSetCtrl:ChangeHead_OnClick()
  gTools_WorkSpaceHead:AddCoverPicture(gTools_WorkSpaceHead.handler(self, self.OnHeadPicked))
end

function WorkSpaceSetCtrl:OnHeadPicked(path)
  gTools_WorkSpaceHead:RefreshHeadUI(self.view:GetHeadPic(), path)
end

function WorkSpaceSetCtrl:ShowAuthentication()
  self:OpenAuthenticationLink()
end

function WorkSpaceSetCtrl:OpenAuthenticationLink()
  local url = ClientUrl:GetUrlString("HttpDeveloperCollege", "/wiki/815.html?id=815")
  open_http_link(url)
end

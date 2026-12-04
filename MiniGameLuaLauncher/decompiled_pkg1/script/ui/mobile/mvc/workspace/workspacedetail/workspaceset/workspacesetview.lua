local WorkSpaceSetView = Class("WorkSpaceSetView", ClassList.UIBaseView)

function WorkSpaceSetView:Create(param)
  return ClassList.WorkSpaceSetView.new(param)
end

function WorkSpaceSetView:Init()
  self.widget = {}
  self.widget.name = self:GetChild("NameEdit")
  self.widget.uin = self:GetChild("Uin")
  self.widget.pic = self:GetChild("HeadIcon")
  self.widget.desc = self:GetChild("DescBoxDescEdit")
  self.widget.descSlider = self:GetChild("DescBox")
  self.widget.descPlane = self:GetChild("DescBoxPlane")
  self.widget.descRichtext = self:GetChild("DescBoxContent")
  self.widget.desc:setMaxChar(50)
  self.widget.notice = self:GetChild("NoticeBoxNoticeEdit")
  self.widget.noticeSlider = self:GetChild("NoticeBox")
  self.widget.noticePlane = self:GetChild("NoticeBoxPlane")
  self.widget.noticeRichtext = self:GetChild("NoticeBoxContent")
  self.widget.notice:setMaxChar(260)
  self.widget.switch = self:GetChild("AuthoritySwitch")
  self.widget.tiptext = self:GetChild("TipText")
  self.widget.tipButton = self:GetChild("TipTextButton")
end

function WorkSpaceSetView:RefreshUI(name, uin, avatar, desc, desc_maxchar, notice, notice_maxchar)
  self.widget.name:SetText(name)
  self.widget.uin:SetText("id:" .. tostring(uin))
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, desc_maxchar)
  self:SetDescText(text_final)
  local text_final2, length2 = GetInst("ShareArchiveInterface"):GetStringLength(notice, notice_maxchar)
  self:SetNoticeText(text_final2)
end

function WorkSpaceSetView:GetHeadPic()
  return self.widget.pic
end

function WorkSpaceSetView:UpdateHeadInfo(data)
  if data.workIcon and data.cachePath then
    DownloadThumbnail({
      data.workIcon
    }, data.cachePath, self.widget.pic:GetName(), nil)
  end
end

function WorkSpaceSetView:SetDescText(text)
  self.widget.desc:SetText(text)
  self.widget.descRichtext:SetText(text)
  local lines = self.widget.descRichtext:GetTextLines()
  if 3 < lines then
    self.widget.descSlider:setDealMsg(true)
  else
    self.widget.descSlider:setDealMsg(false)
    lines = 3
  end
  local height = lines * 28
  self.widget.descPlane:SetSize(1050, height)
  if "" == text then
    self.widget.descRichtext:Show()
    self.widget.descRichtext:AddText(GetS(60059), 162, 162, 162)
  else
    self.widget.descRichtext:Hide()
  end
end

function WorkSpaceSetView:OnFocusDescEdit()
  self.widget.descRichtext:Hide()
end

function WorkSpaceSetView:SetNoticeText(text)
  self.widget.notice:SetText(text)
  self.widget.noticeRichtext:SetText(text)
  local lines = self.widget.noticeRichtext:GetTextLines()
  if 3 < lines then
    self.widget.noticeSlider:setDealMsg(true)
  else
    self.widget.noticeSlider:setDealMsg(false)
    lines = 3
  end
  local height = lines * 28
  self.widget.noticePlane:SetSize(1050, height)
  if "" == text then
    self.widget.noticeRichtext:Show()
    self.widget.noticeRichtext:AddText(GetS(60059), 162, 162, 162)
  else
    self.widget.noticeRichtext:Hide()
  end
end

function WorkSpaceSetView:OnFocusNoticeEdit()
  self.widget.noticeRichtext:Hide()
end

function WorkSpaceSetView:GetEditName()
  return self.widget.name:GetText()
end

function WorkSpaceSetView:GetEditDesc()
  return self.widget.desc:GetText()
end

function WorkSpaceSetView:GetEditNotice()
  return self.widget.notice:GetText()
end

function WorkSpaceSetView:SetSwitchStatus(status)
  self.widget.switch:SetClientID(status)
end

function WorkSpaceSetView:GetSwitchStatus()
  return self.widget.switch:GetClientID()
end

function WorkSpaceSetView:SetTipButtonVisible(b_show)
  if b_show then
    self.widget.tipButton:Show()
    self.widget.tiptext:Show()
  else
    self.widget.tipButton:Hide()
    self.widget.tiptext:Hide()
  end
end

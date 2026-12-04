local CloudServerManagementView = Class("CloudServerManagementView", ClassList.UIBaseView)

function CloudServerManagementView:Create(param)
  return ClassList.CloudServerManagementView.new(param)
end

function CloudServerManagementView:Init()
  getglobal("CloudServerManagementTitleFrameName"):SetText(GetS(9549))
  self.tabList = getglobal("CloudServerManagementLeft")
  self.pageList = getglobal("CloudServerManagementRight")
  self.roomPage = getglobal("CloudServerManagementRightPage1")
  self.roomPageNameEdit = getglobal("CloudServerManagementRightPage1NameContent")
  self.roomPageDescEdit = getglobal("CloudServerManagementRightPage1IntroductionEdit")
  self.limitPanel = getglobal("CloudServerManagementRightPage4")
  self.ui_notice_edit = getglobal("CloudServerNotice")
  self.backupLeftBtn = getglobal("CloudServerManagementLeftBtn3")
  self.backupLeftBtnBkg = getglobal("CloudServerManagementLeftBtn3Normal")
  self.page1SaveBtn = getglobal("CloudServerManagementRightPage1SaveBtn")
  self.page1SaveBtnBkg = getglobal("CloudServerManagementRightPage1SaveBtnNormal")
  getglobal("CloudServerManagementLimit2StartName"):SetText(GetS(9124))
  getglobal("CloudServerManagementLimit2CloseName"):SetText(GetS(9606))
  getglobal("CloudServerManagementRightPage4Limit1Title"):SetLinkTextColor(61, 69, 70)
  getglobal("CloudServerManagementRightPage4Limit1Title"):SetText(GetS(9757))
  getglobal("CloudServerManagementRightPage4Limit2Title"):SetLinkTextColor(61, 69, 70)
  getglobal("CloudServerManagementRightPage4Limit2Title"):SetText(GetS(9576))
  getglobal("CloudServerManagementRightPage4NoticeTitle"):SetLinkTextColor(61, 69, 70)
  getglobal("CloudServerManagementRightPage4NoticeTitle"):SetText(GetS(9577), 61, 69, 70)
  getglobal("CloudServerManagementRightPage4AutoTitle"):SetLinkTextColor(61, 69, 70)
  getglobal("CloudServerManagementRightPage4AutoTitle"):SetText("#L" .. GetS(9523))
  getglobal("CloudServerManagementTitleFrameName"):SetFontSize(36)
  self.switch1 = getglobal("CloudServerManagementRightPage4Limit1Switch1")
  self.restart = getglobal("CloudServerManagementRightPage4Limit1ReStart")
  self.autopay = getglobal("CloudServerManagementRightPage4AutoPay")
  self.page4detail = getglobal("CloudServerManagementRightPage4Detail")
  self.roomPageNameCheckTips = getglobal("CloudServerManagementRightPage1NameCheckTips")
  self.roomPageDescCheckTips = getglobal("CloudServerManagementRightPage1IntroductionCheckTips")
end

function CloudServerManagementView:SetLeftTabState(id)
  for i = 1, self.define.leftTabsCount do
    local tabBtn = self:GetChild("Btn" .. i, self.tabList)
    local tabName = self:GetChild("Name", tabBtn)
    local tabCheck = self:GetChild("Checked", tabBtn)
    local offsetX = self.define.leftTabsOffsetX
    local offsetY = (self.define.leftTabsOffsetY + self.define.leftTabsHeight) * (i - 1)
    tabBtn:SetPoint("top", "CloudServerManagementLeftPlane", "top", offsetX, offsetY)
    tabName:SetText(GetS(self.define.leftTabsNames[i]))
    if id == i then
      tabCheck:Show()
    else
      tabCheck:Hide()
    end
  end
end

function CloudServerManagementView:SetBackupBtnState(state)
  if state then
    self.backupLeftBtnBkg:SetGray(state)
    self.backupLeftBtn:Enable()
  else
    self.backupLeftBtnBkg:SetGray(state)
    self.backupLeftBtn:Disable()
  end
end

function CloudServerManagementView:SetSaveBtnState(state)
  if state then
    self.page1SaveBtnBkg:SetGray(state)
    self.page1SaveBtn:Enable()
  else
    self.page1SaveBtnBkg:SetGray(state)
    self.page1SaveBtn:Disable()
  end
end

function CloudServerManagementView:SetRightPage(id, param, roomDesc)
  for i = 1, self.define.leftTabsCount do
    if i ~= 2 and i ~= 3 then
      local page = self:GetChild("Page" .. i, self.pageList)
      if page then
        if i == id then
          page:Show()
        else
          page:Hide()
        end
      end
    end
  end
  if id == self.define.tabType.RoomTab then
    self:SetRoomPageDetail(id, param, roomDesc)
  elseif id == self.define.tabType.ServerTab then
    self:SetServerPageDetail(id, param, roomDesc)
  end
end

function CloudServerManagementView:SetRoomPageDetail(i, param, roomDesc)
  local page = self:GetChild("Page" .. i, self.pageList)
  local name = self:GetChild("NameContent", page)
  local introduce = self:GetChild("IntroductionEdit", page)
  local password = self:GetChild("PasswordContent", page)
  local friendPic = self:GetChild("LimitFirendTick", page)
  local whitelistPic = self:GetChild("LimitWhitelistTick", page)
  if password.IsCoderEditMethod and password:IsCoderEditMethod() then
    password:SetPassword(param.password)
  else
    password:SetText(param.password)
  end
  local tmpRoomName = GetCSRoomNameShow(roomDesc)
  name:SetText(tmpRoomName)
  local tmpRoomMemo = GetCSRoomMemoShow(roomDesc)
  introduce:SetText(tmpRoomMemo)
  if param.permission.canFriendEnter == "1" or param.permission.canFriendEnter == 1 then
    friendPic:Show()
  else
    friendPic:Hide()
  end
  if param.permission.canWhitelistEnter == "1" or param.permission.canWhitelistEnter == 1 then
    whitelistPic:Show()
  else
    whitelistPic:Hide()
  end
  name:Show()
  introduce:Show()
  local nameStat = roomDesc.room_name_stat
  local memoStat = roomDesc.room_memo_stat
  local uin, _ = getRoomUinAndRoomID(roomDesc._k_)
  self.roomPageNameCheckTips:Hide()
  self.roomPageDescCheckTips:Hide()
end

function CloudServerManagementView:ShowRoomPageNameCheckTips(show)
  local name = self:GetRoomPageNameEditText()
  if not show or name ~= "" then
    repeat
      do break end -- pseudo-goto
      self.roomPageNameCheckTips:Show()
    until true
  else
    self.roomPageNameCheckTips:Hide()
  end
end

function CloudServerManagementView:ShowRoomPageDescCheckTips(show)
  local desc = self:GetRoomPageDescEditText()
  if not show or desc ~= "" then
    repeat
      do break end -- pseudo-goto
      self.roomPageDescCheckTips:Show()
    until true
  else
    self.roomPageDescCheckTips:Hide()
  end
end

function CloudServerManagementView:SetServerPageDetail(i, param, roomDesc)
  if param == nil then
    return
  end
  print("SetServerPageDetail", param, i)
  local page = self:GetChild("Page" .. i, self.pageList)
  if i == 4 then
    local point = self:GetChild("Limit1Switch1Point", page)
    local desc = self:GetChild("Limit1Switch1Desc", page)
    local bkg = self:GetChild("Limit1Switch1Bkg", page)
    local blockbkg = self:GetChild("Limit1Switch1BlockBkg", page)
    local ui_notice_txt = self:GetChild("NoticeEditDefaultTxt", page)
    local ui_notice_edit_normal = self:GetChild("NoticeEditNormal", page)
    local ui_notice_btn = self:GetChild("NoticeEdit", page)
    local startbtn = getglobal("CloudServerManagementLimit2Start")
    local closebtn = getglobal("CloudServerManagementLimit2Close")
    ui_notice_txt:Show()
    ui_notice_btn:Show()
    ui_notice_txt:SetText(param.notice)
    local data1 = param.serverState[1]
    local lefttime = 999
    if roomDesc and roomDesc.expire_time then
      lefttime = roomDesc.expire_time - getServerTime()
    end
    if data1.state then
      desc:SetText(GetS(data1.name))
      point:SetPoint("right", "CloudServerManagementRightPage4Limit1Switch1", "right", 0, 0)
      bkg:Show()
      ui_notice_edit_normal:SetGray(false)
    else
      desc:SetText(GetS(data1.otherName))
      point:SetPoint("left", "CloudServerManagementRightPage4Limit1Switch1", "left", 0, 0)
      bkg:Hide()
      ui_notice_edit_normal:SetGray(true)
    end
    local data2 = param.serverState[2]
    if data2 then
      local startbtnTick = getglobal("CloudServerManagementLimit2StartTick")
      local closebtnTick = getglobal("CloudServerManagementLimit2CloseTick")
      if data2.state then
        startbtnTick:Hide()
        closebtnTick:Show()
        self:UpdateRepairState_UI(true)
      else
        startbtnTick:Show()
        closebtnTick:Hide()
        self:UpdateRepairState_UI(false)
      end
    end
    if lefttime <= 0 then
      desc:SetText(GetS(data1.otherName))
      point:SetPoint("left", "CloudServerManagementRightPage4Limit1Switch1", "left", 0, 0)
      point:SetGray(true)
      bkg:SetGray(true)
      ui_notice_btn:Disable()
      startbtn:Disable()
      closebtn:Disable()
      self:SetBtnGray_UI(self.define.GrayType.Switch1, false)
      self:SetBtnGray_UI(self.define.GrayType.ReStart, false)
    else
      point:SetGray(false)
      bkg:SetGray(false)
      ui_notice_btn:Enable()
      startbtn:Enable()
      closebtn:Enable()
    end
    if roomDesc and IsCSNoticeInLock(roomDesc.notice_lock_time) then
      ui_notice_txt:Hide()
    end
  end
end

function CloudServerManagementView:SetServerPageNotice(notice)
  local page = self:GetChild("Page4", self.pageList)
  local ui_notice = self:GetChild("NoticeEditDefaultTxt", page)
  ui_notice:SetText(notice)
end

function CloudServerManagementView:ResetPasswordState()
  local page = self:GetChild("Page1", self.pageList)
  local password = self:GetChild("PasswordContent", page)
  local ui_coderbtn = self:GetChild("PasswordCoderBtn", page)
  if password:IsCoderEditMethod() == false then
    TemplateEditBoxCoderBtn_OnClick(password, ui_coderbtn)
  end
  local text = ""
  if password.IsCoderEditMethod and password:IsCoderEditMethod() then
    text = password:GetPassWord()
  else
    text = password:GetText()
  end
end

function CloudServerManagementView:SetTipsFrameShow(type)
  local ui_tipsFrame = getglobal("CloudServerManagementRightPage4Tips")
  local ui_arrow = getglobal("CloudServerManagementRightPage4TipsArrow")
  local ui_text = self:GetChild("Text", ui_tipsFrame)
  ui_tipsFrame:Show()
  if type == 1 then
    ui_text:SetText(GetS(9585))
    ui_arrow:SetAngle(-90)
    ui_arrow:SetPoint("topleft", "CloudServerManagementRightPage4TipsBkg", "topleft", 35, -14)
    ui_tipsFrame:SetPoint("topleft", "CloudServerManagementRightPage4Limit1Title", "bottomleft", 60, 5)
  elseif type == 2 then
    ui_text:SetText(GetS(9586))
    ui_arrow:SetAngle(-90)
    ui_arrow:SetPoint("topleft", "CloudServerManagementRightPage4TipsBkg", "topleft", 35, -14)
    ui_tipsFrame:SetPoint("topleft", "CloudServerManagementRightPage4Limit2Title", "bottomleft", 60, 5)
  elseif type == 3 then
    ui_text:SetText(GetS(9524))
    ui_arrow:SetAngle(90)
    ui_arrow:SetPoint("bottomleft", "CloudServerManagementRightPage4TipsBkg", "bottomleft", 35, 12)
    ui_tipsFrame:SetPoint("bottomleft", "CloudServerManagementRightPage4AutoTitle", "topleft", 60, -10)
  end
end

function CloudServerManagementView:SetTipsFrameHide()
  local ui_tipsFrame = getglobal("CloudServerManagementRightPage4Tips")
  ui_tipsFrame:Hide()
end

function CloudServerManagementView:SetBtnGray_UI(btnType, state)
  print("CloudServerManagementView:SetBtnGray_UI", btnType, state)
  if self.define.GrayType.Switch1 == btnType then
    local bkg = self:GetChild("Bkg", self.switch1)
    local point = self:GetChild("Point", self.switch1)
    if state then
      self.switch1:Enable()
      bkg:SetGray(false)
      point:SetGray(false)
    else
      self.switch1:Disable()
      bkg:SetGray(true)
      point:SetGray(true)
    end
    print("elmer343434")
  elseif self.define.GrayType.ReStart == btnType then
    local normal = self:GetChild("Normal", self.restart)
    if state then
      self.restart:Enable()
      normal:SetGray(false)
    else
      self.restart:Disable()
      normal:SetGray(true)
    end
    print("elmer565656")
  end
end

function CloudServerManagementView:CloseCountDown_UI(time, closetype)
  local timetext_switch1 = self:GetChild("TimeText", self.switch1)
  local timetext_restart = self:GetChild("TimeText", self.restart)
  if time < 0 then
    time = 0
  end
  if 0 == time then
    timetext_switch1:SetText("")
    timetext_restart:SetText("")
  else
    if self.define.GrayType.Switch1 == closetype then
      timetext_switch1:SetText("(" .. time .. "s)")
    elseif self.define.GrayType.ReStart == closetype then
      timetext_restart:SetText("(" .. time .. "s)")
    end
    self:SetBtnGray_UI(self.define.GrayType.Switch1, false)
    self:SetBtnGray_UI(self.define.GrayType.ReStart, false)
  end
end

function CloudServerManagementView:UpdatePage4DetailAll_UI(roomDesc)
  print("UpdatePage4DetailAll_UI", roomDesc)
  if roomDesc then
    if roomDesc.room_type then
      local detailIcon = self:GetChild("Icon", self.page4detail)
      detailIcon:SetTexUV(self.define.t_LevelConfig[roomDesc.room_type].texture)
    end
    local text2 = self:GetChild("Text2", self.page4detail)
    local text3 = self:GetChild("Text3", self.page4detail)
    local text4 = self:GetChild("Text4", self.page4detail)
    self:UpdatePage4DetailState_UI(roomDesc.op_stat, roomDesc.stat)
    if roomDesc.expire_time then
      local lefttime = roomDesc.expire_time - getServerTime()
      local stringtext
      if lefttime <= 0 then
        stringtext = GetS(9755) .. "#cff723a" .. ConvertTimeToUnitFormat(lefttime, 5, 2)
        self:UpdatePage4DetailState_UI(roomDesc.op_stat, 0)
      else
        stringtext = GetS(9755) .. ConvertTimeToUnitFormat(lefttime, 5, 2)
      end
      text2:SetText(stringtext)
    end
    if roomDesc.player_max then
      local player_count = roomDesc.player_count or 0
      local stringtext = GetS(9754) .. "(" .. player_count .. "/" .. roomDesc.player_max .. ")"
      text3:SetText(stringtext)
    end
    if roomDesc.init_time then
      local stringtext = GetS(9756) .. os.date("%Y.%m.%d", roomDesc.init_time)
      text4:SetText(stringtext)
    end
  end
end

function CloudServerManagementView:UpdatePage4DetailState_UI(close_stat, stat)
  local text1 = self:GetChild("Text1", self.page4detail)
  local neticon = self:GetChild("NetIcon", self.page4detail)
  if close_stat and self.define.Op_Stat.Closing == close_stat then
    text1:SetText(GetS(9750) .. self.define.StatConfig.Closing.color .. GetS(9752))
    neticon:SetTexUV(self.define.StatConfig.Closing.texture)
    self:SetBtnGray_UI(self.define.GrayType.Switch1, false)
    self:SetBtnGray_UI(self.define.GrayType.ReStart, false)
  elseif stat and stat == 1 then
    text1:SetText(GetS(9750) .. self.define.StatConfig.Open.color .. GetS(9751))
    neticon:SetTexUV(self.define.StatConfig.Open.texture)
    self:SetBtnGray_UI(self.define.GrayType.Switch1, true)
    self:SetBtnGray_UI(self.define.GrayType.ReStart, true)
  elseif stat and stat == 0 then
    text1:SetText(GetS(9750) .. self.define.StatConfig.Close.color .. GetS(9753))
    neticon:SetTexUV(self.define.StatConfig.Close.texture)
    self:SetBtnGray_UI(self.define.GrayType.Switch1, true)
    self:SetBtnGray_UI(self.define.GrayType.ReStart, false)
  end
end

function CloudServerManagementView:UpdateRepairState_UI(stat)
  local repairIcon = self:GetChild("RepairIcon", self.page4detail)
  if stat then
    repairIcon:Show()
  else
    repairIcon:Hide()
  end
end

function CloudServerManagementView:SetAutoPaySwitch(state)
  local page = self:GetChild("Page4", self.pageList)
  local switch = self:GetChild("AutoPay", page)
  local point = self:GetChild("Point", switch)
  local desc = self:GetChild("Desc", switch)
  local bkg = self:GetChild("Bkg", switch)
  if state then
    desc:SetText(GetS(21742))
    point:SetPoint("right", switch:GetName(), "right", 0, 0)
    bkg:Show()
  else
    desc:SetText(GetS(21743))
    point:SetPoint("left", switch:GetName(), "left", 0, 0)
    bkg:Hide()
  end
end

function CloudServerManagementView:GetRoomPageNameEditText()
  return self.roomPageNameEdit:GetText()
end

function CloudServerManagementView:GetRoomPageDescEditText()
  return self.roomPageDescEdit:GetText()
end

function CloudServerManagementView:EnabledNameEdit(enable)
  self.roomPageNameEdit:enableEdit(enable)
end

function CloudServerManagementView:EnabledDescEdit(enable)
  self.roomPageDescEdit:enableEdit(enable)
end

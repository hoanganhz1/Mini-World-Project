local MailDetailView = Class("MailDetailView", ClassList.UIBaseView)

function MailDetailView:Create(param)
  return ClassList.MailDetailView.new(param)
end

function MailDetailView:Init(param)
  self.super:Init(param)
end

function MailDetailView:InitView()
  self.report_view_type = 1
end

function MailDetailView:Refresh()
  self.widgets.btn_vftCode:setVisible(false)
  self.widgets.btn_vftCode:setTitle(self.define.VTFCODE_BUTTON_STATE.SHOW_VFTCODE)
  self.widgets.listview_reward:setVisible(false)
  self.widgets.listview_reward:setVirtual()
  self.widgets.btn_bigThumbnail:setVisible(false)
  self.widgets.listview_thumbnail:setVirtual()
  self:UpdateCurMailContent()
  self:SetNextMailButtonVisible(GetMailIndex(GetCurMailIdx() + 1) ~= nil)
  self:SetPreMailButtonVisible(GetMailIndex(GetCurMailIdx() - 1) ~= nil)
  local maildata = GetCurMail()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "MailPop", "view", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = GetSelectMailType(),
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id,
    standby6 = nil,
    standby7 = self.report_view_type
  })
  self.report_view_type = 0
end

function MailDetailView:OnViewMailContentClick()
  if not self.mailContentExtStr or self.mailContentExtStr == "" then
    return
  end
  local curMail = GetCurMail()
  if self.mailContentExtStr == "connoisseur_ins" then
    getglobal("ConnoisseurHelpFrame"):Show()
  elseif curMail.jump_to == "463" then
    global_jump_ui(99, GetInst("WorkSpaceDataManager"):GetRuleUrl())
  end
end

function MailDetailView:ThumbnailTableCellAtIndex(comp, idx, obj, maildata)
  if not maildata then
    return
  end
  if not maildata.extraImages or not maildata.extraImages[idx] then
    return
  end
  local cell = tolua.cast(obj, "miniui.GButton")
  if not cell or tolua.isnull(cell) then
    return
  end
  local img_bigPic = cell:getChild("img_bigPic")
  local lbl_desc = cell:getChild("lbl_desc")
  lbl_desc:setVisible(false)
  MailDownloadIconPng(maildata.extraImages[idx], maildata.id, function(szFilepath)
    if not MiniUI_Mail.IsShown() then
      return
    end
    img_bigPic:setURL(szFilepath)
  end)
end

function MailDetailView:RefreshVFTCodeVisible(maildata)
  if self.widgets.btn_vftCode:getTitle() == self.define.VTFCODE_BUTTON_STATE.SHOW_VFTCODE then
    self.widgets.lbl_text:setText(maildata.content)
    self.widgets.btn_vftCode:setTitle(self.define.VTFCODE_BUTTON_STATE.HIDE_VFTCODE)
  else
    local content = ConverVerificationCodeToAsterisk(maildata.verify_code, maildata.content)
    self.widgets.lbl_text:setText(content)
    self.widgets.btn_vftCode:setTitle(self.define.VTFCODE_BUTTON_STATE.SHOW_VFTCODE)
  end
end

function MailDetailView:UpdateCurMailContent(excuteMail)
  if #GetCurMailList() == 0 then
    return
  end
  local maildata = excuteMail or GetCurMail()
  local desc = GetMailDesc(maildata)
  local strContent = desc.strContent
  strContent, self.mailContentExtStr = GenerateUBBStr_old(strContent)
  local fontColor = {
    61,
    69,
    70
  }
  self.widgets.lbl_text:setText(strContent)
  self:UpdateCurMailButtonState(maildata)
  local items = maildata.items
  self.widgets.listview_reward:setVisible(0 < #maildata.items)
  self.widgets.listview_reward:setNumItems(#maildata.items)
  if maildata.extraImages ~= nil and next(maildata.extraImages) ~= nil then
    self.widgets.lbl_picTitle:setText("\233\151\174\233\162\152\229\155\190\231\137\135\229\177\149\231\164\186\239\188\154[color=#c1ec832](\231\130\185\229\135\187\229\155\190\231\137\135\230\148\190\229\164\167\230\152\190\231\164\186)[/color]")
    self.widgets.lbl_picTitle:setColor(fontColor)
    self.widgets.lbl_picTitle:setVisible(true)
    self.widgets.listview_reward:setTouchable(false)
    self.widgets.listview_thumbnail:setVisible(true)
    self.widgets.listview_thumbnail:setNumItems(#maildata.extraImages)
  else
    self.widgets.lbl_picTitle:setVisible(false)
    self.widgets.listview_thumbnail:setVisible(false)
    self.widgets.listview_reward:setTouchable(true)
  end
  if self.widgets.listview_reward:isVisible() then
    self.widgets.img_bigPic:setVisible(false)
    self.widgets.listview_thumbnail:setVisible(false)
  elseif self.widgets.listview_thumbnail:isVisible() then
    self.widgets.img_bigPic:setVisible(false)
  end
  if not mailservice.USE_DEBUG_DATA then
    MailCommentViewStandReport(maildata, "MailCard", "view", true)
    MailCommentViewStandReport(maildata, "Check", "view", true)
    if self.widgets.btn_goto:isVisible() then
      MailJumpStandReport(maildata, "JumpButton", "view", true, self.widgets.btn_goto:getTitle())
    end
    if self.widgets.btn_take:isVisible() then
      MailCommentViewStandReport(maildata, "GetButton", "view", true)
    end
  end
end

function MailDetailView:SetBigThumbnailVisible(bView)
  self.widgets.btn_bigThumbnail:setVisible(bView)
end

function MailDetailView:SetBigThumbnailIcon(szFilepath)
  self.widgets.btn_bigThumbnail:setURL(szFilepath)
end

function MailDetailView:RewardTableCellAtIndex(comp, idx, obj, maildata)
  if not maildata then
    return
  end
  local item = maildata.items[idx]
  if not item then
    return
  end
  local cell = tolua.cast(obj, "miniui.GComponent")
  if not cell or tolua.isnull(cell) then
    return
  end
  local img_icon = cell:getChild("img_icon")
  local img_iconChip = cell:getChild("img_iconChip")
  local lbl_num = cell:getChild("lbl_num")
  MiniuiSetItemIcon(item.id, img_icon)
  local itemDef = ItemDefCsv:get(item.id)
  img_iconChip:setVisible(itemDef and itemDef.Chip == 1 or false)
  local ctrl_reward_state = cell:getController("reward_state")
  if maildata.have_taken then
    ctrl_reward_state:setSelectedIndex(self.define.REWARD_STATE.ALREADY_GET)
  else
    ctrl_reward_state:setSelectedIndex(self.define.REWARD_STATE.NOT_GET)
  end
  lbl_num:setText("x" .. item.count)
end

function MailDetailView:GetGoToButtonTitle(maildata)
  if not maildata then
    return
  end
  local gotoTitle = ""
  local goto2Title = ""
  local j_ = tonumber(maildata.jump_to)
  if maildata.jump_to and maildata.jump_to ~= "" and j_ ~= 0 then
    if maildata.jump_to == 19 or maildata.jump_to == "19" then
      gotoTitle = GetS(1256)
    elseif maildata.jump_to == "460" then
      gotoTitle = GetS(60029)
      goto2Title = GetS(4994)
    elseif maildata.jump_to == "461" or maildata.jump_to == "462" or maildata.jump_to == "466" then
      gotoTitle = GetS(3034)
    elseif maildata.jump_to == "463" then
      gotoTitle = GetS(4756)
      goto2Title = GetS(4994)
    elseif maildata.jump_to == "464" or maildata.jump_to == "465" then
    elseif maildata.jump_name and maildata.jump_name ~= "" then
      gotoTitle = maildata.jump_name
    else
      gotoTitle = GetS(4084)
    end
  else
  end
  if IsFriendGiftOperaMailType(maildata.type) and GetInst("ShopService"):FindWantGiftMailID(maildata.id) then
    gotoTitle = GetS(30293)
  end
  return gotoTitle, goto2Title
end

function MailDetailView:UpdateCurMailButtonState(maildata)
  self.widgets.lbl_limit:setVisible(false)
  self.widgets.btn_goto:setGrayed(false)
  self.widgets.btn_goto:setTouchable(true)
  self.widgets.btn_goto2:setVisible(false)
  self.widgets.btn_switch:setVisible(false)
  local j_ = tonumber(maildata.jump_to)
  if maildata.jump_to and maildata.jump_to ~= "" and j_ ~= 0 then
    self.widgets.btn_goto:setVisible(true)
    if maildata.jump_to == 19 or maildata.jump_to == "19" then
      self.widgets.btn_goto:setTitle(GetS(1256))
      self.widgets.btn_goto:setGrayed(getExpert().stat == 2)
    elseif maildata.jump_to == "460" then
      self.widgets.btn_goto:setTitle(GetS(60029))
      self.widgets.btn_goto2:setVisible(true)
      self.widgets.btn_goto2:setTitle(GetS(4994))
    elseif maildata.jump_to == "461" or maildata.jump_to == "462" or maildata.jump_to == "466" then
      self.widgets.btn_goto:setTitle(GetS(3034))
    elseif maildata.jump_to == "463" then
      self.widgets.btn_goto:setTitle(GetS(4756))
      self.widgets.btn_goto2:setVisible(true)
      self.widgets.btn_goto2:setTitle(GetS(4994))
    elseif maildata.jump_to == "464" or maildata.jump_to == "465" then
      self.widgets.btn_goto:setVisible(false)
    elseif maildata.jump_name and maildata.jump_name ~= "" then
      self.widgets.btn_goto:setTitle(maildata.jump_name)
    else
      self.widgets.btn_goto:setTitle(GetS(4084))
    end
  else
    self.widgets.btn_goto:setVisible(false)
  end
  local hasTaken = false
  local loader = self.widgets.btn_take:getChild("loader")
  if 0 < #maildata.items and _G.check_use_new_server() then
    self.widgets.btn_take:setVisible(true)
    if maildata.have_taken then
      self.widgets.btn_take:setTitle(GetS(3484))
    else
      hasTaken = true
      self.widgets.btn_take:setTitle(GetS(4083))
    end
  else
    self.widgets.btn_take:setTitle(GetS(3484))
  end
  if IsFriendGiftOperaMailType(maildata.type) then
    self.widgets.btn_take:setVisible(true)
    self.widgets.btn_goto:setVisible(true)
    if GetInst("ShopService"):FindWantGiftMailID(maildata.id) then
      self.widgets.btn_take:setTitle(GetS(3484))
      self.widgets.btn_goto:setTitle(GetS(30293))
      self.widgets.btn_goto:setGrayed(true)
      self.widgets.btn_goto:setTouchable(false)
    else
      self.widgets.btn_take:setTitle(GetS(30197))
      self.widgets.btn_goto:setTitle(GetS(30196))
      self.widgets.lbl_limit:setVisible(true)
      self.widgets.btn_switch:setVisible(true)
      local receivelimitdays = 0
      if g_enum_comm.email_comm_type.wantgift == tonumber(maildata.type) then
        receivelimitdays = ns_shop_config2 and ns_shop_config2.demand_skin_conf and ns_shop_config2.demand_skin_conf.hide_demand or 0
      elseif g_enum_comm.email_comm_type.vipcard_demand == tonumber(maildata.type) then
        receivelimitdays = ns_shop_config2 and ns_shop_config2.VipSystemConfig and ns_shop_config2.VipSystemConfig.Open_vipgift.hide_demand or 0
      elseif g_enum_comm.email_comm_type.demandItem == tonumber(maildata.type) then
        local jsonData = DecodeMailData(maildata.ctx, true)
        if jsonData then
          receivelimitdays = GetInst("MallGiveDataMgr"):GetConfigByFriendGiftType(jsonData.giftType).hide_demand or 0
        end
      end
      self.widgets.lbl_limit:setText(GetS(30294, receivelimitdays))
    end
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.mapReportResult == tonumber(maildata.type) then
    self.widgets.btn_goto:setVisible(true)
    self.widgets.btn_goto:setTitle(GetS(192008))
    self.widgets.btn_goto2:setVisible(true)
    self.widgets.btn_goto2:setTitle(GetS(10615))
    if getServerTime() - maildata.create_time > 604800 then
      self.widgets.btn_goto2:setGrayed(true)
      self.widgets.btn_goto2:setTouchable(false)
    else
      self.widgets.btn_goto2:setGrayed(false)
      self.widgets.btn_goto2:setTouchable(true)
    end
    local jsonData = DecodeMailData(maildata.ctx)
    if jsonData.content_type == 0 then
      self.widgets.btn_goto:setVisible(false)
      self.widgets.btn_goto2:setVisible(false)
    elseif jsonData.content_type == 1 then
      self.widgets.btn_goto2:setVisible(false)
    end
  end
  if g_enum_comm.email_comm_type.feedback == tonumber(maildata.type) then
    self.widgets.btn_goto:setVisible(true)
    self.widgets.btn_goto:setTitle(GetS(181023))
  end
  if maildata.jump_to == "460" or maildata.jump_to == "463" then
    self.widgets.btn_take:setVisible(false)
  end
  if maildata.image and maildata.image ~= "" then
    self.widgets.img_bigPic:setHeight(115)
    self.widgets.img_bigPic:setVisible(true)
    self.widgets.img_bigPic:setCustomData(maildata.image)
    MailDownloadIconPng(maildata.image, maildata.id, function(szFilepath)
      if not MiniUI_Mail.IsShown() then
        return
      end
      if tolua.isnull(self.widgets.img_bigPic) then
        return
      end
      self.widgets.img_bigPic:setURL(szFilepath)
    end)
  else
    self.widgets.img_bigPic:setVisible(false)
    self.widgets.img_bigPic:setHeight(0)
  end
  if maildata.verify_code and maildata.verify_code ~= "" then
    self.widgets.btn_vftCode:setVisible(true)
  else
    self.widgets.btn_vftCode:setVisible(false)
  end
  if self.widgets.btn_switch:isVisible() then
    self.widgets.comp_menu:setX(self.define.COMP_MENU.POSX2)
  else
    self.widgets.comp_menu:setX(self.define.COMP_MENU.POSX1)
  end
  if maildata.extraImages and #maildata.extraImages > 5 then
    self.widgets.comp_menu:setY(self.define.COMP_MENU.POSY_DOWN)
  else
    self.widgets.comp_menu:setY(self.define.COMP_MENU.POSY_UP)
  end
  NewRedDotMgr:UpdateUI(self.widgets.btn_take, NewRedDotConst.E_RedDotType.RedDot, hasTaken and 1 or 0)
end

function MailDetailView:IsCheckboxSelected()
  return self.widgets.btn_switch:isSelected()
end

function MailDetailView:SetPreMailButtonVisible(bView)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_SetPreBtnVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", bView))
end

function MailDetailView:SetNextMailButtonVisible(bView)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_SetNextBtnVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", bView))
end

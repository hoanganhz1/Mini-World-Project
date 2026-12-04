mailservice = {
  mails = {},
  mailsSystem = {},
  mailsFriend = {},
  pullingMails = false,
  isOneKeyTakeMail = false,
  isOneKeyDelMail = false,
  MAIL_TYPE = {MAIL_SYSTEM = 1, MAIL_FRIEND = 2},
  MAIL_CONTENT_REWARD_ITEM_MAX_NUM = 14,
  curMailIndex = 0,
  curSelMailType = 1,
  desc = {},
  USE_DEBUG_DATA = false,
  WRITE_PATH_FORMAT = "G:/miniw/mailData/%s",
  MAX_REWARD_NUM = 6
}

function ResetMailData()
  mailservice.mails = {}
  mailservice.mailsSystem = {}
  mailservice.mailsFriend = {}
end

function DecodeMailData(strEncode, isBase64)
  local content = ns_http.func.url_decode(strEncode)
  if not content or content == "" then
    return {}
  end
  if isBase64 then
    content = ns_http.func.base64_decode(content)
  end
  local data = JSON:decode(content)
  return data
end

local function CreateMailRequest(_server, _path)
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = ""
  }
  builder.__index = builder
  
  function builder:addparam(name, value, url_escape)
    if #self.authparams > 0 then
      self.url = self.url .. "&"
      self.authparams = self.authparams .. "&"
    else
      self.url = self.url .. "?"
    end
    if url_escape then
      self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
    else
      self.url = self.url .. name .. "=" .. value
    end
    self.authparams = self.authparams .. name .. "=" .. value
    return self
  end
  
  function builder:finish()
    local md5 = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
    self.url = self.url .. "&auth=" .. md5
    return self.url
  end
  
  function builder:finishwithoutauth()
    return self.url
  end
  
  return builder
end

local function GetMailMobileOS()
  local mobile_os = -1
  if GetClientInfo():isPC() then
    mobile_os = 3
  elseif GetClientInfo():isAndroid() then
    mobile_os = 1
  elseif GetClientInfo():isApple() then
    mobile_os = 2
  end
  return mobile_os
end

local function GetMailCreatorFlag()
  SynloadDeveloperInfo()
  local CreateLevel = getCreateLevel()
  local uin = tonumber(AccountManager:getUin())
  if CreateLevel ~= -1 and uin then
    return "&creator=" .. (CreateLevel + 365) * uin
  end
  return nil
end

function ReqGetMailList(mailType)
  GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(1, getServerTime())
  GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(2, getServerTime())
end

function TransferMsgToMailDataList()
  ResetMailData()
  local msgList = GetInst("MessageCenterDataMgr"):GetChannelMsgData(GetSelectMailType())
  if not msgList or not msgList.msg_ids then
    return
  end
  for msgID, msgData in pairs(msgList.msg_ids) do
    if msgData.detail then
      local mail = CreateNewMailData(msgData.detail)
      table.insert(mailservice.mails, mail)
    end
  end
end

function CreateMailData(src)
  local mail = {
    id = src.id or -1,
    title = src.title or "",
    content = src.body or "",
    create_time = src.send_time or 0,
    end_time = src.end_time or 0,
    have_read = false,
    have_taken = false,
    items = {},
    jump_to = src.jump_to or nil,
    isImportant = src.important == 1,
    type = src.type or 0,
    sender = src.sender or "",
    image = src.image or nil,
    image_jump_to = src.image_jump_to or nil,
    from = src.from or nil,
    unique_id = src.unique_id or -1,
    jump_name = src.jump_name or "",
    ctx = src.ctx or "",
    extraImages = JSON:decode(src.extraImages or "")
  }
  ParseMailMultiLangContent(mail, src.loadstringId)
  ParseMailAttachs(mail, src.attach)
  ParseVerifyCode(mail)
  return mail
end

function CreateNewMailData(src)
  DealMsgDataMultilingual(src)
  local mail = {
    id = src.id or -1,
    title = src.title or "",
    content = src.content or "",
    create_time = src.createtime or 0,
    recv = src.recv,
    have_read = src.status == 1 or src.status == 3,
    have_taken = src.status == 2 or src.status == 3,
    items = {},
    isImportant = src.important == 1,
    channel = src.channel
  }
  if src.extra then
    mail.end_time = src.expiretime or src.extra.end_time or 0
    mail.ctx = src.extra.ctx or ""
    mail.from = src.extra.from
    mail.type = tonumber(src.extra.type) or 0
    mail.unique_id = src.extra.unique_id
    mail.sender = src.extra.sender
    mail.image = src.extra.jump.image
    mail.jump_name = src.extra.jump.jump_name
    mail.jump_to = src.extra.jump.jump_to
    mail.jump_type = src.extra.jump.jump_type
    mail.title = src.extra.title ~= "" and src.extra.title or src.title
    mail.content = src.extra.body ~= "" and src.extra.body or src.content
    mail.image_jump_to = src.extra.jump.image_jump_to
    mail.image_jump_type = src.extra.jump.image_jump_type
    mail.extraImages = JSON:decode(src.extra.extraImages or ""), ParseMailMultiLangContent(mail, src.extra.loadstringId)
    ParseMailAttachs(mail, src.extra.attach)
    ParseVerifyCode(mail)
  end
  print("[CreateNewMailData]create new data:", mail)
  return mail
end

function ParseMailMultiLangContent(mail, loadstringId)
  if not loadstringId then
    return
  end
  local stringIds = StringSplit(loadstringId, ",")
  if stringIds and type(stringIds) == "table" and 2 <= #stringIds then
    mail.title = GetS(tonumber(stringIds[1]))
    if 2 < #stringIds then
      local left_ = {}
      for m = 3, #stringIds do
        if string.sub(stringIds[m], 1, 5) == "GetS_" then
          left_[#left_ + 1] = GetS(string.sub(stringIds[m], 6, -1))
        else
          left_[#left_ + 1] = stringIds[m]
        end
      end
      Log("mail content1")
      local org_str_ = GetS(tonumber(stringIds[2]))
      if string.find(org_str_, "@1") then
        mail.content = GetS(tonumber(stringIds[2]), unpack(left_))
      else
        mail.content = string.format(org_str_, unpack(left_))
      end
    else
      Log("mail content2")
      mail.content = GetS(tonumber(stringIds[2]))
    end
  end
end

function ParseMailAttachs(mail, attach)
  if not attach then
    return
  end
  for j = 1, #attach do
    local itemsrc = attach[j]
    if itemsrc.num > 0 and 0 < itemsrc.id then
      table.insert(mail.items, {
        id = itemsrc.id,
        count = itemsrc.num
      })
    end
  end
end

function ParseVerifyCode(mail)
  if mail.ctx == "" then
    return
  end
  local url_decode_ctxStr = ns_http.func.url_decode(mail.ctx)
  local ctxData = JSON:decode(url_decode_ctxStr)
  if ctxData and ctxData.verify_code then
    mail.verify_code = ctxData.verify_code
  end
end

function SetMailReaded(mail)
  if not (not mailservice.USE_DEBUG_DATA and mail) or not CheckUinLogin() then
    return
  end
  if CheckSendMailReaded(mail) then
    return
  end
  mail.have_read = true
  GetInst("MessageCenterDataMgr"):SetChannelMsgRead(mail.channel, mail.id)
  GetInst("MessageCenterDataMgr"):RequestMailRead(mail.channel, {
    mail.id
  }, RespSetMailReaded)
end

function RespSetMailReaded(ret)
  if not ret or ret.ret ~= 0 then
    return
  end
end

function DeleteMail(index)
  Log("DeleteMail index=" .. index)
  local mail = GetMailIndex(index)
  if not mail then
    Log("mail not exist:index=" .. index)
    return
  end
  if mail.items and #mail.items > 0 and not mail.have_taken then
    ShowGameTipsWithoutFilter(GetS(21004), 3)
    return
  end
  if mail.id and mail.image then
    local szFilepath = g_download_root .. "mailImage_" .. mail.id .. trimUrlFile(mail.image) .. "_"
    if gFunc_isFileExist(szFilepath) then
      gFunc_deleteStdioFile(szFilepath)
    end
  end
  if mail.id and mail.extraImages ~= nil then
    for i, v in ipairs(mail.extraImages) do
      local image = v
      local szFilepath = g_download_root .. "mailImage_" .. mail.id .. trimUrlFile(image) .. "_"
      if gFunc_isFileExist(szFilepath) then
        gFunc_deleteStdioFile(szFilepath)
      end
    end
  end
  GetInst("ShopService"):RemoveWantGiftMailID(mail.id)
  MailFrameSendStatistics(mail, 4)
  Log("mail.id=" .. mail.id)
  for k, v in pairs(mailservice.mails) do
    if v.id == mail.id then
      table.remove(mailservice.mails, k)
      break
    end
  end
  ClassifyMailList()
  if not mail.have_read then
    SetMailReaded(mail)
  end
  GetInst("MessageCenterDataMgr"):RequestChannelMsgDelete(mail.channel, {
    mail.id
  }, nil, function(ret)
    local errCode
    local str = ""
    if ret then
      if ret.ret == ErrorCode.OK then
        str = "success"
      else
        errCode = ret.result
        str = "failed"
      end
    end
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "Delete", str, {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
      standby2 = nil,
      standby3 = nil,
      standby4 = GetMailTitle(mail),
      standby5 = mail.id,
      standby6 = nil,
      standby7 = mailservice.isOneKeyDelMail and 1 or 0,
      standby8 = errCode
    })
    if not ret or ret.ret ~= 0 then
      return
    end
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateMailList", MNSandbox.SandboxContext())
  end)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_Delete", MNSandbox.SandboxContext())
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "Delete", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = nil,
    standby3 = nil,
    standby4 = GetMailTitle(mail),
    standby5 = mail.id,
    standby6 = nil,
    standby7 = mailservice.isOneKeyDelMail and 1 or 0
  })
  MailCommentViewStandReport(mail, "Delete", "click", true)
end

local msgCodeInit = false

local function RegistMsgCodeForMail()
  if not msgCodeInit and RegistMsgCode then
    RegistMsgCode(SystemEnum.MailService, nil, {
      [120260] = {
        msgId = 55779,
        desc = "\233\130\174\228\187\182\229\183\178\232\191\135\230\156\159\239\188\140\230\151\160\230\179\149\233\162\134\229\143\150"
      }
    })
    msgCodeInit = true
  end
end

function TakeMailItems(mail)
  Log("TakeMailItems id=" .. mail.id)
  if #mail.items > 0 and not mail.have_taken then
    local rewardList = {}
    for i = 1, #mail.items do
      if _G.check_use_new_server() then
        local itemDef = ItemDefCsv:get(mail.items[i].id)
        if itemDef then
          table.insert(rewardList, itemDef.ID)
        end
      end
    end
    if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(rewardList) then
      print("\228\187\147\229\186\147\229\183\178\230\187\161")
      mailservice.isOneKeyTakeMail = false
      StashIsFullTips()
      return
    end
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "Receive", "click", {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
      standby2 = nil,
      standby3 = nil,
      standby4 = GenerateUBBStr_old(GetMailTitle(mail)),
      standby5 = mail.id,
      standby6 = nil
    })
    RegistMsgCodeForMail()
    GetInst("MessageCenterDataMgr"):RequestMailAttachments(GetSelectMailType(), {
      mail.id
    }, function(ret, userdata)
      print("lwtaoP RequestMailAttachments ", ret)
      if ret and ret.ret == ErrorCode.OK then
        mail.have_taken = true
        local idInfos = ret.data[mail.id]
        if not idInfos or not next(idInfos) then
          idInfos = userdata or {}
        end
        if not idInfos then
          return
        end
        local list = {}
        for i = 1, #idInfos do
          list[#list + 1] = idInfos[i]
        end
        if 0 < #list then
          local total_reward_items = {}
          for i = 1, #list do
            local item = list[i]
            table.insert(total_reward_items, {
              id = item.id,
              num = item.num
            })
            UpdateActivityRewardListByItemid(item.id)
          end
          local rewardMgr = GetInst("RewardMgr")
          if rewardMgr then
            local rewardList = {}
            rewardList.title = GetS(4090)
            rewardList.data = total_reward_items
            rewardMgr:PushReward(rewardList, rewardMgr:GetDataTypeEnum().mail_items)
          end
          GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "Receive", "success", {
            standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
            standby2 = nil,
            standby3 = nil,
            standby4 = GenerateUBBStr_old(GetMailTitle(mail)),
            standby5 = mail.id,
            standby6 = nil
          })
        end
        SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_MailDetail_Refresh", MNSandbox.SandboxContext())
        SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnTakeMailItems", MNSandbox.SandboxContext())
      else
        local code_ = ret and ret.ret
        ShowMsgCodeTips(SystemEnum.MailService, code_, nil, code_)
        GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "Receive", "failed", {
          standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
          standby2 = nil,
          standby3 = nil,
          standby4 = GenerateUBBStr_old(GetMailTitle(mail)),
          standby5 = mail.id,
          standby6 = nil,
          standby7 = ret.ret
        })
      end
    end, mail.items)
  end
end

local JumpToFucntion = {
  [1] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.mounts)
  end,
  [2] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.skinLib)
  end,
  [3] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    if GetInst("GeniusMgr"):IsOpenGeniusSys() then
      ShopJumpTabView(shoptabDta.skinLib)
    else
      ShopJumpTabView(shoptabDta.role)
    end
  end,
  [4] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.item)
  end,
  [5] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
  end,
  [6] = function()
    JumpToHomeChest()
  end,
  [7] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("LoginReward")
  end,
  [8] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("GetMiniBeanReward")
  end,
  [9] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("ActivationCodeReward")
  end,
  [10] = function()
    JumpToMiniWorks()
    MiniworksGotoLabel(7)
  end,
  [11] = function()
    JumpToMultiplayer()
  end,
  [12] = function()
    JumpToChat()
    InteractiveBtn_OnClick()
  end,
  [13] = function()
    getglobal("FeedBackFrame"):Show()
  end,
  [14] = function()
    JumpToPlayerCenter()
  end,
  [19] = function()
    if getExpert().stat == 2 then
      ShowGameTipsWithoutFilter(GetS(1280), 3)
      return
    else
      OpenQuestionnaireFrame("connoisseur", 20)
    end
  end,
  [20] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.prizeDraw)
  end,
  [26] = function()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.skinLib)
  end,
  [48] = function()
    GongNengFrameActivityGNBtn_OnClick()
    OpenActivityFrame()
    ActivitBtnFunc("WeekendGift", false, {showInActivityFrame = true, from = "mail"})
  end,
  [460] = function(workSpaceId, accept)
    if GetInst("WorkSpaceDataManager") then
      GetInst("WorkSpaceDataManager"):ReqConfirmInvite(tonumber(workSpaceId), accept)
    end
  end,
  [463] = function(accept)
    if accept == 0 then
      GetInst("WorkSpaceDataManager"):ReqConfirmVipInvite(accept)
    else
      GetInst("WorkSpaceDataManager"):gotoWebCheckVipInvite()
    end
  end
}

function DoMailJump(mail, junmptype)
  local jump_to
  local community = 0
  if junmptype == 0 then
    jump_to = mail.jump_to
  elseif junmptype == 1 then
    jump_to = mail.image_jump_to
  end
  if jump_to == "" then
    return
  end
  if type(jump_to) == "string" and #jump_to < 8 then
    local j_ = tonumber(jump_to)
    if j_ and 0 < j_ then
      jump_to = j_
    end
  end
  MiniLog("sundy----->>>DoMailJump", junmptype, table.tostring(mail), gDebugTraceback())
  if type(jump_to) == "number" then
    if mail and mail.unique_id then
      if jump_to == 19 then
        if JumpToFucntion[jump_to] then
          JumpToFucntion[jump_to]()
        end
      elseif jump_to == 460 then
        if JumpToFucntion[jump_to] then
          JumpToFucntion[jump_to](mail.jump_name, 1)
        end
      elseif jump_to == 463 then
        JumpToFucntion[jump_to]()
      elseif jump_to == 48 then
        JumpToFucntion[jump_to]()
      elseif jump_to == 466 then
        global_jump_ui(462)
      elseif jump_to == 467 then
        WWW_file_map_homepage()
        global_jump_ui(jump_to)
      else
        global_jump_ui(jump_to)
      end
      MailFrameSendStatistics(mail, junmptype == 1 and 6 or 5, jump_to)
    elseif JumpToFucntion[jump_to] then
      JumpToFucntion[jump_to]()
    end
    GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
  elseif type(jump_to) == "string" then
    if string.find(jump_to, "http") then
      global_jump_ui(99, jump_to)
    elseif string.find(jump_to, "comment") then
      if isEnableNewCommonSystem and isEnableNewCommonSystem() then
        GetInst("CommentSystemInterface"):MailJump(jump_to)
      end
    else
      community = 23
      global_jump_ui(23, jump_to)
    end
    if mail and mail.unique_id then
      if community == 23 then
        MailFrameSendStatistics(mail, junmptype == 1 and 6 or 5, 23)
      else
        MailFrameSendStatistics(mail, junmptype == 1 and 6 or 5, 99)
      end
    end
  end
end

function MailJumpStandReport(maildata, sid, eventCode, needExtra, btnGoText)
  maildata = maildata or GetCurMail()
  if not maildata then
    return
  end
  local id = maildata.unique_id
  local name = maildata.title
  local jump_to = maildata.jump_to
  local jumpType = 1
  if type(jump_to) == "string" then
    jumpType = 2
  end
  standReportEvent(30, "MAIL_CONTENT", sid, eventCode, {
    standby1 = btnGoText,
    standby2 = jumpType,
    standby3 = id,
    button_state = name
  })
end

function RemoveOverdueMail()
  local curtime = os.time()
  print("kekeke RemoveOverdueMail", curtime, mailservice.mails)
  for i = #mailservice.mails, 1, -1 do
    if mailservice.mails[i].end_time > 0 and curtime > mailservice.mails[i].end_time then
      table.remove(mailservice.mails, i)
    end
  end
end

function SetCurMailIdx(idx)
  mailservice.curMailIndex = idx or 1
end

function GetCurMailIdx()
  return mailservice.curMailIndex
end

function GetCurMailList()
  local selectType = GetSelectMailType()
  if selectType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
    return mailservice.mailsSystem
  else
    return mailservice.mailsFriend
  end
end

function DoMailFeedBackJump(jsonData)
  if jsonData and type(jsonData) == "table" then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/feedback"
    })
    GetInst("MiniUIManager"):OpenUI("feedback", "miniui/miniworld/feedback", "feedbackAutoGen", {
      map_id = jsonData.map_id,
      seq = jsonData.seq
    })
  end
end

mailservice.isOneKeyTakeMail = false

function MailTemplateDeleteBtn_OnClick()
  local index = GetCurMailIdx()
  local curMail = GetCurMail()
  if curMail.isImportant then
    MessageBox(5, GetS(4035), function(btn)
      if btn == "left" then
        DeleteMail(index)
      end
    end)
    getglobal("MessageBoxFrame"):SetClientUserData(0, index)
    getglobal("MessageBoxFrame"):SetClientString("\229\136\160\233\153\164\233\130\174\228\187\182")
  else
    DeleteMail(index)
    ShowGameTipsWithoutFilter(GetS(3992), 3)
  end
end

function MailDownloadIconPng(url, id, callfunc)
  local tmpPath = g_download_root .. "mailImage_" .. id .. trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "mailImage_" .. id .. trimUrlFile(url) .. "_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    ns_http.func.downloadPng(url, tmpPath, nil, nil, function()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      callfunc(szFilepath)
    end)
  else
    callfunc(szFilepath)
  end
end

function MailFrameMailOneKeyTakeBtn_OnClick()
  if not mailservice.isOneKeyTakeMail then
    print("\231\130\185\229\135\187\228\186\134\230\140\137\233\146\174\228\184\128\233\148\174\233\162\134\229\143\150\230\137\128\230\156\137\233\153\132\228\187\182")
    MessageBox(5, GetS(21213))
    getglobal("MessageBoxFrame"):SetClientString("\228\184\128\233\148\174\233\162\134\229\143\150\230\137\128\230\156\137\233\153\132\228\187\182")
  end
end

function MailFrameMailOneKeyTakeBtn_OnClickCallback()
  print("\228\184\128\233\148\174\233\162\134\229\143\150\230\137\128\230\156\137\233\153\132\228\187\182\231\161\174\232\174\164\229\155\158\232\176\131")
  mailservice.isOneKeyTakeMail = true
  MailFrameMailOneKeyTakeContinue()
end

function MailFrameMailOneKeyTakeContinue()
  print("\231\187\167\231\187\173\233\162\134\229\143\150\233\153\132\228\187\1821")
  local mails = GetMailList()
  local excuteMail, index
  for i = 1, #mails do
    local aMail = mails[i]
    if not aMail.have_read then
      SetMailReaded(aMail)
    end
    if aMail.items and #aMail.items > 0 and not aMail.have_taken then
      excuteMail = aMail
      index = i
      break
    end
  end
  if excuteMail then
    MailFrameSendStatistics(excuteMail, 7)
    local id = excuteMail.unique_id
    local name = excuteMail.title
    if GetSelectMailType() == mailservice.MAIL_TYPE.MAIL_SYSTEM then
      MailAllReceiveStandReport(excuteMail, "MAIL_OFFICIALl_CONTENT", "AllReceive", "click")
    else
      MailAllReceiveStandReport(excuteMail, "MAIL_FRIEND_CONTENT", "AllReceive", "click")
    end
    print("\231\187\167\231\187\173\233\162\134\229\143\150\233\153\132\228\187\1822")
    TakeMailItems(excuteMail)
  else
    print("\229\129\156\230\173\162\233\162\134\229\143\150\233\153\132\228\187\182")
    mailservice.isOneKeyTakeMail = false
    UpdateMiniLobbyFrameMailRedTag()
  end
end

function MailAllReceiveStandReport(maildata, cid, sid, eventCode)
  maildata = maildata or GetCurMail()
  if not maildata then
    return
  end
  local id = maildata.unique_id
  local name = maildata.title
  local mailType = tonumber(maildata.type) or 0
  local numJump = tonumber(maildata.jump_to)
  if type(numJump) == "number" and 460 <= numJump and numJump <= 466 then
    mailType = g_enum_comm.email_comm_type.workSpace or 20
  end
  local ct = getServerTime() - maildata.create_time
  standReportEvent(30, cid, sid, eventCode, {
    standby1 = mailType,
    button_state = name,
    standby2 = ct,
    standby3 = id
  })
end

function MailFrameMailOneKeyDeleteBtn_OnClick()
  local isNeedDelete = false
  local mails = GetMailList()
  for i = 1, #mails do
    if CheckSendMailReaded(mails[i]) then
      isNeedDelete = true
      break
    end
  end
  if isNeedDelete then
    print("\231\130\185\229\135\187\228\186\134\229\136\160\233\153\164\229\183\178\232\175\187\233\130\174\228\187\182")
    MessageBox(5, GetS(181013), function(btn)
      local selectType = GetSelectMailType()
      if btn == "right" then
        if selectType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
          standReportEvent(30, "MAIL_OFFICIALl_CONTENT", "DeleteInterface", "click", {standby1 = 2})
        else
          standReportEvent(30, "MAIL_FRIEND_CONTENT", "DeleteInterface", "click", {standby1 = 2})
        end
      elseif btn == "left" then
        MailFrameMailOneKeyDeleteBtn_OnClickCallback()
        if selectType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
          standReportEvent(30, "MAIL_OFFICIALl_CONTENT", "DeleteInterface", "click", {standby1 = 1})
        else
          standReportEvent(30, "MAIL_FRIEND_CONTENT", "DeleteInterface", "click", {standby1 = 1})
        end
      end
    end)
  else
    ShowGameTipsWithoutFilter(GetS(181014), 3)
  end
  if selectType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
    standReportEvent(30, "MAIL_OFFICIALl_CONTENT", "DeleteHasRead", "click")
  else
    standReportEvent(30, "MAIL_FRIEND_CONTENT", "DeleteHasRead", "click")
  end
end

function MailFrameMailOneKeyDeleteBtn_OnClickCallback()
  print("\229\136\160\233\153\164\229\183\178\232\175\187\233\130\174\228\187\182\231\161\174\232\174\164\229\155\158\232\176\131")
  MailFrameMailOneKeyDeleteContinue()
end

function MailFrameMailOneKeyDeleteContinue()
  print("\231\187\167\231\187\173\233\162\134\229\143\150\233\153\132\228\187\1821")
  mailservice.isOneKeyDelMail = true
  local mails = GetMailList()
  for i = #mails, 1, -1 do
    if CheckSendMailReaded(mails[i]) then
      DeleteMail(i)
    end
  end
  ShowGameTipsWithoutFilter(GetS(3992), 3)
end

function GetMailDataGiftName(jsonData)
  if jsonData.giftType == g_enum_comm.FriendGiftType.SPRAY_PAINT then
    local ID = jsonData.items[1].id
    local itemDef = ItemDefCsv:get(ID)
    if itemDef then
      return itemDef.Name
    end
    return ""
  end
  if jsonData.giftType == g_enum_comm.FriendGiftType.WEAPON_SKIN then
    local skinID = ItemUseSkinDefTools:getSkinIDByItemID(jsonData.items[1].id)
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(skinID)
    if weaponDef then
      return weaponDef.Name
    end
    return ""
  end
  if jsonData.giftType == g_enum_comm.FriendGiftType.CUSTOM_SKIN then
    local partModleList = {}
    for i, v in ipairs(jsonData.items) do
      local avatarModelID = ItemUseSkinDefTools:getAvatarModelIDByItemID(v.id)
      if avatarModelID then
        table.insert(partModleList, avatarModelID)
      end
    end
    local strs = {}
    for k, v in pairs(partModleList) do
      local modelDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
      local id = tonumber(modelDef.AstringID)
      local itemdef = ItemDefCsv:get(id) or {}
      local name = itemdef.Name
      local str = GetS(30321, 1, name or "")
      table.insert(strs, str)
    end
    if 0 < #strs then
      return table.concat(strs, ",")
    end
    return ""
  end
  if jsonData.giftType == g_enum_comm.FriendGiftType.ITEM_SPEC or jsonData.giftType == g_enum_comm.FriendGiftType.ITEM_SHOP then
    local itemid = jsonData.items[1].id
    local num = jsonData.items[1].num
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef then
      local str = GetS(30321, num, itemDef.Name)
      return str
    end
    return ""
  end
  return ""
end

function MailCheckboxIsSelect()
  local ret = false
  local resultObj = SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_IsCheckboxSelected", MNSandbox.SandboxContext())
  if resultObj:IsExecSuccessed() then
    ret = resultObj:GetData_Bool("isSelected")
  end
  return ret and 1 or 0
end

function MailFrameMailContTakeBtn_OnClick()
  local maildata = GetCurMail()
  if maildata and maildata.type and (g_enum_comm.email_comm_type.wantgift == tonumber(maildata.type) or g_enum_comm.email_comm_type.vipcard_demand == tonumber(maildata.type) or g_enum_comm.email_comm_type.demandItem == tonumber(maildata.type)) then
    if GetInst("ShopService"):FindWantGiftMailID(maildata.id) then
      mailservice.isOneKeyDelMail = false
      DeleteMail(GetCurMailIdx())
    elseif g_enum_comm.email_comm_type.wantgift == tonumber(maildata.type) then
      local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      local jsonData = JSON:decode(base64_decode_jsonStr)
      local skinid = 0
      local wantuin = 0
      if jsonData then
        skinid = jsonData.skinid or 0
        wantuin = jsonData.wantuin or 0
      end
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinid)
      local skinTime = AccountManager:getAccountData():getSkinTime(skinid)
      if skinid ~= 0 then
        if skinDef then
          GetInst("UIManager"):Open("ShopFriendGift", {
            enterType = 1,
            mailid = maildata.id,
            wantuin = wantuin,
            Data = {ID = skinid},
            giftType = g_enum_comm.FriendGiftType.SKIN,
            frameType = 1,
            HideEditNum = true,
            HideWantTab = skinTime == -1
          })
        else
          ShowGameTipsWithoutFilter(GetS(158))
        end
        GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
      end
    elseif g_enum_comm.email_comm_type.vipcard_demand == tonumber(maildata.type) then
      local jsonData = json2table(maildata.ctx)
      local wantuin = 0
      local giftData
      if jsonData then
        wantuin = jsonData.wantuin or 0
        giftData = jsonData.giftData
      end
      GetInst("UIManager"):Open("ShopFriendGift", {
        enterType = 1,
        mailid = maildata.id,
        wantuin = wantuin,
        Data = giftData,
        giftType = g_enum_comm.FriendGiftType.VIPCARD,
        frameType = 1
      })
      GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
    elseif g_enum_comm.email_comm_type.demandItem == tonumber(maildata.type) then
      local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      local jsonData = JSON:decode(base64_decode_jsonStr)
      local senderNickName = ""
      if jsonData then
        senderNickName = jsonData.sendname or ""
      end
      local wantuin = 0
      local giftData
      
      local function sendGiftSucceedReply()
        if #jsonData.items > 0 then
          local items = {}
          local strs = {}
          for i, v in ipairs(jsonData.items) do
            local str = v.id .. "_" .. v.num
            table.insert(strs, str)
          end
          strs = table.concat(strs, ",")
          local ishide = MailCheckboxIsSelect()
          GetInst("ShopService"):AddWantGiftMailID(maildata.id)
          GetInst("MallGiveDataMgr"):ReplayDemand(strs, jsonData.wantuin, 1, maildata.type, ishide, "", "")
        end
      end
      
      if jsonData then
        wantuin = jsonData.wantuin or 0
        if jsonData.giftType == g_enum_comm.FriendGiftType.SPRAY_PAINT then
          if not AccountSafetyCheck:ShowSafetyBindCheck() then
            ShowGameTipsWithoutFilter(GetS(30174))
            return
          end
          giftData = {
            ID = jsonData.items[1].id,
            COST = GetInst("ShopPaintDataManager"):GetSprayPaint(jsonData.items[1].id).cost_num
          }
          local owned = GetInst("ShopPaintDataManager"):CheckSprayPaintIsOwned(jsonData.items[1].id)
          GetInst("UIManager"):Open("ShopFriendGift", {
            enterType = 1,
            mailid = maildata.id,
            wantuin = wantuin,
            Data = giftData,
            giftType = jsonData.giftType,
            frameType = 1,
            HideEditNum = true,
            sendGiftSucceedReply = sendGiftSucceedReply,
            HideWantTab = owned
          })
        elseif jsonData.giftType == g_enum_comm.FriendGiftType.WEAPON_SKIN then
          if not AccountSafetyCheck:ShowSafetyBindCheck() then
            ShowGameTipsWithoutFilter(GetS(30174))
            return
          end
          local skinID = ItemUseSkinDefTools:getSkinIDByItemID(jsonData.items[1].id)
          local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(skinID)
          if weaponDef then
            local weaponView = {
              cameraWidthFov = 30,
              cameraLookAt = {
                0,
                220,
                -1200,
                0,
                128,
                0
              },
              actorPosition = {
                0,
                0,
                400
              },
              actorRotateAngle = 155,
              actorScale = 1,
              actorComparePos1 = 170,
              actorComparePos2 = 410,
              actorComparePos3 = 30,
              actorCompareAngle = 360,
              actorScale1 = 1.6,
              actorPosition1 = {
                0,
                -30,
                0
              },
              actorRotateAngle1 = -25,
              actorScale2 = 2.6
            }
            local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
            local data = {weaponDef = weaponDef, weaponView = weaponView}
            GetInst("UIManager"):Open("ShopFriendGift", {
              Data = data,
              giftType = g_enum_comm.FriendGiftType.WEAPON_SKIN,
              frameType = 1,
              HideEditNum = true,
              wantuin = wantuin,
              sendGiftSucceedReply = sendGiftSucceedReply,
              HideWantTab = weaponSkinTime == -1
            })
          end
        elseif jsonData.giftType == g_enum_comm.FriendGiftType.CUSTOM_SKIN then
          if not AccountSafetyCheck:ShowSafetyBindCheck() then
            ShowGameTipsWithoutFilter(GetS(30174))
            return
          end
          local partModleList = {}
          for i, v in ipairs(jsonData.items) do
            local avatarModelID = ItemUseSkinDefTools:getAvatarModelIDByItemID(v.id)
            if avatarModelID then
              table.insert(partModleList, avatarModelID)
            end
          end
          local data = {PartModleList = partModleList}
          GetInst("UIManager"):Open("ShopFriendGift", {
            Data = data,
            giftType = g_enum_comm.FriendGiftType.CUSTOM_SKIN,
            frameType = 1,
            HideEditNum = true,
            wantuin = wantuin,
            sendGiftSucceedReply = sendGiftSucceedReply
          })
        elseif jsonData.giftType == g_enum_comm.FriendGiftType.ITEM_SPEC or jsonData.giftType == g_enum_comm.FriendGiftType.ITEM_SHOP then
          if not AccountSafetyCheck:ShowSafetyBindCheck() then
            ShowGameTipsWithoutFilter(GetS(30174))
            return
          end
          local itemid = jsonData.items[1].id
          local num = jsonData.items[1].num
          local config = GetInst("MallGiveDataMgr"):GetItemMallGiveCfg(itemid)
          local data = {
            ID = itemid,
            COST = config.mini_coin,
            num = num
          }
          GetInst("UIManager"):Open("ShopFriendGift", {
            Data = data,
            giftType = jsonData.giftType,
            frameType = 1,
            wantuin = wantuin,
            sendGiftSucceedReply = sendGiftSucceedReply
          })
        end
      end
      GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
    end
  elseif #maildata.items == 0 or maildata.have_taken then
    MailTemplateDeleteBtn_OnClick()
  else
    TakeMailItems(GetCurMail())
    MailFrameSendStatistics(GetCurMail(), 3)
  end
  MailCommentViewStandReport(maildata, "GetButton", "click", true)
end

function MailFrameMailContGotoBtn_OnClick()
  local maildata = GetCurMail()
  MiniLog("sundy----->>>MailFrameMailContGotoBtn_OnClick", table.tostring(maildata))
  if not maildata then
    return
  end
  MailCommentViewStandReport(maildata, "Check", "click", true)
  local mailType = maildata.type
  if IsFriendGiftOperaMailType(mailType) then
    if not GetInst("ShopService"):FindWantGiftMailID(maildata.id) then
      if g_enum_comm.email_comm_type.wantgift == mailType then
        local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
        local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
        local jsonData = JSON:decode(base64_decode_jsonStr)
        local skinid = 0
        local wantuin = 0
        local skinprice = 0
        local friendname = ""
        if jsonData then
          skinid = jsonData.skinid or 0
          wantuin = jsonData.wantuin or 0
          skinprice = jsonData.skinprice or 0
          friendname = jsonData.friendname or ""
        end
        local title = ns_http.func.url_encode(GetS(30200))
        local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinid)
        local skinName = ""
        if skinDef then
          skinName = skinDef.Name or ""
        end
        local content = ns_http.func.url_encode(GetS(30199, friendname, skinName))
        local ishide = MailCheckboxIsSelect()
        GetInst("ShopService"):SendWantGiftReq(skinid, wantuin, skinprice, title, content, 0, ishide, nil, {
          titlestr = 30200,
          contentstr = 30199,
          param1 = friendname,
          param2 = skinName,
          skinid = skinid
        })
      elseif g_enum_comm.email_comm_type.vipcard_demand == mailType then
        local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
        local jsonData = JSON:decode(url_decode_jsonStr)
        local store_id = 0
        local wantuin = 0
        local skinprice = 0
        local friendname = ""
        local giftData
        if jsonData then
          giftData = jsonData.giftData
          wantuin = jsonData.wantuin or 0
          skinprice = jsonData.skinprice or 0
          friendname = jsonData.friendname or ""
          store_id = jsonData.giftData and jsonData.giftData.store_id or 0
        end
        local title = ns_http.func.url_encode(GetS(70848))
        local giftName = ""
        if giftData then
          local itemDef = ItemDefCsv:get(giftData.item_id)
          if itemDef then
            giftName = itemDef.Name
          end
        end
        local content = ns_http.func.url_encode(GetS(70849, friendname, giftName))
        local ishide = MailCheckboxIsSelect()
        local ctx = {
          titlestr = 70848,
          contentstr = 70849,
          param1 = friendname,
          param2 = giftName,
          itemid = giftData.item_id
        }
        ctx = JSON:encode(ctx)
        ctx = ns_http.func.base64_encode(ctx)
        GetInst("MembersSysMgr"):ReqVipDemandReply(store_id, wantuin, ishide, title, content, 3, ctx, maildata.id)
      elseif g_enum_comm.email_comm_type.demandItem == mailType then
        local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
        local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
        local jsonData = JSON:decode(base64_decode_jsonStr)
        if 0 < #jsonData.items then
          local items = {}
          local strs = {}
          for i, v in ipairs(jsonData.items) do
            local str = v.id .. "_" .. v.num
            table.insert(strs, str)
          end
          strs = table.concat(strs, ",")
          local ishide = MailCheckboxIsSelect()
          local content = GetS(30327, "[color=#cFA7A0F]" .. AccountManager:getNickName() .. "[/color]", "[color=#cFA7A0F]" .. GetMailDataGiftName(jsonData) .. "[/color]")
          GetInst("MallGiveDataMgr"):ReplayDemand(strs, jsonData.wantuin, 0, maildata.type, ishide, GetS(30325), content, {
            titlestr = 30325,
            contentstr = 30327,
            replyname = AccountManager:getNickName(),
            items = copy_table(jsonData.items),
            giftType = jsonData.giftType
          })
        end
      end
      mailservice.isOneKeyDelMail = false
      DeleteMail(GetCurMailIdx())
    end
  elseif g_enum_comm.email_comm_type.XQlabelresult == mailType then
    local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
    local jsonData = JSON:decode(url_decode_jsonStr)
    local appeal_end_time = 0
    if jsonData then
      appeal_end_time = jsonData.appeal_end_time or 0
    end
    local ct = getServerTime()
    if appeal_end_time and appeal_end_time ~= 0 and appeal_end_time < ct then
      ShowGameTipsWithoutFilter(GetS(181016), 3)
    else
      DoMailJump(GetCurMail(), 0)
    end
  elseif g_enum_comm.email_comm_type.mapReportResult == mailType then
    local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
    local jsonData = JSON:decode(url_decode_jsonStr)
    if jsonData.modify_api then
      ns_http.func.rpc_string_raw(jsonData.modify_api, function(res)
        local ok, json = pcall(CJson.decode, res)
        if ok and type(json) == "table" then
          ShowGameTipsWithoutFilter(json.message)
        end
      end)
    end
  elseif g_enum_comm.email_comm_type.feedback == mailType then
    local url_decode_jsonStr = ns_http.func.url_decode(maildata.ctx)
    local jsonData = JSON:decode(url_decode_jsonStr) or {}
    DoMailFeedBackJump(jsonData)
  else
    DoMailJump(GetCurMail(), 0)
  end
  MailJumpStandReport(GetCurMail(), "JumpButton", "click", true)
end

function MailFrameMailContGotoBtn2_OnClick()
  local maildata = GetCurMail()
  if maildata.jump_to == "460" then
    JumpToFucntion[460](maildata.jump_name, 0)
  elseif maildata.jump_to == "463" then
    JumpToFucntion[463](0)
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.mapReportResult == tonumber(maildata.type) then
    local url_decode_jsonStr = ns_http.func.url_decode(maildata.jump_to)
    global_jump_ui(99, url_decode_jsonStr)
  end
end

function ConverVerificationCodeToAsterisk(verify_code, content)
  if not verify_code then
    return content
  end
  verify_code = tostring(verify_code)
  if verify_code == "" then
    return content
  end
  local asterisk = ""
  for i = 1, #verify_code do
    asterisk = asterisk .. "*"
  end
  content = string.gsub(content, verify_code, asterisk, 1)
  return content
end

function SortListMail()
  if mailservice.mails and #mailservice.mails > 0 then
    table.sort(mailservice.mails, function(a, b)
      if not a or not b then
        return false
      end
      if a == b then
        return false
      end
      if a.have_read and not b.have_read then
        return false
      end
      if b.have_read and not a.have_read then
        return true
      end
      if a.create_time and b.create_time then
        return a.create_time > b.create_time
      end
      return false
    end)
  end
end

function UpdateMiniLobbyFrameMailRedTag()
  local notread_mails = 0
  local msgCount = GetInst("MessageCenterDataMgr"):GetMsgTabUnReadCount(false)
  local newMsgCount = GetInst("MessageCenterDataMgr"):GetMsgTabNewsCount(false)
  notread_mails = notread_mails + msgCount + newMsgCount
  if 0 < notread_mails then
    ShowMiniLobbyMailRedTag()
    SetMiniLobbyMailRedTagNumber(notread_mails)
  else
    HideMiniLobbyMailRedTag()
  end
end

local function canOneKeyTake()
  local mails = GetMailList()
  if #mails == 0 then
    return false
  end
  local bCanOneKeyTake = false
  for i = 1, #mails do
    local aMail = mails[i]
    if 0 < #aMail.items and not aMail.have_taken then
      bCanOneKeyTake = true
      break
    end
  end
  return bCanOneKeyTake
end

function updateOneKeyTakeBtnState()
  local mails = GetMailList()
  local selectType = GetSelectMailType()
  if not canOneKeyTake() then
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateOneKeyTakeState", MNSandbox.SandboxContext():SetData_Bool("isEnabled", false))
  elseif canOneKeyTake() then
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateOneKeyTakeState", MNSandbox.SandboxContext():SetData_Bool("isEnabled", true))
  else
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateOneKeyTakeState", MNSandbox.SandboxContext():SetData_Bool("isEnabled", false))
  end
end

function GetMailList()
  if GetSelectMailType() == mailservice.MAIL_TYPE.MAIL_SYSTEM then
    return mailservice.mailsSystem
  else
    return mailservice.mailsFriend
  end
end

function GetMailIndex(index)
  return GetMailList()[index]
end

function GetCurMail()
  return GetMailIndex(GetCurMailIdx())
end

function MailFrameSendStatistics(maildata, actionID, jump_id)
  if maildata then
    local id = maildata.unique_id
    local name = maildata.title
    local sendtype
    if maildata.from == "backend_send_all" then
      sendtype = 2
    elseif maildata.from == "backend_send_mass" then
      sendtype = 1
    end
  end
end

function MailCommentViewStandReport(maildata, sid, eventCode, needExtra)
  maildata = maildata or GetCurMail()
  if not maildata then
    return
  end
  local id = maildata.unique_id
  local name = maildata.title
  local mailType = tonumber(maildata.type) or 0
  local numJump = tonumber(maildata.jump_to)
  if type(numJump) == "number" and 460 <= numJump and numJump <= 466 then
    mailType = g_enum_comm.email_comm_type.workSpace or 20
  end
  local ct = getServerTime() - maildata.create_time
  standReportEvent(30, "MAIL_CONTENT", sid, eventCode, {
    standby1 = mailType,
    button_state = name,
    standby2 = ct,
    standby3 = id
  })
end

function SetSelectMailType(selectType)
  mailservice.curSelMailType = selectType or mailservice.MAIL_TYPE.MAIL_SYSTEM
end

function GetSelectMailType()
  return mailservice.curSelMailType
end

function CheckSystemMail(maildata)
  if not maildata then
    return true
  end
  if maildata and maildata.type and g_enum_comm.email_comm_type.sendpresent == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.wantgift == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.sharewantgift == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.weaponskin == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.vipcard_present == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.vipcard_demand == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.demandItem == tonumber(maildata.type) then
  elseif maildata and maildata.type and g_enum_comm.email_comm_type.sendItem == tonumber(maildata.type) then
  else
    return true
  end
  return false
end

function ClassifyMailList()
  mailservice.mailsSystem = {}
  mailservice.mailsFriend = {}
  for k, maildata in pairs(mailservice.mails) do
    if maildata.channel == mailservice.MAIL_TYPE.MAIL_SYSTEM then
      table.insert(mailservice.mailsSystem, maildata)
    else
      table.insert(mailservice.mailsFriend, maildata)
    end
  end
end

function CheckSendMailReaded(maildata)
  if not maildata then
    return false
  end
  if maildata and maildata.have_read == false then
    return false
  elseif maildata.items and #maildata.items > 0 and not maildata.have_taken then
    return false
  end
  return true
end

function GetFriendMailUnreadNum()
  local count = 0
  for k, maildata in pairs(mailservice.mailsFriend) do
    if not CheckSendMailReaded(maildata) then
      count = count + 1
    end
  end
  return count
end

function GetSysMailUnreadNum()
  local count = 0
  for k, maildata in pairs(mailservice.mailsSystem) do
    if not CheckSendMailReaded(maildata) then
      count = count + 1
    end
  end
  return count
end

function GetMailTitle(maildata)
  local desc = GetMailDesc(maildata)
  local strTitle, _ = GenerateUBBStr_old(desc and desc.strTitle or "")
  return strTitle
end

local function GetSkinAskForContent(organizedContent, jsonData)
  local strContent = organizedContent
  if jsonData.skinid and jsonData.blesssStr then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(jsonData.skinid)
    local skinName = skinDef and skinDef.Name or ""
    local tipsText = GetS(jsonData.blesssStr, "#cFA7A0F" .. skinName .. "#n")
    strContent = GetS(30198, jsonData.friendname, tipsText) or ""
  end
  return strContent
end

local function GetWeaponSkinContent(organizedContent, jsonData)
  if jsonData.blesssStr then
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(jsonData.weaponid)
    local weaponName = weaponDef.Name .. "\239\188\136" .. GetS(611) .. "\239\188\137"
    local senduin = jsonData and jsonData.senduin
    local sendname = jsonData and jsonData.sendname or ""
    if HasFriendNote(senduin) then
      sendname = GetFriendNote(senduin)
      sendname = string.gsub(sendname, "<", "&lt;")
    end
    organizedContent = GetS(30169, sendname, senduin, weaponName, GetS(jsonData.blesssStr))
  end
  return string.gsub(organizedContent, "\\n", "#r") or ""
end

local function GetVipPresentContent(organizedContent, jsonData)
  if jsonData.vipstr and jsonData.giftData then
    local itemDef = ItemDefCsv:get(jsonData.giftData.item_id)
    local vipcardName = itemDef and itemDef.Name or ""
    local senduin = jsonData and jsonData.friendUin
    local sendname = jsonData and jsonData.sendname or ""
    if HasFriendNote(senduin) then
      sendname = GetFriendNote(senduin)
      sendname = string.gsub(sendname, "<", "&lt;")
    end
    organizedContent = GetS(30169, sendname, senduin, vipcardName, GetS(jsonData.vipstr))
  end
  return string.gsub(organizedContent, "\\n", "#r") .. GetS(70850) or ""
end

local function GetVipCardDemandContent(organizedContent, jsonData)
  if jsonData.vipstr and jsonData.giftData then
    local btis = jsonData.vipstr
    local itemDef = ItemDefCsv:get(jsonData.giftData.item_id)
    local giftName = itemDef and itemDef.Name or ""
    local tipsText = GetS(btis, "#cFA7A0F" .. giftName .. "#n")
    organizedContent = GetS(30198, jsonData.friendname, tipsText)
  end
  return string.gsub(organizedContent, "\\n", "#r") or ""
end

local function GetSendItemContent(organizedContent, maildata, jsonData)
  local itemid = maildata.items[1].id
  local num = maildata.items[1].count
  local itemDef = ItemDefCsv:get(itemid)
  local itemName = itemDef and GetS(30321, num, itemDef.Name) or ""
  local senduin = jsonData and jsonData.uin or 0
  local sendname = jsonData and jsonData.sendname or ""
  if senduin and HasFriendNote(senduin) then
    sendname = GetFriendNote(senduin)
    sendname = string.gsub(sendname, "<", "&lt;")
  end
  return GetS(30169, sendname, senduin, itemName, organizedContent) or ""
end

local function GetMailOffcialContent(organizedContent, maildata, jsonData)
  if jsonData and jsonData.strid and jsonData.friendname and jsonData.skinName then
    organizedContent = GetS(jsonData.strid, jsonData.friendname, jsonData.skinName)
  end
  if maildata.verify_code and maildata.verify_code ~= "" then
    organizedContent = ConverVerificationCodeToAsterisk(maildata.verify_code, organizedContent)
  else
    organizedContent = string.gsub(organizedContent, "\\n", "#r") or ""
  end
  return organizedContent
end

local function GetRewardListStr(maildata)
  local itemName = ""
  for i = 1, mailservice.MAIL_CONTENT_REWARD_ITEM_MAX_NUM do
    if i <= #maildata.items and _G.check_use_new_server() then
      local item = maildata.items[i]
      local itemDef = ItemDefCsv:get(item.id)
      local iName = ""
      if itemDef then
        iName = itemDef.Name
      end
      if i == 1 then
        itemName = itemName .. iName
      else
        itemName = itemName .. "," .. iName
      end
    end
  end
  return itemName
end

function IsFriendGiftOperaMailType(mailType)
  if mailType == g_enum_comm.email_comm_type.wantgift or mailType == g_enum_comm.email_comm_type.vipcard_demand or mailType == g_enum_comm.email_comm_type.demandItem then
    return true
  end
  return false
end

function GetMailDesc(maildata)
  if not maildata then
    return
  end
  if mailservice.desc[maildata.id] then
    return mailservice.desc[maildata.id]
  end
  local strTitle = ""
  local strSource = ""
  local strContent = ""
  local organizedContent = maildata.content or ""
  local mailType = tonumber(maildata.type)
  local enumMailType = g_enum_comm.email_comm_type
  if enumMailType.sendpresent == mailType then
    local _, _, senderNickName, senderUin = string.find(maildata.sender, "(.+)%((%d+)%)")
    local contentNickName = ""
    if HasFriendNote(tonumber(senderUin)) then
      senderNickName = GetFriendNote(tonumber(senderUin))
      contentNickName = GetFriendNote(tonumber(senderUin))
      contentNickName = string.gsub(contentNickName, "<", "&lt;")
    end
    strTitle = GetS(30168)
    strSource = GetS(30159, senderNickName)
    strContent = GetS(30169, contentNickName, senderUin, GetRewardListStr(maildata), organizedContent) or ""
  elseif enumMailType.wantgift == mailType then
    local jsonData = DecodeMailData(maildata.ctx, true)
    local wantuin = jsonData and jsonData.wantuin
    local sendname = jsonData and jsonData.sendname or ""
    if wantuin and HasFriendNote(wantuin) then
      sendname = GetFriendNote(wantuin)
    end
    strTitle = GetS(30185)
    strSource = GetS(30159, sendname)
    strContent = GetSkinAskForContent(organizedContent, jsonData)
  elseif enumMailType.sharewantgift == mailType then
    strTitle = GetS(30168)
    strSource = GetS(30295)
    strContent = GetS(30296, GetRewardListStr(maildata))
  elseif enumMailType.weaponskin == mailType or enumMailType.vipcard_present == mailType then
    local jsonData = DecodeMailData(maildata.ctx)
    local senduin
    if enumMailType.weaponskin == mailType then
      senduin = jsonData and jsonData.senduin
    elseif enumMailType.vipcard_present == mailType then
      senduin = jsonData and jsonData.friendUin
    end
    local sendname = jsonData and jsonData.sendname or ""
    if senduin and HasFriendNote(senduin) then
      sendname = GetFriendNote(senduin)
    end
    strTitle = GetS(30168)
    strSource = GetS(30159, sendname)
    if enumMailType.vipcard_present == mailType then
      strContent = GetVipPresentContent(organizedContent, jsonData)
    else
      strContent = GetWeaponSkinContent(organizedContent, jsonData)
    end
  elseif enumMailType.vipcard_demand == mailType then
    local jsonData = DecodeMailData(maildata.ctx)
    local wantuin = jsonData and jsonData.wantuin
    local sendname = jsonData and jsonData.sendname or ""
    if wantuin and HasFriendNote(wantuin) then
      sendname = GetFriendNote(wantuin)
    end
    strTitle = GetS(70840)
    strSource = GetS(30159, sendname)
    strContent = GetVipCardDemandContent(organizedContent, jsonData)
  elseif enumMailType.demandItem == mailType then
    local jsonData = DecodeMailData(maildata.ctx, true)
    local wantuin = jsonData and jsonData.wantuin
    local sendname = jsonData and jsonData.sendname or ""
    if wantuin and HasFriendNote(wantuin) then
      sendname = GetFriendNote(wantuin)
    end
    strTitle = GetS(30323)
    strSource = GetS(30159, sendname)
    strContent = GetS(jsonData.contentStr, "#cFA7A0F" .. GetMailDataGiftName(jsonData) .. "#n")
  elseif enumMailType.sendItem == mailType then
    local jsonData = DecodeMailData(maildata.ctx, true)
    local senduin = jsonData and jsonData.uin
    local sendname = jsonData and jsonData.sendname or ""
    if senduin and HasFriendNote(senduin) then
      sendname = GetFriendNote(senduin)
    end
    strTitle = GetS(30168)
    strSource = GetS(30159, sendname)
    strContent = GetSendItemContent(GetS(jsonData.contentStr), maildata, jsonData)
  elseif enumMailType.demandItemReplay == mailType then
    local jsonData = DecodeMailData(maildata.ctx, true)
    maildata.title = GetS(jsonData.titlestr)
    strTitle = maildata.title
    strContent = GetS(jsonData.contentstr, "#cFA7A0F" .. jsonData.replyname .. "#n", "#cFA7A0F" .. GetMailDataGiftName(jsonData.items or {}) .. "#n")
  elseif enumMailType.sendFriendGift == mailType then
    local jsonData = JSON:decode(maildata.ctx)
    if jsonData and jsonData.id and jsonData.num and jsonData.role_name then
      local itemDef = ItemDefCsv:get(jsonData.id)
      strTitle = GetS(70972, jsonData.num, itemDef and itemDef.Name or "")
      strSource = GetS(4082)
      local config = GetInst("FriendGiftDataMgr"):GetItemConfig(jsonData.id)
      strContent = GetS(70973, jsonData.role_name, jsonData.num, itemDef and itemDef.Name or "", config and config.charm_value, config.intimacies)
    else
      strTitle = maildata.title or ""
      strSource = GetS(4082)
      strContent = GetMailOffcialContent(organizedContent, maildata, jsonData)
    end
  elseif enumMailType.sendRedPocket == mailType then
    local jsonData = JSON:decode(maildata.ctx)
    if jsonData and jsonData.minicoin and jsonData.rolename then
      strTitle = maildata.title or ""
      strSource = GetS(4082)
      strContent = GetS(70987, jsonData.rolename, jsonData.minicoin, GetS(74))
    else
      strTitle = maildata.title or ""
      strSource = GetS(4082)
      strContent = GetMailOffcialContent(organizedContent, maildata, jsonData)
    end
  else
    local jsonData = DecodeMailData(maildata.ctx, true)
    if jsonData and jsonData.titlestr then
      maildata.title = GetS(jsonData.titlestr)
      organizedContent = GetS(jsonData.contentstr, jsonData.param1, jsonData.param2)
    end
    strTitle = maildata.title or ""
    strSource = GetS(4082)
    strContent = GetMailOffcialContent(organizedContent, maildata, jsonData)
    local numJump = tonumber(maildata.jump_to)
    if type(numJump) == "number" and 460 <= numJump and numJump <= 466 then
      strSource = ""
    end
  end
  local strlen, bOverflow = getStringLength(strTitle, 45)
  if bOverflow then
    strTitle = string.sub(strTitle, 1, strlen) .. "..."
  end
  mailservice.desc[maildata.id] = {
    strTitle = strTitle,
    strSource = strSource,
    strContent = strContent
  }
  return mailservice.desc[maildata.id]
end

local CJson = require("cjson")

function DealMsgDataMultilingual(data)
  local lang = tostring(get_game_lang())
  if data.title and data.title ~= "" and not tonumber(data.title) then
    local ok, titleConf = pcall(CJson.decode, data.title)
    if ok and titleConf then
      local title_lang = titleConf[lang] or titleConf.default
      data.title = title_lang
    end
  end
  if data.content and data.content ~= "" and not tonumber(data.content) then
    local ok, contentConf = pcall(CJson.decode, data.content)
    if ok and contentConf then
      local content_lang = contentConf[lang] or contentConf.default
      data.content = content_lang
    end
  end
  if data.extra then
    if data.extra.jump and next(data.extra.jump) then
      local jumpInfo = data.extra.jump
      if jumpInfo.jump_to and jumpInfo.jump_to ~= "" and not tonumber(jumpInfo.jump_to) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.jump_to)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.jump_to = content_lang
        end
      end
      if jumpInfo.image_jump_to and jumpInfo.image_jump_to ~= "" and not tonumber(jumpInfo.image_jump_to) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.image_jump_to)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.image_jump_to = content_lang
        end
      end
      if jumpInfo.image and jumpInfo.image ~= "" and not tonumber(jumpInfo.image) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.image)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.image = content_lang
        end
      end
      if jumpInfo.jump_name and jumpInfo.jump_name ~= "" and not tonumber(jumpInfo.jump_name) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.jump_name)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.jump_name = content_lang
        end
      end
      if jumpInfo.image_jump_type and jumpInfo.image_jump_type ~= "" and not tonumber(jumpInfo.image_jump_type) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.image_jump_type)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.image_jump_type = content_lang
        end
      end
      if jumpInfo.jump_type and jumpInfo.jump_type ~= "" and not tonumber(jumpInfo.jump_type) then
        local ok, contentConf = pcall(CJson.decode, jumpInfo.jump_type)
        if ok and contentConf then
          local content_lang = contentConf[lang] or contentConf.default
          data.extra.jump.jump_type = content_lang
        end
      end
    end
    if data.extra.body and not tonumber(data.extra.body) then
      local ok, contentConf = pcall(CJson.decode, data.extra.body)
      if ok and contentConf then
        local content_lang = contentConf[lang] or contentConf.default
        data.extra.body = content_lang
      end
    end
    if data.extra.title and not tonumber(data.extra.title) then
      local ok, contentConf = pcall(CJson.decode, data.extra.title)
      if ok and contentConf then
        local content_lang = contentConf[lang] or contentConf.default
        data.extra.title = content_lang
      end
    end
  end
  return data
end

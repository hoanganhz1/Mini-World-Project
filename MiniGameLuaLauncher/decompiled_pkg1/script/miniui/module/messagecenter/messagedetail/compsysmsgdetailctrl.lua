local CompSysMsgDetailCtrl = Class("CompSysMsgDetailCtrl", ClassList.UIBaseCtrl)

function CompSysMsgDetailCtrl:Create(param)
  return ClassList.CompSysMsgDetailCtrl.new(param)
end

function CompSysMsgDetailCtrl:Init(param)
  self.super:Init(param)
end

function CompSysMsgDetailCtrl:Start()
  self.super:Start()
  self.define.EVENT_NAME_LIST = {
    "MsgCenter_ChoosePreMsg",
    "MsgCenter_ChooseNextMsg"
  }
  self.view:InitView()
  self:RegisterEvents()
end

function CompSysMsgDetailCtrl:Refresh()
  self.super:Refresh()
  self:SetDetail(self.model:GetIncomingParam(), 1)
end

function CompSysMsgDetailCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function CompSysMsgDetailCtrl:FGUIHandleEvent(eventName)
end

function CompSysMsgDetailCtrl:RegisterEvents()
  self:UnregisterEvents()
  for k, eventName in pairs(self.define.EVENT_NAME_LIST) do
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if self[eventName] then
        return self[eventName](self, param)
      end
    end)
    self.eventHandlers[eventName] = handler
  end
end

function CompSysMsgDetailCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function CompSysMsgDetailCtrl:MsgCenter_ChoosePreMsg()
  local data = self.model:GetDetailData()
  local index = data.index
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(data.channel)
  local idlist = GetInst("MessageCenterDataMgr"):GetChannelMsgIdList(data.channel)
  if msglist[index - 1] then
    data.index = data.index - 1
    data.data = idlist[msglist[index - 1].msgid].detail
    local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(data.channel, data.data.id)
    self:SetReportDataItem(data.reportParam, data.data)
    self:SetDetail(data)
    if data.updatelistCall then
      data.updatelistCall()
    end
    local call = self.model:GetIncomingParam().changeCall
    if call then
      local title_content = data.data.title
      if data.data.extra.title then
        title_content = data.data.extra.title
      end
      call(title_content, bReadState)
    end
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "Last", "click", data.reportParam)
end

function CompSysMsgDetailCtrl:MsgCenter_ChooseNextMsg()
  local data = self.model:GetDetailData()
  local index = data.index
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(data.channel)
  local idlist = GetInst("MessageCenterDataMgr"):GetChannelMsgIdList(data.channel)
  if msglist[index + 1] then
    data.index = data.index + 1
    data.data = idlist[msglist[index + 1].msgid].detail
    local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(data.channel, data.data.id)
    self:SetReportDataItem(data.reportParam, data.data)
    self:SetDetail(data)
    if data.updatelistCall then
      data.updatelistCall()
    end
    local call = self.model:GetIncomingParam().changeCall
    if call then
      local title_content = data.data.title
      if data.data.extra.title then
        title_content = data.data.extra.title
      end
      call(title_content, bReadState)
    end
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "Next", "click", data.reportParam)
end

function CompSysMsgDetailCtrl:MsgCenter_SetArrowtBtnVisible()
  local data = self.model:GetDetailData()
  local index = data.index
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(data.channel)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_SetPreBtnVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", index ~= 1))
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_SetNextBtnVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", index ~= #msglist))
end

function CompSysMsgDetailCtrl:SetDetail(data, showType)
  self.model:SetDetailData(data)
  self.view:SetDetailView(data.channel, data.data)
  self:RigisterClickEvent(self.view.widgets.contentText, UIEventType_Click, function(obj, context)
    local param = data.data
    if string.find(param.content, "connoisseur_ins") then
      getglobal("ConnoisseurHelpFrame"):Show()
    else
      local jump = param.extra and param.extra.jump or {}
      if tonumber(jump.jump_to or 0) == 463 then
        global_jump_ui(99, GetInst("WorkSpaceDataManager"):GetRuleUrl())
      end
    end
  end)
  self:MsgCenter_SetArrowtBtnVisible()
  GetInst("MessageCenterDataMgr"):SetChannelMsgRead(data.channel, data.data.id)
  data.reportParam.standby7 = showType or 0
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "MailPop", "view", data.reportParam)
end

function CompSysMsgDetailCtrl:BtnDelClick()
  MessageBox(28, GetS(9310020), function(btn)
    if btn == "left" then
      local data = self.model:GetDetailData()
      if data.deleteCall then
        data.deleteCall(data.channel, data.data.id)
      end
      MiniUI_SysMsgDetail.CloseUI()
      MiniUI_MsgDetailFrame.CloseUI()
    elseif btn == "right" then
    end
  end)
end

function CompSysMsgDetailCtrl:BtnRefuseClick()
  local data = self.model:GetDetailData()
  local msgData = data.data
  if msgData then
    local jump = msgData.extra and msgData.extra.jump or {}
    if next(jump) then
      if tonumber(jump.jump_to) == 460 then
        if GetInst("WorkSpaceDataManager") then
          GetInst("WorkSpaceDataManager"):ReqConfirmInvite(tonumber(jump.jump_name), 0)
        end
      elseif tonumber(jump.jump_to) == 463 then
        GetInst("WorkSpaceDataManager"):ReqConfirmVipInvite(0)
      end
    end
  end
end

function CompSysMsgDetailCtrl:BtnGotoClick()
  local data = self.model:GetDetailData()
  local msgData = data.data
  if msgData then
    local jump = msgData.extra and msgData.extra.jump or {}
    if next(jump) then
      if tonumber(jump.jump_to) == 460 then
        if GetInst("WorkSpaceDataManager") then
          GetInst("WorkSpaceDataManager"):ReqConfirmInvite(tonumber(jump.jump_name), 1)
        end
      elseif tonumber(jump.jump_to) == 463 then
        GetInst("WorkSpaceDataManager"):gotoWebCheckVipInvite()
      else
        threadpool:work(function()
          self:MsgItemJump(jump.jump_type, jump.jump_to, {type = 0, jump = jump})
        end)
      end
    end
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "JumpButton", "click", data.reportParam)
end

function CompSysMsgDetailCtrl:BtnImageClick()
  local data = self.model:GetDetailData()
  local msgData = data.data
  if msgData then
    local jump = msgData.extra and msgData.extra.jump or {}
    if next(jump) then
      threadpool:work(function()
        self:MsgItemJump(jump.image_jump_type, jump.image_jump_to, {type = 1, jump = jump})
      end)
    end
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "PicButton", "click", data.reportParam)
end

function CompSysMsgDetailCtrl:MsgItemJump(sType, param, mailJumpData)
  local params = string.split(param, ",")
  if sType == "gameinside" then
    global_jump_ui(tonumber(params[1]), params[2], params[3])
    GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
  elseif sType == "gameoutside" then
    open_http_link(params[1], params[2], params[3])
  elseif sType == "shequ" then
    open_http_link(params[1], params[2], params[3])
  elseif sType == "partner" then
    global_jump_ui(12)
    FriendSwitchTabs(8)
    GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
  else
    local formatMailParam = {
      unique_id = "",
      jump_name = mailJumpData.jump.jump_name
    }
    if mailJumpData.type == 0 then
      formatMailParam.jump_to = mailJumpData.jump.jump_to
    elseif mailJumpData.type == 1 then
      formatMailParam.image_jump_to = mailJumpData.jump.image_jump_to
    end
    DoMailJump(formatMailParam, mailJumpData.type)
  end
end

function CompSysMsgDetailCtrl:SetReportDataItem(reportParam, msgData)
  reportParam.standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag)
  reportParam.standby4 = msgData.title
  reportParam.standby5 = msgData.id
  reportParam.standby6 = msgData.extra and msgData.extra.template_id
end

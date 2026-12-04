local CompMsgDetailFrameView = Class("CompMsgDetailFrameView", ClassList.UIBaseView)

function CompMsgDetailFrameView:Create(param)
  return ClassList.CompMsgDetailFrameView.new(param)
end

function CompMsgDetailFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2000)
end

function CompMsgDetailFrameView:InitView()
end

function CompMsgDetailFrameView:ShowCurMsgDetail(msgType, param)
  if msgType == "mail" then
    local curmail = GetCurMail()
    self:SetNewFlagVisible(not curmail.have_read)
    local title_content = curmail.title
    if curmail.extra and curmail.extra.title then
      title_content = curmail.extra.title
    end
    self.widgets.lbl_title:setText((clearUBBStr(title_content)))
    MiniUI_MailDetail.ShowUI(self.widgets.panel_container)
  else
    local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(param.channel, param.data.id)
    self:SetNewFlagVisible(not bReadState)
    local title_content = param.data.title
    if param.data.extra and param.data.extra.title then
      title_content = param.data.extra.title
    end
    self.widgets.lbl_title:setText((clearUBBStr(title_content)))
    param.rootNode = self.widgets.panel_msgcontainer
    
    function param.changeCall(title, readState)
      self.widgets.lbl_title:setText((clearUBBStr(title)))
      self:SetNewFlagVisible(not readState)
    end
    
    MiniUI_SysMsgDetail.ShowUI(param)
  end
end

function CompMsgDetailFrameView:SetMailTitle(msgType)
  if msgType == "mail" then
    local curmail = GetCurMail()
    local title_content = curmail.title
    if curmail.extra and curmail.extra.title then
      title_content = curmail.extra.title
    end
    self.widgets.lbl_title:setText(Utf8StringSubByWidth(clearUBBStr(title_content), 30))
  end
end

function CompMsgDetailFrameView:SetPreMsgBtnVisible(bView)
  self.widgets.btn_preMsg:setVisible(bView)
end

function CompMsgDetailFrameView:SetNextMsgBtnVisible(bView)
  self.widgets.btn_nextMsg:setVisible(bView)
end

function CompMsgDetailFrameView:SetNewFlagVisible(bVisivle)
  self.widgets.flag_new:setVisible(bVisivle)
end

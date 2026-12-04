local VerifyCodeView = Class("VerifyCodeView", ClassList.UIBaseView)

function VerifyCodeView:Create(param)
  return ClassList.VerifyCodeView.new(param)
end

function VerifyCodeView:Init(param)
  self.SendAndCheck = getglobal("VerifyCodeSendAndCheck")
end

function VerifyCodeView:Refresh(frameInfo)
  switch = {
    [VerifyCode.CheckType.PHONE_SENDCHECK] = function()
      local sendAndCheck = self:GetFrameObj(frameInfo.Type)
      local title = self:GetChild("TitleFrameTitle", sendAndCheck)
      title:SetText(frameInfo.TitleStr)
      local tips = self:GetChild("Tips", sendAndCheck)
      tips:SetText(frameInfo.TipsStr)
      local Edit1Title = self:GetChild("Edit1Title", sendAndCheck)
      Edit1Title:SetText(frameInfo.Edit1TitleStr)
      local Edit2Title = self:GetChild("Edit2Title", sendAndCheck)
      Edit2Title:SetText(frameInfo.Edit2TitleStr)
      local ConfirmBtnName = self:GetChild("ConfirmBtnText", sendAndCheck)
      ConfirmBtnName:SetText(frameInfo.ConfirmBtnName)
      local Edit1 = self:GetChild("Edit1", sendAndCheck)
      local Edit1Coder = self:GetChild("Edit1CoderBtn", sendAndCheck)
      Edit1:SetText("")
      TemplateEditBoxCoderBtn_OnShow(Edit1, Edit1Coder)
      local Edit2 = self:GetChild("Edit2", sendAndCheck)
      local Edit2Coder = self:GetChild("Edit2CoderBtn", sendAndCheck)
      Edit2:SetText("")
      TemplateEditBoxCoderBtn_OnShow(Edit2, Edit2Coder)
      sendAndCheck:Show()
    end,
    [VerifyCode.CheckType.EMAIL_SENDCHECK] = function()
      local sendAndCheck = self:GetFrameObj(frameInfo.Type)
      local title = self:GetChild("TitleFrameTitle", sendAndCheck)
      title:SetText(frameInfo.TitleStr)
      local tips = self:GetChild("Tips", sendAndCheck)
      tips:SetText(frameInfo.TipsStr)
      local Edit1Title = self:GetChild("Edit1Title", sendAndCheck)
      Edit1Title:SetText(frameInfo.Edit1TitleStr)
      local Edit2Title = self:GetChild("Edit2Title", sendAndCheck)
      Edit2Title:SetText(frameInfo.Edit2TitleStr)
      local ConfirmBtnName = self:GetChild("ConfirmBtnText", sendAndCheck)
      ConfirmBtnName:SetText(frameInfo.ConfirmBtnName)
      local Edit1 = self:GetChild("Edit1", sendAndCheck)
      local Edit1Coder = self:GetChild("Edit1CoderBtn", sendAndCheck)
      Edit1:SetText("")
      TemplateEditBoxCoderBtn_OnShow(Edit1, Edit1Coder)
      local Edit2 = self:GetChild("Edit2", sendAndCheck)
      local Edit2Coder = self:GetChild("Edit2CoderBtn", sendAndCheck)
      Edit2:SetText("")
      TemplateEditBoxCoderBtn_OnShow(Edit2, Edit2Coder)
      sendAndCheck:Show()
    end
  }
  switch[frameInfo.Type]()
end

function VerifyCodeView:Reset()
end

function VerifyCodeView:GetFrameObj(ctype)
  switch = {
    [VerifyCode.CheckType.PHONE_SENDCHECK] = self.SendAndCheck,
    [VerifyCode.CheckType.EMAIL_SENDCHECK] = self.SendAndCheck
  }
  return switch[ctype]
end

function VerifyCodeView:Close(ctype)
end

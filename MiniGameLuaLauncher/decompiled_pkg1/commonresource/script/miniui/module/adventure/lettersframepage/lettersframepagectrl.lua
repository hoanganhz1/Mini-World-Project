local lettersFramePageCtrl = Class("lettersFramePageCtrl", ClassList.UIBaseCtrl)

function lettersFramePageCtrl:Create(param)
  return ClassList.lettersFramePageCtrl.new(param)
end

function lettersFramePageCtrl:Init(param)
  self.super:Init(param)
end

function lettersFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function lettersFramePageCtrl:Refresh()
  self.super:Refresh()
end

function lettersFramePageCtrl:Reset()
  self.super:Reset()
end

function lettersFramePageCtrl:Remove()
  self.super:Reset()
end

function lettersFramePageCtrl:FGUIHandleEvent(eventName)
end

function lettersFramePageCtrl:Btn_SaveClick()
  local title = self.view.widgets.rlb_Tittle:getText()
  local context = self.view.widgets.rlb_Context:getText()
  local bolChecked = true
  local holdBackup = title
  local holdBackup2 = context
  if DefMgr:checkFilterString(title) or FilterMgr.GetFilterScore(title) or DefMgr:filterString(holdBackup) ~= title then
    self.view.widgets.rlb_Tittle:setText("")
    bolChecked = false
  end
  if DefMgr:checkFilterString(context) or FilterMgr.GetFilterScore(context) or DefMgr:filterString(holdBackup2) ~= context then
    self.view.widgets.rlb_Context:setText("")
    bolChecked = false
  end
  if not bolChecked then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    return
  end
  self.view.widgets.rlb_Context:setFocus(false)
  self.view.widgets.rlb_Tittle:setFocus(false)
  LettersFrameSaveBtn_OnClick(true, true)
  GetInst("MiniUIManager"):HideUI("lettersFramePageAutoGen", true)
end

function lettersFramePageCtrl:Btn_CloseClick()
  self.view.widgets.rlb_Context:setFocus(false)
  self.view.widgets.rlb_Tittle:setFocus(false)
  GetInst("MiniUIManager"):HideUI("lettersFramePageAutoGen", true)
  LettersFrame_OnHide()
end

function lettersFramePageCtrl:rlb_ContextClick()
end

function lettersFramePageCtrl:TittleLostFocus()
  local LettersTitle = self.view.widgets.rlb_Tittle:getText()
  if DefMgr:checkFilterString(LettersTitle) then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    self.view.widgets.rlb_Tittle:setText("")
    return
  end
  if Utf8StringLen(LettersTitle) > 40 then
    LettersTitle = Utf8StringSub(LettersTitle, 40)
    ShowGameTips(GetS(6078), 3)
  end
  self.view.widgets.rlb_Tittle:setText(LettersTitle)
  self.view.widgets.rlb_Tittle:setColor({
    r = 61,
    g = 69,
    b = 70
  })
end

function lettersFramePageCtrl:ContextLostFocus()
  local LettersContext = self.view.widgets.rlb_Context:getText()
  if DefMgr:checkFilterString(LettersContext) then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    self.view.widgets.rlb_Context:setText("")
    return
  end
  if Utf8StringLen(LettersContext) > 800 then
    ShowGameTips(GetS(6079), 3)
  end
  if string.len(LettersContext) == 0 then
    self.view.widgets.rlb_Context:setText(GetS(10646))
    self.view.widgets.rlb_Context:setColor({
      r = 77,
      g = 112,
      b = 117
    })
  else
    self.view.widgets.rlb_Context:setColor({
      r = 61,
      g = 69,
      b = 70
    })
  end
end

function lettersFramePageCtrl:TittleGainFocus()
  LettersTitle_OnFocusGained()
end

function lettersFramePageCtrl:ContextGainFocus(obj, context)
  LettersContext_OnFocusGained()
end

function lettersFramePageCtrl:Btn_HideAuthorNameClick()
  LetterAnonymityCheck()
end

function lettersFramePageCtrl:GetTitle()
  return self.view.widgets.rlb_Tittle
end

function lettersFramePageCtrl:GetContext()
  return self.view.widgets.rlb_Context
end

function lettersFramePageCtrl:GetAuthorName()
  return self.view.widgets.rlb_AuthorName
end

function lettersFramePageCtrl:GetSaveButton()
  return self.view.widgets.btn_Save
end

function lettersFramePageCtrl:GetCloseButton()
  return self.view.widgets.btn_Close
end

function lettersFramePageCtrl:GetHideAuthorButton()
  return self.view.widgets.btn_HideAuthorName
end

function lettersFramePageCtrl:SetMaskButton(tag)
  if tag then
    self.view.widgets.btn_MaskBtn:setWidth(10)
    self.view.widgets.btn_MaskBtn:setHeight(10)
    self.view.widgets.btn_MaskBtn:setPosition(635, 355)
  else
    self.view.widgets.btn_MaskBtn:setWidth(850)
    self.view.widgets.btn_MaskBtn:setHeight(600)
    self.view.widgets.btn_MaskBtn:setPosition(200, 100)
  end
end

function lettersFramePageCtrl:Btn_MaskButtonClick(obj, context)
  LettersCheck_ShowTips()
end

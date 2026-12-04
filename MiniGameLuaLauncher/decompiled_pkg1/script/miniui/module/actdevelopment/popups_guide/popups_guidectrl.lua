local popups_guideCtrl = Class("popups_guideCtrl", ClassList.UIBaseCtrl)

function popups_guideCtrl:Create(param)
  return ClassList.popups_guideCtrl.new(param)
end

function popups_guideCtrl:Init(param)
end

function popups_guideCtrl:Start()
  self.view.widgets.loader_letter:setURL("ui/mobile/texture0/bigtex/img_letter_guide.png")
end

function popups_guideCtrl:Refresh()
  self.view.widgets.text_title:setText(GetS(1110001))
  self.view.widgets.text_content:setText(GetS(1110003))
  self.view.widgets.btn_txt:setText(GetS(1110002))
  if GetInst("mainDataMgr"):GetNewUser() then
    standReportEvent("3902", "NEWPLAYER_GUIDE_MAIL", "Start", "view")
  end
  if GetInst("mainDataMgr"):GetOldUser() then
    standReportEvent("3902", "OLDPLAYER_GUIDE_MAIL", "Start", "view")
  end
end

function popups_guideCtrl:Reset()
end

function popups_guideCtrl:FGUIHandleEvent(eventName)
end

function popups_guideCtrl:Btn_adventureClick(eventName)
  GetInst("MiniUIManager"):CloseUI("popups_guideAutoGen")
  if GetInst("mainDataMgr"):GetNewUser() then
    standReportEvent("3902", "NEWPLAYER_GUIDE_MAIL", "Start", "click")
  end
  if GetInst("mainDataMgr"):GetOldUser() then
    standReportEvent("3902", "OLDPLAYER_GUIDE_MAIL", "Start", "click")
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main")
  if ctrl then
    return ctrl:StartGuide()
  end
end

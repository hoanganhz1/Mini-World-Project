local xumengyuan_popupsCtrl = Class("xumengyuan_popupsCtrl", ClassList.UIBaseCtrl)

function xumengyuan_popupsCtrl:Create(param)
  return ClassList.xumengyuan_popupsCtrl.new(param)
end

function xumengyuan_popupsCtrl:Init(param)
  self.super:Init(param)
end

function xumengyuan_popupsCtrl:Start()
  self.super:Start()
end

function xumengyuan_popupsCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.bg_xumengyuan_popups:setURL("ui/mobile/texture0/bigtex/bg_xumengyuan_popups.png")
  standReportEvent("1003", "CONCERT_POPUP", "Popupui", "view")
end

function xumengyuan_popupsCtrl:Reset()
  self.super:Reset()
end

function xumengyuan_popupsCtrl:FGUIHandleEvent(eventName)
end

function xumengyuan_popupsCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("xumengyuan_popupsAutoGen")
end

function xumengyuan_popupsCtrl:BtnJoinClick()
  standReportEvent("1003", "CONCERT_POPUP", "Gobutton", "click")
  if not GetInst("MiNiMusicFestivalDataMgr"):IsInXuMengYuanConcertTime() then
    ShowGameTips("\230\156\170\229\136\176\229\188\128\229\144\175\230\151\182\233\151\180")
    return
  end
  MainMenuBtn_OnClick()
  threadpool:work(function()
    while true do
      if not ClientCurGame then
        threadpool:wait(1)
      elseif ClientCurGame and ClientCurGame:isInGame() then
        threadpool:wait(1)
      else
        GetInst("MiNiMusicFestivalService"):OpenUI(2)
        break
      end
    end
  end)
end

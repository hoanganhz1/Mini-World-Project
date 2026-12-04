local newbie_beLost_v13Ctrl = Class("newbie_beLost_v13Ctrl", ClassList.UIBaseCtrl)

function newbie_beLost_v13Ctrl:Create(param)
  return ClassList.newbie_beLost_v13Ctrl.new(param)
end

function newbie_beLost_v13Ctrl:Init(param)
  self.super:Init(param)
end

function newbie_beLost_v13Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function newbie_beLost_v13Ctrl:Refresh()
  self.super:Refresh()
  standReportEvent("9933", "NEWPLAYER_GUIDE_TASK", "-", "view")
end

function newbie_beLost_v13Ctrl:Reset()
  self.super:Reset()
end

function newbie_beLost_v13Ctrl:FGUIHandleEvent(eventName)
end

function newbie_beLost_v13Ctrl:BtnCloseClick()
  standReportEvent("9933", "NEWPLAYER_GUIDE_TASK", "CloseButton", "click")
  self:finishStep()
  GetInst("MiniUIManager"):CloseUI("newbie_beLost_v13AutoGen", true)
  self:gotoOnlineHallGuide()
end

function newbie_beLost_v13Ctrl:Btn_laterClick()
  standReportEvent("9933", "NEWPLAYER_GUIDE_TASK", "NotNowButton", "click")
  self:finishStep()
  GetInst("MiniUIManager"):CloseUI("newbie_beLost_v13AutoGen", true)
  self:gotoOnlineHallGuide()
end

function newbie_beLost_v13Ctrl:BtnStartGameClick()
  standReportEvent("9933", "NEWPLAYER_GUIDE_TASK", "StartButton", "click")
  self:finishStep()
  GetInst("MiniUIManager"):CloseUI("newbie_beLost_v13AutoGen", true)
  NewbieGuideManager:StartGoInGame()
end

function newbie_beLost_v13Ctrl:gotoOnlineHallGuide()
  if NewbieGuideManager:CheckShowOnlineHallGuide() then
    minilobby_showOnlineHallGuide()
  end
end

function newbie_beLost_v13Ctrl:finishStep()
  NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_BE_LOST, true)
  NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_BE_LOST)
end

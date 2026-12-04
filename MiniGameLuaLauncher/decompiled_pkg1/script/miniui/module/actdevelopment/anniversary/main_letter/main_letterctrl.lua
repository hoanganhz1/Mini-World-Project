local main_letterCtrl = Class("main_letterCtrl", ClassList.UIBaseCtrl)

function main_letterCtrl:Create(param)
  return ClassList.main_letterCtrl.new(param)
end

function main_letterCtrl:Init(param)
  self.super:Init(param)
end

function main_letterCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_letterCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(9000)
  self.view.widgets.tfTitle:setText(GetS(102646))
  self.view.widgets.tfDesc1:setText(GetS(102647))
  self.view.widgets.tfDesc2:setText(GetS(102648))
  self.view.widgets.tfDesc3:setText(GetS(102649))
  standReportEvent("9925", "MINI_INVITATION", "Invitation", "view")
  local _trans = self.view.root:getTransition("t0")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
end

function main_letterCtrl:Reset()
  self.super:Reset()
end

function main_letterCtrl:FGUIHandleEvent(eventName)
end

function main_letterCtrl:BtnCloseClick(obj, context)
  self:CloseAnimation(1)
end

function main_letterCtrl:BtnGoClick(obj, context)
  standReportEvent("9925", "MINI_INVITATION", "Invitation", "click")
  self:CloseAnimation(2)
end

function main_letterCtrl:CloseAnimation(type)
  self:UpdateKv()
  local _trans = self.view.root:getTransition("chuchang")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play", function()
    GetInst("MiniUIManager"):CloseUI("main_letterAutoGen", true)
    if type == 2 then
      GetInst("ActivityAnniversaryManager"):OpenAnniversaryMainView(type)
    end
  end)
end

function main_letterCtrl:UpdateKv()
  setkv("anniversary_invite_letter", 1)
end

local main_anniversary_rulesCtrl = Class("main_anniversary_rulesCtrl", ClassList.UIBaseCtrl)

function main_anniversary_rulesCtrl:Create(param)
  return ClassList.main_anniversary_rulesCtrl.new(param)
end

function main_anniversary_rulesCtrl:Init(param)
  self.super:Init(param)
end

function main_anniversary_rulesCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_anniversary_rulesCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(9102)
  local msg = self.model:GetIncomingParam()
  local str = GetS(msg.id)
  self.view.widgets.title_content:setText(str)
end

function main_anniversary_rulesCtrl:Reset()
  self.super:Reset()
end

function main_anniversary_rulesCtrl:FGUIHandleEvent(eventName)
end

function main_anniversary_rulesCtrl:FrameTitleBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_anniversary_rulesAutoGen")
end

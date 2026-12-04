local main_popup_helpCtrl = Class("main_popup_helpCtrl", ClassList.UIBaseCtrl)

function main_popup_helpCtrl:Create(param)
  return ClassList.main_popup_helpCtrl.new(param)
end

function main_popup_helpCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_helpCtrl:Start()
  self.super:Start()
end

function main_popup_helpCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.view.widgets.content:setText(param)
  end
end

function main_popup_helpCtrl:Reset()
  self.super:Reset()
end

function main_popup_helpCtrl:FGUIHandleEvent(eventName)
end

function main_popup_helpCtrl:FrameClosebtnClick()
  GetInst("MiniUIManager"):CloseUI("main_popup_helpAutoGen")
end

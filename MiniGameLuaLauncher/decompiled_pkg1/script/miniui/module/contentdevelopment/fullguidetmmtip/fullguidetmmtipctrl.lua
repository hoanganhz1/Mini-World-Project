local FullGuideTmmTipCtrl = Class("FullGuideTmmTipCtrl", ClassList.UIBaseCtrl)

function FullGuideTmmTipCtrl:Create(param)
  return ClassList.FullGuideTmmTipCtrl.new(param)
end

function FullGuideTmmTipCtrl:Init(param)
  self.super:Init(param)
end

function FullGuideTmmTipCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function FullGuideTmmTipCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  local param = self.model:GetIncomingParam() or {}
  if "string" ~= type(param.content) then
    self:CloseUI()
    return
  end
  self.view.widgets.content:setText(param.content)
end

function FullGuideTmmTipCtrl:Reset()
  self.super:Reset()
end

function FullGuideTmmTipCtrl:Remove()
  self.super:Reset()
end

function FullGuideTmmTipCtrl:FGUIHandleEvent(eventName)
end

function FullGuideTmmTipCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("FullGuideTmmTipAutoGen")
end

function FullGuideTmmTipCtrl:RootOnClick(obj, context)
  local param = self.model:GetIncomingParam() or {}
  self:CloseUI()
  if "function" == type(param.clickHideCb) then
    SafeCallFunc(param.clickHideCb)
  end
end

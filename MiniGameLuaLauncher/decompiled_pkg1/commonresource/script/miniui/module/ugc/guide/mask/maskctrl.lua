local MaskCtrl = Class("MaskCtrl", ClassList.UIBaseCtrl)

function MaskCtrl:Create(param)
  return ClassList.MaskCtrl.new(param)
end

function MaskCtrl:Init(param)
  self.super:Init(param)
end

function MaskCtrl:SetMaskCfg(cfg)
  self.view:SetEmtpy(cfg)
end

function MaskCtrl:ResetScreenSize()
  self.view:ResetScreenSize()
end

function MaskCtrl:FGUIHandleEvent(eventName)
end

function MaskCtrl:Reset()
  self.super:Reset()
  self.view:ClearSet()
end

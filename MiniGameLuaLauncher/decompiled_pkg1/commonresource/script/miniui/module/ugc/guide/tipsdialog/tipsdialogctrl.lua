local TipsDialogCtrl = Class("TipsDialogCtrl", ClassList.UIBaseCtrl)

function TipsDialogCtrl:Create(param)
  return ClassList.TipsDialogCtrl.new(param)
end

function TipsDialogCtrl:Init(param)
  self.super:Init(param)
end

function TipsDialogCtrl:Start()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnLeft, UIEventType_Click, function(ctx)
    self:BtnLeftClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnRight, UIEventType_Click, function(ctx)
    self:BtnRightClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.elf, UIEventType_Click, function(ctx)
    self:ClickAnimation()
  end)
end

function TipsDialogCtrl:SetCfg(cfg)
  self.cfg = cfg
  self.autoCloseTime = cfg.autoCloseTime
  cfg.dialogType = cfg.dialogType or GuideCfg.DialogType.A
  self.view:SetCfg(cfg)
  if cfg.dialogType ~= GuideCfg.DialogType.B then
    self:SetNextText()
  end
end

function TipsDialogCtrl:SetInterfaces(interfaces)
  self.interfaces = interfaces
end

function TipsDialogCtrl:BtnRightClick()
  if not self.cfg then
    return
  end
  if self.cfg.dialogType == GuideCfg.DialogType.B then
    if self.cfg.BtnRightFn then
      self.cfg.BtnRightFn()
    end
  else
    self:SetNextText()
  end
end

function TipsDialogCtrl:BtnLeftClick()
  if not self.cfg then
    return
  end
  if self.cfg.dialogType == GuideCfg.DialogType.B and self.cfg.BtnLeftFn then
    self.cfg.BtnLeftFn()
  end
end

function TipsDialogCtrl:SetNextText()
  local isc = self.view:SetNextText()
  if isc then
  else
    self.view:SetDialogAVisible(false)
    self.interfaces.PushEvent(GuideCfg.Event.TipsEnd)
  end
end

function TipsDialogCtrl:ClickAnimation()
  self.view:SetDialogAVisible(true)
end

function TipsDialogCtrl:Refresh()
end

function TipsDialogCtrl:Reset()
end

function TipsDialogCtrl:FGUIHandleEvent(eventName)
end

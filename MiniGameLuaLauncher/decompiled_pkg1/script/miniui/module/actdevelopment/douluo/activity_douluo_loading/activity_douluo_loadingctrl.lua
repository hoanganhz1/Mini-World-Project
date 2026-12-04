local activity_douluo_loadingCtrl = Class("activity_douluo_loadingCtrl", ClassList.UIBaseCtrl)

function activity_douluo_loadingCtrl:Create(param)
  return ClassList.activity_douluo_loadingCtrl.new(param)
end

function activity_douluo_loadingCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_loadingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.rotation = self.view.widgets.img_loading02:getRotation()
  self.alpha = self.view.widgets.img_loading02:getAlpha()
end

function activity_douluo_loadingCtrl:Refresh()
  self.super:Refresh()
  self:RunTransition()
end

function activity_douluo_loadingCtrl:RunTransition()
  self.view.widgets.img_loading02:setRotation(self.rotation)
  self.view.widgets.img_loading02:setAlpha(self.alpha)
  local t = self.view.root:getTransition("yuerzhuan")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
  end)
  GetInst("MiniUIScheduler"):regGloabel(function()
    if GetInst("MiniUIManager"):IsShown("activity_douluo_loadingAutoGen") and not tolua.isnull(self.view.root) then
      self:RunTransition()
    end
  end, 4.5, 0, nil, false)
end

function activity_douluo_loadingCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_loadingCtrl:FGUIHandleEvent(eventName)
end

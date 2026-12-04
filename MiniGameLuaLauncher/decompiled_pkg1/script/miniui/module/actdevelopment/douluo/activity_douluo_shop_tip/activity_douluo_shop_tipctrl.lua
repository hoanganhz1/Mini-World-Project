local activity_douluo_shop_tipCtrl = Class("activity_douluo_shop_tipCtrl", ClassList.UIBaseCtrl)

function activity_douluo_shop_tipCtrl:Create(param)
  return ClassList.activity_douluo_shop_tipCtrl.new(param)
end

function activity_douluo_shop_tipCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_shop_tipCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_shop_tipCtrl:Refresh()
  self.super:Refresh()
end

function activity_douluo_shop_tipCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_shop_tipCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_shop_tipCtrl:FrameClosebtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_shop_tipAutoGen", true)
end

function activity_douluo_shop_tipCtrl:Btn_goClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_shop_tipAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_shopAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_rankingAutoGen", true)
end

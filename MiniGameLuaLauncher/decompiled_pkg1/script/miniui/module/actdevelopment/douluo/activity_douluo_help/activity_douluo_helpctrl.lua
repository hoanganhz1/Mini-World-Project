local activity_douluo_helpCtrl = Class("activity_douluo_helpCtrl", ClassList.UIBaseCtrl)

function activity_douluo_helpCtrl:Create(param)
  return ClassList.activity_douluo_helpCtrl.new(param)
end

function activity_douluo_helpCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_helpCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_helpCtrl:Refresh()
  self.super:Refresh()
end

function activity_douluo_helpCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_helpCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_helpCtrl:FrameClosebtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_helpAutoGen", true)
end

function activity_douluo_helpCtrl:Btn_yellowClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_helpAutoGen", true)
end

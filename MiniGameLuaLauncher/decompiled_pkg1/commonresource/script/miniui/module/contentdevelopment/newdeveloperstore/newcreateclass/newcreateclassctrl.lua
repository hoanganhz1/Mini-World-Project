local NewCreateClassCtrl = Class("NewCreateClassCtrl", ClassList.UIBaseCtrl)

function NewCreateClassCtrl:Create(param)
  return ClassList.NewCreateClassCtrl.new(param)
end

function NewCreateClassCtrl:Init(param)
  self.super:Init(param)
end

function NewCreateClassCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function NewCreateClassCtrl:Refresh()
  self.super:Refresh()
end

function NewCreateClassCtrl:Reset()
  self.super:Reset()
end

function NewCreateClassCtrl:Remove()
  self.super:Reset()
end

function NewCreateClassCtrl:FGUIHandleEvent(eventName)
end

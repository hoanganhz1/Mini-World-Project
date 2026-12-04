local NewCreateClassView = Class("NewCreateClassView", ClassList.UIBaseView)

function NewCreateClassView:Create(param)
  return ClassList.NewCreateClassView.new(param)
end

function NewCreateClassView:Init(param)
  self.super:Init(param)
end

function NewCreateClassView:InitView()
end

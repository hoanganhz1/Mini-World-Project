local thermometerFrameView = ClassEx("thermometerFrameView", ClassList.UIBaseView)

function thermometerFrameView:Create(param)
  return ClassList.thermometerFrameView.new(param)
end

function thermometerFrameView:Init(param)
  self.super:Init(param)
end

function thermometerFrameView:InitView()
end

local StarConvertFrameView = Class("StarConvertFrameView", ClassList.UIBaseView)

function StarConvertFrameView:Create(param)
  return ClassList.StarConvertFrameView.new(param)
end

function StarConvertFrameView:Init(param)
  self.super:Init(param)
end

function StarConvertFrameView:InitView()
  self.widgets.StarConvertFrameHasMiniNum:setText(AccountManager:getAccountData():getMiniCoin())
end

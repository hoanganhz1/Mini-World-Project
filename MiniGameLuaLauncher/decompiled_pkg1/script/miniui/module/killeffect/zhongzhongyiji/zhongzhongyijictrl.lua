local zhongzhongyijiCtrl = Class("zhongzhongyijiCtrl", ClassList.UIBaseCtrl)

function zhongzhongyijiCtrl:Create(param)
  return ClassList.zhongzhongyijiCtrl.new(param)
end

function zhongzhongyijiCtrl:Init(param)
  self.super:Init(param)
end

function zhongzhongyijiCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameLevel(3001)
end

function zhongzhongyijiCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local str = GetS(50692 + param.killNum)
  self.view.root:getChild("n6"):setText(str)
  self.view.root:getChild("n0"):setPlaySettings(0, -1, 1)
  local shanguang = self.view.root:getChild("n8")
  if shanguang then
    shanguang:setPlaySettings(0, -1, 1)
  end
end

function zhongzhongyijiCtrl:Reset()
  self.super:Reset()
end

function zhongzhongyijiCtrl:FGUIHandleEvent(eventName)
end

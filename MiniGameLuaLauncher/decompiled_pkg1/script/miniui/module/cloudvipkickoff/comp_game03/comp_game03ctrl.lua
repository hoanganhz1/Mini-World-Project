local Comp_Game03Ctrl = Class("Comp_Game03Ctrl", ClassList.UIBaseCtrl)

function Comp_Game03Ctrl:Create(param)
  return ClassList.Comp_Game03Ctrl.new(param)
end

function Comp_Game03Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_Game03Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_Game03Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:setClickPass(true)
  self.cnt = 5
  if not self.timeKey then
    self.timeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 1, -1, 0, false)
  end
  self:Update()
end

function Comp_Game03Ctrl:Update()
  if self.cnt <= 0 then
    GetInst("MiniUIManager"):CloseUI("Comp_Game03AutoGen")
    return
  end
  self.view.widgets.title_info01:setText(GetS(500310, self.model:GetIncomingParam().kickName, self.cnt))
  self.cnt = self.cnt - 1
end

function Comp_Game03Ctrl:Reset()
  self.super:Reset()
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function Comp_Game03Ctrl:FGUIHandleEvent(eventName)
end

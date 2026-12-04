local Comp_Game02Ctrl = Class("Comp_Game02Ctrl", ClassList.UIBaseCtrl)

function Comp_Game02Ctrl:Create(param)
  return ClassList.Comp_Game02Ctrl.new(param)
end

function Comp_Game02Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_Game02Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_Game02Ctrl:Refresh()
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

function Comp_Game02Ctrl:Update()
  if self.cnt <= 0 then
    GoToMainMenu()
    GetInst("MiniUIManager"):CloseUI("Comp_Game02AutoGen")
    return
  end
  self.view.widgets.title_info01:setText(GetS(500309, self.cnt))
  self.cnt = self.cnt - 1
end

function Comp_Game02Ctrl:Reset()
  self.super:Reset()
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function Comp_Game02Ctrl:FGUIHandleEvent(eventName)
end

function Comp_Game02Ctrl:Btn_syClick()
  GoToMainMenu()
  GetInst("MiniUIManager"):CloseUI("Comp_Game02AutoGen")
end

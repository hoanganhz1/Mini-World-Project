local UIBaseCtrl = Class("UIBaseCtrl")

function UIBaseCtrl:Create(param)
  return ClassList.UIBaseCtrl.new(param)
end

function UIBaseCtrl:Init(param)
  self.param = param
  self.define = {}
  self.define.uiName = string.gsub(self.className, "Ctrl", "")
  self.event = {}
end

function UIBaseCtrl:Start()
  self.model:SetIncomingParam(self.param)
end

function UIBaseCtrl:Refresh()
  local disableOperateUI = false
  if self.model:GetIncomingParam() then
    disableOperateUI = self.model:GetIncomingParam().disableOperateUI
  end
  if not disableOperateUI and ClientCurGame and ClientCurGame.setOperateUI and self.model:GetOperateUI() == 0 then
    ClientCurGame:setOperateUI(true)
  end
  self.model:IncreaseOperateUI()
end

function UIBaseCtrl:Reset()
  local disableOperateUI = false
  if self.model:GetIncomingParam() then
    disableOperateUI = self.model:GetIncomingParam().disableOperateUI
  end
  if not disableOperateUI and ClientCurGame and ClientCurGame.setOperateUI and self.model:GetOperateUI() == 1 then
    ClientCurGame:setOperateUI(false)
  end
  self.model:DecreaseOperateUI()
end

function UIBaseCtrl:RegisterEvent(eventName)
  if self.view.uiType == UIType.OgreUI then
    self.view.root:RegisterEvent(eventName)
    table.insert(self.event, eventName)
  elseif self.view.uiType == UIType.FGUI then
    GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, eventName, self.FGUIHandleEvent)
  end
end

function UIBaseCtrl:UnRegisterEvent(eventName)
  if self.view.uiType == UIType.OgreUI then
    self.view.root:UnRegisterEvent(eventName)
    for i = 1, #self.event do
      if self.event[i] == eventName then
        table.remove(self.event, i)
      end
    end
  elseif self.view.uiType == UIType.FGUI then
    GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.view.root, eventName)
  end
end

function UIBaseCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function UIBaseCtrl:FGUIHandleEvent(eventName)
end

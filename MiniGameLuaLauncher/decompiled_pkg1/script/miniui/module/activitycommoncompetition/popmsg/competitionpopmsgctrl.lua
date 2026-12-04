local ctrl = Class("CompetitionPopMsgCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:Init(param)
  self.super.Init(self, param)
end

function ctrl:RegisterUIEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.closeBtn, UIEventType_Click, self.closeBtn, self)
end

function ctrl:closeBtn()
  CompetitionLotteryMgr:ClosePopMsg()
end

function ctrl:onShow()
  local title = self.model:GetIncomingParam().title
  local content = self.model:GetIncomingParam().content
  self.view:SetContent(content)
  self.view:SetTitle(title)
end

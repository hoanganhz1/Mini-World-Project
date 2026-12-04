local MiniUILoginTipsCtrl = Class("MiniUILoginTipsCtrl", ClassList.UIBaseCtrl)

function MiniUILoginTipsCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginTipsCtrl:Init(param)
  self.super.Init(self, param)
  self.callFunc_ok = nil
  self.callFunc_no = nil
end

function MiniUILoginTipsCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_yes_0, UIEventType_Click, self.OnBtnYesClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_yes_1, UIEventType_Click, self.OnBtnYesClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_yes_2, UIEventType_Click, self.OnBtnYesClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_yes_3, UIEventType_Click, self.OnBtnYesClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_no_0, UIEventType_Click, self.OnBtnNoClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_no_2, UIEventType_Click, self.OnBtnNoClick, self)
end

function MiniUILoginTipsCtrl:OnBtnYesClick()
  if self.callFunc_ok and type(self.callFunc_ok) == "function" then
    self.callFunc_ok()
  end
  g_AddTeamupRunTimes()
  GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
  self:OnBtnCloseClick()
end

function MiniUILoginTipsCtrl:OnBtnNoClick()
  if self.callFunc_no and type(self.callFunc_no) == "function" then
    self.callFunc_no()
  end
  self:OnBtnCloseClick()
end

function MiniUILoginTipsCtrl:OnShow()
  local incommingData = self.model:GetIncomingParam()
  local title = GetS(16138)
  local okBtnStr = GetS(9217)
  local noBtnStr = GetS(1277)
  local content = ""
  if incommingData then
    if incommingData.bSingleBtn then
      okBtnStr = GetS(3694)
    end
    title = incommingData.title or title
    content = incommingData.content or content
    okBtnStr = incommingData.str_up or okBtnStr
    noBtnStr = incommingData.str_down or noBtnStr
    bCustom = incommingData.isCustom or false
    self.view:UpdatePopupView(title, content, okBtnStr, noBtnStr, incommingData.bSingleBtn, bCustom)
    if incommingData.callback_up then
      self.callFunc_ok = incommingData.callback_up
    end
    if incommingData.callback_down then
      self.callFunc_no = incommingData.callback_down
    end
  end
end

function MiniUILoginTipsCtrl:Refresh()
end

function MiniUILoginTipsCtrl:OnRemove()
end

function MiniUILoginTipsCtrl:OnBtnBackClick()
end

function MiniUILoginTipsCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUILoginTipsAutoGen")
end

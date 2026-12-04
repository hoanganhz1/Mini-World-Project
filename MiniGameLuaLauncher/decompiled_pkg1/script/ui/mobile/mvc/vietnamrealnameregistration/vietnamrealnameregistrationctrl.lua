local VietnamRealNameRegistrationCtrl = Class("VietnamRealNameRegistrationCtrl", ClassList.UIBaseCtrl)

function VietnamRealNameRegistrationCtrl:Create(param)
  return ClassList.VietnamRealNameRegistrationCtrl.new(param)
end

function VietnamRealNameRegistrationCtrl:Init(param)
end

function VietnamRealNameRegistrationCtrl:Start()
end

function VietnamRealNameRegistrationCtrl:Refresh()
end

function VietnamRealNameRegistrationCtrl:Reset()
end

function VietnamRealNameRegistrationCtrl:RegisterEvent(eventName)
end

function VietnamRealNameRegistrationCtrl:UnRegisterEvent(eventName)
end

function VietnamRealNameRegistrationCtrl:OKBtnClick()
  local ret = self.view:HasFilledContent()
  if ret then
    GetInst("UIManager"):Close("VietnamRealNameRegistration")
  end
end

function VietnamRealNameRegistrationCtrl:ExitBtnClick()
  Log("gotoGame exit")
  GameExit()
end

function VietnamRealNameRegistrationCtrl:CloseBtnClick()
  GameExit()
end

function VietnamRealNameRegistrationCtrl:AppEditOnEnterPressed()
end

function VietnamRealNameRegistrationCtrl:MailEditOnEnterPressed()
end

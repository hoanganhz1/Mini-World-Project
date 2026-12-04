local MultiOptionFrameCtrl = ClassEx("MultiOptionFrameCtrl", ClassList.UIBaseCtrl)

function MultiOptionFrameCtrl:Create(param)
  return ClassList.MultiOptionFrameCtrl.new(param)
end

function MultiOptionFrameCtrl:Init(param)
end

function MultiOptionFrameCtrl:Start()
end

function MultiOptionFrameCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.view:Update(incomingParam)
end

function MultiOptionFrameCtrl:Reset()
end

function MultiOptionFrameCtrl:OnClose(strType)
  GetInst("MiniUIManager"):CloseUI("MultiOptionFrameAutoGen")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.callBack then
    incomingParam.callBack(strType, incomingParam.optionIds)
  end
end

function MultiOptionFrameCtrl:CloseBtnClicked()
  self:OnClose("cancel", 0)
end

function MultiOptionFrameCtrl:OkBtnClicked()
  self:OnClose("ok")
end

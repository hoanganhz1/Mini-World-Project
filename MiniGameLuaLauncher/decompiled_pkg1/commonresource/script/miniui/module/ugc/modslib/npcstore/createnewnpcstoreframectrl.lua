local CreateNewNPCStoreFrameCtrl = ClassEx("CreateNewNPCStoreFrameCtrl", ClassList.UIBaseCtrl)

function CreateNewNPCStoreFrameCtrl:Create(param)
  return ClassList.CreateNewNPCStoreFrameCtrl.new(param)
end

function CreateNewNPCStoreFrameCtrl:Init(param)
end

function CreateNewNPCStoreFrameCtrl:Start()
end

function CreateNewNPCStoreFrameCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.title then
    self.view:SetTitle(incomingParam.title)
  end
  if incomingParam.btnTitle then
    self.view:SetNewBtnTitle(incomingParam.btnTitle)
  end
end

function CreateNewNPCStoreFrameCtrl:Reset()
end

function CreateNewNPCStoreFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("CreateNewNPCStoreFrameAutoGen")
end

function CreateNewNPCStoreFrameCtrl:NewBtnClicked()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.callback then
    incomingParam.callback()
  end
  self:CloseBtnClicked()
end

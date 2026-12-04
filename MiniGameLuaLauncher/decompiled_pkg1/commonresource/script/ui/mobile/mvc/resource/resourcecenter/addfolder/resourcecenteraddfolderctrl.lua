local ResourceCenterAddFolderCtrl = Class("ResourceCenterAddFolderCtrl", ClassList.UIBaseCtrl)

function ResourceCenterAddFolderCtrl:Create(param)
  return ClassList.ResourceCenterAddFolderCtrl.new(param)
end

function ResourceCenterAddFolderCtrl:Init(param)
end

function ResourceCenterAddFolderCtrl:Start()
end

function ResourceCenterAddFolderCtrl:Refresh()
  local str = self.model:getIncomeName()
  self.view:SetEditText(str)
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
end

function ResourceCenterAddFolderCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  self.model:SetIncomingParam(nil)
  self.view:SetEditText("")
end

function ResourceCenterAddFolderCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterAddFolderCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterAddFolderCtrl:ConfirmBtnClicked()
  local data = self.model:GetIncomingParam()
  local str_name = self.view:GetEditText()
  print("ResourceCenterAddFolderCtrl:ConfirmBtnClicked()--", str_name)
  if DefMgr:checkFilterString(str_name) then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    getglobal("ResourceCenterAddFolderContentNameEdit"):Clear()
    return
  end
  if data.opType == "add" and data.callback then
    data.callback(str_name)
  elseif data.opType == "modify" and data.callback then
    data.callback(str_name)
  end
  self:CloseBtnClicked()
end

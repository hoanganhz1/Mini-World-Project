local ModifyNameCtrl = Class("ModifyNameCtrl", ClassList.UIBaseCtrl)

function ModifyNameCtrl:Create(param)
  return ClassList.ModifyNameCtrl.new(param)
end

function ModifyNameCtrl:Init(param)
end

function ModifyNameCtrl:Start()
end

function ModifyNameCtrl:Refresh()
end

function ModifyNameCtrl:Reset()
end

function ModifyNameCtrl:OnTextEditFocusGained()
  local text = ReplaceFilterString(this:GetText())
  if text == GetS(9233) then
    getglobal("CloudServerNoticeTextEdit"):SetText("")
  end
end

function ModifyNameCtrl:OnTextEditOnFocusLost()
  local text = ReplaceFilterString(this:GetText())
  if text == "" then
    this:SetText(GetS(9233))
  else
    this:SetText(text)
  end
end

function ModifyNameCtrl:SureBtnClick()
  local text = ReplaceFilterString(self.view:getEditText())
  if text == "" or text == GetS(9233) then
    ShowGameTips(GetS(10625))
  else
    local objId = self.model:GetIncomingParam().objId
    if objId then
      AIFunctionMgr:modifyName(objId, text)
    end
    GetInst("UIManager"):Close("ModifyName")
  end
end

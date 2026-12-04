local TemplateCtrl = Class("TemplateCtrl", ClassList.UIBaseCtrl)

function TemplateCtrl:Create(param)
  return ClassList.TemplateCtrl.new(param)
end

function TemplateCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
end

function TemplateCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self:RegisterEvent("GIE_LEAVE_WORLD")
  self.model:SetTitles(self.model:GetIncomingParam())
  self:SelectType(self.define.selectTypeEnum.type1)
end

function TemplateCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function TemplateCtrl:Reset()
  self.model:SetSelectTimes(0)
end

function TemplateCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function TemplateCtrl:SelectType(chooseType)
  local curSelectType = self.model:GetSelectType() or self.define.selectTypeEnum.none
  if curSelectType ~= chooseType then
    local exampleData = self.model:GetByKey("exampleData")
    self.model:SetSelectType(chooseType)
    self.model:SetSelectTimes(self.model:GetSelectTimes() + 1)
    self.view:UpdateSelectType(chooseType)
    self.view:UpdatePanel(chooseType, exampleData)
  end
end

function TemplateCtrl:TypeBtnClicked()
  local index = this:GetClientID()
  self:SelectType(index)
end

function TemplateCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

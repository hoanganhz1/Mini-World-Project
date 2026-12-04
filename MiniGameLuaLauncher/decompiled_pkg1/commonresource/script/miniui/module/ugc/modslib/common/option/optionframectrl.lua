local OptionFrameCtrl = ClassEx("OptionFrameCtrl", ClassList.UIBaseCtrl)

function OptionFrameCtrl:Create(param)
  return ClassList.OptionFrameCtrl.new(param)
end

function OptionFrameCtrl:Init(param)
end

function OptionFrameCtrl:Start()
end

function OptionFrameCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.view:Update(incomingParam)
end

function OptionFrameCtrl:Reset()
end

function OptionFrameCtrl:OnClose(strType, index)
  GetInst("MiniUIManager"):CloseUI("OptionFrameAutoGen")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    local txtName
    if 0 < index and incomingParam.optionList and incomingParam.optionList[index] then
      local data = incomingParam.optionList[index]
      txtName = data.txtName
    end
    incomingParam.OnClose(strType, index, txtName)
  end
end

function OptionFrameCtrl:CloseBtnClicked()
  self:OnClose("cancel", 0)
end

function OptionFrameCtrl:OptionBtnClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.list:getChildIndex(item)
  index = index + 1
  self:OnClose("ok", index)
  GetInst("AIEditorInterface"):StandReportEventEnter("CREATURE_PAGE", index == 1 and "BhvCard" or "AiTree", "click")
end

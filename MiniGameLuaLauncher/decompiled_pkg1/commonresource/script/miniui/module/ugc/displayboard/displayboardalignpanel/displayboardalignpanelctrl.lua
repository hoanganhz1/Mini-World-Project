local DisplayBoardAlignPanelCtrl = Class("DisplayBoardAlignPanelCtrl", ClassList.UIBaseCtrl)

function DisplayBoardAlignPanelCtrl:Create(param)
  return ClassList.DisplayBoardAlignPanelCtrl.new(param)
end

function DisplayBoardAlignPanelCtrl:Init(param)
  self.super:Init(param)
end

function DisplayBoardAlignPanelCtrl:Start()
  self.view:Start()
end

function DisplayBoardAlignPanelCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:followNode(param and param.node)
  self.view:showSelect(param and param.orderIndex)
end

function DisplayBoardAlignPanelCtrl:Reset()
  self.super:Reset()
end

function DisplayBoardAlignPanelCtrl:FGUIHandleEvent(eventName)
end

function DisplayBoardAlignPanelCtrl:close()
  GetInst("MiniUIManager"):CloseUI("DisplayBoardAlignPanelAutoGen")
end

function DisplayBoardAlignPanelCtrl:callBack(val)
  local param = self.model:GetIncomingParam()
  if param and param.callBack then
    param.callBack(val)
  end
end

function DisplayBoardAlignPanelCtrl:Con1Click(obj, context)
  self:callBack(1)
end

function DisplayBoardAlignPanelCtrl:ConClick(obj, context)
  self:callBack(2)
end

function DisplayBoardAlignPanelCtrl:Con3Click(obj, context)
  self:callBack(3)
end

function DisplayBoardAlignPanelCtrl:Con4Click(obj, context)
  self:callBack(4)
end

function DisplayBoardAlignPanelCtrl:Con5Click(obj, context)
  self:callBack(5)
end

function DisplayBoardAlignPanelCtrl:Con6Click(obj, context)
  self:callBack(6)
end

function DisplayBoardAlignPanelCtrl:Con7Click(obj, context)
  self:callBack(7)
end

function DisplayBoardAlignPanelCtrl:Con8Click(obj, context)
  self:callBack(8)
end

function DisplayBoardAlignPanelCtrl:Con9Click(obj, context)
  self:callBack(9)
end

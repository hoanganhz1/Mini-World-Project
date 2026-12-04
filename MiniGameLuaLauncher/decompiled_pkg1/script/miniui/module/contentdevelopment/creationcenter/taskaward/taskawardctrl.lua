local TaskAwardCtrl = Class("TaskAwardCtrl", ClassList.UIBaseCtrl)

function TaskAwardCtrl:Create(param)
  return ClassList.TaskAwardCtrl.new(param)
end

function TaskAwardCtrl:Init(param)
  self.super:Init(param)
end

function TaskAwardCtrl:Start()
  self.super:Start()
  local awardInfo = self.model:GetAwardInfo()
  local getAwardType = self.model:GetAwardType()
  self.view:InitView(awardInfo, getAwardType)
  self.view.widgets.awardList:setNumItems(#awardInfo)
end

function TaskAwardCtrl:Refresh()
  self.super:Refresh()
end

function TaskAwardCtrl:Reset()
  self.super:Reset()
end

function TaskAwardCtrl:AwardListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local data = self.model:GetAwardByIdx(index)
  self.view:AwardListItemRenderer(itemObj, data, actGiftType)
end

function TaskAwardCtrl:OkBtnClick()
  GetInst("MiniUIManager"):CloseUI("TaskAwardAutoGen")
end

function TaskAwardCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("TaskAwardAutoGen")
end

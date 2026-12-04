local reward_about_expireCtrl = Class("reward_about_expireCtrl", ClassList.UIBaseCtrl)

function reward_about_expireCtrl:Create(param)
  return ClassList.reward_about_expireCtrl.new(param)
end

function reward_about_expireCtrl:Init(param)
  self.super:Init(param)
end

function reward_about_expireCtrl:Start()
  self.super:Start()
end

function reward_about_expireCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  print(" reward_about_expireCtrl:Refresh()", param)
  self.super:Refresh()
  self.datas = param.items
  self.view.widgets.n2:setNumItems(#self.datas)
  standReportEvent("9906", "OVERDUE", "-", "view")
end

function reward_about_expireCtrl:Reset()
  self.super:Reset()
end

function reward_about_expireCtrl:FGUIHandleEvent(eventName)
end

function reward_about_expireCtrl:N2ItemRenderer(comp, idx, obj)
  print(" function reward_about_expireCtrl:N2ItemRenderer(comp, idx, obj) ")
  local item = tolua.cast(obj, "miniui.GComponent")
  local data = self.datas[idx + 1]
  local icon = item:getChild("n1")
  local tex = MiniuiGetItemIconTexture(data.id)
  icon:setTexture(tex)
  local num = item:getChild("n2")
  num:setText("" .. data.num)
end

function reward_about_expireCtrl:BtnSureClick()
  GetInst("UserTaskDataManager"):ReqNewNoviceTaskGetExpireAward(function(ret)
    if ret.ret == 0 then
      ShowGameTips(GetS(758))
    else
      ShowGameTips(ret.msg)
    end
  end)
  local curIndex = self.view.widgets.checkCtrl:getSelectedIndex()
  if curIndex == 1 then
    setkv("autoexpire", 1)
  end
  standReportEvent("9906", "OVERDUE", "GetButton", "click", {
    standby1 = self.view.widgets.checkCtrl:getSelectedIndex()
  })
  GetInst("MiniUIManager"):CloseUI("reward_about_expireAutoGen")
end

function reward_about_expireCtrl:BtnCancelClick()
  standReportEvent("9906", "OVERDUE", "GiveupButton", "click", {
    standby1 = self.view.widgets.checkCtrl:getSelectedIndex()
  })
  local curIndex = self.view.widgets.checkCtrl:getSelectedIndex()
  if curIndex == 1 then
    setkv("autoexpire", 0)
  end
  GetInst("MiniUIManager"):CloseUI("reward_about_expireAutoGen")
end

function reward_about_expireCtrl:BtnNoticeClick()
  local curIndex = self.view.widgets.checkCtrl:getSelectedIndex()
  if curIndex == 0 then
    self.view.widgets.checkCtrl:setSelectedIndex(1)
  else
    self.view.widgets.checkCtrl:setSelectedIndex(0)
  end
end

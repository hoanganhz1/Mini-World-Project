local CommonTipsCtrl = Class("CommonTipsCtrl", ClassList.UIBaseCtrl)

function CommonTipsCtrl:Create(param)
  return ClassList.CommonTipsCtrl.new(param)
end

function CommonTipsCtrl:Init(param)
  self.super:Init(param)
end

function CommonTipsCtrl:Start()
  self.super:Start()
  self.ctrl = self.view.root:getController("move_ctrl")
end

function CommonTipsCtrl:Refresh()
  self.super:Refresh()
  local titleText, btnText, time = self.model:GetTitleText(), self.model:GetBtnText(), self.model:GetTime()
  self.view:InitView(titleText, btnText)
  self.reg_1 = GetInst("MiniUIScheduler"):reg(function()
    self.ctrl:setSelectedIndex(1)
  end, time, 1, nil, false)
  self.reg_2 = GetInst("MiniUIScheduler"):reg(function()
    GetInst("MiniUIManager"):CloseUI("CommonTipsAutoGen")
  end, time + 1, 1, nil, false)
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function CommonTipsCtrl:Reset()
  self.super:Reset()
  self.ctrl:setSelectedIndex(0)
  if self.reg_1 then
    GetInst("MiniUIScheduler"):unreg(self.reg_1)
  end
  if self.reg_2 then
    GetInst("MiniUIScheduler"):unreg(self.reg_2)
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function CommonTipsCtrl:BtnClick()
  local cb = self.model:GetCallBack()
  if cb then
    cb()
  else
    GetInst("MiniUIManager"):CloseUI("CommonTipsAutoGen")
  end
end

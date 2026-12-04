local MessageBoxCheckBoxCtrl = Class("MessageBoxCheckBoxCtrl", ClassList.UIBaseCtrl)

function MessageBoxCheckBoxCtrl:Create(param)
  return ClassList.MessageBoxCheckBoxCtrl.new(param)
end

function MessageBoxCheckBoxCtrl:Init(param)
  self.super:Init(param)
end

function MessageBoxCheckBoxCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function MessageBoxCheckBoxCtrl:Refresh()
  self.super:Refresh()
  self.param = self.model:GetIncomingParam()
  local param = self.param
  self.view.widgets.content:setText(param.content)
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(2000)
  local sureTxt = param.sureTxt
  local cancelTxt = param.cancelTxt
  if sureTxt then
    self.view.widgets.button_sure:getChild("title"):setText(sureTxt)
  end
  if cancelTxt then
    self.view.widgets.button_cancel:getChild("title"):setText(cancelTxt)
  end
  local tipTxt = param.tipTxt
  if tipTxt then
    self.view.root:getChild("n18"):setText(tipTxt)
  end
  if param.haveTitle then
    local title = self.view.root:getChild("m1_title")
    local titleShowCtrl = self.view.root:getController("titleShow")
    title:setText(param.title)
    titleShowCtrl:setSelectedIndex(0)
  end
  self.view.widgets.button_checkbox:getController("selStatus"):setSelectedIndex(0)
  self:RefreshCheckBox()
end

function MessageBoxCheckBoxCtrl:RefreshCheckBox()
  if self.param.ignoreCheckBoxKV then
  else
    local key = self.param.key or "weekend_open_notice"
    local kv = getkv(key) or 0
    if kv == 0 then
      self.view.widgets.button_checkbox:getController("selStatus"):setSelectedIndex(0)
    else
      self.view.widgets.button_checkbox:getController("selStatus"):setSelectedIndex(1)
    end
  end
end

function MessageBoxCheckBoxCtrl:Reset()
  self.super:Reset()
end

function MessageBoxCheckBoxCtrl:FGUIHandleEvent(eventName)
end

function MessageBoxCheckBoxCtrl:Button_checkboxClick()
  local ctrl = self.view.widgets.ctrl_checkBox
  local currentSelectIndex = ctrl:getSelectedIndex()
  if currentSelectIndex == 0 then
    ctrl:setSelectedIndex(1)
  else
    ctrl:setSelectedIndex(0)
  end
  local checkBoxFunc = self.param.checkBoxFunc
  if checkBoxFunc then
    checkBoxFunc()
    self:RefreshCheckBox()
  end
end

function MessageBoxCheckBoxCtrl:Button_sureClick()
  local sureFunc = self.param.sureFunc
  if sureFunc then
    sureFunc()
  end
  GetInst("MiniUIManager"):CloseUI("MessageBoxCheckBoxAutoGen")
end

function MessageBoxCheckBoxCtrl:Button_cancelClick()
  local cancelFunc = self.param.cancelFunc
  if cancelFunc then
    cancelFunc()
  end
  GetInst("MiniUIManager"):CloseUI("MessageBoxCheckBoxAutoGen")
end

function MessageBoxCheckBoxCtrl:Button_closeClick()
  GetInst("MiniUIManager"):CloseUI("MessageBoxCheckBoxAutoGen")
end

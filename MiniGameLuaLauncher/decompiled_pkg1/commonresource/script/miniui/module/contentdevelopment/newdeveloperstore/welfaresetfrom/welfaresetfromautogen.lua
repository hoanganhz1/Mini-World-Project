local WelfareSetFromAutoGen = Class("WelfareSetFromAutoGen", ClassList.MiniUICommonNodeClass)
local WelfareSetFromCtrl, WelfareSetFromModel, WelfareSetFromView = GetInst("MiniUIManager"):GetMVC("WelfareSetFromAutoGen")

function WelfareSetFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WelfareSetFromAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function WelfareSetFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function WelfareSetFromAutoGen:onHide()
  self.ctrl:Reset()
end

function WelfareSetFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WelfareSetFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.HelpClick then
      self:HelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_delete, UIEventType_Click, function(obj, context)
    if self.btn_delete_Click then
      self:btn_delete_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_submit, UIEventType_Click, function(obj, context)
    if self.btn_submit_Click then
      self:btn_submit_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_addItem, UIEventType_Click, function(obj, context)
    if self.btn_addItem_Click then
      self:btn_addItem_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rewardNumInput, UIEventType_LostFocus, function(obj, context)
    if self.rewardNumInput_LostFocus then
      self:rewardNumInput_LostFocus(obj, context)
    end
  end)
  for i = 1, 6 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["btn_con" .. i], UIEventType_Click, function(obj, context)
      if self.btn_condition_Click then
        self:btn_condition_Click(obj, context, i)
      end
    end)
  end
  for i = 1, 4 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["btn_p" .. i], UIEventType_Click, function(obj, context)
      if self.btn_period_Click then
        self:btn_period_Click(obj, context, i)
      end
    end)
  end
  for i = 1, 2 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["btn_consume" .. i], UIEventType_Click, function(obj, context)
      if self.btn_consume_Click then
        self:btn_consume_Click(obj, context, i)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.consumeNumInput, UIEventType_LostFocus, function(obj, context)
    if self.consumeNumInput_LostFocus then
      self:consumeNumInput_LostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.indateNumInput, UIEventType_LostFocus, function(obj, context)
    if self.indateNumInput_LostFocus then
      self:indateNumInput_LostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.uploadSwitch, UIEventType_Click, function(obj, context)
    if self.UploadSwitchClick then
      self:UploadSwitchClick(obj, context)
    end
  end)
end

function WelfareSetFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_help = self.root:getChildByPath("n1.btn_help")
  self.widgets.close = self.root:getChildByPath("n1.n0.m2_close")
  self.widgets.btn_delete = self.root:getChildByPath("n1.btn_delete")
  self.widgets.btn_submit = self.root:getChildByPath("n1.btn_submit")
  self.widgets.StateCtr = self.root:getChild("n1"):getController("c1")
  self.widgets.item = self.root:getChildByPath("n1.rule.item.itemAdd")
  self.widgets.btn_addItem = self.widgets.item:getChild("AddButton")
  self.widgets.itemName = self.widgets.item:getChild("Itemname")
  self.widgets.itemDesc = self.widgets.item:getChild("Description")
  self.widgets.Ico = self.widgets.btn_addItem:getChild("icon")
  self.widgets.IcoCtr = self.widgets.btn_addItem:getController("c1")
  self.widgets.rewardNumInput = self.root:getChildByPath("n1.rule.rewardNum.numInput.n1")
  self.widgets.conditionCtrl = self.root:getChildByPath("n1.rule"):getController("condition")
  self.widgets.condition = self.root:getChildByPath("n1.rule.condition")
  for i = 1, 6 do
    self.widgets["btn_con" .. i] = self.widgets.condition:getChild("btn_con" .. i)
  end
  self.widgets.period = self.root:getChildByPath("n1.rule.period")
  for i = 1, 4 do
    self.widgets["btn_p" .. i] = self.widgets.period:getChild("btn_p" .. i)
  end
  self.widgets.consumeType = self.root:getChildByPath("n1.rule.consumeType")
  for i = 1, 2 do
    self.widgets["btn_consume" .. i] = self.widgets.consumeType:getChild("btn_consume" .. i)
  end
  self.widgets.consumeNumInput = self.root:getChildByPath("n1.rule.consumeNum.numInput.n1")
  self.widgets.indateNumInput = self.root:getChildByPath("n1.rule.indate.numInput.n1")
  self.widgets.uploadSwitch = self.root:getChildByPath("n1.rule.m2_uploadSwitch")
end

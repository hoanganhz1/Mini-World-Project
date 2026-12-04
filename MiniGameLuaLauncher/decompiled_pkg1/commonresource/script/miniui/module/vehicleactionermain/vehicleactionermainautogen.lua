local vehicleActionerMainAutoGen = Class("vehicleActionerMainAutoGen", ClassList.MiniUICommonNodeClass)
local vehicleActionerMainCtrl, vehicleActionerMainModel, vehicleActionerMainView = GetInst("MiniUIManager"):GetMVC("vehicleActionerMainAutoGen")

function vehicleActionerMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("vehicleActionerMainAutoGen", {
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

function vehicleActionerMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function vehicleActionerMainAutoGen:onHide()
  self.ctrl:Reset()
end

function vehicleActionerMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function vehicleActionerMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setRopeLeft, UIEventType_Click, function(obj, context)
    if self.SetRopeLeftBtnClicked then
      self:SetRopeLeftBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setRopeRight, UIEventType_Click, function(obj, context)
    if self.SetRopeRightBtnClicked then
      self:SetRopeRightBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setRopeSlider:getChildByPath("grip"), UIEventType_Click, function(obj, context)
    self:RopeBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setRopeSlider:getChildByPath("grip"), UIEventType_TouchEnd, function(obj, context)
    self:RopeBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setRopeSlider:getChildByPath("grip"), UIEventType_TouchMove, function(obj, context)
    self:RopeBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setAngleRight, UIEventType_Click, function(obj, context)
    if self.SetAngleRightBtnClicked then
      self:SetAngleRightBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setAngleLeft, UIEventType_Click, function(obj, context)
    if self.SetAngleLeftBtnClicked then
      self:SetAngleLeftBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setAngleSlider:getChildByPath("grip"), UIEventType_Click, function(obj, context)
    self:AngleBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setAngleSlider:getChildByPath("grip"), UIEventType_TouchEnd, function(obj, context)
    self:AngleBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setAngleSlider:getChildByPath("grip"), UIEventType_TouchMove, function(obj, context)
    self:AngleBarOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_modelScaleLeft, UIEventType_Click, function(obj, context)
    if self.RunTimeLeftBtnClicked then
      self:RunTimeLeftBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_modelScaleRight, UIEventType_Click, function(obj, context)
    if self.RunTimeRightBtnClicked then
      self:RunTimeRightBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setScaleSlider:getChildByPath("grip"), UIEventType_Click, function(obj, context)
    self:RunTimeOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setScaleSlider:getChildByPath("grip"), UIEventType_TouchEnd, function(obj, context)
    self:RunTimeOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setScaleSlider:getChildByPath("grip"), UIEventType_TouchMove, function(obj, context)
    self:RunTimeOnValueChanged()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reset, UIEventType_Click, function(obj, context)
    if self.ResetBtnClicked then
      self:ResetBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_save, UIEventType_Click, function(obj, context)
    if self.SaveBtnClicked then
      self:SaveBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_loop, UIEventType_Click, function(obj, context)
    if self.LoopBtnClicked then
      self:LoopBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.HelpBtnClicked then
      self:HelpBtnClicked(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_emptyClick then
      self:Btn_emptyClick(obj, context)
    end
  end)
end

function vehicleActionerMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_setRopeLeft = self.root:getChild("btn_setRopeLeft")
  self.widgets.btn_setRopeRight = self.root:getChild("btn_setRopeRight")
  self.widgets.btn_setAngleRight = self.root:getChild("btn_setAngleRight")
  self.widgets.btn_setAngleLeft = self.root:getChild("btn_setAngleLeft")
  self.widgets.btn_modelScaleLeft = self.root:getChild("btn_modelScaleLeft")
  self.widgets.btn_modelScaleRight = self.root:getChild("btn_modelScaleRight")
  self.widgets.btn_reset = self.root:getChild("btn_reset")
  self.widgets.btn_save = self.root:getChild("btn_save")
  self.widgets.btn_loop = self.root:getChild("btn_loop")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
  self.widgets.list_box = self.root:getChild("list_box")
  self.widgets.setScaleSlider = self.root:getChild("setScaleSlider")
  self.widgets.setRopeSlider = self.root:getChild("setRopeSlider")
  self.widgets.setAngleSlider = self.root:getChild("setAngleSlider")
end

return vehicleActionerMainAutoGen

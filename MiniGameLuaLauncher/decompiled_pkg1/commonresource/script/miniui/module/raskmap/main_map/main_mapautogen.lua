local pixelmapAutoGen = ClassEx("pixelmapAutoGen", ClassList.MiniUICommonNodeClass)
local pixelmapCtrl, pixelmapModel, pixelmapView = GetInst("MiniUIManager"):GetMVC("pixelmapAutoGen")

function pixelmapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("pixelmapAutoGen", {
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

function pixelmapAutoGen:onShow()
  self.ctrl:Refresh()
end

function pixelmapAutoGen:onHide()
  self.ctrl:Reset()
end

function pixelmapAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function pixelmapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_increase, UIEventType_Click, function(obj, context)
    if self.Btn_increaseClick then
      self:Btn_increaseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_narrow, UIEventType_Click, function(obj, context)
    if self.Btn_narrowClick then
      self:Btn_narrowClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_display, UIEventType_Click, function(obj, context)
    if self.Btn_displayClick then
      self:Btn_displayClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_question, UIEventType_Click, function(obj, context)
    if self.Btn_questionClick then
      self:Btn_questionClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_pointFrameTitleBtn, UIEventType_Click, function(obj, context)
    if self.Popups_pointFrameTitleBtnClick then
      self:Popups_pointFrameTitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_pointFrameTitleN16, UIEventType_Click, function(obj, context)
    if self.Popups_pointFrameTitleN16Click then
      self:Popups_pointFrameTitleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_pointT_btn_bb, UIEventType_Click, function(obj, context)
    if self.Popups_pointT_btn_bbClick then
      self:Popups_pointT_btn_bbClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_pointT_btn_br, UIEventType_Click, function(obj, context)
    if self.Popups_pointT_btn_brClick then
      self:Popups_pointT_btn_brClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_addpointFrameTitleBtn, UIEventType_Click, function(obj, context)
    if self.Popups_addpointFrameTitleBtnClick then
      self:Popups_addpointFrameTitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_addpointFrameTitleN16, UIEventType_Click, function(obj, context)
    if self.Popups_addpointFrameTitleN16Click then
      self:Popups_addpointFrameTitleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_addpointN40, UIEventType_Click, function(obj, context)
    if self.Popups_addpointN40Click then
      self:Popups_addpointN40Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_addpointN41, UIEventType_Click, function(obj, context)
    if self.Popups_addpointN41Click then
      self:Popups_addpointN41Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.popups_addpointN42, UIEventType_Click, function(obj, context)
    if self.Popups_addpointN42Click then
      self:Popups_addpointN42Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function pixelmapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_increase = self.root:getChild("btn_increase")
  self.widgets.btn_narrow = self.root:getChild("btn_narrow")
  self.widgets.btn_display = self.root:getChild("btn_display")
  self.widgets.btn_question = self.root:getChild("btn_question")
  self.widgets.popups_pointFrameTitleBtn = self.root:getChildByPath("popups_point.frame.title.btn")
  self.widgets.popups_pointFrameTitleN16 = self.root:getChildByPath("popups_point.frame.title.n16")
  self.widgets.popups_pointT_btn_bb = self.root:getChildByPath("popups_point.t_btn_bb")
  self.widgets.popups_pointT_btn_br = self.root:getChildByPath("popups_point.t_btn_br")
  self.widgets.popups_addpointFrameTitleBtn = self.root:getChildByPath("popups_addpoint.frame.title.btn")
  self.widgets.popups_addpointFrameTitleN16 = self.root:getChildByPath("popups_addpoint.frame.title.n16")
  self.widgets.popups_addpointN40 = self.root:getChildByPath("popups_addpoint.n40")
  self.widgets.popups_addpointN41 = self.root:getChildByPath("popups_addpoint.n41")
  self.widgets.popups_addpointN42 = self.root:getChildByPath("popups_addpoint.n42")
  self.widgets.btn_close = self.root:getChild("btn_close")
end

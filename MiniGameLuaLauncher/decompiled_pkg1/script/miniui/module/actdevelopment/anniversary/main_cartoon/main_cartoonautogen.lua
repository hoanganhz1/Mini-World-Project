local main_cartoonAutoGen = Class("main_cartoonAutoGen", ClassList.MiniUICommonNodeClass)
local main_cartoonCtrl, main_cartoonModel, main_cartoonView = GetInst("MiniUIManager"):GetMVC("main_cartoonAutoGen")

function main_cartoonAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_cartoonAutoGen", {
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

function main_cartoonAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_cartoonAutoGen:onHide()
  self.ctrl:Reset()
end

function main_cartoonAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_cartoonCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dotList, UIEventType_ClickItem, function(obj, context)
    if self.DotListClickItem then
      self:DotListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.dotList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DotListItemRenderer then
      self:DotListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_left, UIEventType_Click, function(obj, context)
    if self.Btn_leftClick then
      self:Btn_leftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right, UIEventType_Click, function(obj, context)
    if self.Btn_rightClick then
      self:Btn_rightClick(obj, context)
    end
  end)
end

function main_cartoonView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.dotList = self.root:getChild("dotList")
  self.widgets.btn_left = self.root:getChild("btn_left")
  self.widgets.btn_right = self.root:getChild("btn_right")
end

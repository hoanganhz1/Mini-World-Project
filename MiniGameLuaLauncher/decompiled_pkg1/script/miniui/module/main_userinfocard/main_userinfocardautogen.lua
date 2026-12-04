local main_userinfocardAutoGen = Class("main_userinfocardAutoGen", ClassList.MiniUICommonNodeClass)
local main_userinfocardCtrl, main_userinfocardModel, main_userinfocardView = GetInst("MiniUIManager"):GetMVC("main_userinfocardAutoGen")

function main_userinfocardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_userinfocardAutoGen", {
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

function main_userinfocardAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_userinfocardAutoGen:onHide()
  self.ctrl:Reset()
end

function main_userinfocardAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_userinfocardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.Btn_maskClick then
      self:Btn_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn1, UIEventType_Click, function(obj, context)
    if self.Btn1Click then
      self:Btn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn2, UIEventType_Click, function(obj, context)
    if self.Btn2Click then
      self:Btn2Click(obj, context)
    end
  end)
end

function main_userinfocardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_mask = self.root:getChild("btn_mask")
  self.widgets.btn1 = self.root:getChild("btn1")
  self.widgets.btn2 = self.root:getChild("btn2")
end

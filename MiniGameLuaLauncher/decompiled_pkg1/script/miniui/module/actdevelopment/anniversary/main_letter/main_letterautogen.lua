local main_letterAutoGen = Class("main_letterAutoGen", ClassList.MiniUICommonNodeClass)
local main_letterCtrl, main_letterModel, main_letterView = GetInst("MiniUIManager"):GetMVC("main_letterAutoGen")

function main_letterAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_letterAutoGen", {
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

function main_letterAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_letterAutoGen:onHide()
  self.ctrl:Reset()
end

function main_letterAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_letterCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGo, UIEventType_Click, function(obj, context)
    if self.BtnGoClick then
      self:BtnGoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function main_letterView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnGo = self.root:getChild("btnGo")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.img_paper_bg = self.root:getChild("img_paper_bg")
  self.widgets.img_ribbon_yqh = self.root:getChild("img_ribbon_yqh")
  self.widgets.tfTitle = self.root:getChild("tfTitle")
  self.widgets.tfDesc1 = self.root:getChild("tfDesc1")
  self.widgets.tfDesc2 = self.root:getChild("tfDesc2")
  self.widgets.tfDesc3 = self.root:getChild("tfDesc3")
end

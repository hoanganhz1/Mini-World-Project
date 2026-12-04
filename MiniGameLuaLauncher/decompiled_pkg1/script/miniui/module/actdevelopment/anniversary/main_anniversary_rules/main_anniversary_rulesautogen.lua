local main_anniversary_rulesAutoGen = Class("main_anniversary_rulesAutoGen", ClassList.MiniUICommonNodeClass)
local main_anniversary_rulesCtrl, main_anniversary_rulesModel, main_anniversary_rulesView = GetInst("MiniUIManager"):GetMVC("main_anniversary_rulesAutoGen")

function main_anniversary_rulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_anniversary_rulesAutoGen", {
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

function main_anniversary_rulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_anniversary_rulesAutoGen:onHide()
  self.ctrl:Reset()
end

function main_anniversary_rulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_anniversary_rulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameTitleBtn, UIEventType_Click, function(obj, context)
    if self.FrameTitleBtnClick then
      self:FrameTitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameTitleN16, UIEventType_Click, function(obj, context)
    if self.FrameTitleN16Click then
      self:FrameTitleN16Click(obj, context)
    end
  end)
end

function main_anniversary_rulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameTitleBtn = self.root:getChildByPath("frame.title.btn")
  self.widgets.frameTitleN16 = self.root:getChildByPath("frame.title.n16")
end

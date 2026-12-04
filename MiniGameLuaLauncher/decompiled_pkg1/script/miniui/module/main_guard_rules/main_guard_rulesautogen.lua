local main_guard_rulesAutoGen = Class("main_guard_rulesAutoGen", ClassList.MiniUICommonNodeClass)
local main_guard_rulesCtrl, main_guard_rulesModel, main_guard_rulesView = GetInst("MiniUIManager"):GetMVC("main_guard_rulesAutoGen")

function main_guard_rulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_guard_rulesAutoGen", {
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

function main_guard_rulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_guard_rulesAutoGen:onHide()
  self.ctrl:Reset()
end

function main_guard_rulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_guard_rulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function main_guard_rulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChildByPath("frame.title.btn")
  self.widgets.titleTxt = self.root:getChildByPath("frame.title.title")
  self.widgets.title_content = self.root:getChild("title_content")
end

local main_miniWorker_rulesAutoGen = Class("main_miniWorker_rulesAutoGen", ClassList.MiniUICommonNodeClass)
local main_miniWorker_rulesCtrl, main_miniWorker_rulesModel, main_miniWorker_rulesView = GetInst("MiniUIManager"):GetMVC("main_miniWorker_rulesAutoGen")

function main_miniWorker_rulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_miniWorker_rulesAutoGen", {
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

function main_miniWorker_rulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_miniWorker_rulesAutoGen:onHide()
  self.ctrl:Reset()
end

function main_miniWorker_rulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_miniWorker_rulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
end

function main_miniWorker_rulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.n2")
  self.widgets.content = self.root:getChild("m1_content")
end

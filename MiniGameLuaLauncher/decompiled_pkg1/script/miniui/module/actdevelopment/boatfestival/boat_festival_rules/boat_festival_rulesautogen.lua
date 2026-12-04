local boat_festival_rulesAutoGen = Class("boat_festival_rulesAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_rulesCtrl, boat_festival_rulesModel, boat_festival_rulesView = GetInst("MiniUIManager"):GetMVC("boat_festival_rulesAutoGen")

function boat_festival_rulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_rulesAutoGen", {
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

function boat_festival_rulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_rulesAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_rulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_rulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
end

function boat_festival_rulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChild("btn_close01")
  self.widgets.content = self.root:getChild("m1_content")
end

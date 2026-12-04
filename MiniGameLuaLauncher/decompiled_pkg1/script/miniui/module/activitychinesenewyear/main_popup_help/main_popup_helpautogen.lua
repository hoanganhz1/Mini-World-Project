local main_popup_helpAutoGen = Class("main_popup_helpAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_helpCtrl, main_popup_helpModel, main_popup_helpView = GetInst("MiniUIManager"):GetMVC("main_popup_helpAutoGen")

function main_popup_helpAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_helpAutoGen", {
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

function main_popup_helpAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_helpAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_helpAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_helpCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
end

function main_popup_helpView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.content = self.root:getChild("m1_content")
end

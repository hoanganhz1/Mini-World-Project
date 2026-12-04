local Comp_room01AutoGen = Class("Comp_room01AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_room01Ctrl, Comp_room01Model, Comp_room01View = GetInst("MiniUIManager"):GetMVC("Comp_room01AutoGen")

function Comp_room01AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_room01AutoGen", {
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

function Comp_room01AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_room01AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_room01AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_room01Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameCloseButton, UIEventType_Click, function(obj, context)
    if self.FrameCloseButtonClick then
      self:FrameCloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_BB, UIEventType_Click, function(obj, context)
    if self.Btn_BBClick then
      self:Btn_BBClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_BY, UIEventType_Click, function(obj, context)
    if self.Btn_BYClick then
      self:Btn_BYClick(obj, context)
    end
  end)
end

function Comp_room01View:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameCloseButton = self.root:getChildByPath("frame.closeButton")
  self.widgets.title_info03 = self.root:getChild("m1_title_info03")
  self.widgets.comp_headHeadicon = self.root:getChildByPath("comp_head.m1_headicon")
  self.widgets.comp_headHeadframe = self.root:getChildByPath("comp_head.m1_headframe")
  self.widgets.title_info04 = self.root:getChild("m1_title_info04")
  self.widgets.btn_BB = self.root:getChild("btn_BB")
  self.widgets.btn_BY = self.root:getChild("btn_BY")
end

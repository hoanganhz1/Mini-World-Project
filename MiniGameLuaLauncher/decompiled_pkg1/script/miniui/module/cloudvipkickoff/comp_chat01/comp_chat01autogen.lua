local Comp_chat01AutoGen = Class("Comp_chat01AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_chat01Ctrl, Comp_chat01Model, Comp_chat01View = GetInst("MiniUIManager"):GetMVC("Comp_chat01AutoGen")

function Comp_chat01AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_chat01AutoGen", {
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

function Comp_chat01AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_chat01AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_chat01AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_chat01Ctrl:RegisterUIEvents()
end

function Comp_chat01View:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame_headHeadicon = self.root:getChildByPath("frame_head.m1_headicon")
  self.widgets.frame_headHeadframe = self.root:getChildByPath("frame_head.m1_headframe")
  self.widgets.title_info02 = self.root:getChild("m1_title_info02")
  self.widgets.title_info03 = self.root:getChild("m1_title_info03")
  self.widgets.title_info04 = self.root:getChild("m1_title_info04")
  self.widgets.title_info06 = self.root:getChild("m1_title_info06")
  self.widgets.title_info08 = self.root:getChild("m1_title_info08")
end

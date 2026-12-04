local Comp_Game01AutoGen = Class("Comp_Game01AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_Game01Ctrl, Comp_Game01Model, Comp_Game01View = GetInst("MiniUIManager"):GetMVC("Comp_Game01AutoGen")

function Comp_Game01AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_Game01AutoGen", {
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

function Comp_Game01AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_Game01AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_Game01AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_Game01Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sb, UIEventType_Click, function(obj, context)
    if self.Btn_sbClick then
      self:Btn_sbClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy, UIEventType_Click, function(obj, context)
    if self.Btn_syClick then
      self:Btn_syClick(obj, context)
    end
  end)
end

function Comp_Game01View:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame_headHeadicon = self.root:getChildByPath("frame_head.m1_headicon")
  self.widgets.frame_headHeadframe = self.root:getChildByPath("frame_head.m1_headframe")
  self.widgets.title_info01 = self.root:getChild("m1_title_info01")
  self.widgets.title_info02 = self.root:getChild("m1_title_info02")
  self.widgets.title_info03 = self.root:getChild("m1_title_info03")
  self.widgets.btn_sb = self.root:getChild("btn_sb")
  self.widgets.btn_sy = self.root:getChild("btn_sy")
end

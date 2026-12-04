local RoleAttrFrameAutoGen = Class("RoleAttrFrameAutoGen", ClassList.MiniUICommonNodeClass)
local RoleAttrFrameCtrl, RoleAttrFrameModel, RoleAttrFrameView = GetInst("MiniUIManager"):GetMVC("RoleAttrFrameAutoGen")

function RoleAttrFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RoleAttrFrameAutoGen", {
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

function RoleAttrFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function RoleAttrFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function RoleAttrFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RoleAttrFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.gHelp, UIEventType_Click, function(obj, context)
    if self.GHelpClick then
      self:GHelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_stashBtn, UIEventType_Click, function(obj, context)
    if self.Btn_stashBtnClick then
      self:Btn_stashBtnClick(obj, context)
    end
  end, true)
  for i = 1, 4 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["btn_labelBtn" .. i], UIEventType_Click, function(obj, context)
      if self.Btn_labelBtnClick then
        self:Btn_labelBtnClick(obj, context, i)
      end
    end, true)
  end
end

function RoleAttrFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.gHelp = self.root:getChild("gHelp")
  self.widgets.btn_stashBtn = self.root:getChild("btn_stashBtn")
  self.widgets.btn_labelBtn1 = self.root:getChild("btn_labelBtn1")
  self.widgets.btn_labelBtn2 = self.root:getChild("btn_labelBtn2")
  self.widgets.btn_labelBtn3 = self.root:getChild("btn_labelBtn3")
  self.widgets.btn_labelBtn4 = self.root:getChild("btn_labelBtn4")
end

return RoleAttrFrameAutoGen

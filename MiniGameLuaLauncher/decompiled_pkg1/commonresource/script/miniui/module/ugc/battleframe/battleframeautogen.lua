local BattleFrameAutoGen = Class("BattleFrameAutoGen", ClassList.MiniUICommonNodeClass)
local BattleFrameCtrl, BattleFrameModel, BattleFrameView = GetInst("MiniUIManager"):GetMVC("BattleFrameAutoGen")

function BattleFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BattleFrameAutoGen", {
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

function BattleFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function BattleFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function BattleFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:UnRegisterUIEvents()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BattleFrameCtrl:RegisterUIEvents()
  self.btnCloseHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.OnCloseClick then
      self:OnCloseClick(obj, context)
    end
  end)
  self.itemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
end

function BattleFrameCtrl:UnRegisterUIEvents()
  if self.btnCloseHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnClose, self.btnCloseHandle)
    self.btnCloseHandle = nil
  end
  if self.itemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRendererHandle)
    self.itemRendererHandle = nil
  end
end

function BattleFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnClose = self.root:getChildByPath("main.close")
  self.widgets.list = self.root:getChildByPath("main.list")
  self.widgets.title = self.root:getChildByPath("main.title")
end

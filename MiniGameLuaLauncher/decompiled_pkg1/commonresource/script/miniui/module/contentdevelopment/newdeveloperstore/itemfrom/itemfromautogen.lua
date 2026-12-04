local ItemFromAutoGen = Class("ItemFromAutoGen", ClassList.MiniUICommonNodeClass)
local ItemFromCtrl, ItemFromModel, ItemFromView = GetInst("MiniUIManager"):GetMVC("ItemFromAutoGen")

function ItemFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ItemFromAutoGen", {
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

function ItemFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function ItemFromAutoGen:onHide()
  self.ctrl:Reset()
end

function ItemFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ItemFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
end

function ItemFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.icon = self.root:getChildByPath("n1.m2_Icon")
  self.widgets.desc = self.root:getChildByPath("n1.m2_Desc")
  self.widgets.name = self.root:getChildByPath("n1.m2_name")
  self.widgets.close = self.root:getChildByPath("n1.m2_close")
end

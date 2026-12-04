local weaponGainAutoGen = Class("weaponGainAutoGen", ClassList.MiniUICommonNodeClass)
local weaponGainCtrl, weaponGainModel, weaponGainView = GetInst("MiniUIManager"):GetMVC("weaponGainAutoGen")

function weaponGainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("weaponGainAutoGen", {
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

function weaponGainAutoGen:onShow()
  self.ctrl:Refresh()
end

function weaponGainAutoGen:onHide()
  self.ctrl:Reset()
end

function weaponGainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function weaponGainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ok, UIEventType_Click, function(obj, context)
    if self.Btn_okClick then
      self:Btn_okClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_share, UIEventType_Click, function(obj, context)
    if self.Btn_shareClick then
      self:Btn_shareClick(obj, context)
    end
  end)
end

function weaponGainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_ok = self.root:getChild("btn_ok")
  self.widgets.btn_share = self.root:getChild("btn_share")
end

return weaponGainAutoGen

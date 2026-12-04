local weaponUseDescAutoGen = Class("weaponUseDescAutoGen", ClassList.MiniUICommonNodeClass)
local weaponUseDescCtrl, weaponUseDescModel, weaponUseDescView = GetInst("MiniUIManager"):GetMVC("weaponUseDescAutoGen")

function weaponUseDescAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("weaponUseDescAutoGen", {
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

function weaponUseDescAutoGen:onShow()
  self.ctrl:Refresh()
end

function weaponUseDescAutoGen:onHide()
  self.ctrl:Reset()
end

function weaponUseDescAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function weaponUseDescCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_next, UIEventType_Click, function(obj, context)
    if self.Btn_nextClick then
      self:Btn_nextClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_nextClick then
      self:Btn_nextClick(obj, context)
    end
  end)
end

function weaponUseDescView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_next = self.root:getChild("btn_next")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
end

return weaponUseDescAutoGen

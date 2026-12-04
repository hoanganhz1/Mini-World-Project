local main_createroleAutoGen = Class("main_createroleAutoGen", ClassList.MiniUICommonNodeClass)
local main_createroleCtrl, main_createroleModel, main_createroleView = GetInst("MiniUIManager"):GetMVC("main_createroleAutoGen")

function main_createroleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_createroleAutoGen", {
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

function main_createroleAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_createroleAutoGen:onHide()
  self.ctrl:Reset()
end

function main_createroleAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_createroleCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_createrole, UIEventType_Click, function(obj, context)
    if self.Btn_createroleClick then
      self:Btn_createroleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dice_hpm, UIEventType_Click, function(obj, context)
    if self.Btn_dice_hpmClick then
      self:Btn_dice_hpmClick(obj, context)
    end
  end)
end

function main_createroleView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_createrole = self.root:getChild("btn_createrole")
  self.widgets.btn_dice_hpm = self.root:getChild("btn_dice_hpm")
  self.widgets.loader_blackmask_hpm = self.root:getChild("loader_blackmask_hpm")
  self.widgets.txtName = self.root:getChild("txtName")
  self.widgets.tpRoles = self.root:getController("tpRoles")
  self.widgets.txtMale = self.root:getChild("txtMale")
  self.widgets.iconMale = self.root:getChild("iconMale")
  self.widgets.txtMaleDesc = self.root:getChild("txtMaleDesc")
  self.widgets.txtFemale = self.root:getChild("txtFemale")
  self.widgets.iconFemale = self.root:getChild("iconFemale")
  self.widgets.txtFemaleDesc = self.root:getChild("txtFemaleDesc")
end

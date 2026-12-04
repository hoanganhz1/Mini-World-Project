local DeveloperStoreItemSetAutoGen = Class("DeveloperStoreItemSetAutoGen", ClassList.MiniUICommonNodeClass)
local DeveloperStoreItemSetCtrl, DeveloperStoreItemSetModel, DeveloperStoreItemSetView = GetInst("MiniUIManager"):GetMVC("DeveloperStoreItemSetAutoGen")

function DeveloperStoreItemSetAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DeveloperStoreItemSetAutoGen", {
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

function DeveloperStoreItemSetAutoGen:onShow()
  self.ctrl:Refresh()
end

function DeveloperStoreItemSetAutoGen:onHide()
  self.ctrl:Reset()
end

function DeveloperStoreItemSetAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DeveloperStoreItemSetCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_delete, UIEventType_Click, function(obj, context)
    if self.Btn_deleteClick then
      self:Btn_deleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ok, UIEventType_Click, function(obj, context)
    if self.Btn_okClick then
      self:Btn_okClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_safety_check_tips, UIEventType_Click, function(obj, context)
    if self.Btn_Safety_Check_Tips_Click then
      self:Btn_Safety_Check_Tips_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_create_prop_type_node_close, UIEventType_Click, function(obj, context)
    if self.BtnCreatePropTypeNodeCloseClick then
      self:BtnCreatePropTypeNodeCloseClick(obj, context)
    end
  end)
end

function DeveloperStoreItemSetView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_help = self.root:getChildByPath("n1.btn_help")
  self.widgets.btn_close = self.root:getChildByPath("n1.btn_close")
  self.widgets.btn_delete = self.root:getChildByPath("n1.btn_delete")
  self.widgets.btn_ok = self.root:getChildByPath("n1.btn_ok")
  self.widgets.btn_safety_check_tips = self.root:getChildByPath("n1.safety_check_tips.btn_empty")
  self.widgets.btn_create_prop_type_node_close = self.root:getChildByPath("n1.create_prop_type_node.btn_close")
  self.widgets.input_create_prop = self.root:getChildByPath("n1.create_prop_type_node.input_name")
  self.widgets.btn_ok_create_prop = self.root:getChildByPath("n1.create_prop_type_node.btn_ok")
end

return DeveloperStoreItemSetAutoGen

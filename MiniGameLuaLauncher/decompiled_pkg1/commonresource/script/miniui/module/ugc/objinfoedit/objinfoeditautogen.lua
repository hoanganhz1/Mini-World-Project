local ObjInfoEditAutoGen = Class("ObjInfoEditAutoGen", ClassList.MiniUICommonNodeClass)
local ObjInfoEditCtrl, ObjInfoEditModel, ObjInfoEditView = GetInst("MiniUIManager"):GetMVC("ObjInfoEditAutoGen")

function ObjInfoEditAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ObjInfoEditAutoGen", {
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

function ObjInfoEditAutoGen:onShow()
  self.ctrl:Refresh()
end

function ObjInfoEditAutoGen:onHide()
  self.ctrl:Reset()
end

function ObjInfoEditAutoGen:onRemove()
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ObjInfoEditCtrl:RegisterUIEvents()
  self.keyCloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.keyPropertyBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_propertyBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:PropertyBtnClicked()
    end
  end)
  self.keyAddTriggerBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_addTriggerBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:AddTriggerBtnClicked()
    end
  end)
  self.keyAddScriptBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.m_addScriptBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:AddScriptBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.m_rightList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.RightListItemRenderer then
      self.view:RightListItemRenderer(comp, idx, obj)
    end
  end)
end

function ObjInfoEditCtrl:RemoveUIEvents()
  if self.keyCloseBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_closeBtn, self.keyCloseBtn)
    self.keyCloseBtn = nil
  end
  if self.keyPropertyBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_propertyBtn, self.keyPropertyBtn)
    self.keyPropertyBtn = nil
  end
  if self.keyAddTriggerBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_addTriggerBtn, self.keyAddTriggerBtn)
    self.keyAddTriggerBtn = nil
  end
  if self.keyAddScriptBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.m_addScriptBtn, self.keyAddScriptBtn)
    self.keyAddScriptBtn = nil
  end
end

function ObjInfoEditView:GetHandleNodes()
  self.m_titleNode = self.root:getChild("titleNode")
  self.m_closeBtn = self.m_titleNode:getChild("btn")
  self.m_leftNode = self.root:getChild("leftNode")
  self.m_itemIcon = self.m_leftNode:getChild("icon")
  self.m_itemName = self.m_leftNode:getChild("name")
  self.m_propertyBtn = self.m_leftNode:getChild("propertyBtn")
  self.m_addTriggerBtn = self.m_leftNode:getChild("addTriggerBtn")
  self.m_addScriptBtn = self.m_leftNode:getChild("addScriptBtn")
  self.m_rightList = self.root:getChild("rightList")
end

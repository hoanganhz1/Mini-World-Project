local ShareMapSelectTagAutoGen = Class("ShareMapSelectTagAutoGen", ClassList.MiniUICommonNodeClass)
local ShareMapSelectTagCtrl, ShareMapSelectTagModel, ShareMapSelectTagView = GetInst("MiniUIManager"):GetMVC("ShareMapSelectTagAutoGen")

function ShareMapSelectTagAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ShareMapSelectTagAutoGen", {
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

function ShareMapSelectTagAutoGen:onShow()
  self.ctrl:Refresh()
end

function ShareMapSelectTagAutoGen:onHide()
  self.ctrl:Reset()
end

function ShareMapSelectTagAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ShareMapSelectTagCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selectedList, UIEventType_ClickItem, function(obj, context)
    if self.SelectedListClickItem then
      self:SelectedListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tagPoolList, UIEventType_ClickItem, function(obj, context)
    if self.TagPoolListClickItem then
      self:TagPoolListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sureBtn, UIEventType_Click, function(obj, context)
    if self.SureBtnClick then
      self:SureBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeTouchObj, UIEventType_Click, function(obj, context)
    if self.CloseTouchObjClick then
      self:CloseTouchObjClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ruleTouchObj, UIEventType_Click, function(obj, context)
    if self.RuleTouchObjClick then
      self:RuleTouchObjClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputAdd, UIEventType_Click, function(obj, context)
    if self.InputAddClick then
      self:InputAddClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeRuleTouchObj, UIEventType_Click, function(obj, context)
    if self.CloseRuleTouchObjClick then
      self:CloseRuleTouchObjClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputEdit, UIEventType_LostFocus, function(obj, context)
    if self.InputEditLostFocus then
      self:InputEditLostFocus(obj, context)
    end
  end)
end

function ShareMapSelectTagView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title = self.root:getChild("m2_title")
  self.widgets.selectCnt = self.root:getChild("m2_selectCnt")
  self.widgets.closeTouchObj = self.root:getChild("m2_closeTouchObj")
  self.widgets.ruleTouchObj = self.root:getChild("m2_ruleTouchObj")
  self.widgets.selectedList = self.root:getChild("m2_selectedList")
  self.widgets.tagPoolList = self.root:getChild("m2_tagPoolList")
  self.widgets.sureBtn = self.root:getChild("m2_sureBtn")
  self.widgets.inputCompObj = self.root:getChild("m2_input")
  self.widgets.inputEdit = self.root:getChildByPath("m2_input.edit")
  self.widgets.inputAdd = self.root:getChildByPath("m2_input.addBtn")
  self.widgets.groupRule = self.root:getChild("m2_groupRule")
  self.widgets.ruleText = self.root:getChild("m2_ruleText")
  self.widgets.closeRuleTouchObj = self.root:getChild("m2_closeRuleTouchObj")
  self.widgets.groupContent = self.root:getChild("m2_goupConttent")
end

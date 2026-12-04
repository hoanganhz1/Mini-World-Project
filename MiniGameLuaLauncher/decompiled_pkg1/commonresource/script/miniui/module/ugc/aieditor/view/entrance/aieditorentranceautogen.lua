local AIEditorEntranceAutoGen = Class("AIEditorEntranceAutoGen", ClassList.MiniUICommonNodeClass)
local AIEditorEntranceCtrl, AIEditorEntranceModel, AIEditorEntranceView = GetInst("MiniUIManager"):GetMVC("AIEditorEntranceAutoGen")

function AIEditorEntranceAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AIEditorEntranceAutoGen", {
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

function AIEditorEntranceAutoGen:onShow()
  self.ctrl:Refresh()
end

function AIEditorEntranceAutoGen:onHide()
  self.ctrl:Reset()
end

function AIEditorEntranceAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AIEditorEntranceCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bindBtn, UIEventType_Click, function(obj, context)
    if self.BindBtnClick then
      self:BindBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bindedBtn, UIEventType_Click, function(obj, context)
    if self.BindedBtnClick then
      self:BindedBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bindedBtn, UIEventType_RightClick, function(obj, context)
    if self.BindedBtnRightClick then
      self:BindedBtnRightClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bindedBTMoreOpBtn, UIEventType_Click, function(obj, context)
    if self.BindedBTMoreOperateClick then
      self:BindedBTMoreOperateClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.createNewBTBtn, UIEventType_Click, function(obj, context)
    if self.CreateNewBTBtnClick then
      self:CreateNewBTBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.availableBTList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AvailableListItemRenderer then
      local clickIdx = idx + 1
      self:AvailableListItemRenderer(comp, clickIdx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.availableBTList, UIEventType_ClickItem, function(obj, context)
    if self.AvailableListItemClick then
      self:AvailableListItemClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.availableListCloseBtn, UIEventType_Click, function(obj, context)
    if self.AvailableListCloseBtnClick then
      self:AvailableListCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmCloseBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmCloseBtnClick then
      self:ConfirmCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmOKBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmOKBtnClick then
      self:ConfirmOKBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmCancelBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmCancelBtnClick then
      self:ConfirmCancelBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.renameCloseBtn, UIEventType_Click, function(obj, context)
    if self.RenameCloseBtnClick then
      self:RenameCloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.renameOkBtn, UIEventType_Click, function(obj, context)
    if self.RenameOkBtnClick then
      self:RenameOkBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.renameEdit, UIEventType_LostFocus, function(obj, context)
    if self.RenameEditLostFocus then
      self:RenameEditLostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.renameEdit, UIEventType_GainFocus, function(obj, context)
    if self.RenameEditGainFocus then
      self:RenameEditGainFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreOptFrameRoot, UIEventType_Click, function(obj, context)
    if self.HideMoreOptFrameClick then
      self:HideMoreOptFrameClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.moreOptList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MoreOptListRenderer then
      local clickIdx = idx + 1
      self:MoreOptListRenderer(comp, clickIdx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.moreOptList, UIEventType_ClickItem, function(obj, context)
    if self.MoreOptListItemClick then
      self:MoreOptListItemClick(obj, context)
    end
  end)
end

function AIEditorEntranceView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bindBtn = self.root:getChild("bind_btn")
  self.widgets.bindedBtn = self.root:getChild("binded_btn")
  self.widgets.bindedBTName = self.root:getChildByPath("binded_btn.title")
  self.widgets.bindedBTMoreOpBtn = self.root:getChildByPath("binded_btn.more_btn")
  self.widgets.btAvailableListFrameRoot = self.root:getChild("bt_available_list_frame")
  self:InitAvailableListFrame()
  self.widgets.btDeleteConfirmFrameRoot = self.root:getChild("delete_confirm_frame")
  self:InitDeleteConfirmFrame()
  self.widgets.renameFrameRoot = self.root:getChild("rename_frame")
  self:InitRenameFrame()
  self.widgets.moreOptFrameRoot = self.root:getChild("moreopt_frame")
  self:InitMoreOptFrame()
end

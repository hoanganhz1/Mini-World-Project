local UgcBluePrintSaveAutoGen = Class("UgcBluePrintSaveAutoGen", ClassList.MiniUICommonNodeClass)
local UgcBluePrintSaveCtrl, UgcBluePrintSaveModel, UgcBluePrintSaveView = GetInst("MiniUIManager"):GetMVC("UgcBluePrintSaveAutoGen")

function UgcBluePrintSaveAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("UgcBluePrintSaveAutoGen", {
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

function UgcBluePrintSaveAutoGen:onShow()
  self.ctrl:Refresh()
end

function UgcBluePrintSaveAutoGen:onHide()
  self.ctrl:Reset()
end

function UgcBluePrintSaveAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function UgcBluePrintSaveCtrl:RegisterUIEvents()
  self.btnCloseHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  self.cancleHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cancle, UIEventType_Click, function(obj, context)
    if self.CancleClick then
      self:CancleClick(obj, context)
    end
  end)
  self.sureHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sure, UIEventType_Click, function(obj, context)
    if self.SureClick then
      self:SureClick(obj, context)
    end
  end)
  self.inputNameHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputName, UIEventType_LostFocus, cc.handler(self, function(obj, context)
    if self.InputTextFinish then
      self:InputTextFinish(context)
    end
  end), 101)
  self.inputNameFinishHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputName, UIEventType_KeyReturn, cc.handler(self, function(obj, context)
    if self.InputTextFinish then
      self:InputTextFinish(context)
    end
  end), 101)
  self.inputNameChangeHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputName, UIEventType_TextChange, cc.handler(self, function(obj, context)
    if self.InputTextChange then
      self:InputTextChange(context)
    end
  end), 101)
end

function UgcBluePrintSaveCtrl:UnRegisterUIEvents()
  if self.btnCloseHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnClose, self.btnCloseHandle)
    self.btnCloseHandle = nil
  end
  if self.cancleHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.cancle, self.cancleHandle)
    self.cancleHandle = nil
  end
  if self.sureHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.sure, self.sureHandle)
    self.sureHandle = nil
  end
  if self.inputNameHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.inputName, self.inputNameHandle)
    self.inputNameHandle = nil
  end
  if self.inputNameChangeHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.inputName, self.inputNameChangeHandle)
    self.inputNameChangeHandle = nil
  end
  if self.inputNameFinishHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.inputName, self.inputNameFinishHandle)
    self.inputNameFinishHandle = nil
  end
end

function UgcBluePrintSaveView:GetHandleNodes()
  self.widgets = {}
  self.widgets.titleName = self.root:getChildByPath("m2_node.m2_titleName")
  self.widgets.btnClose = self.root:getChildByPath("m2_node.m2_btnClose")
  self.widgets.loaderIcon3D = self.root:getChildByPath("m2_node.m2_loaderIcon3D")
  self.widgets.loaderIcon2D = self.root:getChildByPath("m2_node.m2_loaderIcon2D")
  self.widgets.inputName = self.root:getChildByPath("m2_node.m2_inputName")
  self.widgets.cancle = self.root:getChildByPath("m2_node.m2_cancle")
  self.widgets.sure = self.root:getChildByPath("m2_node.m2_sure")
  self.widgets.cancle_string = self.root:getChildByPath("m2_node.m2_cancle_string")
  self.widgets.sure_string = self.root:getChildByPath("m2_node.m2_sure_string")
  self.widgets.node = self.root:getChild("m2_node")
  self.widgets.bluePrintSize = self.root:getChildByPath("m2_node.m2_bluePrintSize")
end

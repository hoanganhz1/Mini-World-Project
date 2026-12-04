local ComDiaLogAutoGen = Class("ComDiaLogAutoGen", ClassList.MiniUICommonNodeClass)
local ComDiaLogCtrl, ComDiaLogModel, ComDiaLogView = GetInst("MiniUIManager"):GetMVC("ComDiaLogAutoGen")

function ComDiaLogAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ComDiaLogAutoGen", {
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

function ComDiaLogAutoGen:onShow()
  self.ctrl:Refresh()
end

function ComDiaLogAutoGen:onHide()
  self.ctrl:Reset()
end

function ComDiaLogAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ComDiaLogCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dialogButtonCtrLeftBtn, UIEventType_Click, function(obj, context)
    if self.DialogButtonCtrLeftBtnClick then
      self:DialogButtonCtrLeftBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dialogButtonCtrRightBtn, UIEventType_Click, function(obj, context)
    if self.DialogButtonCtrRightBtnClick then
      self:DialogButtonCtrRightBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dialogButtonCtrMidBtn, UIEventType_Click, function(obj, context)
    if self.DialogButtonCtrMidBtnClick then
      self:DialogButtonCtrMidBtnClick(obj, context)
    end
  end)
end

function ComDiaLogView:GetHandleNodes()
  self.widgets = {}
  self.widgets.status = self.root:getChild("m1_dialog"):getController("m1_status")
  self.widgets.dialogShowText = self.root:getChildByPath("m1_dialog.m1_showText")
  self.widgets.dialogInputInputText = self.root:getChildByPath("m1_dialog.m1_input.m1_inputText")
  self.widgets.dialogInput = self.root:getChildByPath("m1_dialog.m1_input")
  self.widgets.dialogTitile = self.root:getChildByPath("m1_dialog.m1_titile")
  self.widgets.btnStatus = self.root:getChildByPath("m1_dialog.m1_buttonCtr"):getController("m1_btnStatus")
  self.widgets.dialogButtonCtrLeftBtn = self.root:getChildByPath("m1_dialog.m1_buttonCtr.m1_leftBtn")
  self.widgets.dialogButtonCtrRightBtn = self.root:getChildByPath("m1_dialog.m1_buttonCtr.m1_rightBtn")
  self.widgets.dialogButtonCtrMidBtn = self.root:getChildByPath("m1_dialog.m1_buttonCtr.m1_midBtn")
  self.widgets.dialogButtonCtr = self.root:getChildByPath("m1_dialog.m1_buttonCtr")
  self.widgets.dialog = self.root:getChild("m1_dialog")
end

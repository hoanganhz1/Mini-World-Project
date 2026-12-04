local curtainSignFrameAutoGen = ClassEx("curtainSignFrameAutoGen", ClassList.MiniUICommonNodeClass)
local curtainSignFrameCtrl, curtainSignFrameModel, curtainSignFrameView = GetInst("MiniUIManager"):GetMVC("curtainSignFrameAutoGen")

function curtainSignFrame_OnShow(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/adventure"
  })
  GetInst("MiniUIManager"):OpenUI("curtainSignFrame", "miniui/miniworld/adventure", "curtainSignFrameAutoGen", param)
end

function curtainSignFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("curtainSignFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl.m_blockpos = param.blockpos
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function curtainSignFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function curtainSignFrameAutoGen:onHide()
  ClientCurGame:setOperateUI(false)
  self.ctrl:Reset()
end

function curtainSignFrameAutoGen:onRemove()
  ClientCurGame:setOperateUI(false)
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function curtainSignFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curtainFrameBtn_close, UIEventType_Click, function(obj, context)
    self:onClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curtainFrameBtn_save, UIEventType_Click, function(obj, context)
    self:onSave(false)
    self:onClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curtainFrameText_sign, UIEventType_Click, function(obj, context)
    self.view.widgets.curtainFrameText_bkg:setVisible(false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curtainFrameText_sign, UIEventType_LostFocus, function(obj, context)
    self:onSave(true)
    self.view.widgets.curtainFrameText_bkg:setVisible(false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.curtainFrameText_sign, UIEventType_TextChange, function(obj, context)
    self:onTextChage()
  end)
end

function curtainSignFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.curtainFrame = self.root:getChild("curtainFrame")
  self.widgets.curtainFrameBtn_close = self.widgets.curtainFrame:getChild("btn_close")
  self.widgets.curtainFrameBtn_save = self.widgets.curtainFrame:getChild("btn_save")
  self.widgets.curtainFrameText_title = self.widgets.curtainFrame:getChild("text_title")
  self.widgets.curtainFrameText_sign = self.widgets.curtainFrame:getChild("text_sign")
  self.widgets.curtainFrameBtn_save_text = self.widgets.curtainFrame:getChildByPath("btn_save.text_btn")
  self.widgets.curtainFrameText_bkg = self.widgets.curtainFrame:getChild("text_bkg")
end

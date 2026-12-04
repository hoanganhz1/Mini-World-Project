local main_popup_csjlAutoGen = Class("main_popup_csjlAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_csjlCtrl, main_popup_csjlModel, main_popup_csjlView = GetInst("MiniUIManager"):GetMVC("main_popup_csjlAutoGen")

function main_popup_csjlAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_csjlAutoGen", {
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

function main_popup_csjlAutoGen:onShow()
  self.ctrl:Refresh()
  standReportEvent("1003", "WEALTH_CAME_TOP", "WealthButton", "view")
  standReportEvent("1003", "WEALTH_POPUP", "WealthPopup", "view")
end

function main_popup_csjlAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_csjlAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_csjlCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmBtnClick then
      self:ConfirmBtnClick(obj, context)
    end
  end)
end

function main_popup_csjlView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
end

local activity_douluo_pailianAutoGen = Class("activity_douluo_pailianAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_pailianCtrl, activity_douluo_pailianModel, activity_douluo_pailianView = GetInst("MiniUIManager"):GetMVC("activity_douluo_pailianAutoGen")

function activity_douluo_pailianAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_pailianAutoGen", {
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

function activity_douluo_pailianAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_pailianAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_pailianAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_pailianCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_go, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.loader_pn0dldl, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
end

function activity_douluo_pailianView:GetHandleNodes()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(9999)
  self.widgets = {}
  self.widgets.pn0dldl = self.root:getChild("loader_pn0dldl")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_go = self.root:getChild("btn_go")
  self.widgets.loader_pn0dldl = self.root:getChild("loader_pn0dldl")
end

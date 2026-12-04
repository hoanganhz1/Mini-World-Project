local SvrMapDetailAutoGen = Class("SvrMapDetailAutoGen", ClassList.MiniUICommonNodeClass)
local SvrMapDetailCtrl, SvrMapDetailModel, SvrMapDetailView = GetInst("MiniUIManager"):GetMVC("SvrMapDetailAutoGen")

function SvrMapDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SvrMapDetailAutoGen", {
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

function SvrMapDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function SvrMapDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function SvrMapDetailAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SvrMapDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_openTemplate, UIEventType_Click, function(obj, context)
    if self.Btn_openTemplateClick then
      self:Btn_openTemplateClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_join, UIEventType_Click, function(obj, context)
    if self.Btn_joinClick then
      self:Btn_joinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function SvrMapDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_map = self.root:getChild("loader_map")
  self.widgets.loader_head = self.root:getChild("loader_head")
  self.widgets.loader_headframe = self.root:getChild("loader_headframe")
  self.widgets.lbl_playerNum = self.root:getChild("lbl_playerNum")
  self.widgets.lbl_svrName = self.root:getChild("lbl_svrName")
  self.widgets.lbl_hostName = self.root:getChild("lbl_hostName")
  self.widgets.lbl_svrDesc = self.root:getChild("lbl_svrDesc")
  self.widgets.lbl_limit_friendOnly = self.root:getChild("lbl_limit_friendOnly")
  self.widgets.lbl_limit_whiteList = self.root:getChild("lbl_limit_whiteList")
  self.widgets.lbl_openTemplateDesc0 = self.root:getChildByPath("btn_openTemplate.lbl_desc0")
  self.widgets.lbl_openTemplateDesc1 = self.root:getChildByPath("btn_openTemplate.lbl_desc1")
  self.widgets.btn_join = self.root:getChild("btn_joinSvr")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_openTemplate = self.root:getChild("btn_openTemplate")
  self.widgets.comp_comment = self.root:getChild("comp_comment")
  self.widgets.comp_input = self.root:getChild("comp_input")
end

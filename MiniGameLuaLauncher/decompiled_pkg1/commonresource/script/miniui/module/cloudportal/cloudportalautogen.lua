local CloudPortalAutoGen = Class("CloudPortalAutoGen", ClassList.MiniUICommonNodeClass)
local CloudPortalCtrl, CloudPortalModel, CloudPortalView = GetInst("MiniUIManager"):GetMVC("CloudPortalAutoGen")

function CloudPortalAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CloudPortalAutoGen", {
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

function CloudPortalAutoGen:onShow()
  self.ctrl:Refresh()
end

function CloudPortalAutoGen:onHide()
  self.ctrl:Reset()
end

function CloudPortalAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CloudPortalCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClick then
      self:SaveBtnClick(obj, context)
    end
  end)
  if isAbroadEvn() then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.openWikiBtn, UIEventType_Click, function(obj, context)
      if self.OpenWikiBtnClick then
        self:OpenWikiBtnClick(obj, context)
      end
    end)
  end
end

function CloudPortalView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.saveBtn = self.root:getChild("m2_saveBtn")
  self.widgets.openWikiBtn = self.root:getChild("btn_openWiki")
  self.widgets.label1TmplInput = self.root:getChildByPath("Label1Tmpl.m1_input")
  self.widgets.label2TmplInput = self.root:getChildByPath("Label2Tmpl.m1_input")
  self.widgets.label3TmplInput = self.root:getChildByPath("Label3Tmpl.m1_input")
end

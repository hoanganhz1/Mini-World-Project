local GameTemplatePanelAutoGen = Class("GameTemplatePanelAutoGen", ClassList.MiniUICommonNodeClass)
local GameTemplatePanelCtrl, GameTemplatePanelModel, GameTemplatePanelView = GetInst("MiniUIManager"):GetMVC("GameTemplatePanelAutoGen")

function GameTemplatePanelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GameTemplatePanelAutoGen", {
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

function GameTemplatePanelAutoGen:onShow()
  self.ctrl:Refresh()
end

function GameTemplatePanelAutoGen:onHide()
  self.ctrl:Reset()
end

function GameTemplatePanelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GameTemplatePanelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.templateList, UIEventType_ClickItem, function(obj, context)
    if self.TemplateListClickItem then
      self:TemplateListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.templateList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TemplateListItemRenderer then
      self:TemplateListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deleteTemplateBtn, UIEventType_Click, function(obj, context)
    if self.DeleteTemplateBtnClick then
      self:DeleteTemplateBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.downloadBtn, UIEventType_Click, function(obj, context)
    if self.DownloadBtnClick then
      self:DownloadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.startGameBtn, UIEventType_Click, function(obj, context)
    if self.StartGameBtnClick then
      self:StartGameBtnClick(obj, context)
    end
  end)
end

function GameTemplatePanelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("m2_closeBtn")
  self.widgets.templateList = self.root:getChild("templateList")
  self.widgets.deleteTemplateBtn = self.root:getChild("m2_deleteTemplateBtn")
  self.widgets.downloadBtn = self.root:getChild("m2_downloadBtn")
  self.widgets.startGameBtn = self.root:getChild("m2_startGameBtn")
end

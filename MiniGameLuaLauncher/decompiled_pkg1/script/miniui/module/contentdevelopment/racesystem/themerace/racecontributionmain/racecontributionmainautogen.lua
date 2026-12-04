local raceContributionMainAutoGen = Class("raceContributionMainAutoGen", ClassList.MiniUICommonNodeClass)
local raceContributionMainCtrl, raceContributionMainModel, raceContributionMainView = GetInst("MiniUIManager"):GetMVC("raceContributionMainAutoGen")

function raceContributionMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("raceContributionMainAutoGen", {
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

function raceContributionMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function raceContributionMainAutoGen:onHide()
  self.ctrl:Reset()
end

function raceContributionMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function raceContributionMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.M_closeBtnClick then
      self:M_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_contentCtrList, UIEventType_ClickItem, function(obj, context)
    if self.M_contentCtrListClickItem then
      self:M_contentCtrListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_contentCtrList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_contentCtrListItemRenderer then
      self:M_contentCtrListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_contentSpreadBtn, UIEventType_Click, function(obj, context)
    if self.M_contentSpreadBtnClick then
      self:M_contentSpreadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_contentCutImageList, UIEventType_ClickItem, function(obj, context)
    if self.M_contentCutImageListClickItem then
      self:M_contentCutImageListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_contentCutImageList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_contentCutImageListItemRenderer then
      self:M_contentCutImageListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_contentAddCutImageBtn, UIEventType_Click, function(obj, context)
    if self.M_contentAddCutImageBtnClick then
      self:M_contentAddCutImageBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_joinMacth, UIEventType_Click, function(obj, context)
    if self.M_joinMacthClick then
      self:M_joinMacthClick(obj, context)
    end
  end)
end

function raceContributionMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_closeBtn = self.root:getChild("m_closeBtn")
  self.widgets.m_contentCtrList = self.root:getChildByPath("m_content.ctrList")
  self.widgets.m_contentSpreadBtn = self.root:getChildByPath("m_content.spreadBtn")
  self.widgets.m_contentCutImageList = self.root:getChildByPath("m_content.cutImageList")
  self.widgets.m_contentAddCutImageBtn = self.root:getChildByPath("m_content.addCutImageBtn")
  self.widgets.m_joinMacth = self.root:getChild("m_joinMacth")
end

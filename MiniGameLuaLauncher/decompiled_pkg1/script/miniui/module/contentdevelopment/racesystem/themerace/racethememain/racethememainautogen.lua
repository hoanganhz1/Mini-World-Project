local raceThemeMainAutoGen = Class("raceThemeMainAutoGen", ClassList.MiniUICommonNodeClass)
local raceThemeMainCtrl, raceThemeMainModel, raceThemeMainView = GetInst("MiniUIManager"):GetMVC("raceThemeMainAutoGen")

function raceThemeMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("raceThemeMainAutoGen", {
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

function raceThemeMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function raceThemeMainAutoGen:onHide()
  self.ctrl:Reset()
end

function raceThemeMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function raceThemeMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_topTabList, UIEventType_ClickItem, function(obj, context)
    if self.M_topTabListClickItem then
      self:M_topTabListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_topTabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_topTabListItemRenderer then
      self:M_topTabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_themeList, UIEventType_ClickItem, function(obj, context)
    if self.M_themeListClickItem then
      self:M_themeListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_themeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_themeListItemRenderer then
      self:M_themeListItemRenderer(comp, idx, obj)
    end
  end)
end

function raceThemeMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_topTabList = self.root:getChild("m_topTabList")
  self.widgets.m_themeList = self.root:getChild("m_themeList")
end

local QQMusicTriggerAutoGen = Class("QQMusicTriggerAutoGen", ClassList.MiniUICommonNodeClass)
local QQMusicTriggerCtrl, QQMusicTriggerModel, QQMusicTriggerView = GetInst("MiniUIManager"):GetMVC("QQMusicTriggerAutoGen")

function QQMusicTriggerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("QQMusicTriggerAutoGen", {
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

function QQMusicTriggerAutoGen:onShow()
  self.ctrl:Refresh()
end

function QQMusicTriggerAutoGen:onHide()
  self.ctrl:Reset()
end

function QQMusicTriggerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function QQMusicTriggerCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mask, UIEventType_Click, function(obj, context)
    if self.M_maskClick then
      self:M_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerN49, UIEventType_Click, function(obj, context)
    if self.M_playerN49Click then
      self:M_playerN49Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerLeftList, UIEventType_ClickItem, function(obj, context)
    if self.M_playerLeftListClickItem then
      self:M_playerLeftListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_playerLeftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_playerLeftListItemRenderer then
      self:M_playerLeftListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerMusicList, UIEventType_ClickItem, function(obj, context)
    if self.M_playerMusicListClickItem then
      self:M_playerMusicListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_playerMusicList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_playerMusicListItemRenderer then
      self:M_playerMusicListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerSearchButtonSearch, UIEventType_Click, function(obj, context)
    if self.M_playerSearchButtonSearchClick then
      self:M_playerSearchButtonSearchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerSearchButtonSearchClose, UIEventType_Click, function(obj, context)
    if self.M_playerSearchButtonSearchCloseClick then
      self:M_playerSearchButtonSearchCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerButtonPlay, UIEventType_Click, function(obj, context)
    if self.M_playerButtonPlayClick then
      self:M_playerButtonPlayClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerButtonNext, UIEventType_Click, function(obj, context)
    if self.M_playerButtonNextClick then
      self:M_playerButtonNextClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerBouttonSure, UIEventType_Click, function(obj, context)
    if self.M_playerBouttonSureClick then
      self:M_playerBouttonSureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerItemLast, UIEventType_Click, function(obj, context)
    if self.M_playerItemLastClick then
      self:M_playerItemLastClick(obj, context)
    end
  end)
end

function QQMusicTriggerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_mask = self.root:getChild("m_mask")
  self.widgets.m_playerN49 = self.root:getChildByPath("m_player.n49")
  self.widgets.m_playerLeftList = self.root:getChildByPath("m_player.leftList")
  self.widgets.m_playerMusicList = self.root:getChildByPath("m_player.musicList")
  self.widgets.m_playerSearchButtonSearch = self.root:getChildByPath("m_player.search.buttonSearch")
  self.widgets.m_playerSearchButtonSearchClose = self.root:getChildByPath("m_player.search.buttonSearchClose")
  self.widgets.m_playerButtonPlay = self.root:getChildByPath("m_player.buttonPlay")
  self.widgets.m_playerButtonNext = self.root:getChildByPath("m_player.buttonNext")
  self.widgets.m_playerBouttonSure = self.root:getChildByPath("m_player.bouttonSure")
  self.widgets.m_playerItemLast = self.root:getChildByPath("m_player.itemLast")
end

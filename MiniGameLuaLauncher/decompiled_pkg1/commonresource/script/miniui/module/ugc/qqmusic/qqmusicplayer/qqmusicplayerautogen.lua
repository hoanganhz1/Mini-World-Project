local QQMusicPlayerAutoGen = Class("QQMusicPlayerAutoGen", ClassList.MiniUICommonNodeClass)
local QQMusicPlayerCtrl, QQMusicPlayerModel, QQMusicPlayerView = GetInst("MiniUIManager"):GetMVC("QQMusicPlayerAutoGen")

function QQMusicPlayerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("QQMusicPlayerAutoGen", {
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

function QQMusicPlayerAutoGen:onShow()
  self.ctrl:Refresh()
end

function QQMusicPlayerAutoGen:onHide()
  self.ctrl:Reset()
end

function QQMusicPlayerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function QQMusicPlayerCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_mask, UIEventType_Click, function(obj, context)
    if self.M_maskClick then
      self:M_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_buoy, UIEventType_Click, function(obj, context)
    if self.M_buoyClick then
      self:M_buoyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerButtonReturn, UIEventType_Click, function(obj, context)
    if self.M_playerButtonReturnClick then
      self:M_playerButtonReturnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerSearchButtonSearch, UIEventType_Click, function(obj, context)
    if self.M_playerSearchButtonSearchClick then
      self:M_playerSearchButtonSearchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerLeftList, UIEventType_ClickItem, function(obj, context)
    if self.M_playerLeftListClickItem then
      self:M_playerLeftListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_playerMusicList, UIEventType_ClickItem, function(obj, context)
    if self.M_playerMusicListClickItem then
      self:M_playerMusicListClickItem(obj, context)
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
end

function QQMusicPlayerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_mask = self.root:getChild("m_mask")
  self.widgets.m_mask_right = self.root:getChild("m_mask_right")
  self.widgets.m_buoy = self.root:getChild("m_buoy")
  self.widgets.m_playerButtonReturn = self.root:getChildByPath("m_player.buttonReturn")
  self.widgets.m_playerSearchButtonSearch = self.root:getChildByPath("m_player.search.buttonSearch")
  self.widgets.m_playerLeftList = self.root:getChildByPath("m_player.leftList")
  self.widgets.m_playerMusicList = self.root:getChildByPath("m_player.musicList")
  self.widgets.m_playerButtonPlay = self.root:getChildByPath("m_player.buttonPlay")
  self.widgets.m_playerButtonNext = self.root:getChildByPath("m_player.buttonNext")
end

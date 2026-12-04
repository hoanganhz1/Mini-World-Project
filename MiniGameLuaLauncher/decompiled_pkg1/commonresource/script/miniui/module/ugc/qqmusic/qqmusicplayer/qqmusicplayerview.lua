local QQMusicPlayerView = Class("QQMusicPlayerView", ClassList.UIBaseView)

function QQMusicPlayerView:Create(param)
  return ClassList.QQMusicPlayerView.new(param)
end

function QQMusicPlayerView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameLevel(11)
  end
end

function QQMusicPlayerView:GetMusicPlayer()
  self.widgets.m_buoy = self.root:getChild("m_buoy")
  self.widgets.m_buoy_right = self.root:getChild("m_buoy_right")
  self.widgets.m_player = self.root:getChild("m_player")
  self.widgets.m_help = self.root:getChild("m_help")
  if self.widgets.m_buoy then
    self.widgets.m_buoy:SetFrameLevel(1)
  end
  if self.widgets.m_mask_right then
    self.widgets.m_mask_right:SetFrameLevel(1005)
  end
  if self.widgets.m_buoy_right then
    self.widgets.m_buoy_right:SetFrameLevel(1006)
  end
  if self.widgets.m_player then
    self.widgets.m_player:SetFrameLevel(5100)
  end
end

function QQMusicPlayerView:InitUI(param)
  self.components = param
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:InitUI()
    end
    if self.components.buoyNodeRight then
      self.components.buoyNodeRight:InitUI()
    end
    if self.components.playerNode then
      self.components.playerNode:InitUI()
    end
    if self.components.helpNode then
      self.components.helpNode:InitUI()
    end
  end
end

function QQMusicPlayerView:ResetUI()
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:OnRemove()
    end
    if self.components.playerNode then
      self.components.playerNode:OnRemove()
    end
    if self.components.buoyNodeRight then
      self.components.buoyNodeRight:OnRemove()
    end
  end
end

function QQMusicPlayerView:ShowMask()
  if self.widgets.m_mask then
    self.widgets.m_mask:setVisible(true)
    self.widgets.m_mask:setTouchable(true)
  end
end

function QQMusicPlayerView:HideMask()
  if self.widgets.m_mask then
    self.widgets.m_mask:setVisible(false)
    self.widgets.m_mask:setTouchable(false)
  end
end

function QQMusicPlayerView:ShowMaskRight()
  if self.widgets.m_mask_right then
    self.widgets.m_mask_right:setVisible(true)
    self.widgets.m_mask_right:setTouchable(true)
  end
end

function QQMusicPlayerView:HideMaskRight()
  if self.widgets.m_mask_right then
    self.widgets.m_mask_right:setVisible(false)
    self.widgets.m_mask_right:setTouchable(false)
  end
end

function QQMusicPlayerView:refreshPlayStateView(info, state, PLAYSTATE)
  if state == PLAYSTATE.PLAY and info then
    if self.components then
      if self.components.buoyNode then
        self.components.buoyNode:OnPlayMusic(info)
      end
      if self.components.buoyNodeRight then
        self.components.buoyNodeRight:OnPlayMusic(info)
      end
      if self.components.playerNode then
        self.components.playerNode:OnPlayMusic(info)
      end
    end
  elseif state == PLAYSTATE.PAUSE then
    if self.components then
      if self.components.buoyNode then
        self.components.buoyNode:OnPauseMusic()
      end
      if self.components.buoyNodeRight then
        self.components.buoyNodeRight:OnPauseMusic()
      end
      if self.components.playerNode then
        self.components.playerNode:OnPauseMusic()
      end
    end
  elseif state == PLAYSTATE.STOP and self.components then
    if self.components.buoyNode then
      self.components.buoyNode:OnStopMusic()
    end
    if self.components.buoyNodeRight then
      self.components.buoyNodeRight:OnStopMusic()
    end
    if self.components.playerNode then
      self.components.playerNode:OnStopMusic()
    end
  end
end

function QQMusicPlayerView:OpenMusicPlayer()
  if self.widgets.m_player then
    self.widgets.m_player:setVisible(true)
    if GetClientInfo():isPC() then
      getglobal("PhraseLibraryFrameMask"):Show()
    end
  end
  if self.components.playerNode then
    GetInst("QQMusicPlayerManager"):StandReportEventWithParam("MUSIC_PLAYER_CONTAINER", "-", "view")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Search", "view")
    GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Exit", "view")
    self.components.playerNode:ResetRecommendList()
    self.components.playerNode:RefreshUI(true)
  end
end

function QQMusicPlayerView:FreshRecommmendList()
  if self.components.playerNode then
    self.components.playerNode:ResetRecommendList()
    self.components.playerNode:RefreshUI()
  end
end

function QQMusicPlayerView:HideMusicPlayer()
  if self.widgets.m_player then
    self.widgets.m_player:setVisible(false)
    if GetClientInfo():isPC() then
      getglobal("PhraseLibraryFrameMask"):Hide()
    end
    self.components.playerNode:EscKeyBoardPressListenerEnable(false)
  end
end

function QQMusicPlayerView:RefreshMusicList(currentType, loading)
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshMusicList(currentType, loading)
  end
end

function QQMusicPlayerView:RefreshLeftList(currentType)
  if self.components and self.components.playerNode then
    self.components.playerNode:SelectLeftItem(currentType)
  end
end

function QQMusicPlayerView:RefreshRecord(filePath)
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshRecord(filePath)
  end
end

function QQMusicPlayerView:RefreshAllowInset()
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshAllowInset()
  end
  if self.components and self.components.buoyNode then
    self.components.buoyNode:RefreshAllowInset()
  end
end

function QQMusicPlayerView:RefreshPlayerNodeAllowInset()
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshAllowInset()
  end
end

function QQMusicPlayerView:RefreshPlayMode()
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshPlayMode()
  end
end

function QQMusicPlayerView:IsShowPlayNode()
  if self.components and self.components.playerNode and self.components.playerNode.rootNode then
    return self.components.playerNode.rootNode:isVisible()
  end
  return false
end

function QQMusicPlayerView:isSearchViewShow()
  if self.components and self.components.playerNode then
    return self.components.playerNode:isSearchViewShow()
  end
  return false
end

function QQMusicPlayerView:SetLoading(state)
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:SetLoading(state)
    end
    if self.components.buoyNodeRight then
      self.components.buoyNodeRight:SetLoading(state)
    end
    if self.components.playerNode then
      self.components.playerNode:SetLoading(state)
    end
  end
end

function QQMusicPlayerView:ShowRoomBuoy()
  if self.widgets.m_buoy_right then
    self.widgets.m_buoy_right:setVisible(true)
  end
  GetInst("QQMusicPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "RoomMusicPlay", "view")
end

function QQMusicPlayerView:HideRoomBuoy()
  if self.widgets.m_buoy_right then
    self.widgets.m_buoy_right:setVisible(false)
  end
end

function QQMusicPlayerView:OnLeaderRefreshNotify()
  if self.components.buoyNode then
    self.components.buoyNode:OnLeaderRefreshNotify()
  end
end

function QQMusicPlayerView:OnChangeMusic()
  if self.components.buoyNode then
    self.components.buoyNode:OnChangeMusic()
  end
end

function QQMusicPlayerView:RefreshEnterRoom()
  if self.components.buoyNode then
    self.components.buoyNode:RefreshEnterRoom()
  end
end

local MiniClubPlayerView = Class("MiniClubPlayerView", ClassList.UIBaseView)

function MiniClubPlayerView:Create(param)
  return ClassList.MiniClubPlayerView.new(param)
end

function MiniClubPlayerView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameLevel(2)
  end
end

function MiniClubPlayerView:GetMusicPlayer()
  self.widgets.m_buoy = self.root:getChild("m_buoy")
  self.widgets.m_player = self.root:getChild("m_player")
  self.widgets.m_help = self.root:getChild("m_help")
  if self.widgets.m_buoy then
    self.widgets.m_buoy:SetFrameLevel(2)
  end
  if self.widgets.m_player then
    self.widgets.m_player:SetFrameLevel(5100)
  end
end

function MiniClubPlayerView:InitUI(param)
  self.components = param
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:InitUI()
    end
    if self.components.playerNode then
      self.components.playerNode:InitUI()
    end
    if self.components.helpNode then
      self.components.helpNode:InitUI()
    end
  end
end

function MiniClubPlayerView:ResetUI()
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:OnRemove()
    end
    if self.components.playerNode then
      self.components.playerNode:OnRemove()
    end
  end
end

function MiniClubPlayerView:ShowMask()
  if self.widgets.m_mask then
    self.widgets.m_mask:setVisible(true)
    self.widgets.m_mask:setTouchable(true)
  end
end

function MiniClubPlayerView:HideMask()
  if self.widgets.m_mask then
    self.widgets.m_mask:setVisible(false)
    self.widgets.m_mask:setTouchable(false)
  end
end

function MiniClubPlayerView:refreshPlayStateView(info, state, PLAYSTATE)
  if state == PLAYSTATE.PLAY and info then
    if self.components then
      if self.components.buoyNode then
        self.components.buoyNode:OnPlayMusic(info)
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
      if self.components.playerNode then
        self.components.playerNode:OnPauseMusic()
      end
    end
  elseif state == PLAYSTATE.STOP and self.components then
    if self.components.buoyNode and not tolua.isnull(self.components.buoyNode) then
      self.components.buoyNode:OnStopMusic()
    end
    if self.components.playerNode then
      self.components.playerNode:OnStopMusic()
    end
  end
end

function MiniClubPlayerView:OpenMusicPlayer()
  if self.widgets.m_player then
    self.widgets.m_player:setVisible(true)
    if GetClientInfo():isPC() then
      getglobal("PhraseLibraryFrameMask"):Show()
    end
  end
  if self.components.playerNode then
    GetInst("MiniClubPlayerManager"):StandReportEventWithParam("MUSIC_PLAYER_CONTAINER", "-", "view")
    GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Search", "view")
    GetInst("MiniClubPlayerManager"):StandReportEvent("MUSIC_PLAYER_CONTAINER", "Exit", "view")
    self.components.playerNode:RefreshUI(true)
  end
end

function MiniClubPlayerView:HideMusicPlayer()
  if self.widgets.m_player then
    self.widgets.m_player:setVisible(false)
    if GetClientInfo():isPC() then
      getglobal("PhraseLibraryFrameMask"):Hide()
    end
    self.components.playerNode:EscKeyBoardPressListenerEnable(false)
  end
end

function MiniClubPlayerView:RefreshMusicList(currentType, loading)
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshMusicList(currentType, loading)
  end
end

function MiniClubPlayerView:RefreshLeftList(currentType)
  if self.components and self.components.playerNode then
    self.components.playerNode:SelectLeftItem(currentType)
  end
end

function MiniClubPlayerView:RefreshRecord(filePath)
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:RefreshRecord(filePath)
    end
    if self.components.playerNode then
      self.components.playerNode:RefreshRecord(filePath)
    end
  end
end

function MiniClubPlayerView:RefreshAllowInset()
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshAllowInset()
  end
end

function MiniClubPlayerView:RefreshPlayMode()
  if self.components and self.components.playerNode then
    self.components.playerNode:RefreshPlayMode()
  end
end

function MiniClubPlayerView:IsShowPlayNode()
  if self.components and self.components.playerNode and self.components.playerNode.rootNode then
    return self.components.playerNode.rootNode:isVisible()
  end
  return false
end

function MiniClubPlayerView:isSearchViewShow()
  if self.components and self.components.playerNode then
    return self.components.playerNode:isSearchViewShow()
  end
  return false
end

function MiniClubPlayerView:SetLoading(state)
  if self.components then
    if self.components.buoyNode then
      self.components.buoyNode:SetLoading(state)
    end
    if self.components.playerNode then
      self.components.playerNode:SetLoading(state)
    end
  end
end

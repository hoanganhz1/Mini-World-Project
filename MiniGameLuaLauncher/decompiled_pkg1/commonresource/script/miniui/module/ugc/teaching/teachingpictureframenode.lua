local TeachingPictureFrameNode = ClassEx("TeachingPictureFrameNode")

function TeachingPictureFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingPictureFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingPictureFrameNode:InitData()
  self.data = {}
  self.url = ""
  self.imageType = TeachingDef.ui_type.image
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_small
end

function TeachingPictureFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.picture = self.root:getChild("picture")
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.retryFrame = self.root:getChild("retryFrame")
    self.widgets.bg = self.root:getChild("bg")
    if self.widgets.retryFrame then
      self.widgets.retryBtn = self.widgets.retryFrame:getChild("retryBtn")
      if self.widgets.retryBtn then
        self.widgets.retryBtnText1 = self.widgets.retryBtn:getChild("text1")
        self.widgets.retryBtnText1:setText(GetS(300355))
      end
      self.widgets.retryText = self.widgets.retryFrame:getChild("text")
      if self.widgets.retryText then
        self.widgets.retryText:setText(GetS(300357))
      end
    end
    self.lastPos = self.root:getPosition()
  end
  self:RegisterEvents()
end

function TeachingPictureFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function TeachingPictureFrameNode:RegisterEvents()
  if self.widgets.closeBtn then
    self.click_close_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.picture_close_btn_event)
      context:stopPropagation()
    end)
  end
  if self.widgets.retryBtn then
    self.click_retry_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.retryBtn, UIEventType_Click, function(obj, context)
      self:RetryDownload()
      context:stopPropagation()
    end)
  end
end

function TeachingPictureFrameNode:UnRegisterEvents()
  if self.widgets.closeBtn and self.click_close_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_close_key)
  end
  if self.widgets.retryBtn and self.click_retry_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.retryBtn, self.click_retry_key)
  end
end

function TeachingPictureFrameNode:SetPicture(url)
  self:HideRetryFrame()
  if not url or url == "" then
    if self.widgets.picture then
      self.widgets.picture:setURL("ui://ugc_common/image/img_noroom")
    end
    return
  end
  self.url = url
  self.imageType = TeachingDef.ui_type.image
  GetInst("TeachingNetwork"):DownloadImg(url, function(filePath)
    if tolua.isnull(self.widgets.picture) then
      return
    end
    if filePath then
      if self.widgets.picture then
        self.widgets.picture:setURL(filePath)
      end
    else
      if self.widgets.picture then
        self.widgets.picture:setURL("ui://ugc_common/image/img_noroom")
      end
      self:ShowRetryFrame()
    end
  end)
end

function TeachingPictureFrameNode:SetGift(url)
  self:HideRetryFrame()
  if not url or url == "" then
    if self.widgets.picture then
      self.widgets.picture:setURL("ui://ugc_common/image/img_noroom")
    end
    return
  end
  self.url = url
  self.imageType = TeachingDef.ui_type.gift
  GetInst("TeachingNetwork"):DownloadFile(url, function(filePath)
    if tolua.isnull(self.widgets.picture) then
      return
    end
    if filePath then
      if self.widgets.picture then
        local texture = CustomPicMgr:CreateSeqTextureFromCustomMiniFile(filePath)
        if texture then
          self.widgets.picture:setSequenceTexture(texture)
        end
      end
    else
      if self.widgets.picture then
        self.widgets.picture:setURL("ui://ugc_common/image/img_noroom")
      end
      self:ShowRetryFrame()
    end
  end)
end

function TeachingPictureFrameNode:FullScreen(width, height)
  if self.root then
    self.lastPos = self.root:getPosition()
    self.root:setPosition(0, 0)
    self.root:setSize(width, height)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  if self.widgets.picture then
    self.widgets.picture:setSize(width, height)
    self.widgets.picture:setFill(1)
  end
  self:ShowCloseBtn()
  if self.widgets.bg then
    self.widgets.bg:setSize(width, height)
    self.widgets.bg:setVisible(true)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_full
end

function TeachingPictureFrameNode:ShowMiddleWindow()
  self:HideCloseBtn()
  if self.root then
    self.root:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
    self.root:setSize(TeachingDef.mediaSize.middle.width, TeachingDef.mediaSize.middle.height)
  end
  if self.widgets.picture then
    self.widgets.picture:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.picture:setSize(TeachingDef.mediaSize.middle.width, TeachingDef.mediaSize.middle.height)
    self.widgets.picture:setFill(1)
  end
  if self.widgets.bg then
    self.widgets.bg:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.bg:setSize(TeachingDef.mediaSize.middle.width, TeachingDef.mediaSize.middle.height)
    self.widgets.bg:setVisible(true)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_middle
end

function TeachingPictureFrameNode:ShowSmallWindow()
  self:HideCloseBtn()
  if self.root then
    self.root:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
    self.root:setSize(TeachingDef.mediaSize.small.width, TeachingDef.mediaSize.small.height)
  end
  if self.widgets.picture then
    self.widgets.picture:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.picture:setSize(TeachingDef.mediaSize.small.width, TeachingDef.mediaSize.small.height)
    self.widgets.picture:setFill(1)
  end
  if self.widgets.bg then
    self.widgets.bg:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.bg:setSize(TeachingDef.mediaSize.small.width, TeachingDef.mediaSize.small.height)
    self.widgets.bg:setVisible(true)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_small
end

function TeachingPictureFrameNode:HideCloseBtn()
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(false)
  end
end

function TeachingPictureFrameNode:ShowCloseBtn()
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
end

function TeachingPictureFrameNode:HideRetryFrame()
  if self.widgets.retryFrame then
    self.widgets.retryFrame:setVisible(false)
  end
end

function TeachingPictureFrameNode:ShowRetryFrame()
  if self.widgets.retryFrame then
    self.widgets.retryFrame:setVisible(true)
  end
end

function TeachingPictureFrameNode:RetryDownload()
  if self.url then
    if self.imageType == TeachingDef.ui_type.image then
      self:SetPicture(self.url)
    else
      if self.imageType == TeachingDef.ui_type.gift then
        self:SetGift(self.url)
      else
      end
    end
  end
  self:HideRetryFrame()
end

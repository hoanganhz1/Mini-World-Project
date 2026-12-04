local MapMaterialInfoFrameNode = ClassEx("MapMaterialInfoFrameNode")

function MapMaterialInfoFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function MapMaterialInfoFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function MapMaterialInfoFrameNode:InitData()
end

function MapMaterialInfoFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.introduceBtn = self.root:getChild("introduce")
    self.widgets.headBtn = self.root:getChild("headBtn")
    if self.widgets.headBtn then
      self.widgets.icon = self.widgets.headBtn:getChild("icon")
    end
    self.widgets.nameText = self.root:getChild("Name")
    self.widgets.nameTitleText = self.root:getChild("NameTitle")
    self.widgets.authorTitleText = self.root:getChild("AuthorTitle")
    self.widgets.authorText = self.root:getChild("Author")
    self.widgets.thumbPic = self.root:getChild("ThumbPic")
    self.widgets.DescBg = self.root:getChild("DescBg")
    self.widgets.Desc = self.root:getChild("Desc")
  end
  self:RegisterEvents()
end

function MapMaterialInfoFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function MapMaterialInfoFrameNode:RegisterEvents()
  if self.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:HideUI()
      context:stopPropagation()
    end)
  end
end

function MapMaterialInfoFrameNode:UnRegisterEvents()
  if self.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
end

function MapMaterialInfoFrameNode:HideUI()
  self.root:setVisible(false)
end

function MapMaterialInfoFrameNode:ShowUI(config)
  if config then
    self:RefreshInfo(config)
  end
  self.root:setVisible(true)
end

function MapMaterialInfoFrameNode:RefreshInfo(config)
  if self.widgets.icon then
    self.widgets.icon:setURL("ui/roleicons/999.png")
  end
  if self.widgets.thumbPic then
    if config and config.rootDir then
      if ModEditorMgr:checkFileExist(config.rootDir .. "/icon.png") then
        self.widgets.thumbPic:setURL(config.rootDir .. "/icon.png")
      elseif ModEditorMgr:checkFileExist(config.rootDir .. "/icon.png_") then
        self.widgets.thumbPic:setURL(config.rootDir .. "/icon.png_")
      else
        self.widgets.thumbPic:setURL("ui/mobile/texture0/bigtex/materialmodthumb.png")
      end
    else
      self.widgets.thumbPic:setURL("ui/mobile/texture0/bigtex/materialmodthumb.png")
    end
  end
  if self.widgets.nameTitleText then
    self.widgets.nameTitleText:setText(GetS(351) .. ": ")
  end
  if self.widgets.nameText and config then
    self.widgets.nameText:setText(config.name or "")
  end
  if self.widgets.authorTitleText then
    self.widgets.authorTitleText:setText(GetS(352) .. ": ")
  end
  if self.widgets.authorText and config then
    self.widgets.authorText:setText(config.author or "")
  end
  if self.widgets.Desc and config then
    self.widgets.Desc:setText(config.description or "")
  end
end

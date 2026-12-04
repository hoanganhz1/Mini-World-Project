local SettingItemPicture = ClassEx("SettingItemPicture", ClassList.SettingItemBase)

function SettingItemPicture:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemPicture:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.icon = self.root:getChild("icon")
    self.widgets.add = self.root:getChild("add")
    self.widgets.text = self.root:getChild("text")
    self.controller = self.root:getController("c1")
    self.addhandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
      self:OnChangePictur(obj, context)
    end)
  end
end

function SettingItemPicture:OnRemove()
  if self.addhandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.root, self.addhandle)
    self.addhandle = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemPicture:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.PICTURE_CAPTURE_FINISH] = function(eventName, param)
      if param and param.uiNode and param.uiNode == self.root then
        self:OnCaptureReturn()
      end
    end
  }
  return switch
end

function SettingItemPicture:Refresh()
  if self.root and self.config and self.config.ruleid == "GameDescPic" then
    if not self.param and next(self.param) then
      return
    end
    local imgix = self.config:getValue(self.param)
    if self.controller then
      if 0 < imgix then
        self.controller:setSelectedIndex(1)
        local picPath = SnapshotForGame:getSnapshotPath(imgix)
        if picPath and picPath ~= "" and gFunc_isStdioFileExist(picPath) then
          self.widgets.icon:setForceIcon(picPath)
        else
          self.controller:setSelectedIndex(0)
        end
        if not self.param.enableimg then
          self.controller:setSelectedIndex(2)
        end
      else
        self.controller:setSelectedIndex(0)
      end
    end
  end
end

function SettingItemPicture:OnChangePictur(obj, context)
  if not self.param.imgix then
    return
  end
  local imgIdx = self.param.imgix
  if 0 < imgIdx then
    self:OnShowCaptureView(imgIdx)
  end
end

function SettingItemPicture:OnShowCaptureView(index)
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SHOW_SCENE_SHOT, {
    imgIndex = index,
    uiNode = self.root
  })
end

function SettingItemPicture:OnCaptureReturn()
  self:Refresh()
end

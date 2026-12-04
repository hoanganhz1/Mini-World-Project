local DeveloperUIRoot = ClassEx("DeveloperUIRoot", ClassList.UIEditorBaseNode)
g_developerUI = nil

function DeveloperUIRoot:Init(param)
  GetInst("UgcMsgHandler"):ClearUIEditor()
  self.uiEditorNode = nil
  self.devUINode = nil
  self:initData(param)
end

function DeveloperUIRoot:initData(param)
  param = param or {}
  self.param = param
  self.owid = param.owid
  self.modelMG:LoadMapProject(self.owid)
end

function DeveloperUIRoot:resetRootPos()
  self.rootNode:makeFullScreen()
  self.rootNode:setPosition(0, 0)
end

function DeveloperUIRoot:onLoad()
  g_developerUI = self
  self:registerMsg()
  self.rootNode:SetFrameLevel(FrameLevelDef.BACKGROUND.DevNode)
  self.rootNode:SetFrameStrata(FrameLevelDef.BACKGROUND.Strata)
  self:resetRootPos()
  self.rootNode:addRelation(self.rootNode:getParent(), 14)
  self.rootNode:addRelation(self.rootNode:getParent(), 15)
  self:showDeveloperUI()
  threadpool:work(function()
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    else
      local customPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
      if customPicMgrCtrl then
        customPicMgrCtrl:ReloadReourcesTable(false, MAP_LIB)
      end
    end
  end)
  MiniLog("DeveloperUIRoot:onLoad  ---- ")
end

function DeveloperUIRoot:onShow()
end

function DeveloperUIRoot:onHide()
end

function DeveloperUIRoot:closeOldNode()
  if self.uiEditorNode then
    self.uiEditorNode.rootNode:removeFromParent()
    self.uiEditorNode = nil
  end
  self.rootNode:SetFrameLevel(FrameLevelDef.BACKGROUND.DevNode)
  self.rootNode:SetFrameStrata(FrameLevelDef.BACKGROUND.Strata)
end

function DeveloperUIRoot:showUiEditorNode(param)
  self:resetRootPos()
  self:closeOldNode()
  MiniLog("DeveloperUIRoot:showUiEditorNode ... 1")
  self.rootNode:SetFrameLevel(FrameLevelDef.HIGH.uiEditorNode)
  self.rootNode:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  param = param or {}
  param.parent = self.rootNode
  local node = ClassList.UIEditorNode.new(param)
  self.uiEditorNode = node
  MiniLog("DeveloperUIRoot:showUiEditorNode ... Ok")
end

function DeveloperUIRoot:showDeveloperUI()
  self:resetRootPos()
  local param = {
    parent = self.rootNode
  }
  local node = ClassList.DevUINode.new(param)
  self.devUINode = node
  MiniLog("DeveloperUIRoot:showDeveloperUI ... Ok")
end

function DeveloperUIRoot:ChangeBasicOldVisible(obj, value)
  if self.devUINode then
    self.devUINode:ChangeBasicOldVisible(obj, value)
  end
end

function DeveloperUIRoot:showCheckUI(idx)
  if not self.checkUINode then
    self.checkUINode = GComponent:create()
    self.rootNode:addChild(self.checkUINode)
    MiniLog("DeveloperUIRoot create showCheckUI")
  end
  DevUIFrameMgr:ReleaseAllFrame()
  local mapModels = self.modelMG:getMapModel()
  if mapModels and mapModels[idx] then
    local _view = DevUIFrameMgr:OpenFrame(mapModels[idx]:getUiid())
    if _view then
      _view = tolua.cast(_view, "miniui.GObject")
      if _view then
        self.checkUINode:addChild(_view)
        _view:makeFullScreen()
      end
    end
  else
    MiniLog("error !! showCheckUI not find map uiproject:", idx)
  end
end

function DeveloperUIRoot:OnExit()
  g_developerUI = nil
  if self._messagebox then
    self._messagebox:release()
    self._messagebox = nil
  end
  GetInst("UIEditorInfo"):clearUp()
  MiniLog("DeveloperUIRoot onExit")
end

function DeveloperUIRoot:ShowMessageBox(type, title, content, btnNames, node, callBacks, param)
  if not self._messagebox then
    self._messagebox = Window:create()
    self._messagebox:retain()
    self._messagebox:setContentPane(UIPackage:createObject("UIEditor", "MessageBox"))
    self._messagebox:center()
    self._messagebox:SetFrameLevel(100)
    self._messagebox:SetFrameStrata(FS_HIGH)
    local pane = self._messagebox:getContentPane()
    local _button_close = pane:getChild("button_close")
    self:AddEventListener(_button_close, UIEventType_Click, function(content)
      if callBacks and callBacks[3] then
        callBacks[3](node, param)
      else
        self:HideMessageBox()
      end
    end)
  end
  if self._messagebox then
    local pane = self._messagebox:getContentPane()
    local _title = pane:getChild("title")
    local _content = pane:getChild("content")
    local _button_sure = pane:getChild("button_sure")
    local _button_cancel = pane:getChild("button_cancel")
    if _title and title then
      _title:setText(title)
    end
    if _content then
      _content:setText(content)
    end
    if _button_sure then
      if btnNames and btnNames[1] then
        _button_sure:setTitle(btnNames[1])
      end
      self:AddEventListener(_button_sure, UIEventType_Click, function(content)
        if callBacks and callBacks[1] then
          callBacks[1](node, param)
        end
      end)
    end
    if _button_cancel then
      if btnNames and btnNames[2] then
        _button_cancel:setTitle(btnNames[2])
      end
      self:AddEventListener(_button_cancel, UIEventType_Click, function(content)
        if callBacks and callBacks[2] then
          callBacks[2](node, param)
        end
      end)
    end
    GRoot:getInstance():showPopup(self._messagebox)
  end
end

function DeveloperUIRoot:HideMessageBox()
  if self._messagebox then
    GRoot:getInstance():hidePopup(self._messagebox)
  end
end

function DeveloperUIRoot:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "3401"
  eventTb = eventTb or {}
  eventTb.cid = tostring(G_GetFromMapid())
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

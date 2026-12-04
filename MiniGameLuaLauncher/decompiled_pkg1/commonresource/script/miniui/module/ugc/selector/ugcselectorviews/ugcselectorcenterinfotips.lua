local UGCSelectorCenterInfoTips = ClassEx("UGCSelectorCenterInfoTips")

function UGCSelectorCenterInfoTips:Create(param)
  return ClassList.UGCSelectorCenterInfoTips.new(param)
end

function UGCSelectorCenterInfoTips:Init(param)
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self:CreateFuiNode()
end

function UGCSelectorCenterInfoTips:OnRefresh()
  self:RegisetEvent()
end

function UGCSelectorCenterInfoTips:OnReset()
end

function UGCSelectorCenterInfoTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function UGCSelectorCenterInfoTips:CreateFuiNode()
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("CenterTipsRoot")
  local tipsPanel = UIPackage:createObject("ugc_visualcode", "CenterCommonTips")
  tipRoot:addChild(tipsPanel)
  self.tipsTitle = tipsPanel:getChild("title")
  self.tipsDesc = tipsPanel:getChild("info")
  self.closeBtn = tipsPanel:getChild("closeBtn")
  self.tipsPanel = tipsPanel
  self._parentNode:addChild(tipRoot)
  self._fuiNode = tipRoot
  self._fuiNode:setVisible(false)
  self.closeBtn:addEventListener(UIEventType_Click, function(context)
    self:CloseBtnClicked()
  end, 100)
end

function UGCSelectorCenterInfoTips:RefreshTips(title, desc)
  self.tipsTitle:setText(title)
  self.tipsDesc:setText(desc)
  self:AdjustUI()
end

function UGCSelectorCenterInfoTips:AdjustUI()
  local screenSize = GetInst("VisualCodeInterface"):GetBaseSize()
  local size = self.tipsPanel:getSize()
  self._fuiNode:setPosition((screenSize.width - size.width) / 2, (screenSize.height - size.height) / 2)
  self._fuiNode:setSize(size.width, size.height)
end

function UGCSelectorCenterInfoTips:RegisetEvent()
end

function UGCSelectorCenterInfoTips:CloseBtnClicked()
  self._fuiNode:setVisible(false)
end

function UGCSelectorCenterInfoTips:EventTab()
  local switch = {
    [UGCSelectorDef.msg.SHOW_CENTERTIPS] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:RefreshTips(param.title, param.desc)
      end
    end,
    [UGCSelectorDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [UGCSelectorDef.msg.CLOSE_CENTERTIPS] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end
  }
  return switch
end

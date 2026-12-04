local VisualCodeCenterInfoTips = ClassEx("VisualCodeCenterInfoTips")

function VisualCodeCenterInfoTips:Create(param)
  return ClassList.VisualCodeCenterInfoTips.new(param)
end

function VisualCodeCenterInfoTips:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self:CreateFuiNode()
end

function VisualCodeCenterInfoTips:OnRefresh()
  self:RegisetEvent()
end

function VisualCodeCenterInfoTips:OnReset()
end

function VisualCodeCenterInfoTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeCenterInfoTips:CreateFuiNode()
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
  FuiRegEventAutoRecycle(self.closeBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:CloseBtnClicked()
  end))
end

function VisualCodeCenterInfoTips:RefreshTips(title, desc)
  self.tipsTitle:setText(title)
  self.tipsDesc:setText(desc)
  self:AdjustUI()
end

function VisualCodeCenterInfoTips:AdjustUI()
  local screenSize = GetInst("VisualCodeInterface"):GetBaseSize()
  local size = self.tipsPanel:getSize()
  self._fuiNode:setPosition((screenSize.width - size.width) / 2, (screenSize.height - size.height) / 2)
  self._fuiNode:setSize(size.width, size.height)
end

function VisualCodeCenterInfoTips:RegisetEvent()
end

function VisualCodeCenterInfoTips:CloseBtnClicked()
  self._fuiNode:setVisible(false)
end

function VisualCodeCenterInfoTips:EventTab()
  local switch = {
    [VisualCodeDef.msg.SHOW_CENTERTIPS] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:RefreshTips(param.title, param.desc)
      end
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [VisualCodeDef.msg.CLOSE_CENTERTIPS] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end
  }
  return switch
end

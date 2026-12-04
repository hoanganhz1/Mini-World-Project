local MiniUIDownLoaderView = Class("MiniUIDownLoaderView")

function MiniUIDownLoaderView:onLoad()
  if not self.rootNode then
    return
  end
end

function MiniUIDownLoaderView:initCurrUI()
  local rootNode = self.rootNode
  self.rootNode:makeFullScreen()
  self.rootNode:setPosition(0, 0)
  print("viewxxxxxxxxxxxxxxx", self.mainItemType, self.uiType)
  if self.uiType == 1 then
    self.mask = rootNode:getChild("n12")
    self.window_frame = rootNode:getChild("frame2")
    self.window_frame:setTitle(GetS(1000502))
    self.closeBtn = self.window_frame:getChild("closeButton")
    self.cancelTaskBtn = rootNode:getChild("btn15")
    self.cancelTaskBtn:setTitle(GetS(1000503))
    self.pauseTaskBtn = rootNode:getChild("btn21")
    self.pauseTaskBtn:setTitle(GetS(1000504))
    self.confirmBtn = rootNode:getChild("btn0")
    self.confirmBtn:setTitle(GetS(1000512))
    self.content = rootNode:getChild("n1")
    self.contentDesc = self.content:getChild("n1")
    self.contentProgressBar = self.content:getChild("n3")
    self.contentProgressBar:setValue(0)
    self.contentProgressTxt = self.content:getChild("n4")
    print("MiniUIDownLoaderView: content", MiniUIMiniBaseDownLoaderManager:getCurrTaskTitle())
    self.contentDesc:setText(MiniUIMiniBaseDownLoaderManager:getCurrTaskTitle())
    self.taskCancelSucessDesc = rootNode:getChild("n11")
    self.taskCancelSucessDesc:setText(GetS(1000510))
    self.tipsConfirmBtn = rootNode:getChild("btn_yes")
    self.tipsConfirmBtn:setTitle(GetS(1000512))
    if self.mainItemType == 0 then
      local value = MiniUIMiniBaseDownLoaderManager:calDownLoadPercent()
      self.contentProgressBar:setValue(value)
      local percent = string.format("%d%s", value, "%")
      self.contentProgressTxt:setText(GetS(1000507, percent))
    elseif self.mainItemType == 1 then
      self.confirmBtn:setTitle(GetS(1000505))
      local value = MiniUIMiniBaseDownLoaderManager:calDownLoadPercent()
      self.contentProgressBar:setValue(value)
      local percent = string.format("%d%s", value, "%")
      self.contentProgressTxt:setText(GetS(1000508, percent))
      local net_work_power = GetClientInfo():getNetworkSignal() or 0
      local isNoNetwork = GetClientInfo():getNetworkState() or 0
      if (isNoNetwork == 1 or isNoNetwork == 2) and net_work_power ~= 0 then
        if net_work_power == 1 or net_work_power == 2 then
          self.contentProgressTxt:setVisible(true)
        else
          self.contentProgressTxt:setVisible(false)
        end
      else
        self.contentProgressTxt:setVisible(true)
      end
    elseif self.mainItemType == 2 then
      self.confirmBtn:setTitle(GetS(1000506))
      self.cancelTaskBtn:setTitle(GetS(1000513))
      self.contentProgressBar:setValue(100)
      self.contentProgressTxt:setText(GetS(1000509))
    elseif self.mainItemType == 6 then
      self.confirmBtn:setTitle(GetS(1000505))
      local value = MiniUIMiniBaseDownLoaderManager:calDownLoadPercent()
      self.contentProgressBar:setValue(value)
      local percent = string.format("%d%s", value, "%")
      if MiniUIMiniBaseDownLoaderManager:getDownloadTaskStatus(true) == 5 then
        local noenoughTips = GetS(1000519, percent)
        self.contentProgressTxt:setText(noenoughTips)
      else
        self.contentProgressTxt:setText(GetS(1000508, percent))
      end
      self.contentProgressTxt:setVisible(true)
    end
  else
    self.mask = rootNode:getChild("n5")
    self.window_frame = rootNode:getChild("frame")
    self.closeBtn = self.window_frame:getChild("closeButton")
    self.delConfirmDesc = rootNode:getChild("n2")
    self.delConfirmBtn = rootNode:getChild("btn15")
    self.delKeepBtn = rootNode:getChild("btn21")
    if self.mainItemType == 4 then
      self.delConfirmDesc:setText(GetS(1000511))
      self.delConfirmBtn:setTitle(GetS(1000513))
      self.delKeepBtn:setTitle(GetS(1000514))
    elseif self.mainItemType == 5 then
      self.delConfirmDesc:setText(GetS(1000515))
      self.delConfirmBtn:setTitle(GetS(1000516))
      self.delKeepBtn:setTitle(GetS(1000517))
    end
  end
  if self.mask then
    self.mask:makeFullScreen()
    self.mask:setPosition(0, 0)
  end
end

function MiniUIDownLoaderView:updateDownProgress(param)
  print("MiniUIDownLoaderView updateDownProgress: ", self.mainItemType)
  if self.mainItemType == 0 or self.mainItemType == 1 then
    local value = string.format("%d%s", param, "%")
    self.contentProgressBar:setValue(param)
    self.contentProgressTxt:setText(GetS(1000507, value))
  end
end

function MiniUIDownLoaderView:init(uiType, itemType)
  print("MiniUIDownLoaderView:init", itemType, uiType)
  if uiType then
    self.uiType = uiType
  end
  if itemType then
    self.mainItemType = itemType
  end
  self:initCurrUI()
end

function MiniUIDownLoaderView:setVisibleMode(index)
  local controller = self.rootNode:getController("tpCondition")
  if controller then
    controller:setSelectedIndex(index)
  end
end

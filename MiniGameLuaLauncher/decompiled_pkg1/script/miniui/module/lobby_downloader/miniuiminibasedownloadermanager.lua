local MiniUIMiniBaseDownLoaderManager = Class("MiniUIMiniBaseDownLoaderManager")
_G.MiniUIMiniBaseDownLoaderManager = nil

function MiniUIMiniBaseDownLoaderManager:GetInst()
  if not _G.MiniUIMiniBaseDownLoaderManager then
    _G.MiniUIMiniBaseDownLoaderManager = ClassList.MiniUIMiniBaseDownLoaderManager.instance()
  end
  return _G.MiniUIMiniBaseDownLoaderManager
end

function MiniUIMiniBaseDownLoaderManager:Init()
  print("=======MiniUIMiniBaseDownLoaderManager:Init()=======")
  self.downLoadStatus = 0
  self.downLoadUIType = 0
  self.downTaskTitle = getkv("miniBaseDownLoaderTaskTitle")
  self.currFileSize = 0
  self.totalFileSize = 0
  self.downLoaderTest = false
  self.FingerScale = 1
  self.ScaleSpeed = 0.1
  self.isNetworkExction = false
end

function MiniUIMiniBaseDownLoaderManager:setDownLoadStatus(status)
  self.downLoadStatus = status
  self:resetNextUIStatus()
  self:updateLobbyDownLoaderBtn()
end

function MiniUIMiniBaseDownLoaderManager:getDownLoadStatus()
  return self.downLoadStatus
end

function MiniUIMiniBaseDownLoaderManager:refreshLobbyDownBtnAction()
  local lobbyDownLoadBtn = getglobal("MiniLobbyFrameCenterMiniBaseDownloadManagerBtn")
  if self.downLoadStatus == 1 then
    if lobbyDownLoadBtn:IsShown() then
      self.FingerScale = self.FingerScale + self.ScaleSpeed
      if self.FingerScale > 1.2 then
        self.FingerScale = 1.2
        self.ScaleSpeed = -0.05
      elseif 1 > self.FingerScale then
        self.FingerScale = 1
        self.ScaleSpeed = 0.05
      end
      getglobal("MiniLobbyFrameCenterMiniBaseDownloadManagerBtnIcon"):SetSize(41.5 * self.FingerScale, 31.5 * self.FingerScale)
    end
  elseif lobbyDownLoadBtn:IsShown() then
    getglobal("MiniLobbyFrameCenterMiniBaseDownloadManagerBtnIcon"):SetSize(41.5, 31.5)
  end
end

function MiniUIMiniBaseDownLoaderManager:onUpdate()
  if GetClientInfo():isAndroid() then
    local bShow = false
    if IsShowFguiMain() then
      local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
      if not (node and node.ctrl) or not node.ctrl.view then
        return
      end
      local lobbyDownLoadBtn = node.ctrl.view.widgets.btn_downloading
      if lobbyDownLoadBtn and lobbyDownLoadBtn:isVisible() then
        bShow = true
      end
    else
      local miniBaseDownBtn = getglobal("MiniLobbyFrameCenterMiniBaseDownloadManagerBtn")
      if miniBaseDownBtn and miniBaseDownBtn:IsShown() then
        bShow = true
      end
    end
    if bShow then
      self:refreshLobbyDownBtnAction()
      local isNoNetwork = GetClientInfo():getNetworkState() or 0
      self:basePrint("MiniUIMiniBaseDownLoaderManager:onUpdate\239\188\154 ", self.downLoadStatus, isNoNetwork)
      if isNoNetwork ~= 0 then
        if (self.downLoadStatus == 2 or self.downLoadStatus == 4) and self.isNetworkExction then
          self:continueDownloadTask()
          self:refreshCurrShowViewAction(1, 0, 0)
          self.isNetworkExction = false
        end
      else
        if self.downLoadStatus == 1 then
          self:pauseDownloadTask()
          self.isNetworkExction = true
        end
        if self.downLoadStatus == 1 or self.downLoadStatus == 2 or self.downLoadStatus == 4 then
          self:refreshCurrShowViewAction(1, 6, 1)
        end
      end
    end
  end
end

function MiniUIMiniBaseDownLoaderManager:refreshCurrShowViewAction(uiType, mainItemType, index)
  local MiniUIDownLoaderMain = GetInst("MiniUIManager"):GetUI("MiniUIDownLoaderMain")
  if MiniUIDownLoaderMain and (getglobal("MiniLobbyFrame"):IsShown() or FguiMainIsVisible()) then
    MiniUIDownLoaderMain.view.uiType = uiType
    MiniUIDownLoaderMain.view.mainItemType = mainItemType
    MiniUIDownLoaderMain.view:initCurrUI()
    MiniUIDownLoaderMain.view:setVisibleMode(index)
  end
end

function MiniUIMiniBaseDownLoaderManager:resetNextUIStatus()
  print("resetNextUIStatus1", self.downLoadStatus, self.downLoadUIType)
  if self.downLoadStatus == 1 then
    self:setDownLoadUIType(0)
  elseif self.downLoadStatus == 2 then
    self:setDownLoadUIType(1)
  elseif self.downLoadStatus == 3 then
    self:setDownLoadUIType(2)
  elseif self.downLoadStatus == 4 then
    self:setDownLoadUIType(6)
  end
end

function MiniUIMiniBaseDownLoaderManager:setDownLoadUIType(type)
  self.downLoadUIType = type
end

function MiniUIMiniBaseDownLoaderManager:showLobbyDownLoaderUI()
  local MiniUIManager = GetInst("MiniUIManager")
  local MiniUIDownLoaderMain = MiniUIManager:GetUI("MiniUIDownLoaderMain")
  if MiniUIDownLoaderMain then
    MiniUIManager:CloseUI("MiniUIDownLoaderMain")
    MiniUIDownLoaderMain = nil
  end
  if MiniUIDownLoaderMain == nil and (getglobal("MiniLobbyFrame"):IsShown() or FguiMainIsVisible()) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/lobby_downloader"
    })
    if self.downLoadUIType == 0 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 0})
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_FLOATING_1", "DownFloating", "click", {standby1 = 1})
    elseif self.downLoadUIType == 1 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 1})
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_FLOATING_1", "DownFloating", "click", {standby1 = 2})
    elseif self.downLoadUIType == 2 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 2})
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_FLOATING_1", "DownFloating", "click", {standby1 = 3})
    elseif self.downLoadUIType == 3 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 3})
    elseif self.downLoadUIType == 4 then
      MiniUIManager:OpenUI("popup_se", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 2, itemType = 4})
    elseif self.downLoadUIType == 5 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 5})
    elseif self.downLoadUIType == 6 then
      MiniUIManager:OpenUI("main", "miniui/miniworld/lobby_downloader", "MiniUIDownLoaderMain", {uiType = 1, itemType = 6})
    end
  end
end

function MiniUIMiniBaseDownLoaderManager:refreshCurrTaskDownPencent(component, finish)
  if IsShowFguiMain() then
    local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
    if not (node and node.ctrl) or not node.ctrl.view then
      return
    end
    local progress = node.ctrl.view.root:getChildByPath("btn_downloading.progress")
    if progress and progress:isVisible() then
      if finish then
        progress:setWidth(30)
      elseif self.currFileSize == 0 or self.totalFileSize == 0 then
        progress:setWidth(0)
      else
        local imgWidth = 30 * string.format("%.3f", self.currFileSize / self.totalFileSize)
        progress:setWidth(imgWidth)
      end
    end
  elseif component and component:IsShown() then
    if finish then
      component:SetWidth(40)
    elseif self.currFileSize == 0 or self.totalFileSize == 0 then
      component:SetWidth(0)
    else
      local imgWidth = 40 * string.format("%.3f", self.currFileSize / self.totalFileSize)
      component:SetWidth(imgWidth)
    end
  end
end

function MiniUIMiniBaseDownLoaderManager:updateLobbyDownLoaderBtn()
  if IsShowFguiMain() then
    local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
    if not (node and node.ctrl) or not node.ctrl.view then
      return
    end
    local downComponent = node.ctrl.view.widgets.btn_downloading
    if self.downLoadStatus > 0 then
      downComponent:setVisible(true)
      if self.downLoadStatus == 1 then
        downComponent:getController("tpSelect"):setSelectedIndex(0)
        self:refreshCurrTaskDownPencent()
      elseif self.downLoadStatus == 2 then
        downComponent:getController("tpSelect"):setSelectedIndex(2)
        self:calDownLoadPercent()
        self:refreshCurrTaskDownPencent()
      elseif self.downLoadStatus == 3 then
        downComponent:getController("tpSelect"):setSelectedIndex(1)
        self:refreshCurrTaskDownPencent(nil, true)
      elseif self.downLoadStatus == 4 or self.downLoadStatus == 5 then
        downComponent:getController("tpSelect"):setSelectedIndex(2)
        self:calDownLoadPercent()
        self:refreshCurrTaskDownPencent()
      end
    else
      downComponent:setVisible(false)
    end
    node.ctrl:RefreshBtnPos()
  else
    local miniBaseDownBtnKey = "MiniLobbyFrameCenterMiniBaseDownloadManagerBtn"
    local downComponent = getglobal(miniBaseDownBtnKey)
    if self.downLoadStatus > 0 then
      downComponent:Show()
      local btnIcon = getglobal(miniBaseDownBtnKey .. "Icon")
      local btnProgress = getglobal(miniBaseDownBtnKey .. "ProgressTex")
      if not btnIcon then
        return
      end
      if not btnProgress then
        return
      end
      btnIcon:SetTextureHuiresXml("ui/mobile/texture0/minilobby.xml")
      btnProgress:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
      if self.downLoadStatus == 1 then
        btnIcon:SetTexUV("icon_downloading.png")
        btnProgress:SetTexUV("img_bar_orange.png")
        self:refreshCurrTaskDownPencent(btnProgress)
      elseif self.downLoadStatus == 2 then
        btnIcon:SetTexUV("icon_download_suspend.png")
        btnProgress:SetTexUV("img_bar_red.png")
        self:calDownLoadPercent()
        self:refreshCurrTaskDownPencent(btnProgress)
      elseif self.downLoadStatus == 3 then
        btnIcon:SetTexUV("icon_downloaded.png")
        btnProgress:SetTexUV("img_bar_finish.png")
        self:refreshCurrTaskDownPencent(btnProgress, true)
      elseif self.downLoadStatus == 4 or self.downLoadStatus == 5 then
        btnIcon:SetTexUV("icon_download_suspend.png")
        btnProgress:SetTexUV("img_bar_red.png")
        self:calDownLoadPercent()
        self:refreshCurrTaskDownPencent(btnProgress)
      end
    else
      downComponent:Hide()
    end
  end
end

function MiniUIMiniBaseDownLoaderManager:calDownLoadPercent()
  self.currFileSize = self:getDownloadTotalOffset()
  self.totalFileSize = self:getDownloadTotalLength()
  return math.floor(100 * (self.currFileSize / self.totalFileSize))
end

function MiniUIMiniBaseDownLoaderManager:startDownloadTask(content)
  if content then
    print("MiniUIDownLoaderMain startDownloadTask\239\188\154", content)
    setkv("miniBaseDownLoaderTaskTitle", content)
    self:setDownLoadStatus(1)
  end
end

function MiniUIMiniBaseDownLoaderManager:getCurrTaskTitle()
  if self.downTaskTitle and GetClientInfo():isAndroid() then
    return self.downTaskTitle
  else
    local title = getkv("miniBaseDownLoaderTaskTitle")
    if not title or title == "" then
      title = GetS(1000518)
    end
    return title
  end
end

function MiniUIMiniBaseDownLoaderManager:pauseDownloadTaskFail(msg)
  print("MiniUIDownLoaderMain: pauseDownloadTaskFail", msg)
  self:setDownLoadStatus(1)
end

function MiniUIMiniBaseDownLoaderManager:completedDownloadTask()
  self:setDownLoadStatus(3)
  if getglobal("MiniLobbyFrame"):IsShown() or FguiMainIsVisible() then
    self:showLobbyDownLoaderUI()
    GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
    self:startInstallApp()
  end
end

function MiniUIMiniBaseDownLoaderManager:progressDownloadTask(currentProgress, totalLength)
  if currentProgress and totalLength and 0 < currentProgress and 0 < totalLength then
    self.currFileSize = currentProgress
    self.totalFileSize = totalLength
    local MiniUIDownLoaderMain = GetInst("MiniUIManager"):GetUI("MiniUIDownLoaderMain")
    if MiniUIDownLoaderMain then
      MiniUIDownLoaderMain.view:updateDownProgress(math.floor(100 * (self.currFileSize / self.totalFileSize)))
    end
    local miniBaseDownBtnKey = "MiniLobbyFrameCenterMiniBaseDownloadManagerBtn"
    local btnProgress = getglobal(miniBaseDownBtnKey .. "ProgressTex")
    if btnProgress and btnProgress:IsShown() then
      self:refreshCurrTaskDownPencent(btnProgress)
    end
  end
end

function MiniUIMiniBaseDownLoaderManager:errorDownloadTask(msg)
  print("MiniUIDownLoaderMain: errorDownloadTask", msg)
  local currstatus = self:getDownloadTaskStatus(true)
  self:setDownLoadStatus(4)
  if currstatus == 5 then
    self:showLobbyDownLoaderUI()
  end
end

function MiniUIMiniBaseDownLoaderManager:cancelDownloadSuccess()
  self:setDownLoadStatus(0)
  self:setDownLoadUIType(5)
  self:showLobbyDownLoaderUI()
end

function MiniUIMiniBaseDownLoaderManager:cancelDownloadFail(msg)
  print("MiniUIDownLoaderMain: cancelDownloadFail", msg)
end

function MiniUIMiniBaseDownLoaderManager:runTheFileSuccess()
  print("MiniUIDownLoaderMain: runTheFileSuccess")
  self:setDownLoadStatus(0)
  setkv("miniBaseDownLoaderTaskTitle", "")
end

function MiniUIMiniBaseDownLoaderManager:runTheFileFail(msg)
  print("MiniUIDownLoaderMain: runTheFileFail", msg)
end

function MiniUIMiniBaseDownLoaderManager:continueDownloadTask()
  local net_work_power = GetClientInfo():getNetworkSignal() or 0
  local isNoNetwork = GetClientInfo():getNetworkState() or 0
  if isNoNetwork == 0 or net_work_power == 0 then
    ShowGameTips(GetS(146))
    return
  end
end

function MiniUIMiniBaseDownLoaderManager:pauseDownloadTask()
end

function MiniUIMiniBaseDownLoaderManager:cancelDownloadTask()
  if self.downLoaderTest then
    self:setDownLoadUIType(3)
    self:showLobbyDownLoaderUI()
  end
end

function MiniUIMiniBaseDownLoaderManager:getDownloadTaskStatus(flag)
  if self.downLoaderTest then
    self:setDownLoadStatus(result)
    self:updateLobbyDownLoaderBtn()
  end
  return result
end

function MiniUIMiniBaseDownLoaderManager:startInstallApp()
end

function MiniUIMiniBaseDownLoaderManager:getDownloadTotalLength()
  local length = 1
  return length
end

function MiniUIMiniBaseDownLoaderManager:getDownloadTotalOffset()
  local offset = 1
  return offset
end

function BaseDownLoaderMgr_ReportEvent(sceneID, programID, componentID, event_code, ext)
  if FguiMainIsVisible() then
    sceneID = "1"
  end
  standReportEvent(sceneID, programID, componentID, event_code, ext)
end

MiniUIMiniBaseDownLoaderManager:GetInst()

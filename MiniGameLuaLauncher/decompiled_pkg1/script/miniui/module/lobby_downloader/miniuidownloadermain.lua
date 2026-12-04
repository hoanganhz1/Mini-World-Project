local MiniUIDownLoaderMain = Class("MiniUIDownLoaderMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIDownLoaderMain")

function MiniUIDownLoaderMain:init(param)
  print("MiniUIDownLoaderMain:init", param)
  if self.rootNode then
    self.rootNode:makeFullScreen()
    self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.rootNode:SetFrameLevel(3)
  end
  self.uiType = 1
  self.mainItemType = 0
  if param and next(param) ~= nil then
    if param.uiType then
      self.uiType = param.uiType
    end
    if param.itemType then
      self.mainItemType = param.itemType
    end
  end
  print("mainxxxxxxxxxxxxxxx", self.mainItemType, self.uiType)
  self.model:init()
  self.model:SetMainItemType(self.mainItemType)
  self.view:init(self.uiType, self.mainItemType)
  self:registerEventCallbacks()
end

function MiniUIDownLoaderMain:onLoad()
  print("MiniUIDownLoaderMain:onLoad")
  if not self.rootNode then
    return
  end
  self.model = ClassList.MiniUIDownLoaderModel:new()
  self.view = ClassList.MiniUIDownLoaderView:new()
  self.view.rootNode = self.rootNode
  self.view.main = self
  self.view:onLoad()
end

function MiniUIDownLoaderMain:registerEventCallbacks()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    print("zzzzzzzzzzzz-close UI-zzzzzzzzzzzzzzz")
    GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
    MiniUIMiniBaseDownLoaderManager:resetNextUIStatus()
  end)
  if self.uiType == 1 then
    MiniUIEventDispatcher:addEventListener(self.view.cancelTaskBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
      if self.mainItemType == 0 then
        MiniUIMiniBaseDownLoaderManager:setDownLoadUIType(4)
        MiniUIMiniBaseDownLoaderManager:showLobbyDownLoaderUI()
      elseif self.mainItemType == 1 or self.mainItemType == 6 then
        MiniUIMiniBaseDownLoaderManager:setDownLoadUIType(4)
        MiniUIMiniBaseDownLoaderManager:showLobbyDownLoaderUI()
      elseif self.mainItemType == 2 then
        MiniUIMiniBaseDownLoaderManager:setDownLoadUIType(4)
        MiniUIMiniBaseDownLoaderManager:showLobbyDownLoaderUI()
      end
    end)
    MiniUIEventDispatcher:addEventListener(self.view.pauseTaskBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
      MiniUIMiniBaseDownLoaderManager:pauseDownloadTask()
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupPause", "click")
    end)
    MiniUIEventDispatcher:addEventListener(self.view.confirmBtn, UIEventType_Click, function(obj, context)
      if self.mainItemType == 1 or self.mainItemType == 6 then
        GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
        MiniUIMiniBaseDownLoaderManager:continueDownloadTask()
        BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupStart", "click")
      elseif self.mainItemType == 2 then
        GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
        MiniUIMiniBaseDownLoaderManager:startInstallApp()
        BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupInstall", "click")
      elseif self.mainItemType == 3 then
        GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
        MiniUIMiniBaseDownLoaderManager:setDownLoadStatus(0)
      end
    end)
    MiniUIEventDispatcher:addEventListener(self.view.tipsConfirmBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
      MiniUIMiniBaseDownLoaderManager:setDownLoadStatus(0)
    end)
  else
    MiniUIEventDispatcher:addEventListener(self.view.delConfirmBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
      if self.mainItemType == 4 then
        MiniUIMiniBaseDownLoaderManager:cancelDownloadTask()
        BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupDelete", "click")
      elseif self.mainItemType == 5 then
        MiniUIMiniBaseDownLoaderManager:cancelDownloadTask()
      end
    end)
    MiniUIEventDispatcher:addEventListener(self.view.delKeepBtn, UIEventType_Click, function(obj, context)
      if self.mainItemType == 4 then
        MiniUIMiniBaseDownLoaderManager:resetNextUIStatus()
        GetInst("MiniUIManager"):CloseUI("MiniUIDownLoaderMain")
      elseif self.mainItemType == 5 then
      end
    end)
  end
end

function MiniUIDownLoaderMain:onShow()
  self:setOperateUI(true)
  print("MiniUIDownLoaderMain:onShow")
  if self.uiType == 1 then
    local selectItemIndex = self.model:GetMainItemType()
    print("visibleControllerxxxxxxxxxxxxxxxxxxxxxxxxxxx", selectItemIndex)
    if selectItemIndex ~= 5 then
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupTop", "view")
    end
    if selectItemIndex == 0 then
      self.view:setVisibleMode(0)
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupPause", "view")
    elseif selectItemIndex == 1 then
      self.view:setVisibleMode(1)
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupStart", "view")
    elseif selectItemIndex == 2 then
      self.view:setVisibleMode(1)
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupInstall", "view")
    elseif selectItemIndex == 5 then
      self.view:setVisibleMode(2)
    elseif selectItemIndex == 6 then
      self.view:setVisibleMode(1)
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupNetBreak", "view")
    end
  elseif self.uiType == 2 then
    local selectItemIndex = self.model:GetMainItemType()
    if selectItemIndex == 4 then
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupTop", "view")
      BaseDownLoaderMgr_ReportEvent("9999", "MINI_HOMEPAGE_DWONLOADER_1", "DownPopupDelete", "view")
    end
  end
end

function MiniUIDownLoaderMain:onHide()
  self:setOperateUI(false)
end

function MiniUIDownLoaderMain:onRemove()
  self:setOperateUI(false)
end

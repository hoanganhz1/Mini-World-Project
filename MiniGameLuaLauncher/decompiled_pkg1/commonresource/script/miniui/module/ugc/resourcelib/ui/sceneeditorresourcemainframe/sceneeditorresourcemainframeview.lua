local SceneEditorResourceMainFrameView = Class("SceneEditorResourceMainFrameView", ClassList.UIBaseView)

function SceneEditorResourceMainFrameView:Create(param)
  return ClassList.SceneEditorResourceMainFrameView.new(param)
end

function SceneEditorResourceMainFrameView:Init(param)
  self.super:Init(param)
end

function SceneEditorResourceMainFrameView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(10)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.controllers = {}
  self.key = {}
  self.url = {}
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  
  local function getButtonIcon(button)
    if button then
      local icon = button:getChild("icon")
      if icon and icon.getURL then
        return icon:getURL()
      end
    end
  end
  
  self.widgets.main = self.root:getChild("main")
  self.widgets.mainList = self.root:getChildByPath("main.list")
  self.widgets.searchList = self.root:getChildByPath("main.searchList")
  self.widgets.searchText = self.root:getChildByPath("main.searchText")
  self.widgets.buttonSearchClose = self.root:getChildByPath("main.buttonSearchClose")
  self:removeEventListener(self.widgets.buttonSearchClose, self.key.buttonSearchClose)
  self.key.buttonSearchClose = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonSearchClose, UIEventType_Click, function(obj, context)
    self:OnCloseSearch()
  end)
  if self.widgets.main then
    self.widgets.libBtns = self.widgets.main:getChild("libBtns")
    if self.widgets.libBtns then
      self.controllers.libBtns = self.widgets.libBtns:getController("tab")
      self.widgets.buttonMap = self.widgets.libBtns:getChild("buttonMap")
      self:removeEventListener(self.widgets.buttonMap, self.key.buttonMap)
      self.key.buttonMap = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonMap, UIEventType_Click, function(obj, context)
        self:OnLibButtonDown(SceneEditorResourceDef.showlib.map)
      end)
      self.url.buttonMap = getButtonIcon(self.widgets.buttonMap)
      local iconMap = self.widgets.libBtns:getChild("iconMap")
      if iconMap and iconMap.getResourceURL then
        self.url.buttonMapDown = iconMap:getResourceURL()
      end
      self.widgets.buttonRes = self.widgets.libBtns:getChild("buttonRes")
      self:removeEventListener(self.widgets.buttonRes, self.key.buttonRes)
      self.key.buttonRes = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRes, UIEventType_Click, function(obj, context)
        self:OnLibButtonDown(SceneEditorResourceDef.showlib.res)
      end)
      self.url.buttonRes = getButtonIcon(self.widgets.buttonRes)
      local iconRes = self.widgets.libBtns:getChild("iconRes")
      if iconRes and iconRes.getResourceURL then
        self.url.buttonResDown = iconRes:getResourceURL()
      end
      self.widgets.buttonStore = self.widgets.libBtns:getChild("buttonStore")
      self:removeEventListener(self.widgets.buttonStore, self.key.buttonStore)
      self.key.buttonStore = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonStore, UIEventType_Click, function(obj, context)
        self:OnLibButtonDown(SceneEditorResourceDef.showlib.store)
      end)
      self.url.buttonStore = getButtonIcon(self.widgets.buttonStore)
      local iconStore = self.widgets.libBtns:getChild("iconStore")
      if iconStore and iconStore.getResourceURL then
        self.url.buttonStoreDown = iconStore:getResourceURL()
      end
    end
    self.widgets.throwMask = self.widgets.main:getChild("mask")
    if self.widgets.throwMask then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.throwMask, UIEventType_Click, function()
        UIEndDrag("MousePickItem")
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.pc_throw_item)
      end, nil, true)
    end
    self.widgets.buttonHelp = self.widgets.main:getChild("buttonHelp")
    if self.widgets.buttonHelp then
      GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonHelp, UIEventType_Click, function()
        self:OpenHelp()
      end)
    end
  end
  self.widgets.mask = self.root:getChild("mask")
  self:removeEventListener(self.widgets.mask, self.key.mask)
  self.key.mask = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
    self:OnMaskDown()
  end)
  self.widgets.rightListPopup = self.root:getChild("rightTip")
  self.widgets.rightListPopupButton1 = self.widgets.rightListPopup:getChild("button1")
  self.widgets.rightListPopupButton2 = self.widgets.rightListPopup:getChild("button2")
  self.widgets.setting = self.root:getChild("setting")
  self.widgets.addModel = self.root:getChild("addModel")
  self.widgets.help = self.root:getChild("help")
  if self.widgets.help then
    local buttonClose = self.widgets.help:getChild("close")
    if buttonClose then
      GetInst("MiniUIEventDispatcher"):addEventListener(buttonClose, UIEventType_Click, function()
        self:OnMaskDown()
      end)
    end
    local content = self.widgets.help:getChild("content")
    if content then
      content:setText(GenerateUBBStr(GetS(300056)))
    end
  end
  local libraryType = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  local curLibrary = GetInst("ResourceLibDataManager"):GetLibrary()
  local showLibKey = SceneEditorResourceDef.showlib.map
  if curLibrary == libraryType.RES then
    showLibKey = SceneEditorResourceDef.showlib.res
  end
  self:RefreshlibBtn(showLibKey)
  self.widgets.centerTips = self.root:getChild("centerTips")
  self.widgets.centerTips:setVisible(false)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.centerTips, UIEventType_Click, cc.handler(self, self.OnCenterTipsClick))
  self.widgets.tipsName = self.widgets.centerTips:getChildByPath("btnSearch.name")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.centerTips, UIEventType_Exit, function(obj, context)
    self:UnRegisterUpdate()
  end)
  self.widgets.mouseItemDropMask1 = self.root:getChildByPath("main.list.mask")
  self.widgets.mouseItemDropMask2 = self.root:getChildByPath("main.searchList.mask")
  self:removeEventListener(self.widgets.mouseItemDropMask1, self.key.itemDropMask1)
  self:removeEventListener(self.widgets.mouseItemDropMask2, self.key.itemDropMask2)
  self.key.itemDropMask1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mouseItemDropMask1, UIEventType_Click, function(obj, context)
    if self.OnMouseItemDropMaskTouch then
      self:OnMouseItemDropMaskTouch(obj, context)
    end
  end, true)
  self.key.itemDropMask2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mouseItemDropMask2, UIEventType_Click, function(obj, context)
    if self.OnMouseItemDropMaskTouch then
      self:OnMouseItemDropMaskTouch(obj, context)
    end
  end, true)
  self.widgets.bkg = self.root:getChild("bkg")
end

function SceneEditorResourceMainFrameView:RefreshlibBtn(libType)
  local function setButtonStatus(button, selectIndex, iconURL)
    if button and selectIndex then
      local status = button:getController("status")
      
      if status then
        status:setSelectedIndex(selectIndex)
      end
      local icon = button:getChild("icon")
      if icon then
        icon:setIcon(iconURL)
      end
    end
  end
  
  local function setLibBtnsStatus(libController, selectIndex)
    if libController and selectIndex then
      libController:setSelectedIndex(selectIndex)
    end
  end
  
  local buttonMapIndex, buttonResIndex, buttonStoreIndex = 0, 0, 0
  local buttonMapIcon, buttonResIcon, buttonStoreIcon = self.url.buttonMap, self.url.buttonRes, self.url.buttonStore
  if libType == SceneEditorResourceDef.showlib.map then
    buttonMapIndex = 1
    buttonMapIcon = self.url.buttonMapDown
    setLibBtnsStatus(self.controllers.libBtns, 0)
  elseif libType == SceneEditorResourceDef.showlib.res then
    buttonResIndex = 1
    buttonResIcon = self.url.buttonResDown
    setLibBtnsStatus(self.controllers.libBtns, 1)
  elseif libType == SceneEditorResourceDef.showlib.search then
  elseif libType == SceneEditorResourceDef.showlib.store then
    buttonStoreIndex = 1
    buttonStoreIcon = self.url.buttonStoreDown
    setLibBtnsStatus(self.controllers.libBtns, 2)
  end
  setButtonStatus(self.widgets.buttonMap, buttonMapIndex, buttonMapIcon)
  setButtonStatus(self.widgets.buttonRes, buttonResIndex, buttonResIcon)
  setButtonStatus(self.widgets.buttonStore, buttonStoreIndex, buttonStoreIcon)
end

function SceneEditorResourceMainFrameView:RefreshUI()
  local resVis = true
  if not GetInst("UGCCommon"):IsHost() then
    resVis = false
  end
  self.widgets.buttonRes:setVisible(resVis)
  local storeVis = true
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() > 0 or worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      storeVis = false
    end
  end
  self.widgets.buttonStore:setVisible(storeVis)
  local libraryType = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  local curLibrary = GetInst("ResourceLibDataManager"):GetLibrary()
  local showLibKey = SceneEditorResourceDef.showlib.map
  if curLibrary == libraryType.RES then
    showLibKey = SceneEditorResourceDef.showlib.res
  end
  self:RefreshlibBtn(showLibKey)
end

function SceneEditorResourceMainFrameView:OnLibButtonDown(libType)
  if libType ~= SceneEditorResourceDef.showlib.store then
    self:RefreshlibBtn(libType)
  end
  if libType == SceneEditorResourceDef.showlib.map then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_map_lib)
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Switchtolocal", "click")
    end
  elseif libType == SceneEditorResourceDef.showlib.res then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_res_lib)
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Switchtomy", "click")
    end
  elseif libType == SceneEditorResourceDef.showlib.search then
  elseif libType == SceneEditorResourceDef.showlib.store then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.open_shop)
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Resourcestore", "click")
    end
  end
end

function SceneEditorResourceMainFrameView:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function SceneEditorResourceMainFrameView:ShowMask(state, alpha)
  if self.widgets.mask then
    self.widgets.mask:setVisible(state)
    if alpha then
      self.widgets.mask:setAlpha(alpha)
    else
      self.widgets.mask:setAlpha(1)
    end
  end
end

function SceneEditorResourceMainFrameView:OnMaskDown()
  self:ShowMask(false)
  self:HideRightListTip()
  self:CloseSettiing()
  self:CloseSearch()
  self:CloseAddModel()
  self:CloseHelp()
end

function SceneEditorResourceMainFrameView:ShowRightListTip(param)
  self:ShowMask(true)
  if self.widgets.rightListPopup then
    self.widgets.rightListPopup:setVisible(true)
    self:removeEventListener(self.widgets.rightListPopupButton1, self.key.rightListPopupButton1)
    self.key.rightListPopupButton1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rightListPopupButton1, UIEventType_Click, function(obj, context)
      self:OnRightListButtonRenameDown(param)
    end)
    self:removeEventListener(self.widgets.rightListPopupButton2, self.key.rightListPopupButton2)
    self.key.rightListPopupButton2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rightListPopupButton2, UIEventType_Click, function(obj, context)
      self:OnRightListButtonDeleteDown(param)
    end)
    if param and param.pos then
      local width = self.widgets.rightListPopup:getWidth() + 10
      self.widgets.rightListPopup:setPosition(param.pos.x - width, param.pos.y)
    end
  end
end

function SceneEditorResourceMainFrameView:HideRightListTip()
  if self.widgets.rightListPopup then
    self.widgets.rightListPopup:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:OnRightListButtonRenameDown(incomeParam)
  if incomeParam and incomeParam.pageID and incomeParam.firstClassifyID and incomeParam.secondClassifyID then
    local param = {
      pageID = incomeParam.pageID,
      firstClassifyID = incomeParam.firstClassifyID,
      secondClassifyID = incomeParam.secondClassifyID
    }
    self:OnModifyFolderName(param)
    self:OnMaskDown()
  end
end

function SceneEditorResourceMainFrameView:OnRightListButtonDeleteDown(incomeParam)
  if incomeParam and incomeParam.pageID and incomeParam.firstClassifyID and incomeParam.secondClassifyID then
    local param = {
      pageID = incomeParam.pageID,
      firstClassifyID = incomeParam.firstClassifyID,
      secondClassifyID = incomeParam.secondClassifyID
    }
    self:OnDeleteFolder(param)
    self:OnMaskDown()
  end
end

function SceneEditorResourceMainFrameView:OnModifyFolderName(param)
  self.m_modifyParam = param
  if param and param.secondClassifyID then
    if param.secondClassifyID <= 0 then
      ShowGameTips(GetS(3913), 3)
      return
    end
    GetInst("UIManager"):Open("ResourceCenterAddFolder", {
      opType = "modify",
      name = "",
      callback = function(name)
        self:ModifyFolderName(name)
      end
    })
  end
end

function SceneEditorResourceMainFrameView:ModifyFolderName(folderName)
  if not self.m_modifyParam then
    return
  end
  if folderName == "" then
    ShowGameTips(GetS(3949), 3)
    return
  end
  if CheckFilterString(folderName) then
    return
  end
  if FilterMgr.GetFilterScore(folderName) then
    ShowGameTips(GetS(121), 3)
    return
  end
  if GetInst("SceneEditorMsgHandler") then
    self.m_modifyParam.folderName = folderName
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.modify_folder_name, self.m_modifyParam)
  end
end

function SceneEditorResourceMainFrameView:OnAddFolder(param)
  self.m_addParam = param
  GetInst("UIManager"):Open("ResourceCenterAddFolder", {
    opType = "add",
    callback = function(name)
      self:AddFolder(name)
    end,
    name = ""
  })
end

function SceneEditorResourceMainFrameView:AddFolder(folderName)
  if not self.m_addParam then
    return
  end
  if folderName == "" then
    ShowGameTips(GetS(3949), 3)
    return
  end
  if CheckFilterString(folderName) then
    return
  end
  if FilterMgr.GetFilterScore(folderName) then
    ShowGameTips(GetS(121), 3)
    return
  end
  if GetInst("SceneEditorMsgHandler") then
    self.m_addParam.folderName = folderName
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.create_folder, self.m_addParam)
  end
end

function SceneEditorResourceMainFrameView:OnDeleteFolder(param)
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3945), 3)
    return
  end
  if param and param.secondClassifyID then
    if 0 >= param.secondClassifyID then
      ShowGameTips(GetS(3913), 3)
      return
    end
    local num = GetInst("ResourceLibDataManager"):GetFolderClassDataNum(param.pageID, param.firstClassifyID, param.secondClassifyID)
    local stringId = 3916
    if 0 < num then
      stringId = 3943
    end
    MessageBox(5, GetS(stringId), function(btn)
      if btn == "left" and GetInst("SceneEditorMsgHandler") then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.delete_folder, param)
      end
    end)
    if GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr") then
      local curLibrary = GetInst("ResourceLibDataManager"):GetLibrary()
      GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ReloadReourcesTable(curLibrary - 1)
    end
  end
end

function SceneEditorResourceMainFrameView:OpenSettiing()
  self:ShowMask(true)
  if self.widgets.setting then
    self.widgets.setting:setVisible(true)
  end
end

function SceneEditorResourceMainFrameView:CloseSettiing()
  if self.widgets.setting then
    self.widgets.setting:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:CloseSearch()
  if self.widgets.search then
    self.widgets.search:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:SetButtonEyeVisible(bVisible)
  if self.widgets.buttonEye then
    self.widgets.buttonEye:setVisible(bVisible)
  end
end

function SceneEditorResourceMainFrameView:GetButtonEyeVisible()
  if self.widgets.buttonEye then
    return self.widgets.buttonEye:isVisible()
  end
  return true
end

function SceneEditorResourceMainFrameView:GetButtonEyeController()
  return self.widgets.buttonEye:getController("status")
end

function SceneEditorResourceMainFrameView:RefreshSearchText(text)
  if text then
    if self.widgets.searchText then
      self.widgets.searchText:setText(text)
    end
    if self.widgets.buttonSearchClose then
      self.widgets.buttonSearchClose:setVisible(true)
    end
  else
    if self.widgets.searchText then
      self.widgets.searchText:setText(GetS(16212))
    end
    if self.widgets.buttonSearchClose then
      self.widgets.buttonSearchClose:setVisible(false)
    end
  end
end

function SceneEditorResourceMainFrameView:ShowItemList()
  if self.widgets.mainList then
    self.widgets.mainList:setVisible(true)
  end
  if self.widgets.searchList then
    self.widgets.searchList:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:ShowSearchList()
  if self.widgets.mainList then
    self.widgets.mainList:setVisible(false)
  end
  if self.widgets.searchList then
    self.widgets.searchList:setVisible(true)
  end
end

function SceneEditorResourceMainFrameView:OnCloseSearch()
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.close_show_search)
  end
end

function SceneEditorResourceMainFrameView:OpenAddModel()
  self:ShowMask(true)
  if self.widgets.addModel then
    self.widgets.addModel:setVisible(true)
  end
end

function SceneEditorResourceMainFrameView:CloseAddModel()
  if self.widgets.addModel then
    self.widgets.addModel:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:OnCenterTipsClick()
  if self.__tipsCallback then
    self.__tipsCallback()
    self.__tipsCallback = nil
  end
end

function SceneEditorResourceMainFrameView:ShowCenterTips(name, callback)
  self.__tipsCallback = callback
  self.widgets.tipsName:setText(name or "")
  self:RegisterUpdate()
end

function SceneEditorResourceMainFrameView:UnRegisterUpdate()
  if self.updateHandle then
    GetInst("MiniUIScheduler"):unreg(self.updateHandle)
  end
  self.updateHandle = nil
end

function SceneEditorResourceMainFrameView:RegisterUpdate()
  self:UnRegisterUpdate()
  local time = 0
  local aphpa = 1
  self.widgets.centerTips:setVisible(true)
  self.widgets.centerTips:setAlpha(aphpa)
  self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    time = time + 0.05
    if 1 <= time then
      aphpa = aphpa - 0.1
      if aphpa <= 0 then
        self.widgets.centerTips:setVisible(false)
      else
        self.widgets.centerTips:setAlpha(aphpa)
      end
    end
  end, 0.05, 31, 0.05, false)
end

function SceneEditorResourceMainFrameView:OnMouseItemDropMaskTouch(obj, context)
  self:DropMousePickItem()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.pc_throw_item)
end

function SceneEditorResourceMainFrameView:DropMousePickItem()
  UIEndDrag("MousePickItem")
end

function SceneEditorResourceMainFrameView:OpenHelp()
  self:ShowMask(true)
  if self.widgets.help then
    self.widgets.help:setVisible(true)
  end
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Help", "click")
  end
end

function SceneEditorResourceMainFrameView:CloseHelp()
  if self.widgets.help then
    self.widgets.help:setVisible(false)
  end
end

function SceneEditorResourceMainFrameView:ShowBkg()
  if self.widgets.bkg then
    self.widgets.bkg:setVisible(true)
  end
end

function SceneEditorResourceMainFrameView:HideBkg()
  if self.widgets.bkg then
    self.widgets.bkg:setVisible(false)
  end
end

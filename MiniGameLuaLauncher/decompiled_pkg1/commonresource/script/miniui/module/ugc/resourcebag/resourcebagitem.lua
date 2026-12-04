local ResourceBagItem = ClassEx("ResourceBagItem", ClassList.SceneEditorItem)
local RefishConfig = {
  [1] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [2] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshCustomActorIcon"
    }
  },
  [3] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [4] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [11] = {
    {},
    {
      refishicon = "RefreshCustomModelIcon"
    }
  },
  [16] = {
    {},
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  }
}
local EditType = {
  [1] = "block",
  [2] = "actor",
  [3] = "item",
  [4] = ""
}
local ItemDownloadState = {
  NOT_DOWNLOADED = 0,
  DOWNLOADED = 1,
  DOWNLOADING = 2
}
local ResourceCurStatus = {
  UNDOWNLOAD = 1,
  DOWNLOADING = 2,
  ILLEGAL = 3,
  VERIFYING = 4
}
local ItemSourceState = {
  CREATED_BY_ME = 1,
  DOWNLOADED = 2,
  OFFICAL = 3,
  MODIFY_OFFICAL = 4
}

function ResourceBagItem:Init(param)
  self.touchBeginX = nil
  self.touchBeginY = nil
  self.moveLongDist = false
  self.touchMoveDeltaMax = 10
  self.listScrolling = false
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  if GetClientInfo():isPC() and self.fuiNode then
    local editableTagBtn = self.fuiNode:getChild("editableTag")
    if editableTagBtn then
      if editableTagBtn.evKeyClick then
        GetInst("MiniUIEventDispatcher"):removeEventListener(editableTagBtn, editableTagBtn.evKeyClick)
        editableTagBtn.evKeyClick = nil
      end
      editableTagBtn.evKeyClick = GetInst("MiniUIEventDispatcher"):addEventListener(editableTagBtn, UIEventType_Click, function()
        self:OnEditableTagClick()
      end)
    end
    local colorTagBtn = self.fuiNode:getChild("colorTag")
    if colorTagBtn then
      if colorTagBtn.evKeyClick then
        GetInst("MiniUIEventDispatcher"):removeEventListener(colorTagBtn, colorTagBtn.evKeyClick)
        colorTagBtn.evKeyClick = nil
      end
      colorTagBtn.evKeyClick = GetInst("MiniUIEventDispatcher"):addEventListener(colorTagBtn, UIEventType_Click, function()
        self:OnColorTagClick()
      end)
    end
  end
end

function ResourceBagItem:SetCustomData(data)
  self.super.SetCustomData(self, data)
end

function ResourceBagItem:OnExit()
  self.super.OnExit(self)
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
end

function ResourceBagItem:Refresh(item)
  self:CleanItemUIState()
  local itemData = self._customData.itemData
  local firstClassify = itemData.firstClassify
  local secondClassify = itemData.secondClassify
  if RefishConfig[firstClassify] and secondClassify then
    local function refishfunc(funcname)
      if self[funcname] then
        local ret, res = pcall(self[funcname], self)
        
        if not ret then
          print("ERROR pcall  ", firstClassify, secondClassify, res)
        end
      else
        print("ERROR no func name = ", funcname, firstClassify, secondClassify)
      end
    end
    
    local scend = math.mod(secondClassify, 10)
    self:RefreshSourceForbidden()
    local funcname = ""
    if scend == 9 or scend == 0 or 10 < firstClassify then
      funcname = RefishConfig[firstClassify][2].refishicon
      if funcname then
        refishfunc(funcname)
      end
      funcname = RefishConfig[firstClassify][2].refishstatus
      if funcname then
        refishfunc(funcname)
      end
    else
      funcname = RefishConfig[firstClassify][1].refishicon
      if funcname then
        refishfunc(funcname)
      end
    end
  else
    print("ERROR firstClassify is fail value =  ", firstClassify, secondClassify)
  end
  if type(itemData.isSingleSelect) == "boolean" and itemData.isSingleSelect then
    self:DownloadResource(itemData)
  end
end

function ResourceBagItem:RefreshItemIcon(gloaderComponent, itemData)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" or type(itemData) ~= "table" then
    return
  end
  if not itemData.firstClassify or not itemData.secondClassify then
    return
  end
  local firstClassifyID = itemData.firstClassify
  local secondClassifyID = itemData.secondClassify
  local colorId = itemData.colorId or 1
  local notOfficial = colorId ~= SceneEditorResourceDef.resourceSource.OFFICIAL
  local itemid = itemData.resourceID
  gloaderComponent:setCustomData("")
  if firstClassifyID == SceneEditorResourceDef.firstClassType.block or firstClassifyID == SceneEditorResourceDef.firstClassType.item or firstClassifyID == SceneEditorResourceDef.firstClassType.play or firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
    if not itemData.resourceID then
      return
    end
    if itemData.uuid and itemData.InvolvedID and firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(gloaderComponent, itemData.InvolvedID)
    else
      local infoDef = ItemDefCsv:get(itemData.resourceID)
      if infoDef == nil then
        return
      end
      if IsDyeableBlockLua(infoDef.ID) then
        local defaultid = GetDefaultBlockId(infoDef.ID)
        MiniuiSetItemIcon(defaultid, gloaderComponent, true)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = itemData.colorValue or 0
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        gloaderComponent:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      else
        MiniuiSetItemIcon(infoDef.ID, gloaderComponent, true)
        gloaderComponent:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.model then
    if not itemData.fileName or not itemData.fileType then
      return
    end
    local modelTexture = MiniuiGetModelIconTexture(itemData.fileName, itemData.fileType)
    if modelTexture then
      gloaderComponent:setTexture(modelTexture)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.object then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_icon"
    })
    if GetInst("SceneTreeInterface"):IsOfficialPrefabClassify(secondClassifyID) then
      if itemData.resourceIcon then
        local prefabIconPath = "ui://ugc_icon/" .. itemData.resourceIcon
        gloaderComponent:setIcon(prefabIconPath)
      end
    else
      local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(itemData.resourceID)
      if info then
        info:SetGloderIcon(gloaderComponent)
      else
        gloaderComponent:setIcon("ui://ugc_icon/prefabCommon")
      end
    end
  end
end

function ResourceBagItem:RefreshItemState()
end

function ResourceBagItem:RefreshOfficialItemIcon()
  local createItem = self.fuiNode
  local itemIcon = createItem:getChild("icon_item")
  local itemId = self:GetItemID()
  local info = ItemDefCsv:get(itemId)
  if info and info.resType then
    ResourceCenterSetResIcon(info.resClass, itemIcon, info.itemName, info.resType)
  else
    local itemData = self._customData.itemData
    if not itemData then
      self:UpdateUnKownFlagVisible(true)
      return
    end
    self:RefreshItemIcon(itemIcon, itemData)
    self:UpdateUiBkg(itemData)
    self:UpdateColorTag(itemData)
    if itemData.needUnlock and info then
      self:UpdateNeedUnLockUI(info)
    end
    if itemData and itemData.isSingleSelect then
      self:RefreshSingleCheckStatus(itemData.isSingleSelect)
    end
    local isNew = itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId, info.Version)
    self:UpdateNewFlagVisible(isNew)
  end
end

function ResourceBagItem:RefreshCustomActorIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  if not data then
    self:UpdateUnKownFlagVisible(true)
    return
  end
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:UpdateUiBkg(data)
  self:UpdateColorTag(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function ResourceBagItem:RefreshCustomModelIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  if data.needDownload then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.UNDOWNLOAD)
  else
    local itemIcon = createItem:getChild("icon_item")
    self:RefreshItemIcon(itemIcon, data)
  end
  if GetInst("ResourceCenterDataManager"):IsResourceInBanResList(data.resId) then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.ILLEGAL)
  end
  self:UpdateIncludeDownloadFlagVisible(data.resourceStatus == CANNOT_UPLOAD_STATUS)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function ResourceBagItem:SetMTipsInfo(grid_index, itemId)
  if itemId <= 0 then
    return
  end
  self.super.SetMTipsInfo(self, grid_index, itemId)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.show_tips)
end

function ResourceBagItem:OnTouchBegin_PC(obj, context)
  self.touchBeginX = context:getInput():getX()
  self.touchBeginY = context:getInput():getY()
  self.moveLongDist = false
  self.editOpProcessed = false
  self.touchHold = false
  self:RegisterTouchBeginUpdate()
end

function ResourceBagItem:OnTouchMove_PC(obj, context)
  local deltaY = math.abs(context:getInput():getY() - self.touchBeginY)
  local deltaX = math.abs(context:getInput():getX() - self.touchBeginX)
  local width = 20
  if self.fuiNode then
    width = self.fuiNode:getWidth()
  end
  if deltaY > self.touchMoveDeltaMax or deltaX > width then
    self:ProcessMouseLeave_PC()
    self.moveLongDist = true
    context:uncaptureTouch()
  elseif not self.moveLongDist and self:IsMTipsInfoShown() then
    local clientId = self:GetItemID()
    if clientId < 0 then
      return
    end
    self:MoveMTips(deltaY)
  end
end

function ResourceBagItem:OnTouchEnd_PC(obj, context, notPick)
  if not self.touchBeginX and not self.touchBeginY then
    return
  end
  self.touchBeginX = nil
  self.touchBeginY = nil
  if self.moveLongDist then
    self.moveLongDist = false
    return
  end
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  local itemId = self:GetItemID(true)
  local isDoubleClick = self:IsDoubleClick(context)
  local isRightButtonDown = self:GetMouseButton(context) == 1
  local pcCtrl = CurMainPlayer:getPCControl()
  local shiftpressed = false
  if pcCtrl then
    shiftpressed = pcCtrl:GetKey(InputKeyCode.SDLK_SHIFT)
  end
  self:RefreshSingleCheckStatus(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.single_check_item_data, {
    item = self.fuiNode,
    data = self._customData.itemData
  })
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Selected", "click", {standby1 = itemId})
  end
  if self.listScrolling then
    return
  end
  self:DownloadResource(itemData)
  if itemData.className == "ResourceCenterDataManager" then
    if GetInst("ResourceCenterDataManager"):IsResourceInBanResList(itemData.resId) then
      ShowGameTips(GetS(16359), 3)
      return
    end
    if self:IsMultiPlayer() then
      ShowGameTips(GetS(16149), 3)
      return
    end
  end
  local bPicked = false
  if itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId) then
    self:UpdateNewFlagVisible(false)
    GetInst("ResourceLibDataManager"):RemoveNewResourceTag(itemData.page, itemData.firstClassify, itemData.secondClassify, itemId)
  end
  if not notPick then
    if itemData.iconClick == 0 then
      if isRightButtonDown then
        if self:IsMousePickItem() then
          bPicked = self:PickGridItemBackPack_UGC(itemId, isRightButtonDown, shiftpressed)
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.select_backpack_item, {itemId = itemId})
        elseif 0 < itemData.editAble then
          self:HideTips(true)
          self:EditSelectItem()
          self.editOpProcessed = true
        elseif itemData.firstClassify == 4 then
          ShowGameTips(GetS(300050), 3)
        end
      elseif itemData.shortcutBars == 1 then
        local curIdx = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurAddEmptyItemIndex()
        if curIdx == nil then
          bPicked = self:PickGridItemBackPack_UGC(itemId, isRightButtonDown, shiftpressed)
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.select_backpack_item, {itemId = itemId})
        else
          local itemDef = ItemDefCsv:get(itemId)
          local unlock = true
          local hasUnlockInfo = true
          if itemDef and 0 < itemDef.UnlockFlag then
            unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
          end
          if not unlock then
            ShowItemUnLockTips(hasUnlockInfo)
            return
          end
          bPicked = false
          if CurMainPlayer then
            self:SetItem(itemId, curIdx + SHORTCUT_START_INDEX_EDIT, 1)
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {
              backpack = true,
              itemData = itemData,
              startPos = self:getIconCenterPos()
            })
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
          end
        end
      end
    elseif itemData.iconClick == 1 and 0 < itemData.editAble then
      self:HideTips(true)
      self:EditSelectItem()
      self.editOpProcessed = true
    end
    if bPicked then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.pc_picked_item)
    end
  end
end

function ResourceBagItem:OnMouseEnter_PC(obj, context)
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  self:RegisterEnterUpdate()
  local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
  if OldUiTipsHackItem then
    self:SetupOldUIAttribute(OldUiTipsHackItem)
    OldUiTipsHackItem:Show()
  end
  local itemData = self._customData.itemData
  if itemData and itemData.shortcutBars == 1 and not GetInst("ResourceCenterDataManager"):IsResourceInBanResList(itemData.resId) then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {
      itemID = self:GetItemID(),
      itemData = itemData,
      startPos = self:getIconCenterPos()
    })
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {itemID = nil})
  end
end

function ResourceBagItem:OnMouseLeave_PC(obj, context)
  self:ProcessMouseLeave_PC()
end

function ResourceBagItem:OnEnterUdpate_PC(dtime)
  if 0.4 < dtime then
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      return
    end
    self:SetMTipsInfo(0, self:GetItemID())
    self:UnRegisterEnterUpdate()
  end
end

function ResourceBagItem:OnTouchBegin_Mobile(obj, context)
  self.touchHold = false
  self:RegisterTouchBeginUpdate()
  self.touchBeginX = context:getInput():getX()
  self.touchBeginY = context:getInput():getY()
  self.moveLongDist = false
end

function ResourceBagItem:OnTouchMove_Mobile(obj, context)
  local deltaY = math.abs(context:getInput():getY() - self.touchBeginY)
  if deltaY > self.touchMoveDeltaMax then
    self.touchHold = false
    self:UnRegisterTouchBeginUpdate()
    self.moveLongDist = true
  end
end

function ResourceBagItem:OnTouchEnd_Mobile(obj, context)
end

function ResourceBagItem:OnTouchUpdate_Mobile(dtime)
  if 0.6 < dtime then
    self.touchHold = true
    self:UnRegisterTouchBeginUpdate()
  end
end

function ResourceBagItem:OnClick_Mobile(obj, context, notPick)
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self.moveLongDist then
    self.moveLongDist = false
    return
  end
  if self._customData.justShow then
    return
  end
  local itemId = self:GetItemID(true)
  local isPrevSingleSelect = itemData.isSingleSelect
  self:RefreshSingleCheckStatus(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.single_check_item_data, {
    item = self.fuiNode,
    data = self._customData.itemData
  })
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Selected", "click", {standby1 = itemId})
  end
  if itemData.needDownload then
    GetInst("ResourceCenterDataManager"):DownModelAndMotions({itemData})
  end
  if not notPick then
    if itemData.iconClick == 0 then
      if itemData.shortcutBars == 1 and type(itemId) == "number" then
        local curIdx = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurAddEmptyItemIndex()
        if curIdx == nil then
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.select_backpack_item, {
            itemId = itemId,
            itemData = itemData,
            startPos = self:getIconCenterPos()
          })
        elseif CurMainPlayer then
          local itemDef = ItemDefCsv:get(itemId)
          local unlock = true
          local hasUnlockInfo = true
          if itemDef and 0 < itemDef.UnlockFlag then
            unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
          end
          if not unlock then
            ShowItemUnLockTips(hasUnlockInfo)
            return
          end
          local num = 1
          if itemDef then
            num = itemDef.StackMax
          end
          self:SetItem(itemId, curIdx + SHORTCUT_START_INDEX_EDIT, num)
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {
            backpack = true,
            itemData = itemData,
            startPos = self:getIconCenterPos()
          })
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
        end
      end
      local itemid = itemData.resourceID
      local isColorBlock = IsDyeableBlockLua(itemid)
      if isPrevSingleSelect then
        if isColorBlock then
          self:OnColorTagClick()
        elseif 0 < itemData.editAble then
          self:HideTips()
          self:EditSelectItem()
        end
      end
    elseif itemData.iconClick == 1 then
      local itemid = itemData.resourceID
      local isColorBlock = IsDyeableBlockLua(itemid)
      if isColorBlock then
        self:OnColorTagClick()
      end
      if 0 < itemData.editAble then
        self:HideTips(true)
        self:EditSelectItem()
      end
    end
  end
  if type(itemId) == "number" then
    local itemDef = ItemDefCsv:get(itemId)
    UpdateTipsFrame(itemDef.Name, 1, itemId, -1, "OldUITipsHackItem")
    if itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId) then
      self:UpdateNewFlagVisible(false)
      GetInst("ResourceLibDataManager"):RemoveNewResourceTag(itemData.page, itemData.firstClassify, itemData.secondClassify, itemId)
    end
  end
end

function ResourceBagItem:GetItemID(isCopy)
  if self.fuiNode == nil then
    print("error", self._nodeNum, debug.traceback())
  end
  local itemData = self._customData.itemData
  if itemData and itemData.firstClassify == 11 and itemData.fileName and itemData.resType and itemData.resId then
    local id = GetInst("ResourceCenterDataManager"):GetResourceItemId(itemData.fileName, itemData.resType, itemData.resId, itemData.secondClassify, isCopy)
    if 0 < id then
      return id
    end
  end
  local cData = self.fuiNode:getCustomData()
  if type(cData) == "table" then
    return cData.itemId
  end
  return 1
end

function ResourceBagItem:ProcessMouseLeave_PC()
  self:UnRegisterTouchBeginUpdate()
  self:UnRegisterEnterUpdate()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  CurSelectGridIndex = -1
  self:HideTips(true)
  local itemData = self._customData.itemData
  if itemData then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {itemID = nil})
  end
end

function ResourceBagItem:CleanItemUIState()
  if self.fuiNode == nil then
    return
  end
  local ui_bkgCustom = self.fuiNode:getChild("img_bkgYellow")
  local unlockProg = self.fuiNode:getChild("Duration")
  local ban = self.fuiNode:getChild("Ban")
  local banText = self.fuiNode:getChild("ban_text")
  local grayBg = self.fuiNode:getChild("icon_mask")
  local redTag = self.fuiNode:getChild("RedTag")
  local check = self.fuiNode:getChild("img_check")
  local lock = self.fuiNode:getChild("Lock")
  local lockText = self.fuiNode:getChild("lock_text")
  local color = self.fuiNode:getChild("img_color")
  local editableIcon = self.fuiNode:getChild("editableTag")
  local editedBg = self.fuiNode:getChild("edited_bg")
  local colorTag = self.fuiNode:getChild("colorTag")
  local notDownloadedMask = self.fuiNode:getChild("img_notValidMark")
  local pkgTips = self.fuiNode:getChild("tip_text")
  if ui_bkgCustom then
    ui_bkgCustom:setVisible(false)
  end
  if unlockProg then
    unlockProg:setVisible(false)
  end
  if ban then
    ban:setVisible(false)
  end
  if banText then
    banText:setVisible(false)
  end
  self:UpdateNewFlagVisible(false)
  if redTag then
    redTag:setVisible(false)
  end
  if check then
    check:setVisible(false)
  end
  if color then
    color:setVisible(false)
  end
  if grayBg then
    grayBg:setVisible(false)
  end
  if editableIcon then
    editableIcon:setVisible(false)
  end
  if editedBg then
    editedBg:setVisible(false)
  end
  if colorTag then
    colorTag:setVisible(false)
  end
  if lock then
    lock:setVisible(false)
  end
  if lockText then
    lockText:setVisible(false)
  end
  if notDownloadedMask then
    notDownloadedMask:setVisible(false)
  end
  if pkgTips then
    pkgTips:setVisible(false)
  end
  self:UpdateUiBkg()
  self:UpdateIncludeDownloadFlagVisible(false)
  self:UpdateIconItemVisible(true)
end

function ResourceBagItem:RefreshSingleCheckStatus(checkState)
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  itemData.isSingleSelect = checkState
  local createItem = self.fuiNode
  local check = createItem:getChild("img_check")
  if check then
    check:setVisible(checkState)
  end
  local editableIcon = createItem:getChild("editableTag")
  if editableIcon then
    if checkState and itemData.editAble > 0 and itemData.editType and 0 < itemData.editType and not self:IsMultiPlayer() then
      editableIcon:setVisible(true)
    else
      editableIcon:setVisible(false)
    end
  end
end

function ResourceBagItem:RefreshSourceForbidden()
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local tempIsBan = itemData.isBan
  if itemData.uuid == nil and type(itemData.resourceID) == "number" then
    tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
  end
  local istrue = tempIsBan or false
  local ban = self.fuiNode:getChild("Ban")
  local banText = self.fuiNode:getChild("ban_text")
  if ban and banText then
    ban:setVisible(istrue)
    banText:setVisible(istrue)
  end
  local curLib = 1
  local libTypeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not istrue and itemData.page == 1 and curLib == libTypeConfig.MAP then
    istrue = itemData.needUnlock
  end
  local grayMarkfg = self.fuiNode:getChild("icon_mask")
  if grayMarkfg then
    grayMarkfg:setVisible(istrue)
  end
end

function ResourceBagItem:EditSelectItem()
  if self:IsMultiPlayer() then
    ShowGameTips(GetS(300012), 3)
    return
  end
  if self:IsSinglePlayerOthersMap() then
    ShowGameTips(GetS(300014), 3)
    return
  end
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local tempIsBan = itemData.isBan
  if itemData.uuid == nil and type(itemData.resourceID) == "number" then
    tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
  end
  if itemData.editType and 0 >= itemData.editType or tempIsBan then
    ShowGameTips(GetS(300050), 3)
    return
  end
  local param = {
    type = EditType[itemData.firstClassify],
    id = itemData.resourceID,
    library = 1,
    uuid = itemData.uuid or ""
  }
  if param.type == "actor" then
    if itemData.InvolvedID then
      param.id = itemData.InvolvedID
    else
      param.id = math.floor(itemData.resourceID % 10000)
    end
  elseif param.type == "modpkg" then
    param.status = itemData.resourceStatus
    param.color = itemData.colorId
  end
  GetInst("PluginDataManager"):SetEditorFlag(1)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, param)
  self:UnRegisterEnterUpdate()
  local itemId = self:GetItemID(true)
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackGridEdit", "click", {standby1 = itemId})
  end
end

function ResourceBagItem:UpdateUiBkg(itemData)
  if self.fuiNode == nil then
    return
  end
  local imgBkg = self.fuiNode:getChild("img_bkg")
  local imgBkgCustom = self.fuiNode:getChild("img_bkgYellow")
  local editedBg = self.fuiNode:getChild("edited_bg")
  if not (imgBkg and imgBkgCustom) or not editedBg then
    return
  end
  if not itemData then
    return
  end
  local copyid = itemData.CopyID or itemData.copyID
  if 0 < copyid then
    imgBkgCustom:setVisible(true)
  elseif itemData.uuid then
    editedBg:setVisible(true)
    imgBkg:setVisible(true)
  else
    imgBkg:setVisible(true)
  end
end

function ResourceBagItem:UpdateColorTag(itemData)
  if self.fuiNode == nil then
    return
  end
  if not itemData then
    return
  end
  if itemData.needUnlock then
    return
  end
  local colorTag = self.fuiNode:getChild("colorTag")
  if not colorTag then
    return
  end
  local itemid = itemData.resourceID
  local isColorBlock = IsDyeableBlockLua(itemid)
  if isColorBlock then
    colorTag:setVisible(true)
  end
end

function ResourceBagItem:UpdateNeedUnLockUI(itemCsvInfo)
  local itemData = self._customData.itemData
  if not (self.fuiNode ~= nil and itemData) or not itemCsvInfo then
    return
  end
  if not itemCsvInfo.InvolvedID or not itemData.chipNum then
    return
  end
  local unlockProg = self.fuiNode:getChild("Duration")
  local grayMark = self.fuiNode:getChild("icon_mask")
  local lock = self.fuiNode:getChild("Lock")
  local lockText = self.fuiNode:getChild("lock_text")
  if not (unlockProg and grayMark and lock) or not lockText then
    return
  end
  unlockProg:setVisible(true)
  grayMark:setVisible(true)
  if not AccountManager or not AccountManager.getAccountData then
    return
  end
  local accountData = AccountManager:getAccountData()
  if not accountData or not accountData.getAccountItemNum then
    return
  end
  local hasNum = accountData:getAccountItemNum(itemCsvInfo.InvolvedID)
  if hasNum <= 0 then
    lock:setVisible(true)
    lockText:setVisible(true)
    unlockProg:setVisible(false)
    return
  end
  local needNum = itemData.chipNum
  unlockProg:setMax(needNum)
  unlockProg:setValue(hasNum)
  lock:setVisible(false)
  lockText:setVisible(false)
end

function ResourceBagItem:UpdateNewFlagVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if self.fuiNode == nil then
    return
  end
  local newTagBG = self.fuiNode:getChild("RedTag")
  if not newTagBG then
    return
  end
  if visible then
    newTagBG:setVisible(true)
  else
    newTagBG:setVisible(false)
  end
end

function ResourceBagItem:UpdateIncludeDownloadFlagVisible(visible)
  if self.fuiNode == nil or self._customData.justShow then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local includeDownloadFlag = self.fuiNode:getChild("rtag")
  if not includeDownloadFlag then
    return
  end
  includeDownloadFlag:setVisible(visible)
end

function ResourceBagItem:UpdateResourceItemStatusTip(status)
  if self.fuiNode == nil then
    return
  end
  if not self._customData.itemData or self._customData.justShow then
    return
  end
  local grayBg = self.fuiNode:getChild("icon_mask")
  local statusIcon = self.fuiNode:getChild("Ban")
  if not grayBg or not statusIcon then
    return
  end
  local undownloadStr = GetS(33139)
  local downloadingStr = GetS(16224)
  local illegalStr = GetS(16266)
  local verifyingStr = GetS(16264)
  grayBg:setVisible(true)
  if status == ResourceCurStatus.DOWNLOADING then
    self:UpdateIconItemVisible(false)
  elseif status == ResourceCurStatus.UNDOWNLOAD then
    self:UpdateIconItemVisible(false)
    self:UpdateUnKownFlagVisible(true)
    statusIcon:setVisible(false)
  elseif status == ResourceCurStatus.ILLEGAL then
  elseif status == ResourceCurStatus.VERIFYING then
  end
end

function ResourceBagItem:UpdateIconItemVisible(visible)
  if self.fuiNode == nil then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local iconItem = self.fuiNode:getChild("icon_item")
  if not iconItem then
    return
  end
  iconItem:setVisible(visible)
end

function ResourceBagItem:UpdateUnKownFlagVisible(visible)
  if self.fuiNode == nil then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local unkownFlag = self.fuiNode:getChild("img_notValidMark")
  if not unkownFlag then
    return
  end
  unkownFlag:setVisible(visible)
end

function ResourceBagItem:IsTheSameData(data)
  local itemData = self._customData.itemData
  if not itemData or not data then
    return false
  end
  return data.firstClassify == itemData.firstClassify and data.secondClassify == itemData.secondClassify and data.resourceID == itemData.resourceID
end

function ResourceBagItem:EventTab()
  local switch = {
    [SceneEditorUIDef.ResourceBagEvent.single_check_item] = function(eventName, param)
      if self:IsSearch() ~= param.isSearch then
        return
      end
      local itemData = self._customData.itemData
      if itemData and not self:IsTheSameData(param and param.data) then
        self:RefreshSingleCheckStatus(false)
      end
    end,
    [SceneEditorUIDef.ResourceBagEvent.clear_check_item] = function(eventName, param)
      local itemData = self._customData.itemData
      if itemData then
        self:RefreshSingleCheckStatus(false)
      end
    end,
    [SceneEditorUIDef.ResourceBagEvent.resource_list_scroll_start] = function()
      if GetClientInfo():isPC() then
        self:ProcessMouseLeave_PC()
      end
      self.listScrolling = true
    end,
    [SceneEditorUIDef.ResourceBagEvent.resource_list_scroll_end] = function()
      self.listScrolling = false
    end,
    [SceneEditorResourceDef.event.refish_single_itemview] = function(eventName, data)
      if self:IsTheSameData(data) then
        for key, value in pairs(self._customData.itemData) do
          if data[key] == nil then
            data[key] = value
          end
        end
        self._customData.itemData = data
        self:Refresh()
      end
    end,
    [SceneEditorResourceDef.event.refresh_itemview_banstate] = function(eventName, data)
      if not (self._customData and self._customData.itemData) or self._customData.itemData.resourceID == nil then
        return
      end
      local itemId = self._customData.itemData.resourceID
      if data == itemId then
        self._customData.itemData.isBan = CheckAllServerBan(itemId) and AccountManager:getMultiPlayer() > 0
        self:RefreshSourceForbidden()
      end
    end
  }
  return switch
end

function ResourceBagItem:OnTouchUpdate_PC(dtime)
  if 0.5 < dtime and not self.listScrolling then
    self.touchHold = true
    self:UnRegisterTouchBeginUpdate()
  end
end

function ResourceBagItem:IsMousePickItem()
  return ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) > 0
end

function ResourceBagItem:HideTips(dispatchCloseEvent)
  self:UnRegisterEnterUpdate()
  CurSelectGridIndex = -1
  self:HideMTipsInfo()
  if dispatchCloseEvent then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_item_tips_close)
  end
end

function ResourceBagItem:IsMultiPlayer()
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    return true
  end
  return false
end

function ResourceBagItem:IsSinglePlayerOthersMap()
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  end
  return false
end

function ResourceBagItem:IsSearch()
  return self._customData.isSearch
end

function ResourceBagItem:DownloadResource(itemData)
  if not itemData then
    return
  end
  if CUSTOM_PIC_TYPE == itemData.resType then
    return
  end
  if itemData.needDownload then
    if itemData.resType == CUSTOM_MODEL_TYPE or itemData.resType == ANIMATION_TYPE then
      GetInst("ResourceCenterDataManager"):DownModelAndMotions({itemData})
    elseif itemData.resType == CUSTOM_SOUND_TYPE or itemData.resType == CUSTOM_MIDI_TYPE then
      GetInst("ResourceLibDataManager"):DownloadCustomMusic(itemData)
    end
  end
end

function ResourceBagItem:OnEditableTagClick()
  if GetClientInfo():isPC() and UIIsInDragState() then
    UIEndDrag("MousePickItem")
  end
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  if self.listScrolling then
    return
  end
  if self.editOpProcessed then
    self.editOpProcessed = false
    return
  end
  if itemData.iconClick == 0 then
    if 0 < itemData.editAble then
      if self:IsMousePickItem() then
        CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
      end
      self:HideTips(true)
      self:EditSelectItem()
    end
  elseif itemData.iconClick == 1 and 0 < itemData.editAble then
    self:HideTips(true)
    self:EditSelectItem()
  end
end

function ResourceBagItem:OnColorTagClick()
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  if self.listScrolling then
    return
  end
  if itemData.needUnlock then
    return
  end
  local isColorBlock = IsDyeableBlockLua(itemData.resourceID)
  if not isColorBlock then
  end
  
  local function selectPaletteCallback(color)
    if color ~= "-1" then
      color = "0x" .. string.upper(color)
      local newBlockID = GetInst("ResourceLibDataManager"):UpdateBlockColor(itemData.resourceID, tonumber(color, 16))
    end
  end
  
  if itemData.iconClick == 0 then
    if self:IsMousePickItem() then
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
    end
    self:HideTips(true)
  elseif itemData.iconClick == 1 then
    self:HideTips(true)
  end
  local param = {selecttype = 1, callback = selectPaletteCallback}
  SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", param)
end

function ResourceBagItem:PickGridItemBackPack_UGC(itemid, rbutton, shiftpressed)
  IsMapModelLibGrid = false
  local pickid = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local itemDef = ItemDefCsv:get(itemid)
  local unlock = true
  local hasUnlockInfo = true
  if itemDef and itemDef.UnlockFlag > 0 then
    unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
  end
  local bPicked = false
  if 0 < pickid and pickid == itemid then
    if not unlock then
      return
    end
    local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    if rbutton then
      self:SetItem(itemid, MOUSE_PICKITEM_INDEX, num - 1)
      bPicked = 0 < num - 1
    else
      local stackmax = ClientBackpack:getGridMaxStack(MOUSE_PICKITEM_INDEX)
      if num >= stackmax then
        return
      end
      if shiftpressed then
        num = stackmax
      else
        num = num + 1
      end
      self:SetItem(itemid, MOUSE_PICKITEM_INDEX, num)
      bPicked = 0 < num
    end
  else
    if 0 < pickid and pickid ~= itemid then
      self:SetItem(0, MOUSE_PICKITEM_INDEX, 0)
      bPicked = false
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
      return bPicked
    end
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return
    end
    if shiftpressed then
      local num = itemDef.StackMax
      self:SetItem(itemid, MOUSE_PICKITEM_INDEX, num)
      bPicked = 0 < num
    else
      self:SetItem(itemid, MOUSE_PICKITEM_INDEX, 1)
      bPicked = true
    end
  end
  return bPicked
end

function ResourceBagItem:SetItem(itemid, grid_index, num)
  BagSetItem(itemid, grid_index, num, self._customData.itemData)
end

function ResourceBagItem:getIconCenterPos()
  local iconItem = self.fuiNode:getChild("icon_item")
  if iconItem then
    local iconSize = {
      w = iconItem:getWidth(),
      h = iconItem:getHeight()
    }
    return iconItem:localToGlobal({
      iconSize.w / 2,
      iconSize.h / 2
    })
  else
    return self.fuiNode:localToGlobal({x = 0, y = 0})
  end
end

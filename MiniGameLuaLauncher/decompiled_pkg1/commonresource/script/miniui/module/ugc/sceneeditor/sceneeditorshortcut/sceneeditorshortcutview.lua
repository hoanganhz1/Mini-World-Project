local SceneEditorShortcutView = Class("SceneEditorShortcutView")

function SceneEditorShortcutView:Create(param)
  return ClassList.SceneEditorShortcutView.new(param)
end

function SceneEditorShortcutView:Init(param)
  self.rolling = false
  self.root = param.root
end

function SceneEditorShortcutView:InitView()
  self.widgets = {}
  self.widgets.content = self.root:getChild("content")
  self.widgets.shortcutList = self.root:getChildByPath("content.m2_ShortcutPanel.list_shortcut")
  self.widgets.backPackBtn = self.root:getChildByPath("content.m2_ShortcutPanel.btn_backPack")
  self.widgets.playActionBtn = self.root:getChildByPath("content.m2_ShortcutPanel.btn_playAction")
  self.widgets.emojiBtn = self.root:getChildByPath("content.m2_ShortcutPanel.emojiBtn")
  self.widgets.surviveBtn = self.root:getChildByPath("content.m2_ShortcutPanel.btn_Survive")
  self.widgets.storageBtn = self.root:getChildByPath("content.m2_ShortcutPanel.btn_Storage")
  self.widgets.shortcutPanel = self.root:getChildByPath("content.m2_ShortcutPanel")
  self.widgets.leftPageBtn = self.root:getChildByPath("content.m2_ShortcutPanel.leftPage")
  self.widgets.rightPageBtn = self.root:getChildByPath("content.m2_ShortcutPanel.rightPage")
  self.widgets.page1Btn = self.root:getChildByPath("content.m2_PagePanel.m2_RadioGroup.btn_page1")
  self.widgets.page2Btn = self.root:getChildByPath("content.m2_PagePanel.m2_RadioGroup.btn_page2")
  self.widgets.page3Btn = self.root:getChildByPath("content.m2_PagePanel.m2_RadioGroup.btn_page3")
  self.widgets.radioGroup = self.root:getChildByPath("content.m2_PagePanel.m2_RadioGroup")
  self.widgets.pagePanel = self.root:getChildByPath("content.m2_PagePanel")
  self.widgets.btnLeftPageQ = self.root:getChildByPath("content.m2_PagePanel.btn_leftPageQ")
  self.widgets.btnRightPageE = self.root:getChildByPath("content.m2_PagePanel.btn_rightPageE")
  self.widgets.multiPlayerMask = self.root:getChildByPath("content.m2_ShortcutPanel.maskBtnForMultPlayer")
  self.pageController = self.widgets.radioGroup:getController("c1")
  self.radioGroupPlatformController = self.widgets.radioGroup:getController("cPlatform")
  self.pagePanelFadeInOutController = self.widgets.pagePanel:getController("cFadeInOut")
  self.listController = self.widgets.shortcutPanel:getController("cList")
  self.radioGroupHoldController = self.widgets.radioGroup:getController("cPower")
  self.btnStateController = self.widgets.shortcutPanel:getController("cBtnState")
  self.listPlatformController = self.widgets.shortcutPanel:getController("cPlatform")
  self.contentPlatformController = self.widgets.content:getController("cPlatform")
  self.resoucePoolOpening = false
  self:RefreshBackPackBtnRedTag()
  self:AdjustPlatform()
  self.btnStateController:setSelectedIndex(0)
  self.radioGroupHoldController:setSelectedIndex(0)
  self.widgets.mask = self.root:getChild("mask")
  if self.widgets.mask then
    self.widgets.mask:setVisible(false)
    self.widgets.mask:setTouchable(false)
  end
  self.widgets.bkg = self.root:getChild("bkg")
  self.flyItem = nil
end

function SceneEditorShortcutView:CheckOneItem(itemIndex, prevItemIndex, shouldBlinkItem, afterBlinkHideCheck)
  if prevItemIndex ~= nil and itemIndex ~= prevItemIndex then
    local prevCheckedItem = self.widgets.shortcutList:getChildAt(prevItemIndex)
    self:SwitchCheckImgVisibility(prevCheckedItem, false)
    self:SetItemIsCheckedControl(prevCheckedItem, false)
  end
  local curCheckedItem = self.widgets.shortcutList:getChildAt(itemIndex)
  if not self.curCheckedItemId or itemIndex ~= self.curCheckedItemId and curCheckedItem then
    if not self.resoucePoolOpening or not UIIsInDragState() then
      self:SwitchCheckImgVisibility(curCheckedItem, true)
      self:SetItemIsCheckedControl(curCheckedItem, true)
    end
    self.curCheckedItemId = itemIndex
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
  end
  if shouldBlinkItem then
    self.afterBlinkHideCheck = afterBlinkHideCheck
    self:UnRegisterItemBlink(true)
    self:RegisterItemBlink(itemIndex)
  end
end

function SceneEditorShortcutView:UpdateCheckState(checkState)
  if not self.curCheckedItemId then
    return
  end
  local curCheckedItem = self.widgets.shortcutList:getChildAt(self.curCheckedItemId)
  if curCheckedItem then
    self:SwitchCheckImgVisibility(curCheckedItem, checkState)
    self:SetItemIsCheckedControl(curCheckedItem, checkState)
  end
end

function SceneEditorShortcutView:SetItemIsCheckedControl(item, checked)
  if item then
    local checkControl = item:getController("cCheckState")
    if checkControl then
      checkControl:setSelectedIndex(checked and 1 or 0)
    end
  end
end

function SceneEditorShortcutView:ListShortcutItemRenderer(item, idx)
  local itemLuaScript = item.luaScript
  if not itemLuaScript then
    item.luaScript = ClassList.SceneEditorShortcutItem.new({
      node = item,
      parentNode = self.widgets.shortcutList
    })
  end
  item:setCustomData({
    clientId = SHORTCUT_START_INDEX_EDIT + idx + 1
  })
end

function SceneEditorShortcutView:RefreshItemBtn(grid_idx, fromEditEvent)
  local idx = grid_idx - SHORTCUT_START_INDEX_EDIT
  local item = self.widgets.shortcutList:getChildAt(idx)
  if item and item.luaScript then
    item.luaScript:Refresh(grid_idx, fromEditEvent)
  end
end

function SceneEditorShortcutView:RefreshItemBtnAll(num)
  local startIdx = SHORTCUT_START_INDEX_EDIT
  for index = startIdx, startIdx + num - 1 do
    self:RefreshItemBtn(index)
  end
end

function SceneEditorShortcutView:ScrollList(pageNum, maxPageNum, triggerEvent)
  local pageIndex = self.pageController:getSelectedIndex()
  print("SceneEditorShortcutCtrl scroll from " .. pageIndex .. " to " .. pageIndex + pageNum)
  pageIndex = pageIndex + pageNum
  if maxPageNum <= pageIndex then
    pageIndex = 0
  end
  if pageIndex < 0 then
    pageIndex = maxPageNum - 1
  end
  self.rolling = true
  self.pageController:setSelectedIndex(pageIndex, triggerEvent)
end

function SceneEditorShortcutView:ScrollListToPage(pageNum, maxPageNum, triggerEvent)
  local curPage = self.pageController:getSelectedIndex()
  if pageNum == curPage then
    return false
  end
  self.rolling = true
  self.pageController:setSelectedIndex(pageNum, triggerEvent)
  return true
end

function SceneEditorShortcutView:SetListRollingState(rollingState)
  self.rolling = rollingState
end

function SceneEditorShortcutView:RegisterItemBlink(checkItemId)
  self:UnRegisterItemBlink()
  if not checkItemId then
    return
  end
  self.curBlinkItem = checkItemId
  local curCheckedItem = self.widgets.shortcutList:getChildAt(checkItemId)
  local dtime = 0
  self.rolling = true
  self.itemBlinkHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 1
    self:OnItemBlink(dtime, curCheckedItem)
  end, 0.05, -1, 0.05, false)
end

function SceneEditorShortcutView:UnRegisterItemBlink(clearCheck)
  if self.itemBlinkHandle then
    if self.curBlinkItem and clearCheck then
      local blinkItem = self.widgets.shortcutList:getChildAt(self.curBlinkItem)
      if blinkItem then
        self:SwitchCheckImgVisibility(blinkItem, false)
        self:SetItemIsCheckedControl(blinkItem, false)
      end
    end
    GetInst("MiniUIScheduler"):unreg(self.itemBlinkHandle)
  end
  self.curBlinkItem = nil
  self.itemBlinkHandle = nil
  self.rolling = false
end

function SceneEditorShortcutView:OnItemBlink(dtime, curCheckedItem)
  local max = 2
  if self.afterBlinkHideCheck then
    max = 3
  end
  if dtime > max then
    if self.curCheckedItemId and self.curCheckedItemId ~= self.curBlinkItem then
      local curBlinkBtn = self.widgets.shortcutList:getChildAt(self.curBlinkItem)
      if curBlinkBtn then
        self:SwitchCheckImgVisibility(curBlinkBtn, false)
        self:SetItemIsCheckedControl(curBlinkBtn, false)
      end
    end
    if self.afterBlinkHideCheck then
      self:SwitchCheckImgVisibility(curCheckedItem, false)
      self.afterBlinkHideCheck = false
    end
    self:UnRegisterItemBlink()
    return
  end
  local visibleFlag = curCheckedItem:getChild("img_check"):isVisible()
  self:SwitchCheckImgVisibility(curCheckedItem, not visibleFlag)
end

function SceneEditorShortcutView:SwitchCheckImgVisibility(item, check)
  if item then
    item:getChild("img_check"):setVisible(check)
    item:getChild("img_bkg"):setVisible(not check)
  end
end

function SceneEditorShortcutView:OnResourcePoolOpen()
  self.resoucePoolOpening = true
  self:ShowMask()
  self.btnStateController:setSelectedIndex(1)
end

function SceneEditorShortcutView:OnResourcePoolClose()
  self.resoucePoolOpening = false
  self:HideMask()
  self.btnStateController:setSelectedIndex(0)
  self:UnRegisterItemBlink()
  self:UnRegisterFlyItem()
  self.afterBlinkHideCheck = false
  self:UpdateCheckState(true)
end

function SceneEditorShortcutView:ShowMask()
  if self.widgets.mask then
    self.widgets.mask:setVisible(true)
    self.widgets.mask:setTouchable(true)
  end
end

function SceneEditorShortcutView:HideMask()
  if self.widgets.mask then
    self.widgets.mask:setVisible(false)
    self.widgets.mask:setTouchable(false)
  end
end

function SceneEditorShortcutView:ShowBkg()
  if self.widgets.bkg then
    self.widgets.bkg:setVisible(true)
  end
end

function SceneEditorShortcutView:HideBkg()
  if self.widgets.bkg then
    self.widgets.bkg:setVisible(false)
  end
end

function SceneEditorShortcutView:OnMaskDown()
  UIEndDrag("MousePickItem")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.pc_throw_item)
end

function SceneEditorShortcutView:AdjustPlatform()
  if GetClientInfo():isPC() then
    self.radioGroupPlatformController:setSelectedIndex(1)
    self.contentPlatformController:setSelectedIndex(0)
    self.listPlatformController:setSelectedIndex(1)
  else
    self.radioGroupPlatformController:setSelectedIndex(1)
    self.contentPlatformController:setSelectedIndex(1)
    self.listPlatformController:setSelectedIndex(1)
  end
end

function SceneEditorShortcutView:AddEmptyItem(itemIndex, prevItemIndex)
  if prevItemIndex ~= nil and itemIndex ~= prevItemIndex then
    local prevCheckedItem = self.widgets.shortcutList:getChildAt(prevItemIndex)
    prevCheckedItem:getChild("img_add"):setVisible(false)
  end
  if itemIndex ~= nil then
    local curCheckedItem = self.widgets.shortcutList:getChildAt(itemIndex)
    if curCheckedItem then
      curCheckedItem:getChild("img_add"):setVisible(true)
      self:SwitchCheckImgVisibility(curCheckedItem, true)
      self:SetItemIsCheckedControl(curCheckedItem, true)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
    end
  end
end

function SceneEditorShortcutView:RefreshBackPackBtnRedTag()
  if self.widgets.backPackBtn then
    local redTag = self.widgets.backPackBtn:getChild("redTag")
    if redTag then
      local has = GetInst("ResourceLibDataManager"):HasAllNewCount()
      redTag:setVisible(has)
    end
  end
end

function SceneEditorShortcutView:SetFlyItem(flyItem)
  self.flyItem = flyItem
end

function SceneEditorShortcutView:RegisterFlyItem(param, itemIndex)
  if not (self.flyItem and param) or not param.startPos then
    return
  end
  self:UnRegisterFlyItem()
  local flyEndItem = self.widgets.shortcutList:getChildAt(itemIndex)
  if flyEndItem then
    local itemData = param.itemData
    self:SetFlyItemIcon(itemData, itemIndex)
    local endItemIcon = flyEndItem:getChild("icon_item")
    if endItemIcon then
      local iconSize = {
        w = endItemIcon:getWidth(),
        h = endItemIcon:getHeight()
      }
      self.flyItem:setSize(iconSize.w, iconSize.h)
      self.flyItemEndPos = endItemIcon:localToGlobal({
        iconSize.w / 2,
        iconSize.h / 2
      })
    else
      self.flyItemEndPos = flyEndItem:localToGlobal({0, 0})
    end
    local parent = self.flyItem:getParent()
    local newPos = {x = 0, y = -999}
    if parent then
      newPos = parent:globalToLocal({
        x = param.startPos.x,
        y = param.startPos.y
      })
    end
    self.flyItem:setPosition(newPos.x, newPos.y)
  end
  local dtime = -0.02
  self.flyItemHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.02
    self:OnFlyItemUpdate(dtime, param.startPos)
  end, 0.02, -1, 0, false)
end

function SceneEditorShortcutView:RegisterFlyItemShortcut(startIndex, itemIndex)
  local startItem = self.widgets.shortcutList:getChildAt(startIndex)
  if startItem then
    local param = {
      startPos = startItem:localToGlobal({0, 0})
    }
    self:RegisterFlyItem(param, itemIndex)
  end
end

function SceneEditorShortcutView:UnRegisterFlyItem()
  if self.flyItemHandle then
    if self.flyItem then
      self.flyItem:setVisible(false)
    end
    GetInst("MiniUIScheduler"):unreg(self.flyItemHandle)
  end
  self.flyItemHandle = nil
end

function SceneEditorShortcutView:OnFlyItemUpdate(dtime, start)
  local max = 0.2
  if dtime >= max then
    self:UnRegisterFlyItem()
    return
  end
  if self.flyItemEndPos then
    local rate = math.min(dtime / max, 1)
    local curPosX = start.x + (self.flyItemEndPos.x - start.x) * rate
    local curPosY = start.y + (self.flyItemEndPos.y - start.y) * rate
    local parent = self.flyItem:getParent()
    local newPos = {x = 0, y = -999}
    if parent then
      newPos = parent:globalToLocal({x = curPosX, y = curPosY})
    end
    self.flyItem:setPosition(newPos.x, newPos.y)
    self.flyItem:setVisible(true)
  end
end

function SceneEditorShortcutView:SimpileCubic(time)
  local lt = time - 1
  return lt * lt * lt + 1
end

function SceneEditorShortcutView:SetFlyItemIcon(itemData, index)
  if itemData then
    if itemData.uuid and itemData.InvolvedID and itemData.firstClassify == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(self.flyItem, itemData.InvolvedID)
    else
      local infoDef = ItemDefCsv:get(itemData.resourceID)
      if infoDef == nil then
        return
      end
      if IsDyeableBlockLua(infoDef.ID) then
        local defaultid = GetDefaultBlockId2(infoDef.ID)
        MiniuiSetItemIcon(defaultid, self.flyItem)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = itemData.colorValue or 0
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        self.flyItem:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      else
        MiniuiSetItemIcon(infoDef.ID, self.flyItem)
        self.flyItem:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  else
    local grid_index = index + SHORTCUT_START_INDEX_EDIT
    local userdata_str = ClientBackpack:getGridUserdataStr(grid_index)
    local itemid = ClientBackpack:getGridItem(grid_index)
    if IsDyeableBlockLua(itemid) then
      local defaultid = GetDefaultBlockId2(itemid)
      MiniuiSetItemIcon(defaultid, self.flyItem, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local new_blockid, new_blockdata = GetInst("ResourceLibDataManager"):GetRealBlockColorID(defaultid)
      local color = GetColorFromBlockInfo(itemid, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
      end
      self.flyItem:setColor({
        r = tempr,
        g = tempg,
        b = tempb
      })
    else
      MiniuiSetItemIcon(itemid, self.flyItem, userdata_str)
      self.flyItem:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
  end
end

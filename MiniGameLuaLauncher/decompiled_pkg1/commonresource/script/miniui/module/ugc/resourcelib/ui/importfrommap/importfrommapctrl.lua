local importFromMapCtrl = Class("importFromMapCtrl", ClassList.UIBaseCtrl)

function importFromMapCtrl:Create(param)
  return ClassList.importFromMapCtrl.new(param)
end

function importFromMapCtrl:Init(param)
  self.super:Init(param)
end

function importFromMapCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.widgets.detailRightList:setVirtual()
  self.view.widgets.detailLeftList:setNumItems(1)
  self:RefreshMapNameList()
  self:RefreshMidList()
  self:RegisterKeyEvent()
end

function importFromMapCtrl:Refresh()
  self.super:Refresh()
end

function importFromMapCtrl:Reset()
  self.super:Reset()
end

function importFromMapCtrl:Remove()
  self.super:Reset()
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function importFromMapCtrl:FGUIHandleEvent(eventName)
end

function importFromMapCtrl:RegisterKeyEvent()
  self.keyCodeEventKey = GetInst("UGCCommon"):RegKeyboardEvents(nil, function(keyCode, isDown, param)
    if InputKeyCode.SDLK_KP_ENTER == keyCode and isDown then
      self:DetailSearchBtnClick()
    end
  end)
end

function importFromMapCtrl:DetailCloseClick()
  GetInst("MiniUIManager"):CloseUI("importFromMapAutoGen")
end

function importFromMapCtrl:DetailClearInputBtnClick()
  self.view.widgets.inputBar:setText("")
  self.model:SetSearchText("")
  self.view.widgets.detailClearInputBtn:setVisible(false)
  self:RefreshMidList()
end

function importFromMapCtrl:DetailSearchBtnClick()
  local text = self.view.widgets.inputBar:getText()
  self.model:SetSearchText(text)
  self:RefreshMidList()
end

function importFromMapCtrl:RefreshMidList()
  self.model:RefreshData()
  self.view.widgets.detailRightList:setNumItems(#self.model.data.listData)
end

function importFromMapCtrl:DetailRightListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local idx = item:getCustomData().idx
  local data = self.model.data.listData[idx]
  if item.luaScript then
    data.beMultiSelect = not data.beMultiSelect
    item.luaScript:RefreshSelectStatus()
  end
end

function importFromMapCtrl:DetailRightListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local data = self.model.data.listData[idx + 1]
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.view.widgets.detailRightList,
          closeEventInit = true
        })
        itemLuaScript = item.luaScript
      end
      item:setCustomData({
        itemId = data.resourceID,
        idx = idx + 1
      })
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = 2,
        importFromMap = true,
        justSignleSelect = true
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function importFromMapCtrl:DetailLeftListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setTitle(self.model.data.resTypeName or "")
end

function importFromMapCtrl:RefreshMapNameList()
  local num = #self.model.data.mapNameList
  local height = num * 50
  if 325 < height then
    height = 325
  end
  self.mapNameCell = {}
  self.view.widgets.detailMapllistList:setHeight(height)
  self.view.widgets.detailMapllistList:setNumItems(#self.model.data.mapNameList)
  self:RefreshMapNameSelect()
end

function importFromMapCtrl:DetailMapllistListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local mapInfo = self.model.data.mapNameList[idx + 1]
  item:setTitle(mapInfo.name)
  item:setCustomData(mapInfo.owid)
  self.mapNameCell[item] = 1
end

function importFromMapCtrl:RefreshMapNameSelect()
  for cell, _ in pairs(self.mapNameCell) do
    local flg = cell:getCustomData() == self.model.data.showMapId
    cell:getChild("select"):setVisible(flg)
  end
  self.view.widgets.mapNameText:setText(self.model.data.showMapName)
end

function importFromMapCtrl:DetailMapllistListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local owid = item:getCustomData()
  self.model:SetCurMapOwid(owid)
  self:RefreshMapNameSelect()
  self:ClickMask()
  self.model:ClearAllSelect()
  self:RefreshMidList()
end

function importFromMapCtrl:DetailChooseMapBtnClick()
  self.view.widgets.mask:setVisible(true)
  self.view.widgets.detailMapllist:setVisible(true)
end

function importFromMapCtrl:ClickMask()
  self.view.widgets.detailMapllist:setVisible(false)
  self.view.widgets.mask:setVisible(false)
end

function importFromMapCtrl:RefreshInputUI()
  local oldVal = self.model.data.searchText
  local text = self.view.widgets.inputBar:getText()
  self.view.widgets.detailClearInputBtn:setVisible(text ~= "")
  if text == "" and oldVal ~= "" then
    self:DetailClearInputBtnClick()
  end
end

function importFromMapCtrl:DetailBtnQuaryClick()
  local resInfos = self.model:GetSelectResouceList()
  UGCGetInst("UGCMapResourceMgr"):ImportFromMap(resInfos, self.model.data.folderIndex)
  GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(UIEditorMsg.UIEDITOR_MSG.refresh_pic_selector)
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.AFTER_SELECTOR_UPLOAD_CUSTOMPIC)
  self:DetailCloseClick()
end

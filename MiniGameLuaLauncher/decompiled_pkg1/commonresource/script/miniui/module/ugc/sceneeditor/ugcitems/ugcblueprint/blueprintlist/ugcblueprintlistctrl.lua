local UgcBluePrintListCtrl = Class("UgcBluePrintListCtrl", ClassList.UIBaseCtrl)
local EnumStyleType = {
  ["\228\184\173\229\188\143"] = 1,
  ["\230\172\167\229\188\143"] = 2,
  ["\229\155\173\232\137\186"] = 3,
  ["\229\141\161\233\128\154"] = 4,
  ["\231\167\145\230\138\128"] = 5
}
local stridStyleName = {
  ["\228\184\173\229\188\143"] = 15050,
  ["\230\172\167\229\188\143"] = 15051,
  ["\229\155\173\232\137\186"] = 15052,
  ["\229\141\161\233\128\154"] = 15053,
  ["\231\167\145\230\138\128"] = 15054
}

function UgcBluePrintListCtrl:Create(param)
  return ClassList.UgcBluePrintListCtrl.new(param)
end

function UgcBluePrintListCtrl:Init(param)
  self.param = param
  self.officialMapTable = {}
end

function UgcBluePrintListCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitStyleList()
  UGCBluePrintMgrIns:SetFirstSelectBluePrint()
  self.bluePrintIdxs = {}
  self.curPage = UGCBluePrintMgrIns:GetSelectType()
  self:SwitchAddBtnVisible()
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function UgcBluePrintListCtrl:InitStyleList()
end

function UgcBluePrintListCtrl:StyleListItemClick(obj, context)
  local styleNameList = {
    "\228\184\173\229\188\143",
    "\230\172\167\229\188\143",
    "\229\155\173\232\137\186",
    "\229\141\161\233\128\154",
    "\231\167\145\230\138\128"
  }
  local styleListIndex = self.view.widgets.styleList:getSelectedIndex() + 1
  local titleName = styleNameList[styleListIndex]
  if titleName then
    titleName = GetS(stridStyleName[titleName])
    for i = 1, #self.officialMapTable do
      if self.officialMapTable[i].nodeType and self.officialMapTable[i].nodeType == "listTitle" and self.officialMapTable[i].name == titleName then
        self.bTouchList = false
        self.view:OffcialScrollToView(i - 1)
        self.view.widgets.pageName:setText(GetS(15031) .. ">" .. titleName)
        return
      end
    end
  end
  self.view:OffcialScrollToView(0)
  self.view.widgets.pageName:setText(GetS(15031) .. ">" .. GetS(15050))
end

function UgcBluePrintListCtrl:Refresh()
  self.view:SetSelectPage(self.curPage)
  self.view:ClearSearchText()
  if self:isFromEditScript() then
    self.view:SetResLiBtnVisible(false)
    self.view:SetFrameLevel()
  end
  self:LoadDefualtData(self.curPage)
  self:RefreshList()
end

function UgcBluePrintListCtrl:LoadDefualtData(type)
  local num = UGCBluePrintMgrIns:GetBluePrintNums(type)
  self.bluePrintIdxs = {}
  for index = 0, num - 1 do
    table.insert(self.bluePrintIdxs, index)
  end
end

function UgcBluePrintListCtrl:RefreshList()
  if UGCBluePrintMgrIns then
    if self.curPage == OfficialBluePrint then
      local officelistData = GetInst("UgcBluePrintService"):GetOfficeList()
      self:SortOfficalList(officelistData)
      self.view:SetOffcialNumItems(#self.officialMapTable)
      local mapIndex = self:BluePrintIndex2MapIndex(OfficialBluePrint, UGCBluePrintMgrIns:GetSelectIndex())
      self:RefreshStyleListSelect(mapIndex)
    else
      if self:isFromEditScript() then
        self.view:SetNumItems(#self.bluePrintIdxs)
      else
        self.view:SetNumItems(#self.bluePrintIdxs + 1)
      end
      self.view:ScrollToView(UGCBluePrintMgrIns:GetSelectIndex())
    end
  end
end

function UgcBluePrintListCtrl:RefreshStyleListSelect(formatIndex, isScroll)
  if formatIndex and self.officialMapTable[formatIndex] then
    local data = self.officialMapTable[formatIndex]
    if data.nodeType == "listTitle" then
      if EnumStyleType[data.name] then
        self.view.widgets.styleList:setSelectedIndex(EnumStyleType[data.name] - 1)
        self.view.widgets.pageName:setText(GetS(15031) .. ">" .. GetS(stridStyleName[data.name]))
      end
    else
      if data.nodeType == "listItem" and EnumStyleType[data.styleName] then
        self.view.widgets.styleList:setSelectedIndex(EnumStyleType[data.styleName] - 1)
        self.view.widgets.pageName:setText(GetS(15031) .. ">" .. GetS(stridStyleName[data.styleName]))
      else
      end
    end
    if not isScroll then
      self.view:OffcialScrollToView(formatIndex - 1)
    end
    return
  end
  if not isScroll then
    self.view:OffcialScrollToView(1)
  end
end

function UgcBluePrintListCtrl:BluePrintIndex2MapIndex(page, index, styleType)
  if page == OfficialBluePrint then
    for i = 1, #self.officialMapTable do
      if self.officialMapTable[i] and self.officialMapTable[i].oriIndex == index then
        return i
      end
    end
  end
  return index
end

function UgcBluePrintListCtrl:MapIndex2BluePrintIndex(page, index)
  if page == OfficialBluePrint and self.officialMapTable[index] and self.officialMapTable[index].oriIndex then
    return self.officialMapTable[index].oriIndex
  end
  return index
end

function UgcBluePrintListCtrl:SortOfficalList(officelistData)
  self.officialMapTable = {}
  local column = 5
  local index = 0
  local itemCount = 0
  
  local function insetStyleItem(typeName)
    if typeName and typeName ~= "\228\184\173\229\188\143" then
      index = index + 1
      itemCount = itemCount + 1
      self.officialMapTable[index] = {
        nodeType = "listTitle",
        name = GetS(stridStyleName[typeName])
      }
      local emptyCount = 5 - itemCount % 5
      if 0 < emptyCount and emptyCount < 5 then
        for i = 1, emptyCount do
          itemCount = itemCount + 1
          index = index + 1
          self.officialMapTable[index] = {
            nodeType = "listNodeEmpty"
          }
        end
      end
    end
    for i = 1, #officelistData do
      local data = officelistData[i]
      if typeName then
        if data.type == typeName then
          index = index + 1
          itemCount = itemCount + 1
          self.officialMapTable[index] = {
            oriData = data,
            nodeType = "listItem",
            styleName = typeName,
            oriIndex = i - 1
          }
        end
      elseif not EnumStyleType[data.type] then
        index = index + 1
        itemCount = itemCount + 1
        self.officialMapTable[index] = {
          oriData = data,
          nodeType = "listItem",
          styleName = "\231\167\145\230\138\128",
          oriIndex = i - 1
        }
      end
    end
    local emptyCount = 5 - itemCount % 5
    if 0 < emptyCount and emptyCount < 5 and typeName ~= "\231\167\145\230\138\128" then
      for i = 1, emptyCount do
        itemCount = itemCount + 1
        index = index + 1
        self.officialMapTable[index] = {nodeType = "listEmpty"}
      end
    end
  end
  
  insetStyleItem("\228\184\173\229\188\143")
  insetStyleItem("\230\172\167\229\188\143")
  insetStyleItem("\229\155\173\232\137\186")
  insetStyleItem("\229\141\161\233\128\154")
  insetStyleItem("\231\167\145\230\138\128")
  insetStyleItem()
end

function UgcBluePrintListCtrl:Reset()
  self:UnRegisterUIEvents()
end

function UgcBluePrintListCtrl:CustomTypeClick()
  if self.curPage == CustomBluePrint then
    return
  end
  if self.itemRroviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRroviderHandle)
    self.itemRroviderHandle = nil
  end
  if self.itemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRendererHandle)
    self.itemRendererHandle = nil
  end
  self.itemRroviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.itemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.curPage = CustomBluePrint
  self.view:SetSelectPage(CustomBluePrint)
  self:LoadDefualtData(CustomBluePrint)
  self:RefreshList()
  self:SwitchAddBtnVisible()
end

function UgcBluePrintListCtrl:OfficialTypeClick()
  if self.curPage == OfficialBluePrint then
    return
  end
  if self.officialItemRroviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.officialItemRroviderHandle)
    self.officialItemRroviderHandle = nil
  end
  if self.officialItemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.officialItemRendererHandle)
    self.officialItemRendererHandle = nil
  end
  self.officialItemRroviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_official, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.officialItemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_official, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.curPage = OfficialBluePrint
  self:LoadDefualtData(OfficialBluePrint)
  self.view:SetSelectPage(OfficialBluePrint)
  self:RefreshList()
  self:SwitchAddBtnVisible()
end

function UgcBluePrintListCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self:CallBackEditScript()
end

function UgcBluePrintListCtrl:ListItemRenderer(comp, idx, item)
  item:setVisible(true)
  if item.newClickKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.newClickKey)
    item.newClickKey = nil
  end
  if self.curPage == CustomBluePrint then
    if idx == 0 and not self:isFromEditScript() then
      item.newClickKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(item, context)
        self:MakeBluePrint()
      end)
    else
      if idx > #self.bluePrintIdxs then
        return
      end
      if self:isFromEditScript() then
        idx = idx + 1
      end
      local bluePrintIdx = self.bluePrintIdxs[idx]
      local bluePrint = UGCBluePrintMgrIns:GetBluePrint(CustomBluePrint, bluePrintIdx)
      if bluePrint then
        if bluePrintIdx == UGCBluePrintMgrIns:GetSelectIndex() and UGCBluePrintMgrIns:GetSelectType() == CustomBluePrint then
          self.view:SetSelectItem(item, true)
        else
          self.view:SetSelectItem(item, false)
        end
        self.view:ItemRenderer(item, {type = CustomBluePrint, bluePrint = bluePrint})
      end
      item.newClickKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(item, context)
        self:OnClickItem(bluePrint, CustomBluePrint, bluePrintIdx)
      end)
    end
  end
  if self.curPage == OfficialBluePrint then
    if not self.officialMapTable[idx + 1] then
      return
    end
    item:setCustomData(idx + 1)
    local officialMapData = self.officialMapTable[idx + 1]
    if officialMapData then
      if officialMapData.nodeType == "listTitle" then
        item:setTitle(officialMapData.name)
      elseif officialMapData.nodeType == "listEmpty" or officialMapData.nodeType == "listNodeEmpty" then
        item:setVisible(false)
      else
        local bluePrintIdx = self:MapIndex2BluePrintIndex(OfficialBluePrint, idx + 1)
        local bluePrint = UGCBluePrintMgrIns:GetBluePrint(OfficialBluePrint, bluePrintIdx)
        if bluePrint and bluePrintIdx == UGCBluePrintMgrIns:GetSelectIndex() and UGCBluePrintMgrIns:GetSelectType() == OfficialBluePrint then
          self.view:SetSelectItem(item, true)
        else
          self.view:SetSelectItem(item, false)
        end
        local bluePrint = UGCBluePrintMgrIns:GetBluePrint(OfficialBluePrint, bluePrintIdx)
        if bluePrint then
          self.view:ItemRenderer(item, {type = OfficialBluePrint, bluePrint = bluePrint})
        end
        item.newClickKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(item, context)
          self:OnClickItem(bluePrint, OfficialBluePrint, bluePrintIdx)
        end)
      end
    end
  end
end

function UgcBluePrintListCtrl:OnClickItem(blueprint, type, idx)
  if self:CallBackEditScript(type, blueprint:GetKey()) then
    threadpool:work(function()
      threadpool:wait(0.001)
      GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
      if ClientCurGame then
        ClientCurGame:setOperateUI(false)
      end
    end)
    return
  end
  if blueprint and blueprint:LoadFinish() then
    if self:UseBluePrint(type, idx) then
      threadpool:work(function()
        threadpool:wait(0.001)
        GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
        if ClientCurGame then
          ClientCurGame:setOperateUI(false)
        end
      end)
    end
  else
    ShowGameTips(GetS(15039))
  end
end

function UgcBluePrintListCtrl:ListItemProvider(comp, index)
  if self.curPage == CustomBluePrint then
    if index == 0 and not self:isFromEditScript() then
      return "ui://ugc_sceneeditor/addBluePrint"
    else
      return "ui://ugc_sceneeditor/bluePrintBrief"
    end
  end
  if self.curPage == OfficialBluePrint and self.officialMapTable and self.officialMapTable[index + 1] then
    local nodeType = self.officialMapTable[index + 1].nodeType
    if nodeType == "listTitle" or nodeType == "listNodeEmpty" then
      return "ui://ugc_sceneeditor/ListTitle"
    elseif nodeType == "listItem" or nodeType == "listEmpty" then
      return "ui://ugc_sceneeditor/bluePrintBrief2"
    end
  end
  return "ui://ugc_sceneeditor/bluePrintBrief"
end

function UgcBluePrintListCtrl:MakeBluePrint()
  UgcBluePrintMake()
  threadpool:work(function()
    threadpool:wait(0.001)
    GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
    if ClientCurGame then
      ClientCurGame:setOperateUI(false)
    end
  end)
end

function UgcBluePrintListCtrl:UseBluePrint(type, index)
  local blueprint = UGCBluePrintMgrIns:GetBluePrint(type, index)
  if blueprint and blueprint:LoadFinish() then
    local key = blueprint:GetKey()
    if not UgcBluePrintSelect(key, type) then
      return false
    else
      UGCBluePrintMgrIns:SetSelectBluePrint(type, index)
      if CurMainPlayer and not CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(true)
      end
      return true
    end
  end
  return false
end

function UgcBluePrintListCtrl:AddBtnClick()
  GetInst("UgcBluePrintDataManager"):pickUpVox()
end

function UgcBluePrintListCtrl:SwitchAddBtnVisible()
  local switchCfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey(UGCGetInst("UGCRemoteConfig").bluePrintOfficeSwitch)
  local switch = check_apiid_ver_conditions(switchCfg)
  if self.curPage == OfficialBluePrint and switch then
    self.view:SetAddBtnVisible(true)
  else
    self.view:SetAddBtnVisible(false)
  end
end

function UgcBluePrintListCtrl:InputSearchFinish(obj, context)
  local text = self.view.widgets.searchText:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchText:setText(text)
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.view.widgets.searchText:setText(clampedText)
  end
  if string.len(clampedText) == 0 then
    local type = self.curPage
    self:LoadDefualtData(type)
    self:RefreshList()
    return
  end
  local searchList = {
    ItemNameList = {}
  }
  local typ = self.curPage
  local itemNameList = {}
  local num = UGCBluePrintMgrIns:GetBluePrintNums(typ)
  for index = 0, num do
    local bluePrint = UGCBluePrintMgrIns:GetBluePrint(typ, index)
    if bluePrint then
      local name = bluePrint:GetName()
      table.insert(searchList.ItemNameList, name)
    end
  end
  local idxs = SearchAlgorithm.Search(clampedText, searchList, false)
  self.bluePrintIdxs = {}
  for i = #idxs, 1, -1 do
    table.insert(self.bluePrintIdxs, idxs[i] - 1)
  end
  self:RefreshList()
end

function UgcBluePrintListCtrl:InputTextChange(obj, context)
  local text = self.view.widgets.searchText:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchText:setText(text)
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.view.widgets.searchText:setText(clampedText)
  end
end

function UgcBluePrintListCtrl:ClampString(str)
  local resStr = str
  local lenInByte = #str
  local count = 0
  local i = 1
  local fontCount = 0
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if byteCount == 3 then
      count = count + 3
    else
      count = count + 1
    end
    fontCount = fontCount + 1
    if 21 <= count or 7 <= fontCount then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end

function UgcBluePrintListCtrl:SwitchAddBtnVisible()
  local switch = UGCGetInst("UGCRemoteConfig"):GetBluePrintManageSwitch()
  if self.curPage == OfficialBluePrint and switch then
    self.view:SetAddBtnVisible(true)
  else
    self.view:SetAddBtnVisible(false)
  end
end

function UgcBluePrintListCtrl:ResLibClick()
  GetInst("MiniUIManager"):CloseUI("UgcBluePrintListAutoGen")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  GetInst("UgcBluePrintUIHelper"):SetOpenBluePrintCB(function()
    GetInst("UgcBluePrintUIHelper"):SetOpenBluePrintCB(nil)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_sceneeditor"
    })
    GetInst("MiniUIManager"):OpenUI("UgcBluePrintList", "miniui/miniworld/ugc_sceneeditor", "UgcBluePrintListAutoGen")
  end)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
    lib = 1,
    pageIndex = 1,
    firstClassifyID = 15,
    hideResourceBag = true
  })
end

function UgcBluePrintListCtrl:isFromEditScript()
  if self.param and self.param.fromEditScript then
    return true
  end
  return false
end

function UgcBluePrintListCtrl:CallBackEditScript(type, key)
  if self.param and self.param.callback then
    self.param.callback(type, key)
    return true
  end
  return false
end

function UgcBluePrintListCtrl:OnListScroll(obj, context)
  if not context then
    return
  end
  local input = context:getInput()
  local isTouchValid = false
  if input and input:getMouseWheelDelta() <= 0 and input:getTouch() then
    local touch = input:getTouch()
    local delta = touch:getDelta()
    if 0 < math.abs(delta.x) and 0 < math.abs(delta.y) then
      isTouchValid = true
    end
  end
  if not isTouchValid and self.bScrolling then
    self.bScrolling = false
  elseif not self.bScrolling and isTouchValid then
    self.bScrolling = true
  end
  if getglobal("MItemTipsFrame"):IsShown() then
    if 0 < getglobal("MItemTipsFrame"):GetClientID() then
      return
    end
    CurSelectGridIndex = -1
    HideMTipsInfo()
  end
  local panePosY = 0
  if self.view.widgets.scrollPane then
    panePosY = self.view.widgets.scrollPane:getPosY()
  end
  local paneHeight = self.view.widgets.scrollPane:getContentSize().height
  local listHeight = self.view.widgets.list_official:getHeight()
  local bRefresh = false
  if panePosY < 10 or math.abs(panePosY + listHeight - paneHeight) < 10 then
    bRefresh = true
  elseif self.startPosY == nil then
    self.startPosY = panePosY
  else
    local cha = math.abs(panePosY - self.startPosY)
    if 50 < cha then
      self.startPosY = nil
      bRefresh = true
    end
  end
  if bRefresh and self.bTouchList then
    self:SyncScrollToStyleList()
  end
end

function UgcBluePrintListCtrl:OnListScrollEnd(obj, context)
  self:SyncScrollToStyleList()
end

function UgcBluePrintListCtrl:SyncScrollToStyleList()
  if self.model and self.view.widgets.list_official then
    local children = self.view.widgets.list_official:getChildren()
    local panePosY = {x = 0, y = 0}
    local scrollPane = self.view.widgets.list_official:getScrollPane()
    if scrollPane then
      panePosY = scrollPane:getPosY()
    end
    local listHeight = self.view.widgets.list_official:getHeight()
    local paneHeight = self.view.widgets.scrollPane:getContentSize().height
    local min
    local formatIndex = -1
    for index = 1, #children do
      local child = children[index]
      if child then
        local mapIdx = child:getCustomData()
        local data = self.officialMapTable[mapIdx]
        if data and (data.nodeType == "listTitle" or data.nodeType == "listItem") then
          local pos = child:getPosition()
          local height = child:getHeight()
          local cha = math.abs(pos.y + height / 2 - panePosY)
          if not min then
            min = cha
            formatIndex = mapIdx
          end
          if cha < min then
            min = cha
            formatIndex = mapIdx
          end
          if panePosY < 30 and self.officialMapTable and self.officialMapTable[1] then
            formatIndex = mapIdx
            break
          end
          if math.abs(panePosY + listHeight - paneHeight) < 10 and self.officialMapTable and 0 < #self.officialMapTable then
            formatIndex = mapIdx
            break
          end
        end
      end
    end
    if 0 < formatIndex then
      self:RefreshStyleListSelect(formatIndex, true)
    end
  end
end

function UgcBluePrintListCtrl:OnListTouchBegin(obj, context)
  self.bTouchList = true
end

function UgcBluePrintListCtrl:OnListTouchEnd()
end

function UgcBluePrintListCtrl:OnListMouseWheel()
  self.bTouchList = true
end

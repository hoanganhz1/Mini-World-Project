local NewTriggerStoreFrameNode = ClassEx("NewTriggerStoreFrameNode")

function NewTriggerStoreFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function NewTriggerStoreFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function NewTriggerStoreFrameNode:InitData()
  self.incomingParam = {}
  self.selectedItem = nil
end

function NewTriggerStoreFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.head = self.root:getChild("head")
    if self.widgets.head then
      self.widgets.closeBtn = self.widgets.head:getChild("m2_close")
    end
    self.widgets.tabList = self.root:getChild("tabList")
    self.widgets.store_title = self.root:getChild("store_title")
    if self.widgets.store_title then
      self.widgets.store_title:setText(GetS(300218))
    end
    self.widgets.network_error = self.root:getChild("network_error")
    if self.widgets.network_error then
      self.widgets.network_error_text = self.widgets.network_error:getChild("text")
      if self.widgets.network_error_text then
        self.widgets.network_error_text:setText(GetS(21678))
      end
    end
    self.widgets.itemList = self.root:getChild("itemList")
    self.widgets.sure_btn = self.root:getChild("sure_btn")
    if self.widgets.sure_btn then
      self.widgets.sure_btn_text = self.widgets.sure_btn:getChild("title")
      if self.widgets.sure_btn_text then
        self.widgets.sure_btn_text:setText(GetS(969))
      end
    end
    self.controller = self.root:getController("type")
  end
  self.incomingParam = self.model:GetIncomingParam()
  self:RegisterEvents()
  if GetClientInfo():getNetworkState() == 0 then
    self:IsShowNoNetworkLayer(true)
  else
    self:IsShowNoNetworkLayer(false)
    self.root:setVisible(false)
    if self:LoadDeveloperPropList() then
      self:BuildTabList()
      local DeveloperPropList = self.model:GetDeveloperPropList()
      if 0 < #DeveloperPropList then
        self.model:SetUserClickPropNumber(1)
      else
        self.model:SetUserClickPropNumber(0)
      end
      self:BuildStoreSkuList()
      self.root:setVisible(true)
    else
      self:CloseUI()
      ShowGameTips(GetS(25104))
      if self.incomingParam and self.incomingParam.callBack and self.incomingParam.fromScriptEditor then
        self.incomingParam.callBack(nil)
      end
    end
  end
end

function NewTriggerStoreFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.selectedItem = nil
end

function NewTriggerStoreFrameNode:RegisterEvents()
  if self.widgets.tabList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TabListCellRenderer then
        self:TabListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_tabCell_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tabList, UIEventType_ClickItem, function(obj, context)
      if self.TabListClickItem then
        self:TabListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.itemList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ItemListCellRenderer then
        self:ItemListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_itemCell_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_ClickItem, function(obj, context)
      if self.ItemListClickItem then
        self:ItemListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
  end
  if self.widgets.sure_btn then
    self.click_sure_btn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.sure_btn, UIEventType_Click, function(obj, context)
      self:EnsureBtnOnClick()
    end)
  end
end

function NewTriggerStoreFrameNode:UnRegisterEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_closeBtn_key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.sure_btn, self.click_sure_btn_key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tabList, self.click_tabCell_key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.itemList, self.click_itemCell_key)
end

function NewTriggerStoreFrameNode:IsShowNoNetworkLayer(isShow)
  if isShow then
    if self.widgets.tabList then
      self.widgets.tabList:setVisible(false)
    end
    if self.widgets.itemList then
      self.widgets.itemList:setVisible(false)
    end
    if self.widgets.sure_btn then
      self.widgets.sure_btn:setGrayed(true)
      self.widgets.sure_btn:setTouchable(false)
    end
  else
    if self.widgets.tabList then
      self.widgets.tabList:setVisible(true)
    end
    if self.widgets.itemList then
      self.widgets.itemList:setVisible(true)
    end
    if self.widgets.sure_btn then
      self.widgets.sure_btn:setGrayed(false)
      self.widgets.sure_btn:setTouchable(true)
    end
  end
  if self.widgets.network_error then
    self.widgets.network_error:setVisible(isShow)
  end
end

function NewTriggerStoreFrameNode:CloseUI()
  GetInst("MiniUIManager"):CloseUI("NewTriggerStoreAutoGen")
end

function NewTriggerStoreFrameNode:EnsureBtnOnClick()
  if self.incomingParam and self.incomingParam.isSelectTag and self.incomingParam.callBack then
    local list, max = self:GetSelectingList()
    self.incomingParam.callBack(list, max)
    self:CloseBtnClicked()
    return
  end
  local DeveloperPropList = self.model:GetDeveloperPropList()
  local UserClickPropNumber = self.model:GetUserClickPropNumber()
  if 0 < UserClickPropNumber and UserClickPropNumber <= #DeveloperPropList then
    local propDef = DeveloperPropList[UserClickPropNumber]
    if propDef then
      if self.incomingParam.callBack then
        self.incomingParam.callBack(propDef)
        self:CloseBtnClicked()
      else
        ShowGameTips(GetS(759))
      end
    else
      ShowGameTips(GetS(23038))
    end
  else
    ShowGameTips(GetS(21613))
  end
end

function NewTriggerStoreFrameNode:GetSelectingList()
  local list = {}
  local children = self.widgets.tabList:getChildren()
  for i = 1, #children do
    local cell = children[i]
    local selectBtn = cell:getChild("selectBtn")
    if selectBtn and selectBtn:isSelected() then
      local data = cell:getCustomData()
      if data and data.GroupID and data.Pos then
        table.insert(list, tostring(data.GroupID) .. "|" .. tostring(data.Pos))
      end
    end
  end
  return list, #children
end

function NewTriggerStoreFrameNode:CloseBtnClicked()
  self:CloseUI()
  local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if ScriptCtrl and ScriptCtrl.IsVisible and ScriptCtrl:IsVisible() and ScriptCtrl.OnIDSelectReturn then
    ScriptCtrl:OnIDSelectReturn()
  end
end

function NewTriggerStoreFrameNode:RefreshStoreSkuList()
  local mapId, authorUin = GetMapIdAndUin()
  local code = ErrorCode.OK
  local list = DeveloperStoreGetItemlist(authorUin, mapId)
  if list then
    for i = #list, 1, -1 do
      if list[i].Updown == 0 then
        table.remove(list, i)
      end
    end
    self.model:SetStoreSkuList(list)
  end
  return code, list
end

function NewTriggerStoreFrameNode:LoadDeveloperPropList(donotrefresh)
  local code = 1
  local list = {}
  local DeveloperPropList = {}
  if not donotrefresh then
    code, list = self:RefreshStoreSkuList()
  end
  local StoreSkuList = self.model:GetStoreSkuList()
  if code == ErrorCode.OK and 0 < #StoreSkuList or donotrefresh then
    for i = 1, #StoreSkuList do
      StoreSkuList[i].RealPos = i
    end
    DeveloperPropList = deep_copy_table(StoreSkuList)
    local SelectPropType = self.model:GetSelectPropType()
    local StoreGroupTypList = self.model:GetStoreGroupTypList()
    local GroupID = StoreGroupTypList[SelectPropType] or 1
    for i = #DeveloperPropList, 1, -1 do
      local bRemoved = false
      local v = DeveloperPropList[i]
      if v.ItemID == nil then
        table.remove(DeveloperPropList, i)
      else
        if v.ItemID == ITEM_PASSPORT and v.PassPortInfo and 0 < #v.PassPortInfo then
          for i = 1, #v.PassPortInfo do
            self.model.define.PassPortInfo[i] = v.PassPortInfo[i]
          end
        end
        if 1 < GroupID and v.ItemGroup ~= GroupID then
          table.remove(DeveloperPropList, i)
          bRemoved = true
        end
        if not bRemoved and CurWorld and CurWorld:isGameMakerRunMode() and v.Tag == self.model.g_DeveloperConfig.Developer.TagType.Timelimit then
          v.PropCurTime = v.LimitEnd - utils.ts2day(getServerNow())
          if 0 >= v.PropCurTime then
            table.remove(DeveloperPropList, i)
          end
        end
      end
    end
  else
    return false
  end
  self.model:SetDeveloperPropList(DeveloperPropList)
  return true
end

function NewTriggerStoreFrameNode:BuildTabList(bneedfresh)
  self:LoadStoreGroupInfo(bneedfresh)
  local groupTypeData = self.model:GetStoreGroupTypList()
  if self.widgets.tabList and groupTypeData and type(groupTypeData) == "table" and 0 < #groupTypeData then
    self.widgets.tabList:setVisible(true)
    self.widgets.tabList:setNumItems(#groupTypeData)
    self.widgets.tabList:setSelectedIndex(self.model:GetSelectPropType() - 1)
  else
    self.widgets.tabList:setVisible(false)
  end
end

function NewTriggerStoreFrameNode:TabListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local groupTypeData = self.model:GetStoreGroupTypList()
  local GroupID = groupTypeData[index]
  if not GroupID then
    return
  end
  local StoreGroupTypeMap = self.model:GetStoreGroupTypeMap()
  local data = StoreGroupTypeMap[GroupID]
  if not data then
    return
  end
  local cell = tolua.cast(obj, "miniui.GComponent")
  if self.incomingParam and self.incomingParam.isSelectTag then
    if self.controller then
      self.controller:setSelectedIndex(1)
    end
    self:RefreshTabListCellSelecting(cell, data)
  else
    if self.controller then
      self.controller:setSelectedIndex(0)
    end
    local name = data.GroupName
    if cell and name then
      local controller = cell:getController("type")
      if controller then
        controller:setSelectedIndex(0)
      end
      local cellText = cell:getChild("name")
      if cellText then
        cellText:setText(name)
      end
    end
  end
end

function NewTriggerStoreFrameNode:RefreshTabListCellSelecting(cell, data)
  if cell and data then
    local controller = cell:getController("type")
    if controller then
      controller:setSelectedIndex(1)
    end
    local name = data.GroupName
    local selectBtn = cell:getChild("selectBtn")
    if selectBtn and name then
      selectBtn:setTitle(name)
      selectBtn.click_key = GetInst("MiniUIEventDispatcher"):addEventListener(selectBtn, UIEventType_Click, function(obj, context)
        context:stopPropagation()
        if selectBtn:isSelected() then
          self.selectItemList[data.GroupID] = {}
          self.selectItemList[data.GroupID].GroupID = data.GroupID
          self.selectItemList[data.GroupID].Pos = data.Pos
        else
          self.selectItemList[data.GroupID] = nil
          local selectNum = table.num_pairs(self.selectItemList)
          if 0 == selectNum then
            ShowGameTips(GetS(300397))
            selectBtn:setSelected(true)
            self.selectItemList[data.GroupID] = {}
            self.selectItemList[data.GroupID].GroupID = data.GroupID
            self.selectItemList[data.GroupID].Pos = data.Pos
          end
        end
      end)
    end
    if self.selectItemList then
      local bShow = self.selectItemList[data.GroupID] ~= nil
      selectBtn:setSelected(bShow)
    else
      selectBtn:setSelected(true)
    end
    cell:setCustomData(data)
  end
end

function NewTriggerStoreFrameNode:TabListClickItem(obj, context)
  if not self.widgets.tabList then
    return
  end
  local index = self.widgets.tabList:getSelectedIndex()
  self.model:SetSelectPropType(index + 1)
  self:LoadDeveloperPropList()
  local DeveloperPropList = self.model:GetDeveloperPropList()
  if 0 < #DeveloperPropList then
    self.model:SetUserClickPropNumber(1)
  else
    self.model:SetUserClickPropNumber(0)
  end
  self:BuildStoreSkuList()
end

function NewTriggerStoreFrameNode:BuildStoreSkuList()
  local developerPropData = self.model:GetDeveloperPropList()
  if self.widgets.itemList and developerPropData and type(developerPropData) == "table" and 0 < #developerPropData then
    self.widgets.itemList:setVisible(true)
    self.widgets.itemList:setNumItems(#developerPropData)
    if self.incomingParam and self.incomingParam.isSelectTag then
      self.widgets.itemList:setSelectedIndex(-1)
    end
  else
    self.widgets.itemList:setVisible(false)
  end
end

function NewTriggerStoreFrameNode:ItemListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local developerPropData = self.model:GetDeveloperPropList()
  local cellData = developerPropData[index]
  if not cellData then
    return
  end
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    cell:setCustomData(index)
    local selected_bg = cell:getChild("select_bg")
    if selected_bg then
      if index == self.model:GetUserClickPropNumber() then
        selected_bg:setVisible(true)
        self.selectedItem = cell
        if self.incomingParam and self.incomingParam.isSelectTag then
          selected_bg:setVisible(false)
        end
      else
        selected_bg:setVisible(false)
      end
    end
    self:UpdateItemByData(cell, cellData)
  end
end

function NewTriggerStoreFrameNode:UpdateItemByData(cell, data)
  if not cell or not data then
    return
  end
  local itemDef = ModEditorMgr:getItemDefById(data.ItemID) or ModEditorMgr:getBlockItemDefById(data.ItemID) or ItemDefCsv:get(data.ItemID)
  local label = cell:getChild("label")
  if label then
    local labelCtrl = label:getController("c1")
    if labelCtrl then
      labelCtrl:setSelectedIndex(data.Tag - 1)
    end
  end
  local Icon = cell:getChild("Icon")
  if Icon and not tolua.isnull(Icon) then
    MiniuiSetItemIcon(data.ItemID, Icon)
  end
  local num = cell:getChild("num")
  local description = cell:getChild("Description")
  if description then
    local desc = ParseItemDescString(data.Desc)
    local contentStr = GenerateUBBStr(desc)
    if itemDef == nil then
      contentStr = GetS(23002)
    end
    local richTextStr = string.gsub(contentStr, "%b[]", "")
    local richTextStrLength = string.len(richTextStr)
    local maxStringNum = 69
    if richTextStrLength > maxStringNum then
      richTextStr = GetInst("UGCCommon"):ClampString(richTextStr, maxStringNum, 3)
    end
    richTextStr = self:ClampRichTextString(contentStr, richTextStr, maxStringNum)
    description:setText(richTextStr)
  end
  local name = cell:getChild("name")
  if name then
    if itemDef == nil then
      name:setText(GetS(23002))
    else
      name:setText(data.Name)
    end
  end
  local Moneycrl = cell:getController("Moneytype")
  local mony1 = cell:getChild("Money1")
  local mony2 = cell:getChild("Money2")
  local mony1num
  if Moneycrl and mony1 and mony2 then
    local mony1crl = mony1:getController("c1")
    mony1num = mony1:getChild("n0")
    local mony2num = mony2:getChild("n0")
    local mony2crl = mony2:getController("c1")
    if mony1crl and mony1num and mony2num and mony2crl then
      if data.CostType == self.model.g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
        Moneycrl:setSelectedIndex(0)
        mony2crl:setSelectedIndex(1)
        mony1crl:setSelectedIndex(0)
        mony2num:setText(tostring(data.MiniPoint))
      else
        Moneycrl:setSelectedIndex(1)
        mony1crl:setSelectedIndex(self:CostTypeToIndex(data.CostType))
      end
      mony1num:setText(tostring(data.CostNum))
    end
  end
  local styletype = cell:getController("styletype")
  local Discount = cell:getChild("Discount")
  if styletype and Discount then
    local Discountctrl = Discount:getController("c1")
    local Discountnum = Discount:getChild("num")
    if Discountctrl and Discountnum then
      if data.Tag == self.model.g_DeveloperConfig.Developer.TagType.Discount then
        styletype:setSelectedIndex(0)
        Discountctrl:setSelectedIndex(self:CostTypeToIndex(data.CostType))
        Discountnum:setText(tostring(data.CostNum))
        if mony1num then
          mony1num:setText(tostring(data.DiscountCostNum))
        end
      else
        styletype:setSelectedIndex(1)
      end
    end
  end
end

function NewTriggerStoreFrameNode:ClampRichTextString(originStr, resultStr, maxStringNum)
  local firstIndexOrigin, endIndexOrigin, firstIndexResult, endIndexResult, colorStr
  local startIndexOrigin = 1
  local startIndexResult = 1
  local arrayIndex = 1
  local resultStrArray = {}
  repeat
    firstIndexOrigin, endIndexOrigin = string.find(originStr, "%[.-%[/.-%]", startIndexOrigin)
    if firstIndexOrigin and endIndexOrigin then
      resultStrArray[arrayIndex] = string.sub(resultStr, startIndexResult, firstIndexOrigin - 1)
      arrayIndex = arrayIndex + 1
      resultStr = string.sub(resultStr, firstIndexOrigin)
      local strContent = string.match(originStr, "%](.-)%[/.-%]", startIndexOrigin)
      local replaceStr = string.sub(originStr, firstIndexOrigin, endIndexOrigin)
      resultStr = string.gsub(resultStr, strContent, replaceStr, 1)
      firstIndexResult, endIndexResult = string.find(resultStr, "%[.-%[/.-%]", startIndexResult)
      if firstIndexResult and endIndexResult then
        resultStrArray[arrayIndex] = string.sub(resultStr, startIndexResult, endIndexResult)
        if endIndexResult < string.len(resultStr) then
          resultStr = string.sub(resultStr, endIndexResult + 1)
        else
          resultStr = ""
        end
      end
      arrayIndex = arrayIndex + 1
      originStr = string.sub(originStr, endIndexOrigin + 1)
    end
  until not firstIndexOrigin or not endIndexOrigin
  local resultStrTemp = ""
  local length = #resultStrArray
  for idxArray = 1, length do
    resultStrTemp = resultStrTemp .. resultStrArray[idxArray]
  end
  resultStrTemp = resultStrTemp .. resultStr
  return resultStrTemp
end

function NewTriggerStoreFrameNode:CostTypeToIndex(CurrencyType)
  local index = 0
  if CurrencyType == self.model.g_DeveloperConfig.Developer.CurrencyType.Money then
    index = 0
  elseif CurrencyType == self.model.g_DeveloperConfig.Developer.CurrencyType.Coin then
    index = 2
  elseif CurrencyType == self.model.g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    index = 1
  end
  return index
end

function NewTriggerStoreFrameNode:ItemListClickItem(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GButton")
  if cell then
    local index = cell:getCustomData()
    if self.selectedItem then
      self:SetItemSelected(self.selectedItem, false)
    end
    self:SetItemSelected(cell, true)
    if self.incomingParam and self.incomingParam.isSelectTag then
      self:SetItemSelected(cell, false)
      ShowGameTips(GetS(300395))
    end
    self.model:SetUserClickPropNumber(index)
    self.selectedItem = cell
  end
end

function NewTriggerStoreFrameNode:SetItemSelected(cell, selected)
  if cell then
    local selected_bg = cell:getChild("select_bg")
    if selected_bg then
      selected_bg:setVisible(selected)
    end
  end
end

function NewTriggerStoreFrameNode:LoadStoreGroupInfo(bneedfresh)
  LoadStoreGroupInfo(bneedfresh)
  local mapId, authorUin = GetMapIdAndUin()
  local StoreGroupTypList = {}
  if mapId == 0 or authorUin == 0 then
    return
  end
  local tmplist = {}
  local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
  local TempStoreGroupTypeMap = table.clone(StoreGroupTypeMap)
  self.model:SetStoreGroupTypeMap(TempStoreGroupTypeMap)
  for k, v in pairs(StoreGroupTypeMap) do
    table.insert(tmplist, StoreGroupTypeMap[k])
  end
  table.sort(tmplist, function(a, b)
    return a.Pos < b.Pos
  end)
  for i = 1, #tmplist do
    StoreGroupTypList[i] = tmplist[i].GroupID
    tmplist[i].Pos = i
  end
  self.model:SetStoreGroupTypList(StoreGroupTypList)
  if self.incomingParam and self.incomingParam.isSelectTag then
    self.selectItemList = {}
    if self.incomingParam.selectValue and self.incomingParam.selectValue ~= "" then
      local m = string.split(self.incomingParam.selectValue, "#")
      if m[2] then
        local l = string.split(m[2], ",")
        for i = 1, #l do
          local str = l[i]
          local ll = string.split(str, "|")
          if #ll == 2 then
            local item = {}
            item.GroupID = tonumber(ll[1])
            item.Pos = tonumber(ll[2])
            self.selectItemList[item.GroupID] = item
          else
            print("format error!")
          end
        end
      end
    else
      for i = 1, #tmplist do
        self.selectItemList[tmplist[i].GroupID] = {}
        self.selectItemList[tmplist[i].GroupID].GroupID = tmplist[i].GroupID
        self.selectItemList[tmplist[i].GroupID].Pos = tmplist[i].Pos
      end
    end
  end
end

local TriggerStoreCtrl = Class("TriggerStoreCtrl", ClassList.UIBaseCtrl)
local g_DeveloperConfig = _G.g_enum_comm

function TriggerStoreCtrl:Create(param)
  return ClassList.TriggerStoreCtrl.new(param)
end

function TriggerStoreCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.ItemGroupID2Name = {
    [1] = GetS(23047),
    [2] = GetS(23012),
    [3] = GetS(23013),
    [4] = GetS(23014),
    [5] = GetS(23015),
    [6] = GetS(23016),
    [7] = GetS(23017),
    [8] = GetS(23018),
    [9] = GetS(23019),
    [10] = GetS(23020)
  }
  self.define.OldItemGroupID2Name = {
    [1] = GetS(427),
    [2] = GetS(23012),
    [3] = GetS(23013),
    [4] = GetS(23014),
    [5] = GetS(23015),
    [6] = GetS(23016),
    [7] = GetS(23017),
    [8] = GetS(23018),
    [9] = GetS(23019),
    [10] = GetS(23020)
  }
  self.define.PassPortInfo = {
    [1] = 7,
    [2] = 7,
    [3] = 7,
    [4] = 7
  }
  self.incomingParam = {}
  self.curdata = {}
end

function TriggerStoreCtrl:Start()
end

function TriggerStoreCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  self.incomingParam.callBack = param.callBack
  if GetClientInfo():getNetworkState() == 0 then
    self.view:IsShowNoNetworkLayer(true)
  else
    self.view:IsShowNoNetworkLayer(false)
    if self:LoadDeveloperPropList() then
      self:buildPropTypeList(2)
      self:buildStoreSkuList()
      local DeveloperPropList = self.model:GetDeveloperPropList()
      if 0 < #DeveloperPropList then
        local UserClickPropNumber = 1
        self.model:SetUserClickPropNumber(UserClickPropNumber)
        self:updateItemState(UserClickPropNumber, "selected")
      else
        self.model:SetUserClickPropNumber(0)
      end
    else
      self:CloseFrame()
      ShowGameTips(GetS(25104))
    end
  end
end

function TriggerStoreCtrl:Reset()
  self.view:Reset()
  self.model:Reset()
end

function TriggerStoreCtrl:RefreshStoreSkuList()
  local mapId, authorUin = GetMapIdAndUin()
  local needReset = false
  if self.view.root:IsShown() then
    self.view.root:Hide()
    needReset = true
  end
  local code = ErrorCode.OK
  local list = DeveloperStoreGetItemlist(authorUin, mapId)
  if needReset then
    self.view.root:Show()
  end
  if list then
    self.model:SetStoreSkuList(list)
  end
  return code, list
end

function TriggerStoreCtrl:LoadDeveloperPropList(donotrefresh)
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
            self.define.PassPortInfo[i] = v.PassPortInfo[i]
          end
        end
        if 1 < GroupID and v.ItemGroup ~= GroupID then
          table.remove(DeveloperPropList, i)
          bRemoved = true
        end
        if not bRemoved and CurWorld:isGameMakerRunMode() and v.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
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

function TriggerStoreCtrl:buildPropTypeList(type, bneedfresh, notRefreshOffset)
  self:LoadStoreGroupInfo(bneedfresh)
  local listview = getglobal("TriggerStorePropTypeFrameList")
  if notRefreshOffset then
    listview:initData(186, 432, 5, 1, true)
  else
    listview:initData(186, 432, 5, 1)
  end
end

function TriggerStoreCtrl:TabList_tableCellAtIndex(tableview, idx)
  local listname = tableview:GetName()
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", listname .. "Item" .. uiidx, "TriggerStorePropTypeBtnTemplate", listname)
  else
    cell:Show()
  end
  local index = idx + 1
  cell:SetClientUserData(0, index)
  self:setPropTypeInfoTrigger(cell:GetName(), index)
  return cell
end

function TriggerStoreCtrl:TabList_numberOfCellsInTableView(tableview)
  local StoreGroupTypList = self.model:GetStoreGroupTypList()
  return #StoreGroupTypList
end

function TriggerStoreCtrl:TabList_tableCellSizeForIndex(tableview, idx)
  return 21, 11, 160, 66
end

function TriggerStoreCtrl:TabList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function TriggerStoreCtrl:buildStoreSkuList()
  local listview = getglobal("TriggerStoreList")
  if not listview:IsShown() then
    listview:Show()
  end
  listview:initData(1012, 470, 3, 2)
end

function TriggerStoreCtrl:List_tableCellAtIndex(tableview, idx)
  local listname = tableview:GetName()
  local DeveloperPropList = self.model:GetDeveloperPropList()
  local tmpname = "TriggerStoreItemTemplate"
  local typename = "Frame"
  local cell, uiidx = tableview:dequeueCell(0, tmpname)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate(typename, listname .. "Item" .. uiidx, tmpname, listname)
  else
    cell:Show()
  end
  local index = idx + 1
  cell:SetClientUserData(0, index)
  local selected = false
  local UserClickPropNumber = self.model:GetUserClickPropNumber()
  if 0 < index and index <= #DeveloperPropList and UserClickPropNumber == index then
    selected = true
  end
  self.view:setStoreSkuInfo(cell:GetName(), DeveloperPropList[index], selected)
  return cell
end

function TriggerStoreCtrl:List_numberOfCellsInTableView(tableview)
  local DeveloperPropList = self.model:GetDeveloperPropList()
  return #DeveloperPropList
end

function TriggerStoreCtrl:List_tableCellSizeForIndex(tableview, idx)
  local colidx = math.mod(idx, 2)
  return 13 + 498 * colidx, 10, 487, 133
end

function TriggerStoreCtrl:List_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function TriggerStoreCtrl:setPropTypeInfoTrigger(cellname, idx)
  local StoreGroupTypList = self.model:GetStoreGroupTypList()
  local GroupID = StoreGroupTypList[idx]
  if not GroupID then
    return
  end
  local StoreGroupTypeMap = self.model:GetStoreGroupTypeMap()
  local data = StoreGroupTypeMap[GroupID]
  if not data then
    return
  end
  local lab = getglobal(cellname .. "Name")
  lab:SetText(getGroupTypeName(GroupID))
  local SelectPropType = self.model:GetSelectPropType()
  self.view:updatePropTypeTabstate(cellname, SelectPropType == idx and "selected" or "normal")
end

function TriggerStoreCtrl:LoadStoreGroupInfo(bneedfresh)
  local mapId, authorUin = GetMapIdAndUin()
  local StoreGroupTypList = {}
  if mapId == 0 or authorUin == 0 then
    return
  end
  local tmplist = {}
  local StoreGroupTypeMap = self.model:GetStoreGroupTypeMap()
  if bneedfresh or not StoreGroupTypeMap[1] then
    StoreGroupTypeMap = {}
    local code, list, needaddGroup = DeveloperStoreGetItemgrouplist(authorUin, mapId)
    if code and type(list) == "table" then
      local maxnum, baselist = #self.define.ItemGroupID2Name, {}
      for k, v in pairs(list) do
        if type(v) == "table" and v.GroupID and v.Pos then
          table.insert(tmplist, v)
          StoreGroupTypeMap[v.GroupID] = v
          if maxnum >= v.GroupID then
            baselist[v.GroupID] = 1
          end
        end
      end
      if #baselist < 1 then
        if needaddGroup then
          maxnum = #self.define.OldItemGroupID2Name
          for i = 1, maxnum do
            if not baselist[i] then
              local StoreGroupType = {}
              StoreGroupType.GroupID = i
              StoreGroupType.Pos = i
              StoreGroupType.GroupName = self.define.OldItemGroupID2Name[i]
              StoreGroupTypeMap[i] = StoreGroupType
              table.insert(tmplist, StoreGroupType)
            end
          end
        else
          for i = 1, 1 do
            if not baselist[i] then
              local StoreGroupType = {}
              StoreGroupType.GroupID = i
              StoreGroupType.Pos = i
              StoreGroupType.GroupName = self.define.ItemGroupID2Name[i]
              StoreGroupTypeMap[i] = StoreGroupType
              table.insert(tmplist, StoreGroupType)
            end
          end
        end
      end
    else
      local maxnum, baselist = #self.define.ItemGroupID2Name, {}
      if #baselist < 1 then
        for i = 1, 1 do
          if not baselist[i] then
            local StoreGroupType = {}
            StoreGroupType.GroupID = i
            StoreGroupType.Pos = i
            StoreGroupType.GroupName = self.define.ItemGroupID2Name[i]
            StoreGroupTypeMap[i] = StoreGroupType
            table.insert(tmplist, StoreGroupType)
          end
        end
      end
    end
    self.model:SetStoreGroupTypeMap(StoreGroupTypeMap)
  else
    for k, v in pairs(StoreGroupTypeMap) do
      table.insert(tmplist, StoreGroupTypeMap[k])
    end
  end
  table.sort(tmplist, function(a, b)
    return a.Pos < b.Pos
  end)
  for i = 1, #tmplist do
    StoreGroupTypList[i] = tmplist[i].GroupID
    tmplist[i].Pos = i
  end
  self.model:SetStoreGroupTypList(StoreGroupTypList)
end

function TriggerStoreCtrl:PropTypeBtnOnClick()
  local data = this:GetClientUserData(0)
  local SelectPropType = self.model:GetSelectPropType()
  if SelectPropType == data then
    return
  end
  local listview = getglobal("TriggerStorePropTypeFrameList")
  local cell = listview:cellAtIndex(SelectPropType - 1)
  if cell then
    self.view:updatePropTypeTabstate(cell:GetName(), "normal")
  end
  self.model:SetSelectPropType(data)
  self.view:updatePropTypeTabstate(this:GetName(), "selected")
  self:LoadDeveloperPropList()
  self:buildStoreSkuList()
  local DeveloperPropList = self.model:GetDeveloperPropList()
  if 0 < #DeveloperPropList then
    local UserClickPropNumber = 1
    self.model:SetUserClickPropNumber(UserClickPropNumber)
    self:updateItemState(UserClickPropNumber, "selected")
  else
    self.model:SetUserClickPropNumber(0)
  end
end

function TriggerStoreCtrl:updateItemState(propIndex, state)
  local DeveloperPropList = self.model:GetDeveloperPropList()
  if 0 < propIndex and propIndex <= #DeveloperPropList then
    local listview = getglobal("TriggerStoreList")
    local cell = listview:cellAtIndex(propIndex - 1)
    if cell then
      self.view:updateItemState(cell:GetName(), state)
    end
  end
end

function TriggerStoreCtrl:ItemBtnOnClick()
  local index = tonumber(string.sub(this:GetName(), -1, -1))
  if string.find(this:GetName(), "TriggerStoreListItem") then
    index = this:GetClientUserData(0)
  end
  self:updateItemState(self.model:GetUserClickPropNumber(), "normal")
  self.model:SetUserClickPropNumber(index)
  self:updateItemState(index, "selected")
end

function TriggerStoreCtrl:EnsureBtnOnClick()
  local DeveloperPropList = self.model:GetDeveloperPropList()
  local UserClickPropNumber = self.model:GetUserClickPropNumber()
  if 0 < UserClickPropNumber and UserClickPropNumber <= #DeveloperPropList then
    local propDef = DeveloperPropList[UserClickPropNumber]
    if propDef then
      if self.incomingParam.callBack then
        self.incomingParam.callBack(propDef)
        self:CloseBtnClicked()
      else
        ShowGameTips("\229\155\158\232\176\131\229\135\189\230\149\176\233\148\153\232\175\175")
      end
    else
      ShowGameTips("\233\128\137\230\139\169\229\149\134\229\147\129\233\148\153\232\175\175")
    end
  else
    ShowGameTips("\229\189\147\229\137\141\230\156\170\233\128\137\228\184\173\229\149\134\229\147\129")
  end
end

function TriggerStoreCtrl:HandleEvent()
end

function TriggerStoreCtrl:CloseBtnClicked()
  self:CloseFrame()
  local ScriptCtrl = GetInst("MiniUIManager"):GetCtrl("DeveloperScriptEditor")
  if ScriptCtrl and ScriptCtrl.OnIDSelectReturn then
    ScriptCtrl:OnIDSelectReturn()
  end
end

function TriggerStoreCtrl:CloseFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

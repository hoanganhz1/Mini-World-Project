local PlayerArchiveSlotsCtrl = Class("PlayerArchiveSlotsCtrl", ClassList.UIBaseCtrl)

function PlayerArchiveSlotsCtrl:Create(param)
  return ClassList.PlayerArchiveSlotsCtrl.new(param)
end

function PlayerArchiveSlotsCtrl:Init(param)
  self.IsManage = false
  self.define.SelectTypeName = {
    GetS(3820),
    GetS(25807)
  }
  self.define.SortSelectTypeName = {
    GetS(524),
    GetS(34628)
  }
  self.define.SelectNum = 2
  self.define.SortSelectNum = 2
  self.ImageDownload = {}
  self.totalImage = 20
  UITemplateBaseFuncMgr:registerFunc("PlayerArchiveSlotsCloseBtn", function()
    GetInst("UIManager"):Close("PlayerArchiveSlots")
  end)
  self.enableEscapeClose = true
end

function PlayerArchiveSlotsCtrl:Start()
end

function PlayerArchiveSlotsCtrl:ManageBtClick()
  self.IsManage = true
  self.view:ShowManage()
  self.view:CheckMaskShow(self.model:GetCheckData())
end

function PlayerArchiveSlotsCtrl:AddBtClick()
end

function PlayerArchiveSlotsCtrl:CancelBtClick()
  self.IsManage = false
  self.model:ClearSelect()
  self.view:HideManage()
  self.view:CheckMaskHide()
end

function PlayerArchiveSlotsCtrl:TrashBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local str = this:GetParentFrame():GetParentFrame():GetClientString()
  local father = this:GetParentFrame():GetParentFrame():GetParentFrame()
  local iid = father:GetClientID()
  local datas = self.model:GetCurListData()
  local data = datas[iid * 2 + id]
  self:DeleteArchive(data)
end

function PlayerArchiveSlotsCtrl:CancelUploadBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local str = this:GetParentFrame():GetParentFrame():GetClientString()
  local father = this:GetParentFrame():GetParentFrame():GetParentFrame()
  local iid = father:GetClientID()
  local datas = self.model:GetCurListData()
  local data = datas[iid * 2 + id]
  self:CancelUploadArchive(data)
end

function PlayerArchiveSlotsCtrl:UploadBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local str = this:GetParentFrame():GetParentFrame():GetClientString()
  local father = this:GetParentFrame():GetParentFrame():GetParentFrame()
  local iid = father:GetClientID()
  local datas = self.model:GetCurListData()
  local data = datas[iid * 2 + id]
  self:UploadArchive(data)
end

function PlayerArchiveSlotsCtrl:UploadArchive(data, showMessage)
  local function fn()
    if data and data.index and data.owid then
      AddPlayerArchiveUpload(data.owid, function(result)
        local str = tostring(data.owid)
        
        if result == 0 then
          ArchiveMgr:resetArchDataInfoUploadFlag(data.owid, true)
          self.view:ItemBtShow(str, false)
          self:RefreshAdd()
          ShowGameTips(GetS(34645), 3, nil, nil, nil, true)
        elseif result == 1 then
          ShowGameTips(GetS(34627), 3)
        else
          ShowGameTips(GetS(16123), 3)
        end
      end)
    end
  end
  
  if showMessage ~= false then
    MessageBox(5, GetS(34620), function(btn)
      if btn == "left" then
        fn()
      end
      if btn == "right" then
      end
    end)
  else
    fn()
  end
end

function PlayerArchiveSlotsCtrl:DeleteArchive(data, showMessage, remove)
  local function fn()
    if data and data.index then
      local function call_back()
        local tv = {}
        
        tv.owid = data.owid
        tv.playTime = data.playTime
        tv.isOwn = data.isOwn
        tv.moneyCost = data.moneyCost
        tv.coinCost = data.coinCost
        tv.pointCost = data.pointCost
        tv.adNum = data.adNum
        tv.mode = data.mode
        if ArchiveMgr:removeArchDataInfo(data.index - 1) then
          ArchiveGameEnvent(tv.owid, nil, 2, tv)
          self.model:DeleteData(data.index, tv.owid)
          if remove ~= false then
            self.view:RemoveCell(self.model:GetTypeData(self.model:GetCurSelectType(1), true))
          end
          self:RefreshAdd()
          self:RefreshButtons()
        end
      end
      
      if data.uploadFlag == true then
        self:CancelUploadArchive(data, true, nil, call_back)
      else
        call_back()
      end
    end
  end
  
  if showMessage ~= false then
    MessageBox(5, GetS(34619), function(btn)
      if btn == "left" then
        fn()
      end
      if btn == "right" then
      end
    end)
  else
    fn()
  end
end

function PlayerArchiveSlotsCtrl:CancelUploadArchive(data, IsDelete, showMessage, call_back)
  local function fn()
    if data and data.index and data.owid then
      ArchiveCancelUpload(data.owid, function(result)
        if result == 0 or result == 1 then
          if result == 1 then
          end
          ShowGameTips(GetS(34646), 3)
          if IsDelete == true then
          else
            ArchiveMgr:resetArchDataInfoUploadFlag(data.owid, false)
            self.view:ItemBtShow(tostring(data.owid), true)
          end
          self:RefreshAdd()
          if call_back then
            call_back()
          end
          return true
        else
          ShowGameTips(GetS(34644), 3)
        end
      end, data.author)
    end
  end
  
  if IsDelete ~= true and showMessage ~= false then
    MessageBox(5, GetS(34639), function(btn)
      if btn == "left" then
        fn()
      end
      if btn == "right" then
      end
    end)
  else
    fn()
  end
end

function PlayerArchiveSlotsCtrl:SelectAllBtClick()
  local typeData = self.model:GetTypeData(self.model:GetCurSelectType(1), false)
  for index, value in ipairs(typeData) do
    if value.owid then
      local name = tostring(value.owid)
      self.view:ItemCheckByName(name)
      self.model:AddSelect(name)
    end
  end
end

function PlayerArchiveSlotsCtrl:ManageUploadClick()
  local datas = self:FilterSelectData(function(data)
    return data.uploadFlag == false
  end)
  if #datas <= 0 then
    return
  end
  MessageBox(5, GetS(34620), function(btn)
    if btn == "left" then
      for index, value in ipairs(datas) do
        self:UploadArchive(value, false)
      end
      self:CancelBtClick()
    end
    if btn == "right" then
    end
  end)
end

function PlayerArchiveSlotsCtrl:ManageCancelClick()
  local datas = self:FilterSelectData(function(data)
    return data.uploadFlag == true
  end)
  if #datas <= 0 then
    return
  end
  MessageBox(5, GetS(34639), function(btn)
    if btn == "left" then
      for index, value in ipairs(datas) do
        self:CancelUploadArchive(value, false, false)
      end
      self:CancelBtClick()
    end
    if btn == "right" then
    end
  end)
end

function PlayerArchiveSlotsCtrl:ManageDeleteClick()
  local datas = self:FilterSelectData()
  if #datas <= 0 then
    return
  end
  MessageBox(5, GetS(34619), function(btn)
    if btn == "left" then
      for index, value in ipairs(datas) do
        if index == #datas then
          self:DeleteArchive(value, false, true)
        else
          self:DeleteArchive(value, false)
        end
      end
      self:CancelBtClick()
    end
    if btn == "right" then
    end
  end)
end

function PlayerArchiveSlotsCtrl:UnCheckBtClick()
  local frameName = this:GetParentFrame():GetParentFrame():GetName()
  local owid = this:GetParentFrame():GetParentFrame():GetClientString()
  self.view:ItemCheck(frameName)
  self.model:AddSelect(owid)
end

function PlayerArchiveSlotsCtrl:CheckBtClick()
  local frameName = this:GetParentFrame():GetParentFrame():GetName()
  local owid = this:GetParentFrame():GetParentFrame():GetClientString()
  self.view:ItemUnCheck(frameName)
  self.model:CancelSelect(owid)
end

function PlayerArchiveSlotsCtrl:GetSelectName()
  if this == nil then
    return
  end
  local name
  local uiName = this:GetName()
  local pos = string.find(uiName, "Sort") ~= nil
  if pos ~= false then
    name = "SortSelect"
  else
    name = "Select"
  end
  return name
end

function PlayerArchiveSlotsCtrl:GetSelectMessage(id, type)
  if type == "Select" then
    return self.define.SelectTypeName[id], self.define.SelectNum, 1
  end
  if type == "SortSelect" then
    return self.define.SortSelectTypeName[id], self.define.SortSelectNum, 2
  end
end

function PlayerArchiveSlotsCtrl:SelectClick()
  local name = self:GetSelectName()
  local _, num, index = self:GetSelectMessage(nil, name)
  self.view:UpdateSelectContent(self.model:GetCurSelectType(index), nil, name, num)
end

function PlayerArchiveSlotsCtrl:SelectItemClick(id, name)
  if this ~= nil then
    id = id or this:GetClientID()
    name = name or self:GetSelectName()
  end
  local typeName, num, index = self:GetSelectMessage(id, name)
  self.model:SetCurSelectType(index, id)
  self.IsSearch = false
  if self.view:UpdateSelectTop(id, typeName, name) == true then
    self.view:UpdateSelectContent(id, true, name, num)
    local datas = self.model:GetTypeData(self.model:GetCurSelectType(1), true)
    self.view:InitList(datas, self.IsManage, self.model:GetCheckData())
  end
end

function PlayerArchiveSlotsCtrl:SelectItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  local name = self:GetSelectName()
  local typeName, num, index = self:GetSelectMessage(id, name)
  if id ~= self.model:GetCurSelectType(index) then
    self.view:SelectLeave(self.model:GetCurSelectType(index), name)
  end
  self.view:SelectEnter(id, name)
end

function PlayerArchiveSlotsCtrl:SelectItemLeave()
  if this ~= nil then
    id = this:GetClientID()
  end
  local name = self:GetSelectName()
  self.view:SelectLeave(id, name)
end

function PlayerArchiveSlotsCtrl:FilterSelectData(filter)
  local datas = self.model:GetCheckData()
  local ret_data = {}
  for index, _ in pairs(datas) do
    local data = self.model:GetDataById(index)
    if filter and filter(data) ~= true then
    else
      table.insert(ret_data, data)
    end
  end
  return ret_data
end

function PlayerArchiveSlotsCtrl:ListItemClick()
  local str = this:GetClientString()
  local owid = tonumber(str)
  if owid == nil then
    return
  end
  ShowMiniWorksMapDetailByMapID(owid)
end

function PlayerArchiveSlotsCtrl:RefreshAdd()
  local max = GetPlayerArchiveMaxNum()
  local upload = GetPlayerArchiveUploaded()
  self.view:AddValue(upload, max)
end

function PlayerArchiveSlotsCtrl:OnUpdate()
  self.view:UpdateView()
end

function PlayerArchiveSlotsCtrl:RefreshButtons()
  local data = self.model:GetData()
  if #data <= 0 then
    self.view:RefreshContent(false)
  else
    self.view:RefreshContent(true)
  end
end

function PlayerArchiveSlotsCtrl:Refresh()
  self:CancelBtClick()
  self.model:InitData()
  self:RefreshAdd()
  self:RefreshButtons()
  self:SelectItemClick(1, "Select")
  self:SelectItemClick(1, "SortSelect")
  self.view:InitList(self.model:GetTypeData(self.model:GetCurSelectType(1), true), self.IsManage, self.model:GetCheckData())
  statisticsGameEventNew(753, get_game_lang())
  self:ResetListView()
end

function PlayerArchiveSlotsCtrl:ResetListView()
  local tableview = getglobal("PlayerArchiveSlotsContentMiddleListView")
  if tableview then
    for i = 0, 20 do
      local item = getglobal("PlayerArchiveSlotsContentMiddleListViewItem" .. i)
      if item then
        item:Hide()
      end
    end
  end
  self:CancelBtClick()
  self.model:InitData()
  self:RefreshAdd()
  self:RefreshButtons()
  self:SelectItemClick(1, "Select")
  self:SelectItemClick(1, "SortSelect")
  self.view:InitList(self.model:GetTypeData(self.model:GetCurSelectType(1), true), self.IsManage, self.model:GetCheckData())
end

function PlayerArchiveSlotsCtrl:OnShow()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.Archive_GetArchiveInfo, self.Refresh, self)
end

function PlayerArchiveSlotsCtrl:OnHide()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.Archive_GetArchiveInfo, self.Refresh, self)
end

function PlayerArchiveSlotsContentMiddleListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PlayerArchiveSlots").view:UpdatePartCell(tableView, index + 1)
end

function PlayerArchiveSlotsContentMiddleListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PlayerArchiveSlots").view:GetPartCellCount()
end

function PlayerArchiveSlotsContentMiddleListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PlayerArchiveSlots").view:GetPartCellSize(index)
end

function PlayerArchiveSlotsContentMiddleListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

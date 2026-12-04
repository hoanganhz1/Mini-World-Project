local WorkSpaceApplyListCtrl = Class("WorkSpaceApplyListCtrl", ClassList.UIBaseCtrl)

function WorkSpaceApplyListCtrl:Create(param)
  return ClassList.WorkSpaceApplyListCtrl.new(param)
end

function WorkSpaceApplyListCtrl:Init(param)
  self.define.tabsNum = 2
  self.define.tabsCfg = {
    GetS(60034),
    GetS(60035)
  }
  self.define.itemsize = {
    intervalx = 10,
    intervaly = 6,
    width = 904,
    height = 109
  }
  self.define.OP_ID = {
    REGISTER = 1,
    MODIFY = 2,
    MODIFY_NAME = 3,
    INVITE = 4,
    JOIN = 5,
    KICK = 6,
    QUIT = 7,
    ADD_MAP = 8
  }
  
  function self.handler(obj, method)
    return function(...)
      return method(obj, ...)
    end
  end
end

function WorkSpaceApplyListCtrl:Start()
end

function WorkSpaceApplyListCtrl:Refresh()
  local info = self.model:GetWorkSpaceInfo()
  if info and info.uin then
    local requestList = info.requestList
    if requestList then
      local joinList = {}
      local leaveList = {}
      for idx, data in pairs(requestList) do
        local tempData = {}
        tempData.name = data.name
        tempData.sex = data.gender
        tempData.uin = data.op_uin
        tempData.status = data.status
        tempData.head_url = data.head_url
        tempData.headIndexFile = data.headIndexFile
        tempData.head_frame_id = data.head_frame_id
        tempData.Model = data.Model
        tempData.SkinID = data.SkinID
        if self.define.OP_ID.JOIN == data.op then
          table.insert(joinList, tempData)
        end
        if self.define.OP_ID.QUIT == data.op then
          table.insert(leaveList, tempData)
        end
      end
      self.model:SetJoinList(joinList)
      self.model:SetLeaveList(leaveList)
    end
  end
  self.view:InitTabs()
  local default_mode = self.model:GetMode()
  self:ClickTabBtn(default_mode)
end

function WorkSpaceApplyListCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function WorkSpaceApplyListCtrl:ClickDeleteBtn()
end

function WorkSpaceApplyListCtrl:RefreshTableView(index, uin, status, errorcode)
  local myindex = self.model:GetMode()
  if myindex ~= index then
    print("[WorkSpaceApplyListCtrl:RefreshTableView] myindex not equal index")
  end
  if ErrorCode.OK ~= errorcode then
    status = 5
  end
  self.model:SetStatus(index, uin, status)
  self.model:SetMode(index)
  self.view:ChangeTabsStatus(index)
  local list = self.model:GetDataList()
  self.view:InitTableView(list)
end

function WorkSpaceApplyListCtrl:ClickTabBtn(index)
  index = index or this:GetClientID()
  self.model:SetMode(index)
  self.view:ChangeTabsStatus(index)
  local list = self.model:GetDataList()
  self.view:InitTableView(list)
end

function WorkSpaceApplyListBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):tableCellAtIndex(tableView, index)
end

function WorkSpaceApplyListBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):numberOfCellsInTableView(tableView)
end

function WorkSpaceApplyListBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):tableCellSizeForIndex(tableView, index)
end

function WorkSpaceApplyListBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("WorkSpaceApplyList"):tableCellWillRecycle(tableView, cell)
end

function WorkSpaceApplyListCtrl:tableCellAtIndex(tableView, index)
  local data = self.model:GetData(index + 1)
  return self.view:UpdateTableViewCell(data, index)
end

function WorkSpaceApplyListCtrl:numberOfCellsInTableView(tableView)
  local datalist = self.model:GetDataList()
  local num = #(datalist or {})
  self.view:UpdateTableViewNumber(num)
  return num
end

function WorkSpaceApplyListCtrl:tableCellSizeForIndex(tableView, index)
  return self.define.itemsize.intervalx, self.define.itemsize.intervaly, self.define.itemsize.width, self.define.itemsize.height
end

function WorkSpaceApplyListCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function WorkSpaceApplyListCtrl:TableViewItemClicked()
  local index = this:GetClientID()
  local data = self.model:GetData(index + 1)
  local mode = self.model:GetMode()
  GetInst("WorkSpaceApplyListOperationFrame"):Open(this, index, self.define.itemsize, data.uin, mode, self.handler(self, self.OperationFrameCloseCallBack))
  self.view:DisableTableView()
end

function WorkSpaceApplyListCtrl:LookInfoClicked()
  local index = this:GetClientID()
  local data = self.model:GetData(index + 1)
  if data and data.uin then
    local interface = GetInst("WorkSpaceInterface")
    interface:RememberOpenList()
    if interface:GetMyViewType() == 1 then
      interface:CloseWorkSpace()
    end
    OpenNewPlayerCenter(data.uin)
    self:CloseBtnClicked()
    PEC_SetCloseCallBack(function()
      interface:ResetTime()
      local viewType = interface:GetMyViewType()
      if viewType == 2 then
        JumpToPlayerCenter()
        ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabStudio)
      end
      interface:ReOpenList()
    end)
  end
end

function WorkSpaceApplyListCtrl:OperationFrameCloseCallBack()
  self.view:EnableTableView()
end

local WorkSpaceApplyListOperationFrame = Class("WorkSpaceApplyListOperationFrame")
local instance

function WorkSpaceApplyListOperationFrame:GetInst()
  if instance == nil then
    instance = ClassList.WorkSpaceApplyListOperationFrame.instance()
  end
  return instance
end

function WorkSpaceApplyListOperationFrame:Init()
  self.data = {}
  self.callback_close = nil
  self.frameUI = "WorkSpaceApplyListOperationFrame"
  self.frame = getglobal(self.frameUI)
  self.bkg = getglobal(self.frameUI .. "Bkg")
  self.arrow = getglobal(self.frameUI .. "ArrowTop")
  self.agreebtn = getglobal(self.frameUI .. "AgreeBtn")
  self.refusebtn = getglobal(self.frameUI .. "RefuseBtn")
  self.frame:SetInputTransparent(false)
end

function WorkSpaceApplyListOperationFrame:Close()
  if self.callback_close then
    self.callback_close()
  end
  self.frame:Hide()
end

function WorkSpaceApplyListOperationFrame:Open(btnUI, index, item_size, uin, mode, callback)
  self.data.uin = uin
  self.data.mode = mode
  self.callback_close = callback
  self.frame:Show()
  local planeUI = "WorkSpaceApplyListBoxPlane"
  local plane = getglobal("WorkSpaceApplyListBoxPlane")
  if plane and btnUI then
    local posBtnX = btnUI:GetAnchorOffsetX()
    local posArrowX = self.arrow:GetAnchorOffsetX()
    local bkgWidth = self.bkg:GetWidth()
    local btnWidth = btnUI:GetWidth()
    local btnHeight = btnUI:GetHeight()
    local ArrowHeight = self.arrow:GetAnchorOffsetX()
    local posPlaneY = plane:GetAnchorOffsetY()
    local posX = item_size.width - math.abs(posBtnX) - btnWidth / 2 - bkgWidth / 2 + math.abs(posArrowX) / 2
    local posY = item_size.height / 2 + index * (item_size.height + item_size.intervaly) + btnHeight / 2 + ArrowHeight / 2
    self.bkg:SetPoint("topleft", "WorkSpaceApplyListBoxPlane", "topleft", posX, posY)
  end
end

function WorkSpaceApplyListOperationFrame:OnAgree()
  local uin = self.data.uin
  local mode = self.data.mode
  if 1 == mode then
    GetInst("WorkSpaceDataManager"):ApplyMemberJoin(uin, 1)
  else
    if 2 == mode then
      GetInst("WorkSpaceDataManager"):ApplyMemberLeave(uin, 1)
    else
    end
  end
  self:Close()
end

function WorkSpaceApplyListOperationFrame:OnRefuse()
  local uin = self.data.uin
  local mode = self.data.mode
  if 1 == mode then
    GetInst("WorkSpaceDataManager"):ApplyMemberJoin(uin, 0)
  else
    if 2 == mode then
      GetInst("WorkSpaceDataManager"):ApplyMemberLeave(uin, 0)
    else
    end
  end
  self:Close()
end

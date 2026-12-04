local WorkSpaceDetailCtrl = Class("WorkSpaceDetailCtrl", ClassList.UIBaseCtrl)

function WorkSpaceDetailCtrl:Create(param)
  return ClassList.WorkSpaceDetailCtrl.new(param)
end

function WorkSpaceDetailCtrl:Init(param)
  self.define.tabsNum = 2
  self.define.tabsCfg = {
    GetS(60021),
    GetS(60022)
  }
  self.define.mapListSize = {
    [1] = {594, 445},
    [2] = {566, 480}
  }
  self.define.mapCellSize = {
    [1] = {594, 124},
    [2] = {566, 124}
  }
  self.define.memberListSize = {
    [1] = {594, 445},
    [2] = {566, 480}
  }
  self.define.memberCellSize = {
    [1] = {594, 112},
    [2] = {566, 112}
  }
  self.define.adjustKey = "uiAdjustIsOk"
end

function WorkSpaceDetailCtrl:Refresh()
  print("[WorkSpaceDetailCtrl:Refresh] called!!!!")
  GetInst("WorkSpaceDataManager"):ReqWorkSpaceInfo(self.model:GetWorkSpaceId())
  self.model:SetByKey(self.define.adjustKey, false)
  self.view:ResetBtn()
  self.view:AdjustView(self.model:GetViewType())
  self:ClickTabBtn(self.model:GetIncomingParam().oneLayerTouchIdx or 1)
  self.view:UpdateHeadInfo()
  self.view:UpdateIntroBorad("", "", false, false)
  local num = self.model:GetMapListNum()
  self.model:SetCurShowMapNum(num)
  self.view:UpdateMapList(self.model:GetViewType(), num)
  local num = self.model:GetMemberListNum()
  self.model:SetCurShowMemberNum(num)
  self.view:UpdateMemberList(self.model:GetViewType(), num)
  self.model:SetByKey(self.define.adjustKey, true)
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceDetailCtrl:Start()
  print("function [WorkSpaceDetailCtrl:Start] called!!!")
end

function WorkSpaceDetailCtrl:RefreshViewByData()
  threadpool:work(function()
    while true do
      threadpool:wait(0)
      if self.model:GetByKey(self.define.adjustKey) then
        break
      end
    end
    local viewType = self.model:GetViewType()
    local entryType = self.model:GetEntryType()
    local operation = self.model:GetOperations()
    local workData = self.model:GetWorkSpaceInfo()
    self.view:UpdateHeadInfo(workData)
    self.view:UpdateIntroBorad(workData.intro, workData.board)
    self.view:UpdateBtnStatus(entryType, self.model:GetOperations(), workData)
  end)
end

function WorkSpaceDetailCtrl:RefreshMapList(oldNum)
  threadpool:work(function()
    while true do
      threadpool:wait(0)
      if self.model:GetByKey(self.define.adjustKey) then
        break
      end
    end
    local num = self.model:GetMapListNum()
    self.model:SetCurShowMapNum(num)
    print("call ................... RefreshMapList" .. (oldNum or 0) .. "-" .. num)
    self.view:UpdateMapList(self.model:GetViewType(), num, oldNum)
  end)
end

function WorkSpaceDetailCtrl:RefreshMemberList(oldNum)
  threadpool:work(function()
    while true do
      threadpool:wait(0)
      if self.model:GetByKey(self.define.adjustKey) then
        break
      end
    end
    local num = self.model:GetMemberListNum()
    self.model:SetCurShowMemberNum(num)
    print("call ................... RefreshMemberList" .. (oldNum or 0) .. "-" .. num)
    self.view:UpdateMemberList(self.model:GetViewType(), num, oldNum, self.model:GetIncomingParam().curOffset)
    self.model:GetIncomingParam().curOffset = nil
  end)
end

function WorkSpaceDetailCtrl:CloseBtnClicked()
  self.interface:CloseOpenList()
  GetInst("UIManager"):Close(self.define.uiName)
end

function WorkSpaceDetailCtrl:ApplyJoinWorkSpace()
  local ret = GetInst("WorkSpaceDataManager"):ReqCheckCanApplyJoin(self.model:GetWorkSpaceId())
  if ret == "ok" then
    self.interface:AppendOpenList("WorkSpaceApplyJoin", self.model:GetIncomingParam())
  end
end

function WorkSpaceDetailCtrl:MemberManagement()
  self.interface:AppendOpenList("WorkSpaceMemberList", self.model:GetIncomingParam())
end

function WorkSpaceDetailCtrl:SetSpaceInfo()
  GetInst("UIManager"):Open("WorkSpaceSet", self.model:GetIncomingParam())
end

function WorkSpaceDetailCtrl:LeaveWorkSpace()
  local myWorkInfo = self.model:GetWorkSpaceInfo()
  if myWorkInfo.vipMember == 1 then
    ShowGameTips(GetS(60113), 1)
    return
  end
  local ret = self.interface:OpenDialog(WORKSPACE_DIALOGS_TYPE.CONFIRM_LEAVE, {workData = myWorkInfo})
  if ret == "ok" then
    GetInst("WorkSpaceDataManager"):ReqQuiteSpace(1)
  end
end

function WorkSpaceDetailCtrl:CancelLeaveWorkSpace()
  GetInst("WorkSpaceDataManager"):ReqQuiteSpace(0)
end

function WorkSpaceDetailCtrl:ClickTabBtn(index)
  index = index or this:GetClientID()
  self.model:SetByKey("oneLayerTouchIdx", index)
  self.view:ChangeTabsStatus(index)
end

function WorkSpaceDetailCtrl:GetCurOneLayerTab()
  return self.model:GetByKey("oneLayerTouchIdx")
end

function WorkSpaceDetailCtrl:GetMemberListCurOffset()
  return self.view:GetMemberListCurOffset()
end

function WorkSpaceDetailCtrl:OpenIntroBtnClick()
  self.model:SetByKey("introOpen", true)
  local boardOpen = self.model:GetByKey("boardOpen")
  self.view:UpdateIntroBorad(nil, nil, true, boardOpen)
end

function WorkSpaceDetailCtrl:CloseIntroBtnClick()
  self.model:SetByKey("introOpen", false)
  local boardOpen = self.model:GetByKey("boardOpen")
  self.view:UpdateIntroBorad(nil, nil, false, boardOpen)
end

function WorkSpaceDetailCtrl:OpenBoardBtnClick()
  self.model:SetByKey("boardOpen", true)
  local introOpen = self.model:GetByKey("introOpen")
  self.view:UpdateIntroBorad(nil, nil, introOpen, true)
end

function WorkSpaceDetailCtrl:CloseBoardBtnClick()
  self.model:SetByKey("boardOpen", false)
  local introOpen = self.model:GetByKey("introOpen")
  self.view:UpdateIntroBorad(nil, nil, introOpen, false)
end

function WorkSpaceDetailCtrl:ClickMapbtn(id)
  id = id or this:GetClientID()
  print("ClickMapbtn id", id)
  local data = self.model:GetMapListData()
  if data[id] and data[id].owid and data[id].owid > 0 then
    ShowMiniWorksMapDetailByMapID(data[id].owid)
  end
end

function WorkSpaceDetailCtrl:headBtnClick(id)
  id = id or this:GetClientID()
  local data = self.model:GetMemberData()
  if data[id] and data[id].uin and data[id].uin > 0 then
    local interface = GetInst("WorkSpaceInterface")
    interface:RememberOpenList()
    if interface:GetMyViewType() == 1 then
      interface:CloseWorkSpace()
    end
    OpenNewPlayerCenter(data[id].uin)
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

function WorkSpaceDetailViewMapList_tableCellAtIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  local index = idx + 1
  local data = self.model:GetMapListData()
  local num = self.model:GetCurShowMapNum()
  if index == num - 3 then
    GetInst("WorkSpaceDataManager"):ReqMapList(self.model:GetWorkSpaceId())
  end
  return self.view:UpdateMapListCell(tableview, data[index], index, self.model:GetViewType())
end

function WorkSpaceDetailViewMapList_numberOfCellsInTableView(tableview)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  return self.model:GetCurShowMapNum()
end

function WorkSpaceDetailViewMapList_tableCellSizeForIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  local viewType = self.model:GetViewType()
  local tmpSize = self.define.mapCellSize[viewType]
  return 0, 0, tmpSize[1], tmpSize[2]
end

function WorkSpaceDetailViewMapList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function WorkSpaceDetailViewMemberList_tableCellAtIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  local index = idx + 1
  local data = self.model:GetMemberData()
  local num = self.model:GetCurShowMemberNum()
  if index == num - 3 then
    GetInst("WorkSpaceDataManager"):ReqMemberList(self.model:GetWorkSpaceId())
  end
  return self.view:UpdateMemberListCell(tableview, data[index], index, self.model:GetViewType())
end

function WorkSpaceDetailViewMemberList_numberOfCellsInTableView(tableview)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  return self.model:GetCurShowMemberNum()
end

function WorkSpaceDetailViewMemberList_tableCellSizeForIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceDetail")
  local viewType = self.model:GetViewType()
  local tmpSize = self.define.memberCellSize[viewType]
  return 0, 0, tmpSize[1], tmpSize[2]
end

function WorkSpaceDetailViewMemberList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

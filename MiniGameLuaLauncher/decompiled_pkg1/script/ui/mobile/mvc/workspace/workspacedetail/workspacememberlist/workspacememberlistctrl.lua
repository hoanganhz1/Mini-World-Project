local WorkSpaceMemberListCtrl = Class("WorkSpaceMemberListCtrl", ClassList.UIBaseCtrl)

function WorkSpaceMemberListCtrl:Create(param)
  return ClassList.WorkSpaceMemberListCtrl.new(param)
end

function WorkSpaceMemberListCtrl:Init(param)
end

function WorkSpaceMemberListCtrl:Start()
  print("function [WorkSpaceMemberListCtrl:Start] called!!!")
  self.define.listView = {
    [1] = {1090, 480},
    [2] = {1056, 530}
  }
  self.define.cellSize = {
    [1] = {1090, 111},
    [2] = {1056, 111}
  }
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceMemberListCtrl:Refresh()
  print("[WorkSpaceMemberListCtrl:Refresh] called!!!!")
  local viewType = self.model:GetViewType()
  self.view:AdjustView(viewType)
  self:UpdateListView()
  self:UpdateRedTag()
end

function WorkSpaceMemberListCtrl:UpdateListView(oldNum)
  local num = self.model:GetMemberListNum()
  self.model:SetCurShowMemberNum(num)
  self.view:UpdateListView(self.model:GetViewType(), num, oldNum, self.model:GetIncomingParam().curOffset)
  self.model:GetIncomingParam().curOffset = nil
end

function WorkSpaceMemberListCtrl:UpdateRedTag()
  local num = self.model:GetRequestListNum()
  self.view:UpdateRedTag(0 ~= num)
end

function WorkSpaceMemberListCtrl:GetMemberListCurOffset()
  return self.view:GetListCurOffset()
end

function WorkSpaceMemberListCtrl:CloseBtnClicked()
  self.interface:CloseOpenList()
end

function WorkSpaceMemberListCtrl:ClickInviteBtn()
  GetInst("UIManager"):Open("WorkSpaceInvite", self.model:GetIncomingParam())
end

function WorkSpaceMemberListCtrl:ClinkCheckBtn()
  GetInst("UIManager"):Open("WorkSpaceApplyList", self.model:GetIncomingParam())
end

function WorkSpaceMemberListCtrl:ClickDelBtn(id)
  id = id or this:GetClientID()
  local data = self.model:GetMemberData()
  local ret = self.interface:OpenDialog(WORKSPACE_DIALOGS_TYPE.CONFIRM_DELETE_MEMBER, {
    memberData = data[id]
  })
  if ret == "ok" then
    GetInst("WorkSpaceDataManager"):ReqKickMember(data[id].uin)
  end
end

function WorkSpaceMemberListCtrl:headBtnClick(id)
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

function WorkSpaceMemberListView_tableCellAtIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceMemberList")
  local index = idx + 1
  local data = self.model:GetMemberData()
  local num = self.model:GetCurShowMemberNum()
  if index == num - 3 then
    GetInst("WorkSpaceDataManager"):ReqMemberList(self.model:GetWorkSpaceId())
  end
  return self.view:UpdateListViewCell(tableview, data[index], self.model:GetViewType(), index)
end

function WorkSpaceMemberListView_numberOfCellsInTableView(tableview)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceMemberList")
  return self.model:GetCurShowMemberNum()
end

function WorkSpaceMemberListView_tableCellSizeForIndex(tableview, idx)
  local self = GetInst("UIManager"):GetCtrl("WorkSpaceMemberList")
  local viewType = self.model:GetViewType()
  local tmpSize = self.define.cellSize[viewType]
  return 0, 0, tmpSize[1], tmpSize[2]
end

function WorkSpaceMemberListView_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

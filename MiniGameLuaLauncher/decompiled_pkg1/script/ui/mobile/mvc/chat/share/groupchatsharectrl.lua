local GroupChatShareCtrl = Class("GroupChatShareCtrl", ClassList.UIBaseCtrl)

function GroupChatShareCtrl:Create(param)
  return ClassList.GroupChatShareCtrl.new(param)
end

function GroupChatShareCtrl:Init(param)
  self.define.maxGroupNum = 100
  self.define.groupHeight = 115
  self.define.groupSpacingY = 115
  self.define.groupListHeight = 448
  self.define.memberStr = 31025
end

function GroupChatShareCtrl:Start()
  self.view:InitGroupList()
end

function GroupChatShareCtrl:Refresh()
  local title = MiniWorksShareMapFrame_GetTitle()
  self.view:SetTitle(title)
  local groupData = deep_copy_table(GetGroupListData())
  self.model.data.groupList = groupData
  self.view:UpdateGroupList(groupData)
end

function GroupChatShareCtrl:Reset()
end

function GroupChatShareCtrl:ShareBtnClicked()
  statisticsGameEvent(1901, "%s", "fx_group", "%s", GetShareScene(), "%s", GetShareModelId())
  local shareParam = t_share_data:GetMiniShareParameters()
  local shareData = JSON:encode(shareParam)
  local groupIndex = this:GetParentFrame():GetClientID()
  local groupData = self.model.data.groupList
  local groupId = groupData[groupIndex].groupid
  self.view:DisableShareBtn(groupIndex)
  self:ReqShare(groupId, shareData)
  GetInst("UserTaskInterface"):UserTaskEventReport("ShareMaps", 1)
end

function GroupChatShareCtrl:ReqShare(groupId, shareData)
  local tShareParams = t_share_data:GetMiniShareParameters()
  local text = ""
  if tShareParams.shareType == t_share_data.ShareType.TEXT then
    text = tShareParams.content
  end
  ReqSendGroupChatMessage(groupId, text, shareData, "ShareMsg")
end

function GroupChatShareCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  t_share_data:ShowNextRewardDisplay()
end

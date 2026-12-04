local MemberListView = Class("MemberListView", ClassList.UIBaseView)

function MemberListView:Create(param)
  return ClassList.MemberListView.new(param)
end

function MemberListView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  local currRootNode = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(currRootNode, Size_RelationType)
end

function MemberListView:InitView(pctrl)
  local cnt = self.widgets.playerList:numChildren()
  for idx = 1, cnt do
    local item = self.widgets.playerList:getChildAt(idx - 1)
    if item and item:getChild("inviteBtn") then
      local inviteBtn = item:getChild("inviteBtn")
      GetInst("MiniUIEventDispatcher"):addEventListener(inviteBtn, UIEventType_Click, function(obj, context)
        if pctrl and pctrl.InviteOnClick then
          pctrl:InviteOnClick(obj, context)
        end
      end)
    end
  end
  self.widgets.playerList:setVirtual()
  self.widgets.playerList:setNumItems(0)
end

function MemberListView:SetNumItems(count)
  self.widgets.playerList:setNumItems(count)
end

function MemberListView:ReloadPlayerList()
  self.widgets.playerList:refreshVirtualList()
end

function MemberListView:PlayerListItemRenderer(item, playerinfo)
  local headName = item:getChild("name")
  if headName and playerinfo.nickName then
    headName:setText(playerinfo.nickName)
  end
  local inviteBtn = item:getChild("inviteBtn")
  if inviteBtn ~= nil then
    if playerinfo.status == self.define.mstatus.notInit then
      inviteBtn:setVisible(true)
    else
      inviteBtn:setVisible(false)
      local rejectTitle = item:getChild("rejectTitle")
      if rejectTitle then
        local statusText = self.define.statusText[playerinfo.status]
        if statusText then
          rejectTitle:setText(statusText)
        end
      end
    end
  end
  local isHeadAvt = 0
  if isAbroadEvn() then
    isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(playerinfo.customjson)
  elseif playerinfo.customjson ~= nil and 0 < #playerinfo.customjson then
    isHeadAvt = tonumber(playerinfo.customjson)
  end
  local headIcon = item:getChild("head")
  HeadCtrl:SetPlayerHeadIcoByUin(headIcon, playerinfo.uin, playerinfo.model, playerinfo.accountSkinID, isHeadAvt)
end

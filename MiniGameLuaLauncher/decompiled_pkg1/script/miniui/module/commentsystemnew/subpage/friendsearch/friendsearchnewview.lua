local FriendSearchNewView = Class("FriendSearchNewView", ClassList.UIBaseView)

function FriendSearchNewView:Create(param)
  return ClassList.FriendSearchNewView.new(param)
end

function FriendSearchNewView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3501)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function FriendSearchNewView:InitUI()
  self.widgets.nort:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noroom.png")
end

function FriendSearchNewView:ShowNoResult(isVisible)
  self.widgets.nort:setVisible(isVisible)
end

function FriendSearchNewView:RenderListItem(itemIdx, itemObj, friendInfo)
  self:SetHeadImg(itemIdx, itemObj, friendInfo)
  self:SetFriendInfo(itemIdx, itemObj, friendInfo)
end

function FriendSearchNewView:SetHeadImg(itemIdx, itemObj, friendInfo)
  pcall(function()
    local headImg = itemObj:getChild("head_img")
    HeadCtrl:SetPlayerHeadIcoByUin(headImg, friendInfo.uin, friendInfo.headmodel, friendInfo.headskin, friendInfo.HasAvatar)
  end)
end

function FriendSearchNewView:SetFriendInfo(itemIdx, itemObj, friendInfo)
  local nameLbl = itemObj:getChild("name_lbl")
  local mcodeLbl = itemObj:getChild("minicode_lbl")
  nameLbl:setText(friendInfo.name)
  mcodeLbl:setText(GetS(359) .. friendInfo.uin)
end

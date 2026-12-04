local FriendSearchView = Class("FriendSearchView", ClassList.UIBaseView)

function FriendSearchView:Create(param)
  return ClassList.FriendSearchView.new(param)
end

function FriendSearchView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3501)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function FriendSearchView:InitUI()
  self.widgets.nort:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noroom.png")
end

function FriendSearchView:ShowNoResult(isVisible)
  self.widgets.nort:setVisible(isVisible)
end

function FriendSearchView:RenderListItem(itemIdx, itemObj, friendInfo)
  self:SetHeadImg(itemIdx, itemObj, friendInfo)
  self:SetFriendInfo(itemIdx, itemObj, friendInfo)
end

function FriendSearchView:SetHeadImg(itemIdx, itemObj, friendInfo)
  pcall(function()
    local headImg = itemObj:getChild("head_img")
    HeadCtrl:SetPlayerHeadIcoByUin(headImg, friendInfo.uin, friendInfo.headmodel, friendInfo.headskin, friendInfo.HasAvatar)
  end)
end

function FriendSearchView:SetFriendInfo(itemIdx, itemObj, friendInfo)
  local nameLbl = itemObj:getChild("name_lbl")
  local mcodeLbl = itemObj:getChild("minicode_lbl")
  nameLbl:setText(friendInfo.name)
  mcodeLbl:setText(GetS(359) .. friendInfo.uin)
end

local view = Class("activityWholeCreateRankView", ClassList.UIBaseView)
local defaultPath = "ui/mobile/texture0/bigtex/bg_01.png"
local bgUrl = defaultPath

function view:Create(param)
  return ClassList[self.className].new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(1000)
end

function view:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.share_btn = self.root:getChild("share_btn")
  widgets.close_btn = self.root:getChild("close_btn")
  widgets.rank_list = self.root:getChild("rank_list")
end

function view:OnStart()
  self:RestView()
end

function view:SetRankNum(num)
  self.widgets.rank_list:setNumItems(num)
end

function view:RankListRender(item, idx)
  local rankGameObject = {}
  rankGameObject.ctrl = item:getController("rankeType")
  rankGameObject.name_txt = item:getChild("name_txt")
  rankGameObject.map_loader = item:getChild("map_loader")
  rankGameObject.map_name_txt = item:getChild("map_name_txt")
  rankGameObject.vote_num_txt = item:getChild("vote_num_txt")
  rankGameObject.vote_rank_txt = item:getChild("vote_rank_txt")
  rankGameObject.head_loader = item:getChild("head_loader")
  local mapInfo = activity_whole_create_cfg.voteRank[idx]
  local roleInfo = activity_whole_create_cfg.roleInfo[idx]
  if not roleInfo or not mapInfo then
    return
  end
  local roleDetailInfo = roleInfo.RoleInfo
  if not roleDetailInfo then
    return
  end
  local ctrlIndex = idx - 1
  ctrlIndex = 3 < ctrlIndex and 3 or ctrlIndex
  rankGameObject.ctrl:setSelectedIndex(ctrlIndex)
  rankGameObject.name_txt:setText(roleDetailInfo.NickName)
  rankGameObject.map_name_txt:setText(mapInfo.name)
  rankGameObject.vote_num_txt:setText(mapInfo.upvote)
  rankGameObject.vote_rank_txt:setText(idx)
  if not self.define.mapData then
    return
  end
  local mapData = self.define.mapData[idx]
  if mapData then
    LoadSetMapThumbnail(mapData.map_info, rankGameObject.map_loader)
  else
    rankGameObject.map_loader:setURL(mapservice.thumbnailDefaultTexture)
  end
  if roleInfo.header2 and roleInfo.header2.url then
    HeadCtrl:SetPlayerHead(rankGameObject.head_loader, 1, roleInfo.header2.url)
  else
    HeadCtrl:SetPlayerHeadByUin(rankGameObject.head_loader, roleInfo.uin, roleDetailInfo.head_id, roleDetailInfo.SkinID, roleDetailInfo.HasAvatar)
  end
  return rankGameObject
end

function view:OnOpenShare()
  self.widgets.close_btn:setVisible(false)
  self.widgets.share_btn:setVisible(false)
end

function view:RestView()
  self.widgets.close_btn:setVisible(true)
  self.widgets.share_btn:setVisible(true)
end

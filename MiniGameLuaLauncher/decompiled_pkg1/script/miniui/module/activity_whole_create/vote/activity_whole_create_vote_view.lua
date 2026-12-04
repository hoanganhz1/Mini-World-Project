local view = Class("activityWholeCreateVoteView", ClassList.UIBaseView)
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
  widgets.time_txt = self.root:getChild("time_txt")
  widgets.share_btn = self.root:getChild("share_btn")
  widgets.close_btn = self.root:getChild("close_btn")
  widgets.goto_btn = self.root:getChild("goto_btn")
  widgets.goto_btn_txt = widgets.goto_btn:getChildByPath("titleTxt")
  widgets.map_list = self.root:getChild("map_list")
  widgets.rule_btn = self.root:getChild("rule_btn")
  widgets.find_input = self.root:getChild("find_input")
  widgets.reward_list = self.root:getChild("reward_list")
  widgets.title_txt = self.root:getChild("title_txt")
  widgets.goto_btn_lock = self.root:getChild("goto_btn_lock")
  widgets.goto_btn_lock_txt = widgets.goto_btn_lock:getChildByPath("titleTxt")
  widgets.bgImg = self.root:getChild("bgImg")
  widgets.bgLoader = self.root:getChild("bgLoader")
  widgets.input_tip_txt = self.root:getChild("input_tip_txt")
  widgets.search_btn = self.root:getChild("search_btn")
  widgets.rank_btn = self.root:getChild("rank_btn")
  widgets.vote_tip_txt = self.root:getChild("vote_tip_txt")
  widgets.vote_num_txt = self.root:getChild("vote_num_txt")
  local headItem1 = self.root:getChild("headItem1")
  widgets.headItemHead1 = headItem1:getChildByPath("img")
  widgets.headItemName1 = headItem1:getChildByPath("nick_name_txt")
  widgets.headItemVote1 = headItem1:getChildByPath("vote_num_txt")
  local headItem2 = self.root:getChild("headItem2")
  widgets.headItemHead2 = headItem2:getChildByPath("img")
  widgets.headItemName2 = headItem2:getChildByPath("nick_name_txt")
  widgets.headItemVote2 = headItem2:getChildByPath("vote_num_txt")
  local headItem3 = self.root:getChild("headItem3")
  widgets.headItemHead3 = headItem3:getChildByPath("img")
  widgets.headItemName3 = headItem3:getChildByPath("nick_name_txt")
  widgets.headItemVote3 = headItem3:getChildByPath("vote_num_txt")
  widgets.map_list:setVirtual()
end

function view:SetShowMapNum(num)
  if not tolua.isnull(self.widgets.map_list) then
    self.widgets.map_list:setNumItems(num)
  end
end

function view:MapItemRender(item, idx)
  local imgLoader = item:getChild("imgLoader")
  local mapNameTxt = item:getChild("mapNameTxt")
  local uinTxt = item:getChild("uinTxt")
  local likeBtn = item:getChild("likeBtn")
  local mapItem_btn = item:getChild("mapItem_btn")
  local share_btn = item:getChild("share_btn")
  local likeNumTxt = likeBtn:getChildByPath("likeNumTxt")
  local likeImg = likeBtn:getChildByPath("likeImg")
  local canLikeImg = likeBtn:getChildByPath("canLikeImg")
  local canLikeNumTxt = likeBtn:getChildByPath("canLikeNumTxt")
  local tip_img = item:getChild("tip_img")
  local renderData = self.define.showMapData[idx]
  local mapIdInfo = activity_whole_create_cfg.mapIdInfo[idx]
  for i, v in pairs(activity_whole_create_cfg.mapIdInfo) do
    if tostring(v.mapId) == tostring(renderData.map_info.owid) then
      mapIdInfo = v
      break
    end
  end
  local canShowTip = tonumber(renderData.map_info.owid) == activity_whole_create_cfg.tipMapId
  mapNameTxt:setText(renderData.map_name)
  uinTxt:setText(renderData.map_info.author_name)
  imgLoader:setURL(mapservice.thumbnailDefaultTexture)
  likeNumTxt:setText(mapIdInfo.upvote or "0")
  canLikeNumTxt:setText(mapIdInfo.upvote or "0")
  likeImg:setVisible(mapIdInfo.isUpVote)
  likeNumTxt:setVisible(mapIdInfo.isUpVote)
  canLikeImg:setVisible(not mapIdInfo.isUpVote)
  canLikeNumTxt:setVisible(not mapIdInfo.isUpVote)
  tip_img:setVisible(canShowTip)
  LoadSetMapThumbnail(renderData.map_info, imgLoader)
  if not item:getName() or not tonumber(item:getName()) then
    local function clickMapItem()
      if self.define.RefreshTime and os.time() - self.define.RefreshTime <= 0.1 then
        return
      end
      print("\231\130\185\229\135\187\228\186\134\229\156\176\229\155\190")
      local itemIndex = tonumber(item:getName())
      local renderData = self.define.showMapData[itemIndex]
      local mapId = renderData.map_info.owid
      ShowMiniWorksMapDetailByMapID(mapId)
      activity_whole_create_cfg.tipMapId = nil
      self:SetShowMapNum(#self.define.showMapData)
    end
    
    local function clickLike()
      print("\231\130\185\229\135\187\228\186\134\229\150\156\230\172\162")
      local itemIndex = tonumber(item:getName())
      if self.define.lastVote > 0 then
        local eventMgr = GetInst("eventMgr")
        eventMgr:dispatch(EnumGameEvent.WholeCreate_VoteSuccess)
        mapIdInfo = activity_whole_create_cfg.mapIdInfo[itemIndex]
        activity_whole_create_service:ReqUpVote(mapIdInfo.wid)
      else
        ShowGameTips(GetS(55248), nil, nil, nil, nil, true)
      end
      if tonumber(activity_whole_create_cfg.tipMapId) == tonumber(mapIdInfo.mapId) then
        activity_whole_create_cfg.tipMapId = nil
        self:SetShowMapNum(#self.define.showMapData)
      else
        threadpool:delay(5, function()
          if GetInst("MiniUIManager"):IsShown("activityWholeCreateVoteAutoGen") then
            activity_whole_create_cfg.tipMapId = nil
            self:SetShowMapNum(#self.define.showMapData)
          end
        end)
      end
    end
    
    local function clickShare()
      print("\231\130\185\229\135\187\228\186\134\229\136\134\228\186\171\229\156\176\229\155\190")
      local itemIndex = tonumber(item:getName())
      local ctrl = GetInst("MiniUIManager"):GetCtrl("activityWholeCreateVote")
      ctrl:openShare(itemIndex)
      activity_whole_create_cfg.tipMapId = nil
      self:SetShowMapNum(#self.define.showMapData)
    end
    
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    MiniUIEventDispatcher:addEventListener(mapItem_btn, UIEventType_Click, clickMapItem)
    MiniUIEventDispatcher:addEventListener(likeBtn, UIEventType_Click, clickLike)
    MiniUIEventDispatcher:addEventListener(share_btn, UIEventType_Click, clickShare)
  end
end

function view:setRewardNum(num)
  if not tolua.isnull(self.widgets.reward_list) then
    self.widgets.reward_list:setNumItems(num)
  end
end

function view:RewardItemRender(item, idx)
  local img = item:getChild("img")
  local renderData = self.define.rewardCfg[idx]
  img:setTexture(MiniuiGetItemIconTexture(renderData.itemId))
end

function view:RewardItemClick(item, idx)
  local renderData = self.define.rewardCfg[idx]
  SetMTipsInfo(-1, item:getName(), false, renderData.itemId)
  UpdateMTipsPosForMiniUINode(item)
end

function view:SetRankHeadItem()
  local roleInfo = activity_whole_create_cfg.roleInfo
  local voteInfo = activity_whole_create_cfg.voteRank
  if #activity_whole_create_cfg.roleInfo < 3 or #activity_whole_create_cfg.voteRank < 3 then
    return
  end
  for i = 1, 3 do
    local RoleInfo = roleInfo[i].RoleInfo
    local voteInfo = voteInfo[i]
    local uin = roleInfo[i].uin
    HeadCtrl.otherHeadInfo = {}
    if roleInfo[i].header2 and roleInfo[i].header2.url then
      HeadCtrl:SetPlayerHead(self.widgets["headItemHead" .. i], 1, roleInfo[i].header2.url)
    else
      HeadCtrl:SetPlayerHeadByUin(self.widgets["headItemHead" .. i], uin, RoleInfo.head_id, RoleInfo.SkinID, RoleInfo.HasAvatar)
    end
    if roleInfo[i].RoleInfo and self.widgets["headItemName" .. i] and not tolua.isnull(self.widgets["headItemName" .. i]) then
      self.widgets["headItemName" .. i]:setText(RoleInfo.NickName)
    end
    if voteInfo and not tolua.isnull(self.widgets["headItemName" .. i]) then
      self.widgets["headItemVote" .. i]:setText(voteInfo.upvote)
    end
  end
end

function view:SetTime(timeTxt)
  if timeTxt and not tolua.isnull(self.widgets.time_txt) then
    self.widgets.time_txt:setText(timeTxt)
  end
end

function view:SetTitle(titleTxt)
  if titleTxt and not tolua.isnull(self.widgets.title_txt) then
    self.widgets.title_txt:setText(titleTxt)
  end
end

function view:SetGotoTxt(gotoTxt)
  if gotoTxt and not tolua.isnull(self.widgets.goto_btn_txt) then
    self.widgets.goto_btn_txt:setText(gotoTxt)
    self.widgets.goto_btn_lock_txt:setText(gotoTxt)
  end
end

function view:GetFindTxtInput()
  return self.widgets.find_input:getText()
end

function view:RefreshBg()
  if tolua.isnull(self.widgets.bgLoader) or tolua.isnull(self.widgets.bgImg) or tolua.isnull(self.widgets.bgLoader) then
    return
  end
  self.widgets.bgLoader:setVisible(bgUrl ~= defaultPath)
  self.widgets.bgImg:setVisible(bgUrl == defaultPath)
  self.widgets.bgLoader:setURL(bgUrl)
end

function view:SetBg(url)
  print("set bg url is", url)
  if url ~= "" then
    bgUrl = url
    self:RefreshBg()
  end
end

function view:OnStart()
  self:RefreshBg()
  self.widgets.goto_btn:setVisible(false)
end

function view:SetInputTipShow(isShow)
  self.widgets.input_tip_txt:setVisible(isShow)
end

function view:OnShow()
end

function view:SetVoteLimit(num)
  if tolua.isnull(self.widgets.vote_tip_txt) then
    return
  end
  self.widgets.vote_tip_txt:setText(GetS(55233))
end

function view:SetVoteLast(lastNum)
  if tolua.isnull(self.widgets.vote_num_txt) then
    return
  end
  self.widgets.vote_num_txt:setText(string.format("%s%s", GetS(55232), lastNum))
end

function view:SetTaskCanReceive(canReceive)
  if not tolua.isnull(self.widgets.goto_btn) then
    self.widgets.goto_btn:setVisible(canReceive)
    self.widgets.goto_btn_lock:setVisible(not canReceive)
  end
end

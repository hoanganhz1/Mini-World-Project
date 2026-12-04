local activity_douluo_rankingCtrl = Class("activity_douluo_rankingCtrl", ClassList.UIBaseCtrl)

function activity_douluo_rankingCtrl:Create(param)
  return ClassList.activity_douluo_rankingCtrl.new(param)
end

function activity_douluo_rankingCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_rankingCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local edge = UIFrameMgr:GetScreenEdge()
  if 0 < edge then
    local pos = self.view.widgets.btn_shop:getPosition()
    self.view.widgets.btn_shop:setPosition(pos.x - edge, pos.y)
  end
end

function activity_douluo_rankingCtrl:Refresh()
  self.super:Refresh()
  self.mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  self.config_rank = GetInst("ActivityDouluoManager").config_rank
  self.config_badge = GetInst("ActivityDouluoManager").config_badge
  self.view.widgets.list_player:setNumItems(0)
  self:setConfigView()
  self.rankData = {}
  self.rankType = 1
  self:switchPage()
  standReportEvent("9814", "MINI_DOULUO_ALL_PEOPLE", "-", "view")
end

function activity_douluo_rankingCtrl:refreshViewByMain()
  self.mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  self:setConfigView()
  self:setSelfItemView()
end

function activity_douluo_rankingCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_rankingCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_rankingCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_rankingAutoGen", true)
end

function activity_douluo_rankingCtrl:Btn_shopClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenShop()
end

function activity_douluo_rankingCtrl:Btn_tab01Click(obj, context)
  self.view.widgets.btn_tab01:setSelected(true)
  self.view.widgets.btn_tab02:setSelected(false)
  self.view.widgets.title_info04:setText(GetS(103377))
  if self.rankType == 1 then
    return
  end
  local plane = self.view.widgets.list_player:getScrollPane()
  if plane and plane:getScrollingPosY() > 0 then
    plane:setPosY(0)
  end
  self.rankType = 1
  self:switchPage()
  standReportEvent("9814", "MINI_DOULUO_ALL_PEOPLE", "TabButton", "click", {standby1 = 0})
end

function activity_douluo_rankingCtrl:Btn_tab02Click(obj, context)
  self.view.widgets.btn_tab01:setSelected(false)
  self.view.widgets.btn_tab02:setSelected(true)
  self.view.widgets.title_info04:setText(GetS(55077))
  if self.rankType == 2 then
    return
  end
  local plane = self.view.widgets.list_player:getScrollPane()
  if plane and plane:getScrollingPosY() > 0 then
    plane:setPosY(0)
  end
  self.rankType = 2
  self:switchPage()
  standReportEvent("9814", "MINI_DOULUO_ALL_PEOPLE", "TabButton", "click", {standby1 = 1})
end

function activity_douluo_rankingCtrl:switchPage()
  if not self.rankData[self.rankType] then
    self:getServerData(self.rankType)
  else
    self:setRankMsgView()
  end
end

function activity_douluo_rankingCtrl:Btn_goClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_ALL_PEOPLE", "GoButton", "click")
  if self.config_badge and self.mainMsg then
    local mapId = self.config_badge[self.mainMsg.badge_info.level].mapID
    threadpool:work(function()
      ReqMapInfo({mapId}, function(maps)
        EnterMap(maps, nil, function(ret)
          if not ret then
            ShowGameTips(GetS(35888))
          else
            GetInst("ActivityDouluoManager").rankMapId = tonumber(mapId)
            GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
            GetInst("MiniUIManager"):CloseUI("activity_douluo_rankingAutoGen", true)
            GetInst("ActivityDouluoManager"):SetBackUI(304)
          end
        end)
      end)
    end)
  end
end

function activity_douluo_rankingCtrl:List_playerItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local btn_addFriend = item:getChild("btn_addfriends")
  local frame_head = item:getChild("frame_head")
  self:RemoveListener(btn_addFriend)
  self:RemoveListener(frame_head)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_addFriend, UIEventType_Click, function(obj, context)
    local rankingCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_ranking")
    if rankingCtrl and rankingCtrl.rankData and rankingCtrl.rankData[rankingCtrl.rankType] and rankingCtrl.rankData[rankingCtrl.rankType].rank then
      local rankData = rankingCtrl.rankData[rankingCtrl.rankType].rank[idx + 1]
      if rankData then
        AddUinAsFriend(rankData.uid)
      end
    end
    standReportEvent("9814", "MINI_DOULUO_ALL_PEOPLE", "AddButton", "click")
  end)
  btn_addFriend:setCustomData({
    key = tonumber(key)
  })
  key = GetInst("MiniUIEventDispatcher"):addEventListener(frame_head, UIEventType_Click, function(obj, context)
    local rankingCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_ranking")
    if rankingCtrl and rankingCtrl.rankData and rankingCtrl.rankData[rankingCtrl.rankType] and rankingCtrl.rankData[rankingCtrl.rankType].rank then
      local rankData = rankingCtrl.rankData[rankingCtrl.rankType].rank[idx + 1]
      if rankData and AccountManager:getUin() ~= tonumber(rankData.uid) then
        SearchPlayerByUin(tonumber(rankData.uid))
      end
    end
  end)
  frame_head:setCustomData({
    key = tonumber(key)
  })
end

function activity_douluo_rankingCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function activity_douluo_rankingCtrl:getServerData(rankType)
  local call_back
  if rankType == 1 then
    call_back = self.rankDataCalBack1
  elseif rankType == 2 then
    call_back = self.rankDataCalBack2
  end
  threadpool:work(function()
    local params = {
      mapId = self.config_rank[rankType].id
    }
    GetInst("ActivityDouluoService"):ReqRankingData(params, self:handler(self, call_back))
  end)
end

function activity_douluo_rankingCtrl:setConfigView()
  if self.mainMsg and self.config_badge then
    self.view.widgets.lable_score:setText(string.format(GetS(103379), self.mainMsg.badge_info.score))
    self.view.widgets.lable_money:setText(tostring(self.mainMsg.exchange_num))
    local score_rewards = self.config_badge[self.mainMsg.badge_info.level].score_rewards
    self.view.widgets.lable_winDesc:setText(string.format(GetS(103384), score_rewards[1].score, score_rewards[1].items[1].num))
    if score_rewards[2].score >= 0 then
      self.view.widgets.lable_failDesc:setText(string.format(GetS(103385), score_rewards[2].score, score_rewards[2].items[1].num))
    else
      self.view.widgets.lable_failDesc:setText(string.format(GetS(103386), score_rewards[2].score, score_rewards[2].items[1].num))
    end
    self.view.widgets.lable_limitDay:setText(string.format(GetS(103407), self.mainMsg.daily_max_limit, GetInst("ActivityDouluoManager").config_parse.daily_max_limit))
    self.view.widgets.img_level:setURL("items/icon" .. tostring(16000 + self.mainMsg.badge_info.level - 1) .. ".png")
    self.view.widgets.lable_name:setText(GetS(self.mainMsg.badge_info.level + 55064))
    GetInst("RoomService"):ReqMapSupportQuickupRent(tonumber(self.config_badge[self.mainMsg.badge_info.level].mapID))
    self.view.widgets.nextRefreshTips:setText(GetS(55076, GetInst("ActivityDouluoManager"):calculateRefreshTime()))
  end
end

function activity_douluo_rankingCtrl:setRankMsgView()
  if not self.rankData[self.rankType] then
    return
  end
  if not tolua.isnull(self.view.widgets.list_player) then
    local len = #self.rankData[self.rankType].rank
    self.view.widgets.list_player:setNumItems(len)
    local nodeItem
    for i = 1, len do
      nodeItem = self.view.widgets.list_player:getChildAt(i - 1)
      self.rankData[self.rankType].rank[i].rank = i
      self:setListItemView(nodeItem, self.rankData[self.rankType].rank[i])
    end
  end
  self:setSelfItemView()
end

function activity_douluo_rankingCtrl:setSelfItemView()
  if not self.rankData[self.rankType] or not GetInst("MiniUIManager"):GetCtrl("activity_douluo_ranking") then
    return
  end
  local c1 = self.view.widgets.self_item:getController("c1")
  local c2 = self.view.widgets.self_item:getController("c2")
  local c3 = self.view.widgets.self_item:getController("c3")
  c2:setSelectedIndex(self.rankType - 1)
  c3:setSelectedIndex(1)
  local bg_loader = self.view.widgets.self_item:getChild("loader_nobg")
  bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_board_list_self.png")
  local lable_rank = self.view.widgets.self_item:getChild("n13")
  local img_rank = self.view.widgets.self_item:getChild("img_rank")
  if self.rankData[self.rankType].self.rank > 100 or self.rankData[self.rankType].self.rank < 0 then
    lable_rank:setText(GetS(103145))
    c1:setSelectedIndex(1)
  elseif self.rankData[self.rankType].self.rank > 3 then
    lable_rank:setText(tostring(self.rankData[self.rankType].self.rank))
    c1:setSelectedIndex(1)
  elseif self.rankData[self.rankType].self.rank > 0 then
    c1:setSelectedIndex(0)
    img_rank:getController("c1"):setSelectedIndex(self.rankData[self.rankType].self.rank - 1)
  end
  local title_name = self.view.widgets.self_item:getChild("title_name")
  title_name:setText(AccountManager:getNickName())
  local headIndex = AccountManager:getRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  local loader_head = self.view.widgets.self_item:getChildByPath("frame_head.headicon")
  local loader_headframes = self.view.widgets.self_item:getChildByPath("frame_head.headframe")
  loader_head:setURL("ui/roleicons/" .. headIndex .. ".png")
  local head_frame_id_ = getkv("head_frame_id")
  if head_frame_id_ and 0 < head_frame_id_ then
    setUIObjectHeadPic(loader_headframes, head_frame_id_)
  end
  local title_info = self.view.widgets.self_item:getChild("title_info")
  if self.rankType == 1 then
    title_info:setText(tostring(self.rankData[self.rankType].self.value))
  else
    title_info:setText(tostring(self.rankData[self.rankType].self.value % 100000))
    local img_level = self.view.widgets.self_item:getChild("img_level")
    img_level:setURL("items/icon" .. tostring(16000 + self.mainMsg.badge_info.level - 1) .. ".png")
  end
end

function activity_douluo_rankingCtrl:setListItemView(nodeItem, rankData)
  if not GetInst("MiniUIManager"):GetCtrl("activity_douluo_ranking") then
    return
  end
  local c1 = nodeItem:getController("c1")
  local c2 = nodeItem:getController("c2")
  local c3 = nodeItem:getController("c3")
  c2:setSelectedIndex(self.rankType - 1)
  if AccountManager:getUin() == tonumber(rankData.uid) or IsMyFriend(tonumber(rankData.uid)) then
    c3:setSelectedIndex(1)
  else
    c3:setSelectedIndex(0)
  end
  local lable_rank = nodeItem:getChild("n13")
  local img_rank = nodeItem:getChild("img_rank")
  if rankData.rank > 100 or 0 > rankData.rank then
    lable_rank:setText(GetS(103145))
    c1:setSelectedIndex(1)
  elseif rankData.rank > 3 then
    lable_rank:setText(tostring(rankData.rank))
    c1:setSelectedIndex(1)
  elseif 0 < rankData.rank then
    c1:setSelectedIndex(0)
    img_rank:getController("c1"):setSelectedIndex(rankData.rank - 1)
  end
  local title_name = nodeItem:getChild("title_name")
  title_name:setText(rankData.profile.rolename)
  local loader_head = nodeItem:getChildByPath("frame_head.headicon")
  local loader_headframes = nodeItem:getChildByPath("frame_head.headframe")
  loader_head:setURL("ui/roleicons/" .. rankData.profile.portrait .. ".png")
  setUIObjectHeadPic(loader_headframes, rankData.profile.headframe)
  local title_info = nodeItem:getChild("title_info")
  if self.rankType == 1 then
    title_info:setText(tostring(rankData.value))
  else
    title_info:setText(tostring(rankData.value % 100000))
    local img_level = nodeItem:getChild("img_level")
    local badge_level = math.floor(rankData.value / 100000)
    img_level:setURL("items/icon" .. tostring(16000 + badge_level - 1) .. ".png")
  end
  local bg_loader = nodeItem:getChild("loader_nobg")
  if rankData.rank == 1 then
    bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_board_list_first.png")
  elseif rankData.rank == 2 then
    bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_board_list_second.png")
  elseif rankData.rank == 3 then
    bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_board_list_third.png")
  else
    bg_loader:setURL("ui/mobile/texture0/bigtex/img_douluo_rank_board_list_n.png")
  end
end

function activity_douluo_rankingCtrl:rankDataCalBack1(ret)
  if ret and ret.ret and ret.ret == 0 then
    self.rankData[1] = ret.msg
    self:setRankMsgView()
  elseif not ret or ret.msg then
  end
end

function activity_douluo_rankingCtrl:rankDataCalBack2(ret)
  if ret and ret.ret and ret.ret == 0 then
    self.rankData[2] = ret.msg
    self:setRankMsgView()
  elseif not ret or ret.msg then
  end
end

function activity_douluo_rankingCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

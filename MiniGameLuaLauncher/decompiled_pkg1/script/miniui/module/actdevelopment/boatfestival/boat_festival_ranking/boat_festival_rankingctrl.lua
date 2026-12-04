local boat_festival_rankingCtrl = Class("boat_festival_rankingCtrl", ClassList.UIBaseCtrl)

function boat_festival_rankingCtrl:Create(param)
  return ClassList.boat_festival_rankingCtrl.new(param)
end

function boat_festival_rankingCtrl:Init(param)
  self.super:Init(param)
end

function boat_festival_rankingCtrl:Start()
  self.super:Start()
end

function boat_festival_rankingCtrl:Refresh()
  standReportEvent("9812", "BOAT_FESTIVAL_RANKING_LIST", "-", "view")
  self.super:Refresh()
  self.view:SetBg()
  self.rankData = {}
  self:switchToType2Page()
end

function boat_festival_rankingCtrl:Reset()
  self.super:Reset()
end

function boat_festival_rankingCtrl:FGUIHandleEvent(eventName)
end

function boat_festival_rankingCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("boat_festival_rankingAutoGen", true)
end

function boat_festival_rankingCtrl:switchToType1Page()
  self.view.controller_c1:setSelectedIndex(0)
  self.rankType = 1
  self.view.widgets.rankKey:setText(GetS(103140))
  self:SetRankingData(1, function(msg)
    self:SetListNum(#msg.rank)
    self:SetListItem(self.view.widgets.self_ranking, 0)
    if #msg.rank > 0 then
      self.view.widgets.list_ranking:scrollToView(0)
    end
  end)
end

function boat_festival_rankingCtrl:switchToType2Page()
  self.view.controller_c1:setSelectedIndex(1)
  self.rankType = 2
  self.view.widgets.rankKey:setText(GetS(103141))
  self:SetRankingData(2, function(msg)
    self:SetListNum(#msg.rank)
    self:SetListItem(self.view.widgets.self_ranking, 0)
    if #msg.rank > 0 then
      self.view.widgets.list_ranking:scrollToView(0)
    end
  end)
end

function boat_festival_rankingCtrl:Btn_type1Click(obj, context)
  standReportEvent("9812", "BOAT_FESTIVAL_RANKING_LIST", "TabButton", "click")
  self:switchToType1Page()
end

function boat_festival_rankingCtrl:Btn_type2Click(obj, context)
  standReportEvent("9812", "BOAT_FESTIVAL_RANKING_LIST", "TabButton", "click")
  self:switchToType2Page()
end

function boat_festival_rankingCtrl:List_rankingItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  self:SetListItem(item, idx + 1)
  self:SetListItem(self.view.widgets.self_ranking, 0)
end

function boat_festival_rankingCtrl:SetListNum(num)
  if not tolua.isnull(self.view.widgets.list_ranking) then
    self.view.widgets.list_ranking:setNumItems(num or 0)
  end
end

function boat_festival_rankingCtrl:SetListItem(item, idx)
  if tolua.isnull(item) then
    return
  end
  local c1 = item:getController("c1")
  local c2 = item:getController("c2")
  local text_ranking = item:getChild("title_Ranking")
  local btn_player = item:getChild("btn_player")
  local loader_head = btn_player:getChild("loader_head")
  local loader_headframes = btn_player:getChild("loader_headframes")
  local title_name = item:getChild("title_name")
  local title_no = item:getChild("title_no")
  local btn_addFriend = item:getChild("btn_addFriend")
  local msg = self.rankData[self.rankType]
  self:RemoveListener(btn_addFriend)
  self:RemoveListener(btn_player)
  local rankData = msg.rank[idx]
  if idx == 0 then
    rankData = msg.self
    c2:setSelectedIndex(4)
    btn_addFriend:setVisible(false)
    title_name:setText(AccountManager:getNickName())
    local headIndex = AccountManager:getRoleModel()
    local skinModel = AccountManager:getRoleSkinModel()
    if 0 < skinModel then
      local skinDef = RoleSkinCsv:get(skinModel)
      if skinDef ~= nil then
        headIndex = skinDef.Head
      end
    end
    loader_head:setURL("ui/roleicons/" .. headIndex .. ".png")
    local head_frame_id_ = getkv("head_frame_id")
    if head_frame_id_ and 0 < head_frame_id_ then
      setUIObjectHeadPic(loader_headframes, head_frame_id_)
    end
  elseif 0 < idx then
    rankData = msg.rank[idx]
    rankData.rank = idx
    rankData.uid = tonumber(rankData.uid)
    item:setCustomData(rankData.uid)
    btn_addFriend:setVisible(true)
    local isFriend = IsMyFriend(rankData.uid)
    btn_addFriend:setTouchable(not isFriend)
    btn_addFriend:setGrayed(isFriend)
    btn_addFriend:setVisible(rankData.uid ~= AccountManager:getUin())
    if not isFriend and rankData.uid ~= AccountManager:getUin() then
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_addFriend, UIEventType_Click, function(obj, context)
        standReportEvent("9812", "BOAT_FESTIVAL_RANKING_LIST", "AddButton", "click")
        AddUinAsFriend(rankData.uid)
      end)
      btn_addFriend:setCustomData({
        key = tonumber(key)
      })
    end
    if rankData.uid ~= AccountManager:getUin() then
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_player, UIEventType_Click, function(obj, context)
        if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
          ShowGameTips(GetS(3479))
          return
        end
        OpenNewPlayerCenter(rankData.uid)
      end)
      btn_player:setCustomData({
        key = tonumber(key)
      })
    end
    if idx < 4 and 0 < idx then
      c2:setSelectedIndex(idx - 1)
    else
      c2:setSelectedIndex(3)
    end
    loader_head:setURL("ui/roleicons/" .. rankData.profile.portrait .. ".png")
    title_name:setText(rankData.profile.rolename)
    setUIObjectHeadPic(loader_headframes, rankData.profile.headframe)
  end
  if self.rankType == 1 then
    title_no:setText(rankData.value .. GetS(103142))
  elseif self.rankType == 2 then
    local min = math.floor(rankData.value / 60)
    local sec = math.floor(rankData.value % 60)
    if min ~= 0 or sec ~= 0 then
      title_no:setText(min .. GetS(103143) .. sec .. GetS(103144))
    else
      title_no:setText(GetS(103152))
    end
  end
  if rankData.rank < 4 and rankData.rank > 0 then
    c1:setSelectedIndex(rankData.rank - 1)
  else
    c1:setSelectedIndex(3)
  end
  if rankData.rank > 100 or rankData.rank < 1 then
    text_ranking:setText(GetS(103145))
  else
    text_ranking:setText(rankData.rank)
  end
end

function boat_festival_rankingCtrl:SetRankingData(type, cb)
  self.rankType = type
  if not self.rankData[type] then
    local config_rank = GetInst("BoatFestivalManager").config_rank
    GetInst("BoatFestivalService"):ReqRankingData({
      mapId = config_rank[type].id
    }, function(msg)
      print("ReqRankingData msg", msg)
      self.rankData[type] = msg
      if cb then
        cb(msg)
      end
    end)
  elseif cb then
    cb(self.rankData[type])
  end
end

function boat_festival_rankingCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

local BattleEndFriendListView = Class("BattleEndFriendListView", ClassList.UIBaseView)

function BattleEndFriendListView:Create(param)
  return ClassList.BattleEndFriendListView.new(param)
end

function BattleEndFriendListView:Init(param)
  self.super:Init(param)
end

function BattleEndFriendListView:InitView()
  self.root:SetFrameLevel(20000)
  self.root:SetFrameStrata(5)
  self.root:setSortingOrder(9999)
  if not self.widgets or not self.widgets.listview then
    return
  end
  self.widgets.listview:setVirtual()
  self.widgets.listview:setNumItems(0)
  self.widgets.lbl_title:setText(GetS(1100030))
end

function BattleEndFriendListView:UpdateCellAtIndex(cell, idx, info)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local btn_add = item:getChild("btn_add")
  local icon_gender = item:getChild("icon_gender")
  local icon_head = item:getChild("icon_head")
  local lbl_name = item:getChild("lbl_name")
  local lbl_uin = item:getChild("lbl_uin")
  local lbl_myfriend = item:getChild("lbl_myFriend")
  local lbl_alreadyReq = item:getChild("lbl_alreadyReq")
  local icon_headframe = item:getChild("icon_headframe")
  local icon_country = item:getChild("icon_country")
  AreaFlagMgr:RefreshCountryFlag(info.uin, icon_country, true)
  local nameStr = info.nickname
  local strlen, bdef = getStringLength(nameStr, 12)
  if bdef then
    nameStr = string.sub(nameStr, 1, strlen) .. "..."
  end
  lbl_name:setText(nameStr)
  lbl_uin:setText(getShortUin(info.uin or 0))
  btn_add:setVisible(false)
  lbl_myfriend:setVisible(false)
  lbl_alreadyReq:setVisible(false)
  icon_gender:setVisible(false)
  lbl_alreadyReq:setText(GetS(35957))
  lbl_myfriend:setText(GetS(1100031))
  if IsMyFriend(info.uin) then
    lbl_myfriend:setVisible(true)
  else
    btn_add:setVisible(true)
  end
  HeadCtrl:SetPlayerHeadIcoByUin(icon_head, info.uin, info.model, info.skinid)
  icon_head:setFill(4)
  icon_head:setAlign(1)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(icon_headframe, 1)
end

function BattleEndFriendListView:SettAddFriendAlreadyState(cell)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local lbl_addFriendAlready = item:getChild("lbl_alreadyReq")
  local btn_add = item:getChild("btn_add")
  lbl_addFriendAlready:setVisible(true)
  btn_add:setVisible(false)
end

function BattleEndFriendListView:UpdateFriendListNum(num)
  if self.widgets.listview and not tolua.isnull(self.widgets.listview) then
    self.widgets.listview:setNumItems(num)
  end
end

function BattleEndFriendListView:RefreshView()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local groupX = scence:getWidth()
  local groupY = 0
  local panelW = 444
  local tween = GTween:to({x = groupX, y = groupY}, {
    x = groupX - panelW,
    y = groupY
  }, 0.5)
  tween:setTarget(self.widgets.group_playmates, Position_TweenPropType)
end

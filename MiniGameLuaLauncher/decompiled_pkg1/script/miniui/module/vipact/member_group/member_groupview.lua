local Member_groupView = Class("Member_groupView", ClassList.UIBaseView)

function Member_groupView:Create(param)
  return ClassList.Member_groupView.new(param)
end

function Member_groupView:Init(param)
  self.super:Init(param)
end

function Member_groupView:InitView()
  self.root:getChildByPath("loader_vip_bg01"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg01.png")
  self.root:getChildByPath("loader_vip_title01"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_title01.png")
  self.root:getChildByPath("loader_vip_model"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_model.png")
  self.root:getChildByPath("loader_img_Member_group_bg04"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg04.png")
  self.root:getChildByPath("loader_img_Member_group_bg05"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg05.png")
  self.root:getChildByPath("title_info10"):setText(GetS(171174) .. GetMyUin())
  self.root:getChildByPath("title_info11"):setText(GetS(171175) .. ReplaceFilterString(AccountManager:getNickName()))
  local discount = GetInst("VipActDataManager"):GetGroupDiscount()
  self.root:getChildByPath("title_info02"):setText(GetS(171165, discount[2].rate * 10))
  self.root:getChildByPath("title_info04"):setText(GetS(171166, discount[3].rate * 10))
  self.root:getChildByPath("title_info06"):setText(GetS(171167, discount[5].rate * 10))
  
  local function getItemName(itemid)
    local name = ""
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef and itemDef.Name then
      name = itemDef.Name
    end
    return name
  end
  
  self.root:getChildByPath("title_bean_01"):setText(GetS(171168, discount[2].item[1].num) .. getItemName(discount[2].item[1].id))
  self.root:getChildByPath("title_bean_02"):setText(GetS(171168, discount[3].item[1].num) .. getItemName(discount[3].item[1].id))
  self.root:getChildByPath("title_bean_03"):setText(GetS(171168, discount[5].item[1].num) .. getItemName(discount[5].item[1].id))
end

function Member_groupView:RefreshMainView()
end

function Member_groupView:ConfirmMainAddFriendItem(i, uin, nickname)
  local input = self.root:getChildByPath(string.format("COMP_mini0%d.title_input", i))
  input:setTouchable(false)
  input:setText(uin)
  local name = self.root:getChildByPath(string.format("COMP_name0%d.title_info02", i))
  name:setText(ReplaceFilterString(nickname))
  local btn_cancel = self.root:getChildByPath(string.format("btn_cancel0%d", i))
  local btn_ok = self.root:getChildByPath(string.format("btn_sy0%d", i))
  btn_cancel:setVisible(true)
  btn_ok:setVisible(false)
end

function Member_groupView:ResetMainAddFriendItem(i)
  local input = self.root:getChildByPath(string.format("COMP_mini0%d.title_input", i))
  input:setTouchable(true)
  if input.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(input, input.bindKey)
  end
  input.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_GainFocus, function(obj, context)
    input:setText("")
  end)
  input:setText("")
  input:setPrompt("[color=#7B86A5]" .. GetS(171196) .. "[/color]")
  local name = self.root:getChildByPath(string.format("COMP_name0%d.title_info02", i))
  name:setText("")
  local btn_cancel = self.root:getChildByPath(string.format("btn_cancel0%d", i))
  local btn_ok = self.root:getChildByPath(string.format("btn_sy0%d", i))
  btn_cancel:setVisible(false)
  btn_ok:setVisible(true)
end

function Member_groupView:ResethMainAddFriendView()
  for i = 1, 4 do
    self:ResetMainAddFriendItem(i)
  end
end

function Member_groupView:RefreshFriendListItem(obj, data, selList, callback)
  threadpool:work(function()
    if data and data.needpull and data.needpull < 3 and not data.headframe then
      data.needpull = data.needpull + 1
      local code, ret = BuddyManager:query_friend_info(data.uin)
      if code == ErrorCode.OK then
        OnFriendInfo(ret)
      end
    end
    local item = tolua.cast(obj, "miniui.GButton")
    local head = item:getChild("head")
    local board = item:getChild("board")
    local name = item:getChild("name")
    local uin = item:getChild("uin")
    local check = item:getChild("btn_check")
    if data.headurl and data.headurl ~= "" then
      HeadCtrl:SetPlayerHead(head, 1, data.headurl)
    else
      HeadCtrl:SetPlayerHeadByUin(head, data.uin, data.headmodel, data.headskin, data.HasAvatar)
    end
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(board, data.headframe)
    name:setText(ReplaceFilterString(data.name))
    uin:setText(data.uin)
    local bSel = false
    for k, v in pairs(selList) do
      if v.uin == data.uin then
        bSel = true
        break
      end
    end
    check:setSelected(bSel)
    if check.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(check, check.bindKey)
    end
    check.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(check, UIEventType_Click, function(obj, context)
      if callback then
        callback(obj, context)
      end
    end)
  end)
end

function Member_groupView:RefreshMainAddFriendConfirmView(data, max, isSuccess, buy_cfg)
  local uinTable = {
    self.root:getChild("title_info18"),
    self.root:getChild("title_info19"),
    self.root:getChild("title_info20"),
    self.root:getChild("title_info21")
  }
  local nameTable = {
    self.root:getChild("title_info23"),
    self.root:getChild("title_info24"),
    self.root:getChild("title_info25"),
    self.root:getChild("title_info26")
  }
  self.root:getChildByPath("title_info17"):setText(GetS(171174) .. GetMyUin())
  self.root:getChildByPath("title_info22"):setText(GetS(171175) .. ReplaceFilterString(AccountManager:getNickName()))
  local tab = {}
  for k, v in pairs(data) do
    table.insert(tab, v)
  end
  for i = 1, max do
    if tab[i] then
      uinTable[i]:setText(GetS(171174) .. tab[i].uin)
      nameTable[i]:setText(GetS(171175) .. tab[i].nickname)
    else
      uinTable[i]:setText("")
      nameTable[i]:setText("")
    end
  end
  local title = self.root:getChild("title_info35")
  local title2 = self.root:getChild("title_info16")
  local tips = self.root:getChild("title_info27")
  local btn_pre = self.root:getChild("btn_by02")
  local btn_buy = self.root:getChild("btn_bb")
  local btn_ok = self.root:getChild("btn_by_ok")
  if isSuccess then
    tips:setVisible(false)
    btn_pre:setVisible(false)
    btn_buy:setVisible(false)
    btn_ok:setVisible(true)
    title:setText(GetS(171185))
    title2:setText(GetS(171186))
  else
    tips:setVisible(true)
    btn_pre:setVisible(true)
    btn_buy:setVisible(true)
    btn_ok:setVisible(false)
    title:setText(GetS(171172))
    title2:setText(GetS(171182))
    local people = #tab + 1
    if buy_cfg and buy_cfg[people] then
      btn_buy:setText(GetS(171184, buy_cfg[people]))
    end
  end
end

return Member_groupView

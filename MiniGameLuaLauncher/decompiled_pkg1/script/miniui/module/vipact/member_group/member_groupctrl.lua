local Member_groupCtrl = Class("Member_groupCtrl", ClassList.UIBaseCtrl)

function Member_groupCtrl:Create(param)
  return ClassList.Member_groupCtrl.new(param)
end

function Member_groupCtrl:Init(param)
  self.super:Init(param)
  self.viewType = {
    main = 0,
    main_add_friend = 1,
    main_add_friend_confirm = 2,
    main_self_open = 3,
    main_self_open_success = 4,
    main_add_friend_confirm_success = 11,
    main_add_friend_sel = 5
  }
  self.curType = nil
  self.buy_cfg = {}
end

function Member_groupCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Member_groupCtrl:Refresh()
  self.super:Refresh()
  self:OpenView(self.viewType.main)
  self:InitAvatar()
end

function Member_groupCtrl:Reset()
  self.super:Reset()
  self:ResetAvatar()
end

function Member_groupCtrl:FGUIHandleEvent(eventName)
end

function Member_groupCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("Member_groupAutoGen", true)
end

function Member_groupCtrl:OpenView(toType, param)
  if toType == self.viewType.main_add_friend_confirm_success then
    self.view.root:getController("c1"):setSelectedIndex(self.viewType.main_add_friend_confirm)
  else
    self.view.root:getController("c1"):setSelectedIndex(toType)
  end
  self.curType = toType
  if toType == self.viewType.main then
    self:OpenMainView(param)
  elseif toType == self.viewType.main_add_friend then
    self:OpenMainAddFriendView(param)
  elseif toType == self.viewType.main_add_friend_confirm then
    self:OpenMainAddFriendConfirmView(param)
  elseif toType == self.viewType.main_add_friend_confirm_success then
    self:OpenMainAddFriendConfirmSuccessView(param)
  elseif toType == self.viewType.main_add_friend_sel then
    self:OpenMainAddFriendSelView(param)
  elseif toType == self.viewType.main_self_open then
    self:OpenMainSelfOpenView(param)
  elseif toType == self.viewType.main_self_open_success then
    self:OpenMainSelfOpenSuccessView(param)
  end
end

function Member_groupCtrl:OpenMainView()
  self.model:ResetGroupAddFriendList()
  self:RefreshSelfOpenProgress()
end

function Member_groupCtrl:RefreshSelfOpenProgress()
  local info = GetInst("VipActDataManager"):GetInfo()
  if info then
    self.view.root:getChildByPath("title_info08"):setText(GetS(171170) .. string.format("(%d/%d)", info.friend_times_cur, info.friend_times_max))
  end
end

function Member_groupCtrl:Btn_MainAddFriend_Next_Click()
  if table.num_pairs(self.model:GetGroupAddFriendList()) == 0 then
    ShowGameTipsWithoutFilter(GetS(171194))
    return
  end
  self:OpenView(self.viewType.main_add_friend_confirm)
end

function Member_groupCtrl:OpenMainAddFriendView(param)
  if param and param.bReset then
    self.model:SetGroupAddMaxNum(4)
    self.view:ResethMainAddFriendView()
  end
  if param and param.bRefresh then
    local data = self.model:GetGroupAddFriendList()
    for i = 1, self.model:GetGroupAddMaxNum() do
      if data[i] then
        self.view:ConfirmMainAddFriendItem(i, data[i].uin, data[i].nickname)
      end
    end
  end
  if self.view.widgets.btn_by05.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_by05, self.view.widgets.btn_by05.bindKey)
  end
  self.view.widgets.btn_by05.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by05, UIEventType_Click, function(obj, context)
    for k, v in pairs(self.model:GetGroupAddFriendSelList()) do
      self.model:AddGroupAddFriendListMember(nil, v)
    end
    self:OpenView(self.viewType.main_add_friend, {bRefresh = true})
  end)
end

function Member_groupCtrl:OpenMainAddFriendConfirmView(param)
  self.view:RefreshMainAddFriendConfirmView(self.model:GetGroupAddFriendList(), self.model:GetGroupAddMaxNum(), nil, self.buy_cfg)
end

function Member_groupCtrl:OpenMainAddFriendConfirmSuccessView(param)
  self.view:RefreshMainAddFriendConfirmView(self.model:GetGroupAddFriendList(), self.model:GetGroupAddMaxNum(), true)
end

function Member_groupCtrl:OpenMainSelfOpenView(param)
  if param and param.bReset then
    self.model:SetGroupAddMaxNum(1)
    self.view:ResetMainAddFriendItem(5)
    for i = 1, 4 do
      local btn = self.view.root:getChild("btn_blessing0" .. i)
      btn:setSelected(i == 1)
      if btn.bindKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.bindKey)
      end
      btn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
        btn:setSelected(true)
        for n = 1, 4 do
          local unClickBtn = self.view.root:getChild("btn_blessing0" .. n)
          if unClickBtn ~= btn then
            unClickBtn:setSelected(false)
          end
        end
      end)
    end
    self.view.root:getChild("bth_by03"):setText(GetS(171184, self.buy_cfg[1]))
  end
  if param and param.bRefresh then
    for k, v in pairs(self.model:GetGroupAddFriendSelList()) do
      self.view:ConfirmMainAddFriendItem(5, v.uin, v.nickname)
      break
    end
  end
  if self.view.widgets.btn_by05.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_by05, self.view.widgets.btn_by05.bindKey)
  end
  self.view.widgets.btn_by05.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by05, UIEventType_Click, function(obj, context)
    for k, v in pairs(self.model:GetGroupAddFriendSelList()) do
      self.model:AddGroupAddFriendListMember(5, v)
      break
    end
    self:OpenView(self.viewType.main_self_open, {bRefresh = true})
  end)
end

function Member_groupCtrl:OpenMainSelfOpenSuccessView(param)
  for k, userinfo in pairs(self.model:GetGroupAddFriendList()) do
    local str = GetS(171192, userinfo.nickname, userinfo.uin)
    self.view.root:getChildByPath("title_info33"):setText(str)
    break
  end
end

function Member_groupCtrl:GetBlessingStr()
  for i = 1, 4 do
    local btn = self.view.root:getChild("btn_blessing0" .. i)
    if btn:isSelected() then
      return btn:getText()
    end
  end
end

function Member_groupCtrl:Btn_MainAddFriendConfirmBuyClick()
  GetInst("VipActDataManager"):GroupBuy(self.model:GetGroupAddFriendList(), function(msg)
    if not GetInst("MiniUIManager"):IsShown("Member_group") then
      return
    end
    self:OpenView(self.viewType.main_add_friend_confirm_success)
  end)
end

function Member_groupCtrl:Btn_MainSelfOpenBuyClick()
  if table.num_pairs(self.model:GetGroupAddFriendList()) == 0 then
    ShowGameTipsWithoutFilter(GetS(171178))
  end
  GetInst("VipActDataManager"):SingleBuy(self.model:GetGroupAddFriendList(), self:GetBlessingStr(), function(msg)
    if not GetInst("MiniUIManager"):IsShown("Member_group") then
      return
    end
    self:OpenView(self.viewType.main_self_open_success)
  end)
end

function Member_groupCtrl:Btn_MainAddFriendConfirmClick()
  self:OpenView(self.viewType.main)
end

function Member_groupCtrl:List_friendsItemRenderer(comp, idx, obj)
  idx = idx + 1
  local data = self.model:GetFriendListData()[idx]
  self.view:RefreshFriendListItem(obj, data, self.model:GetGroupAddFriendSelList(), function(obj, context)
    local bSelected = obj:isSelected()
    if bSelected then
      if table.num_pairs(self.model:GetGroupAddFriendList()) + table.num_pairs(self.model:GetGroupAddFriendSelList()) >= self.model:GetGroupAddMaxNum() then
        obj:setSelected(false)
        ShowGameTipsWithoutFilter(GetS(171195))
      else
        self.model:AddGroupAddFriendSelListMember(idx, {
          uin = data.uin,
          nickname = data.name
        })
      end
    else
      self.model:RemoveGroupAddFriendSelListMember(idx, data.uin)
    end
  end)
end

function Member_groupCtrl:OpenMainAddFriendSelView(param)
  self.model:ResetGroupAddFriendSelList()
  local list = self.view.widgets.list_friends
  list:setVirtual()
  list:setNumItems(#self.model:GetFriendListData())
end

function Member_groupCtrl:Btn_GOVIPClick()
  GetInst("VipActDataManager"):GetGroupInfo(function(msg)
    if not GetInst("MiniUIManager"):IsShown("Member_group") then
      return
    end
    if msg.buy_cfg then
      self.buy_cfg = msg.buy_cfg
    end
    if msg.joined == 0 then
      self:OpenView(self.viewType.main_add_friend, {bReset = true})
    else
      ShowGameTipsWithoutFilter(GetS(171199))
    end
  end)
end

function Member_groupCtrl:Btn_GOVIP_04Click()
  GetInst("VipActDataManager"):GetGroupInfo(function(msg)
    if not GetInst("MiniUIManager"):IsShown("Member_group") then
      return
    end
    if msg.buy_cfg then
      self.buy_cfg = msg.buy_cfg
    end
    if msg.friend_times_cur < msg.friend_times_max then
      self:OpenView(self.viewType.main_self_open, {bReset = true})
    else
      ShowGameTipsWithoutFilter(GetS(171200))
    end
  end)
end

function Member_groupCtrl:Btn_GOVIP_Confirm_Click(i)
  local input = self.view.root:getChildByPath(string.format("COMP_mini0%d.title_input", i))
  local uin = tonumber(input:getText()) or 0
  if uin == GetMyUin() then
    input:setText("")
    ShowGameTipsWithoutFilter(GetS(171197))
    return
  end
  if 0 < uin then
    threadpool:work(function()
      local ret = AccountManager:getAccountData():sdkv2_get_nickname_info(uin)
      if ret.code == "OK" then
        self.model:AddGroupAddFriendListMember(i, {
          uin = uin,
          nickname = ret.nickname
        })
        self.view:ConfirmMainAddFriendItem(i, uin, ret.nickname)
      else
        ShowGameTipsWithoutFilter(ret.msg)
      end
    end)
  end
end

function Member_groupCtrl:Btn_ResetMainAddFriendItem_Click(i)
  self.model:RemoveGroupAddFriendListMember(i)
  self.view:ResetMainAddFriendItem(i)
end

function Member_groupCtrl:Btn_MainAddFriend_Sel_Click()
  self:OpenView(self.viewType.main_add_friend_sel)
end

function Member_groupCtrl:Btn_close01Click()
  if self.curType == self.viewType.main_add_friend_sel then
    if self.model:GetGroupAddMaxNum() == 4 then
      self:OpenView(self.viewType.main_add_friend)
    else
      self:OpenView(self.viewType.main_self_open)
    end
  elseif self.curType == self.viewType.main_add_friend_confirm then
    self:OpenView(self.viewType.main_add_friend)
  elseif self.curType == self.viewType.main_add_friend_confirm_success then
    self:OpenView(self.viewType.main)
  else
    self:OpenView(self.viewType.main)
  end
end

function Member_groupCtrl:InitAvatar()
  self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(193)
  if not self.view.root:getChild("loader3d_model01").getOrInitModelView then
    return
  end
  local modelView = self.view.root:getChild("loader3d_model01"):getOrInitModelView()
  if modelView then
    modelView:attachActorBody(self.bodyData, 0, false)
    modelView:setCameraWidthFov(50)
    modelView:setRotateAngle(-5)
  end
  self.bodyData2 = UIActorBodyManager:getSkinBodyWithoutCache(192)
  if not self.view.root:getChild("loader3d_model02").getOrInitModelView then
    return
  end
  local modelView2 = self.view.root:getChild("loader3d_model02"):getOrInitModelView()
  if modelView2 then
    modelView2:attachActorBody(self.bodyData2, 0, false)
    modelView2:setCameraWidthFov(50)
    modelView2:setRotateAngle(5)
  end
end

function Member_groupCtrl:ResetAvatar()
  if self.bodyData then
    self.view.root:getChild("loader3d_model01"):getOrInitModelView():detachActorBody(self.bodyData, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    self.bodyData = nil
  end
  if self.bodyData2 then
    self.view.root:getChild("loader3d_model02"):getOrInitModelView():detachActorBody(self.bodyData2, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData2)
    self.bodyData2 = nil
  end
end

return Member_groupCtrl

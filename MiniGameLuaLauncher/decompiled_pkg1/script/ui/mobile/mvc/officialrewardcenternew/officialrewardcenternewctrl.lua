local OfficialRewardCenterNewCtrl = Class("OfficialRewardCenterNewCtrl", ClassList.UIBaseCtrl)

function OfficialRewardCenterNewCtrl:Create(param)
  return ClassList.OfficialRewardCenterNewCtrl.new(param)
end

function OfficialRewardCenterNewCtrl:Init(param)
  self.define.constData = {
    lableIds = {
      EveryDayGift = 1,
      MiniBoxGift = 2,
      DeveloperServerAccessReq = 3
    },
    reward_get_state = {
      can_get = 1,
      getted = 2,
      cannot_get = 3
    }
  }
end

function OfficialRewardCenterNewCtrl:Start()
  self.model:GetData()
end

function OfficialRewardCenterNewCtrl:Refresh(noReport)
  self.model:GetData()
  local curSelectedIndex = self.model:GetSelectedIndex()
  self.view:FreshLeftLables(self.model.data.reward_info, curSelectedIndex, self.model:GetByKey("everyday_gift_title"), self.model:GetByKey("minibox_title"), self.model:GetByKey("developer_server_title"))
  if curSelectedIndex == self.define.constData.lableIds.EveryDayGift then
    self.view:FreshGuanBanEveryDayGift(self.model:GetGuanBanEveryDayGift())
  elseif curSelectedIndex == self.define.constData.lableIds.MiniBoxGift then
    self.view:FreshMiniBoxGift(self.model:GetMiniBoxGift())
  elseif curSelectedIndex == self.define.constData.lableIds.DeveloperServerAccessReq then
    self.view:FreshDeveloperServerAccesssRequest(self.model:DeveloperServerAccesssRequest())
  end
  if IsShowFguiMain() and not noReport then
    standReportEvent("2", "PRIVILEGE", "-", "view")
    standReportEvent("2", "PRIVILEGE", "OfficialGetButton", "view")
    standReportEvent("2", "PRIVILEGE", "MiniboxGoButton", "view")
    standReportEvent("2", "PRIVILEGE", "MiniboxGetButton", "view")
  end
end

function OfficialRewardCenterNewCtrl:Reset()
end

function OfficialRewardCenterNewCtrl:ClearCache()
end

function OfficialRewardCenterNewCtrl:ORCCRewardBtnTemplate_OnClick()
  local server_config_ = self.model:GetGiftDataByPage(self.model:GetSelectedIndex())
  if not server_config_ then
    return
  end
  local gift_ = {}
  local task_id = this:GetClientUserData(2)
  if server_config_.gift_random then
    task_id = this:GetClientUserData(1)
    SetMTipsInfo(-1, this:GetName(), true, task_id)
    return
  else
    for i = 1, #server_config_ do
      if task_id == server_config_[i].id then
        gift_ = server_config_[i].gift
        break
      end
    end
  end
  local index = this:GetClientID()
  if gift_ and gift_[index] then
    SetMTipsInfo(-1, this:GetName(), true, gift_[index].id)
  end
end

function OfficialRewardCenterNewCtrl:ORCCRewardBtnTemplate_OnMouseEnter_PC()
  self:ORCCRewardBtnTemplate_OnClick()
end

function OfficialRewardCenterNewCtrl:ORCCRewardBtnTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function OfficialRewardCenterNewCtrl:ORCCBtnPressAD_OnClick()
end

function OfficialRewardCenterNewCtrl:ORCCBtnGet_OnClick()
  local task_id = this:GetClientUserData(ns_ma._GET_BTN_TASK_ID_)
  local server_config_ = self.model:GetGiftDataByPage(self.model:GetSelectedIndex())
  local gift_ = {}
  for i = 1, #server_config_ do
    if task_id == server_config_[i].id then
      gift_ = server_config_[i].gift
      break
    end
  end
  local rewardGiftIdList = {}
  local rewardsGift = {}
  for i = 1, #gift_ do
    table.insert(rewardGiftIdList, gift_[i].id)
    table.insert(rewardsGift, gift_[i])
  end
  local true_or_false = AccountManager.itemlist_can_add and AccountManager:itemlist_can_add(rewardGiftIdList) or true
  if true_or_false == false then
    StashIsFullTips()
    return false
  end
  local result = AccountManager:getAccountData():notifyServerReceiveAward(task_id)
  if result == 0 then
    ns_ma.reward_list[task_id].stat = self.define.constData.reward_get_state.getted
    GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
    SetGameRewardFrameInfo(GetS(3403), rewardsGift, "")
  else
    ShowGameTips(GetS(3402), 5)
  end
  self:Refresh(true)
end

function OfficialRewardCenterNewCtrl:ORCCBtnGoto_OnClick()
  local btn_goto_type = this:GetClientUserData(ns_ma._GOTO_BTN_TYPE_)
  local task_id_ = this:GetClientID()
  global_jump_ui(btn_goto_type, this:GetClientString())
  welfare_jump_report(btn_goto_type, task_id_)
  if tonumber(btn_goto_type) < 80 then
    GetInst("UIManager"):Close("OfficialRewardCenter")
  end
end

function OfficialRewardCenterNewCtrl:ORCCCloseBtn_OnClick()
  GetInst("UIManager"):Close("OfficialRewardCenter")
end

function OfficialRewardCenterNewCtrl:ORCCFFuli_OnClick()
  local select_id = this:GetClientID()
  self.model:SetSelectedIndex(select_id)
  self:Refresh(true)
  if IsShowFguiMain() then
    local clickTab = {
      "OfficialGetButton",
      "MiniboxGoButton",
      "MiniboxGetButton"
    }
    standReportEvent("2", "PRIVILEGE", clickTab[select_id] or "", "click")
  end
end

function OfficialRewardCenterNewCtrl:ORCCFFuliApplyAccount_OnClick()
  open_http_link(this:GetClientString())
end

function OfficialRewardCenterNewCtrl:JumpTab(action)
  local select_id = self.model:GetIndexByAction(action)
  self.model:SetSelectedIndex(select_id)
  self:Refresh(true)
end

function OfficialRewardCenterNewCtrl:ResetGuanBanFuliData()
  self.model:ResetGuanBanFuliData()
end

function jumpOfficialRewardByActionNew(action)
  if not IsGuanBanFuliBtnCanShowInFguiMain() then
    return
  end
  ActivityMainCtrl:Active(ActivityMainCtrl.def.type.privilege, false)
  if GetInst("UIManager"):GetCtrl("OfficialRewardCenterNew") then
    GetInst("UIManager"):GetCtrl("OfficialRewardCenterNew"):JumpTab(action)
  end
end

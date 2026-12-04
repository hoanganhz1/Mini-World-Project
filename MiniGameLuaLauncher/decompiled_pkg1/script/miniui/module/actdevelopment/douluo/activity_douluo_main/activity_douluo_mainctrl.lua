local activity_douluo_mainCtrl = Class("activity_douluo_mainCtrl", ClassList.UIBaseCtrl)

function activity_douluo_mainCtrl:Create(param)
  return ClassList.activity_douluo_mainCtrl.new(param)
end

function activity_douluo_mainCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_douluo_mainCtrl:Init(param)
  self.super:Init(param)
  self.mainMsg = nil
end

function activity_douluo_mainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.btnPositions = {
    self.view.widgets.btn_login:getPosition(),
    self.view.widgets.btn_jijie:getPosition(),
    self.view.widgets.btn_vip:getPosition(),
    self.view.widgets.btn_shop:getPosition(),
    self.view.widgets.btn_phone:getPosition()
  }
  local edge = UIFrameMgr:GetScreenEdge()
  if 0 < edge then
    for i, v in pairs(self.btnPositions) do
      v.x = v.x - edge
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.loader_avatar, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.loader_avatar, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
end

function activity_douluo_mainCtrl:Refresh()
  self.super:Refresh()
  if GetInst("MiniUIManager"):GetCtrl("GameHallMain") then
    GetInst("MiniUIManager"):GetCtrl("GameHallMain"):CloseHallMain()
  end
  self.activityBtns = {
    self.view.widgets.btn_login,
    self.view.widgets.btn_jijie,
    self.view.widgets.btn_vip,
    self.view.widgets.btn_shop,
    self.view.widgets.btn_phone
  }
  for i, btn in pairs(self.activityBtns) do
    btn:setVisible(false)
  end
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg then
    self:ReqMainDatasCallback(mainMsg)
  end
  if GetInst("ActivityDouluoManager").delayReq and mainMsg then
    threadpool:delay(5, function()
      if GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
        self:ActivityReqMainDatas()
      end
    end)
  else
    self:ActivityReqMainDatas()
  end
  GetInst("ActivityDouluoManager").delayReq = false
  self:RefreshActivityTime()
  self.view:ShowBodyView()
  self.view.widgets.btn_shop:getChild("point"):setVisible(false)
  self.view.root:getController("new"):setSelectedIndex(3)
  standReportEvent("9814", "MINI_DOULUO_HOMEPAGE", "-", "view")
end

function activity_douluo_mainCtrl:refreshAvatarView()
  if self.view then
    self.view:ShowBodyView()
    if self.mainMsg then
      self.view:RefreshHuan(self.mainMsg)
    end
  end
end

function activity_douluo_mainCtrl:Reset()
  self.super:Reset()
  self.view:RoleViewReset()
  RefreshMapArchiveListRoleView()
end

function activity_douluo_mainCtrl:ActivityReqMainDatas()
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  local param = {
    role_module = tostring(module) .. "_" .. skinId,
    role_name = AccountManager:getNickName()
  }
  GetInst("ActivityDouluoService"):ReqMainDatas(param, self:handler(self, self.ReqMainDatasCallback))
end

function activity_douluo_mainCtrl:RefreshMainView(msg)
  self.mainMsg = msg
  self:RefreshView()
  self:RefreshRedPoints()
  self:RefreshAwardBtnLayout()
  self.view:RefreshHuan(msg)
  local rankingCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_ranking")
  if rankingCtrl then
    rankingCtrl:refreshViewByMain()
  end
end

function activity_douluo_mainCtrl:RefreshActivityTime()
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  if config_parse then
    local sm = string.sub(config_parse.stage[1].startTime, 6, 7)
    local sd = string.sub(config_parse.stage[1].startTime, 9, 10)
    local em = string.sub(config_parse.stage[1].endTime, 6, 7)
    local ed = string.sub(config_parse.stage[1].endTime, 9, 10)
    local time = string.format("%s/%s-%s/%s", sm, sd, em, ed)
    local dateReverse = "10,11,13,14,16,18"
    local finder_ = "," .. get_game_lang() .. ","
    local ret = string.find("," .. dateReverse .. ",", finder_)
    if ret then
      time = string.format("%s/%s-%s/%s", sd, sm, ed, em)
    end
    self.view.widgets.time:setText(GetS(103420, time))
  end
end

function activity_douluo_mainCtrl:ReqMainDatasCallback(msg)
  self:RefreshMainView(msg)
  self:checkGuide()
end

function activity_douluo_mainCtrl:updateExchangeNum(exchange_num)
  self.view.widgets.coin:setText(tostring(exchange_num))
end

function activity_douluo_mainCtrl:RefreshView()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  if not self.mainMsg then
    return
  end
  if tolua.isnull(self.view.widgets.coin) then
    return
  end
  self.mainMsg.level_info = self.mainMsg.level_info or {level = 1}
  self.view.widgets.coin:setText(self.mainMsg.exchange_num)
  self.view.widgets.level:setText(self.mainMsg.level_info.level)
  self.view.widgets.wuhunlevel:setText(GetS(103307 + math.floor(self.mainMsg.level_info.level / 10)))
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local activity_state1 = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[1].startTime, config_parse.stage[1].endTime)
  if activity_state1 == 1 then
    self.view.widgets.btn_level1:getController("button"):setSelectedIndex(0)
  else
    self.view.widgets.btn_level1:getController("button"):setSelectedIndex(2)
  end
  local activity_state2 = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[2].startTime, config_parse.stage[2].endTime)
  if activity_state2 == 1 then
    self.view.widgets.btn_level2:getController("button"):setSelectedIndex(0)
    self.view.widgets.btn_level2:setGrayed(false)
  else
    self.view.widgets.btn_level2:getController("button"):setSelectedIndex(2)
    self.view.widgets.btn_level2:setGrayed(true)
  end
  local sm = string.sub(config_parse.stage[2].startTime, 6, 7)
  local sd = string.sub(config_parse.stage[2].startTime, 9, 10)
  self.view.widgets.btn_level2:getChild("title_01"):setText(string.format(GetS(103423), sm, sd))
  local activity_state3 = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[3].startTime, config_parse.stage[3].endTime)
  if activity_state3 == 1 then
    self.view.widgets.btn_level3:getController("button"):setSelectedIndex(0)
    self.view.widgets.btn_level3:setGrayed(false)
  else
    self.view.widgets.btn_level3:getController("button"):setSelectedIndex(2)
    self.view.widgets.btn_level3:setGrayed(true)
  end
  local sm = string.sub(config_parse.stage[3].startTime, 6, 7)
  local sd = string.sub(config_parse.stage[3].startTime, 9, 10)
  self.view.widgets.btn_level3:getChild("title_01"):setText(string.format(GetS(103423), sm, sd))
  local tipsController = self.view.root:getController("tips")
  if self.mainMsg.level_info.level >= 0 and self.mainMsg.level_info.level <= 55 then
    tipsController:setSelectedIndex(0)
  elseif self.mainMsg.level_info.level >= 56 and self.mainMsg.level_info.level <= 85 then
    if activity_state2 == 1 then
      tipsController:setSelectedIndex(1)
    else
      tipsController:setSelectedIndex(0)
    end
  elseif activity_state3 == 1 then
    tipsController:setSelectedIndex(2)
  elseif activity_state2 == 1 then
    tipsController:setSelectedIndex(1)
  else
    tipsController:setSelectedIndex(0)
  end
end

function activity_douluo_mainCtrl:CheckAppids(noAppids)
  local hideByApiId = false
  local apiId = GetClientInfo():getApiId()
  for key, value in pairs(noAppids) do
    if apiId == value then
      hideByApiId = true
      break
    end
  end
  return hideByApiId
end

function activity_douluo_mainCtrl:RefreshAwardBtnLayout()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  local config = GetInst("ActivityDouluoManager"):getConfig()
  local btns = {}
  local isHide = self:CheckAppids(config.login_rewards.no_appids)
  if self.mainMsg.rewards_status[1] == 0 and not isHide then
    table.insert(btns, self.view.widgets.btn_login)
  end
  local isHide = self:CheckAppids(config.team_rewards.no_appids)
  if self.mainMsg.rewards_status[3] == 0 and not isHide then
    table.insert(btns, self.view.widgets.btn_jijie)
  end
  table.insert(btns, self.view.widgets.btn_shop)
  for i, btn in pairs(self.activityBtns) do
    if not tolua.isnull(btn) then
      btn:setVisible(false)
    end
  end
  for i, btn in pairs(btns) do
    if not tolua.isnull(btn) then
      btn:setVisible(true)
      btn:setPosition(self.btnPositions[i].x, self.btnPositions[i].y)
    end
  end
end

function activity_douluo_mainCtrl:checkGuide()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  local douluo_guide_step1 = getkv("douluo_guide_step1") or 0
  if douluo_guide_step1 == 0 then
    if self.view.widgets.btn_login:isVisible() then
      self.view.root:getController("new"):setSelectedIndex(0)
      setkv("douluo_guide_step1", 1)
    end
  else
    local douluo_guide_step2 = getkv("douluo_guide_step2") or 0
    local douluo_guide_step3 = getkv("douluo_guide_step3") or 0
    if douluo_guide_step2 == 0 and self.mainMsg.level_info.level < 15 then
      self.view.root:getController("new"):setSelectedIndex(1)
    elseif douluo_guide_step3 == 0 and self.mainMsg.level_info.level >= 30 then
      self.view.root:getController("new"):setSelectedIndex(2)
    end
  end
end

function activity_douluo_mainCtrl:RefreshRedPoints()
  if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
    return
  end
  if self.mainMsg then
    self.view.widgets.btn_login:getChild("point"):setVisible(self.mainMsg.rewards_status[1] == 0)
    local isFull = false
    if self.mainMsg.team and #self.mainMsg.team == 7 then
      isFull = true
    end
    self.view.widgets.btn_jijie:getChild("point"):setVisible(isFull and self.mainMsg.rewards_status[3] == 0)
  end
end

function activity_douluo_mainCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_mainCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
end

function activity_douluo_mainCtrl:Btn_closeClick(obj, context)
  GetInst("ActivityDouluoManager"):SetBackUI(nil)
  self:closeView()
  GetInst("RedPointManager"):RedPointMiniLobbyDouLuoDaLu()
end

function activity_douluo_mainCtrl:Btn_helpClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenHelpUI()
end

function activity_douluo_mainCtrl:Btn_level1Click(obj, context)
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local activity_state = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[1].startTime, config_parse.stage[1].endTime)
  if activity_state ~= 1 then
    ShowGameTipsWithoutFilter(GetS(103422))
    return
  end
  if not self.mainMsg then
    return
  end
  GetInst("ActivityDouluoManager"):OpenStage1()
  local douluo_guide_step = getkv("douluo_guide_step") or 0
  if douluo_guide_step == 1 then
    self.view.root:getController("new"):setSelectedIndex(3)
    setkv("douluo_guide_step", 2)
  end
end

function activity_douluo_mainCtrl:Btn_level2Click(obj, context)
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local activity_state = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[2].startTime, config_parse.stage[2].endTime)
  if activity_state ~= 1 then
    ShowGameTipsWithoutFilter(GetS(103422))
    return
  end
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg and mainMsg.level_info.level < 56 then
    ShowGameTipsWithoutFilter(GetS(103430, 56))
    return
  end
  GetInst("ActivityDouluoManager"):OpenStage2()
end

function activity_douluo_mainCtrl:Btn_level3Click(obj, context)
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local activity_state = GetInst("ActivityDouluoManager"):overseaInTimeRange(config_parse.stage[3].startTime, config_parse.stage[3].endTime)
  if activity_state ~= 1 then
    ShowGameTipsWithoutFilter(GetS(103422))
    return
  end
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg and mainMsg.level_info.level < 86 then
    ShowGameTipsWithoutFilter(GetS(103430, 86))
    return
  end
  GetInst("ActivityDouluoManager"):OpenStage3()
end

function activity_douluo_mainCtrl:Btn_level4Click(obj, context)
  local mainMsg = GetInst("ActivityDouluoModel"):GetMainMsg()
  if mainMsg and mainMsg.level_info.level < 30 then
    ShowGameTipsWithoutFilter(GetS(103430, 30))
    return
  end
  GetInst("ActivityDouluoManager"):OpenRank()
end

function activity_douluo_mainCtrl:Btn_togetherClick(obj, context)
  if self.mainMsg then
    GetInst("ActivityDouluoManager"):OpenTeam()
  else
    print("activity_douluo_mainCtrl:Btn_togetherClick,no mainMsg!")
  end
end

function activity_douluo_mainCtrl:Btn_phoneClick(obj, context)
  if self.mainMsg then
    local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
    local bGetReward = self.mainMsg.rewards_status[2] == 1
    GetInst("ActivityDouluoManager"):OpenBindPhoneUI({bBindPhone = bBindPhone})
    if not bBindPhone then
      standReportEvent("9814", "MINI_DOULUO_HOMEPAGE", "BindPhoneButton", "click", {standby1 = 1})
    elseif not bGetReward then
      standReportEvent("9814", "MINI_DOULUO_HOMEPAGE", "BindPhoneButton", "click", {standby1 = 0})
    end
  end
end

function activity_douluo_mainCtrl:Btn_loginClick(obj, context)
  if not self.mainMsg then
    return
  end
  local pick_type = 1
  GetInst("ActivityDouluoService"):ReqPickRewards(pick_type, function(msg)
    if not GetInst("MiniUIManager"):IsShown("activity_douluo_main") then
      return
    end
    self.mainMsg = msg
    local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
    local config_parse = GetInst("ActivityDouluoManager").config_parse
    local num = config_parse.login_rewards.rewards[1].num
    self.view.root:getController("new"):setSelectedIndex(3)
    GetInst("ActivityDouluoManager"):OpenGetUI(itemId, num, function()
      self:checkGuide()
    end, pick_type)
    self:RefreshView()
    self:RefreshAwardBtnLayout()
  end)
end

function activity_douluo_mainCtrl:Btn_jijieClick(obj, context)
  if not self.mainMsg then
    return
  end
  local isFull = false
  if self.mainMsg.team and #self.mainMsg.team == 7 then
    isFull = true
  end
  GetInst("ActivityDouluoManager"):OpenTogetherUI(isFull)
end

function activity_douluo_mainCtrl:Btn_vipClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenVIP()
end

function activity_douluo_mainCtrl:Btn_shopClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenShop()
end

function activity_douluo_mainCtrl:Btn_videoClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenVideo(0, 1)
end

function activity_douluo_mainCtrl:Btn_login01Click(obj, context)
  self:Btn_loginClick(obj, context, true)
end

function activity_douluo_mainCtrl:Btn_level1_02Click(obj, context)
  setkv("douluo_guide_step2", 1)
  self.view.root:getController("new"):setSelectedIndex(3)
  self:Btn_level1Click(obj, context)
end

function activity_douluo_mainCtrl:Btn_level4_03Click(obj, context)
  setkv("douluo_guide_step3", 1)
  self.view.root:getController("new"):setSelectedIndex(3)
  self:Btn_level4Click(obj, context)
end

function activity_douluo_mainCtrl:Btn_raidersClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenVideo(0, 2)
end

local start_angle = 0
local start_pos = {x = 0, y = 0}

function activity_douluo_mainCtrl:modelviewTouchBegin(obj, context)
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  local viewUI = self.view:GetActorView()
  start_angle = viewUI:getRotateAngle(start_angle)
end

function activity_douluo_mainCtrl:modelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local viewUI = self.view:GetActorView()
  local deltaX = cur_pos.x - start_pos.x
  local cur_angle = start_angle - deltaX
  viewUI:setRotateAngle(cur_angle)
end

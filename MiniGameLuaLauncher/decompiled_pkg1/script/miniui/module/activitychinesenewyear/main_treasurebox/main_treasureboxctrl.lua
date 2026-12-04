local main_treasureboxCtrl = Class("main_treasureboxCtrl", ClassList.UIBaseCtrl)

function main_treasureboxCtrl:Create(param)
  return ClassList.main_treasureboxCtrl.new(param)
end

function main_treasureboxCtrl:Init(param)
  self.super:Init(param)
end

function main_treasureboxCtrl:Start()
  self.super:Start()
  self.view:ShowModelView()
end

function main_treasureboxCtrl:Refresh()
  self.super:Refresh()
  self.view:UpdateTaskPageBg()
  self:initView()
  standReportEvent("1003", "SPRING_BOX", "BoxPage", "view")
end

function main_treasureboxCtrl:initView()
  local status = GetInst("TangDynastyDataManager").treasureBox_status
  local config = GetInst("TangDynastyDataManager").treasureBox_config
  if status then
    self.view:initView(status, config)
    self.hadInit = true
  else
    GetInst("TangDynastyDataManager"):ReqTreasureBoxStatus(function(ret)
      self.view:initView(ret.msg, config)
      self.hadInit = true
    end)
  end
end

function main_treasureboxCtrl:Reset()
  self.super:Reset()
  self.view:DetachView(self.view:GetActorView())
end

function main_treasureboxCtrl:FGUIHandleEvent(eventName)
end

function main_treasureboxCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_treasureboxAutoGen")
end

function main_treasureboxCtrl:btn_gift_infoClick(obj, context)
  GetInst("MiniUIManager"):OpenUI("main_popup_box", "miniui/miniworld/activity_Water_Carnival", "main_popup_boxAutoGen")
end

function main_treasureboxCtrl:AddPowerBtnClick(obj, context)
  self:playAnim()
  standReportEvent("1003", "SPRING_BOX", "OpenButton", "click", {standby1 = 1})
end

function main_treasureboxCtrl:AddPowerBtn_playClick(obj, context)
  local adIndex = 34
  if not t_ad_data.canShow(adIndex) then
    ShowGameTipsWithoutFilter("\229\185\191\229\145\138\230\156\170\229\138\160\232\189\189\229\174\140\230\136\144")
    return
  end
  
  local function callBack()
    self:playAnim()
  end
  
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adIndex)
  if curWatchADType then
    t_ad_data.curADCallBack = callBack
    StatisticsAD("onclick", adIndex)
    Advertisement:request(curWatchADType, id, adIndex)
  else
    print("MiNiMusicFestivalCtrl:ADBtnClicked: no curWatchADType")
  end
  standReportEvent("1003", "SPRING_BOX", "OpenButton", "click", {standby1 = 2})
end

function main_treasureboxCtrl:playAnim()
  if self.isPlaying or not self.hadInit then
    return
  end
  self.isPlaying = true
  self.view:playAnim()
  local getAwardRet
  
  local function showInfo(ret)
    self:initView()
    if ret and ret.ret == 0 then
      local itemId = ret.msg.bonus[1].id
      ChineseNewYearRewardUI(itemId, ret.msg.bonus[1].num)
      local param = self.model:GetIncomingParam()
      local mob = param.mob
      NewYearNetworkSubsystem:SendMsgBoxPlayAni(mob:getObjId())
    end
  end
  
  GetInst("TangDynastyDataManager"):ReqTreasureBoxGetAward(function(ret)
    if self.isPlaying then
      getAwardRet = ret
    else
      showInfo(ret)
    end
  end)
  threadpool:delay(1.5, function()
    self.isPlaying = false
    if getAwardRet then
      showInfo(getAwardRet)
    end
  end)
end

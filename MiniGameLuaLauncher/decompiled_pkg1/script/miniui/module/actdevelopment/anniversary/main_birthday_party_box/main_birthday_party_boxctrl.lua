local main_birthday_party_boxCtrl = Class("main_birthday_party_boxCtrl", ClassList.UIBaseCtrl)

function main_birthday_party_boxCtrl:Create(param)
  return ClassList.main_birthday_party_boxCtrl.new(param)
end

function main_birthday_party_boxCtrl:Init(param)
  self.super:Init(param)
end

function main_birthday_party_boxCtrl:Start()
  self.super:Start()
  self.view:ShowModelView()
end

function main_birthday_party_boxCtrl:Refresh()
  self.super:Refresh()
  self.view:UpdateTaskPageBg()
  self:initView()
  standReportEvent(self:getReportSceneID(), "PARTY_BOX", "BoxPage", "view")
end

function main_birthday_party_boxCtrl:initView()
  local config = GetInst("ActivityAnniversaryManager"):getPartyBoxConfig()
  GetInst("ActivityAnniversaryManager"):ReqPartyBoxStatus(function(ret)
    self.view:initView(ret.msg, config)
    self.hadInit = true
  end)
end

function main_birthday_party_boxCtrl:Reset()
  self.super:Reset()
  self.view:DetachView(self.view:GetActorView())
end

function main_birthday_party_boxCtrl:FGUIHandleEvent(eventName)
end

function main_birthday_party_boxCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_birthday_party_boxAutoGen", true)
end

function main_birthday_party_boxCtrl:Btn_gift_infoClick(obj, context)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear",
    "miniui/miniworld/c_weekend_package"
  })
  GetInst("MiniUIManager"):OpenUI("main_party_box_award", "miniui/miniworld/activity_anniversary_partybox", "main_party_box_awardAutoGen")
end

function main_birthday_party_boxCtrl:AddPowerBtnClick(obj, context)
  self:playAnim()
  standReportEvent(self:getReportSceneID(), "PARTY_BOX", "OpenButton", "click", {standby1 = 1})
end

function main_birthday_party_boxCtrl:AddPowerBtn_playClick(obj, context)
  local adIndex = 34
  if not t_ad_data.canShow(adIndex) then
    ShowGameTipsWithoutFilter(GetS(102657))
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
  standReportEvent(self:getReportSceneID(), "PARTY_BOX", "OpenButton", "click", {standby1 = 2})
end

function main_birthday_party_boxCtrl:playAnim()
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
      if itemId == "mis_item_3" then
        itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
      end
      local itemNum = ret.msg.bonus[1].num
      GetInst("ActivityAnniversaryManager"):OpenAnniversaryReward(itemId, itemNum)
      local param = self.model:GetIncomingParam()
      local mob = param.mob
      NewYearNetworkSubsystem:SendMsgBoxPlayAni(mob:getObjId())
    end
  end
  
  GetInst("ActivityAnniversaryManager"):ReqPartyBoxGetAward(function(ret)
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

function main_birthday_party_boxCtrl:getReportSceneID()
  local sceneID = "1003"
  return sceneID
end

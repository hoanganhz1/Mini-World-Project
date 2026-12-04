local StartGameAdPopupCtrl = Class("StartGameAdPopupCtrl", ClassList.UIBaseCtrl)

function StartGameAdPopupCtrl:Create(param)
  return ClassList.StartGameAdPopupCtrl.new(param)
end

function StartGameAdPopupCtrl:Init(param)
end

function StartGameAdPopupCtrl:Start()
end

function StartGameAdPopupCtrl:Refresh()
  self.model:InitData()
  local id = self.model:GetIncomingParam() and self.model:GetIncomingParam().id or 0
  StatisticsAD("show", id)
  if AccountManager.ad_show then
    AccountManager:ad_show(id)
  end
  local rewardID = self.model:GetRewardID()
  self.view:UpdateStartGameAdPopupView(rewardID)
end

function StartGameAdPopupCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function StartGameAdPopupCtrl:ADBtnClicked()
  print("StartGameAdPopupCtrl:ADBtnClicked")
  self:CloseBtnClicked()
  local adIndex = self.model:GetIncomingParam() and self.model:GetIncomingParam().id or 0
  
  local function callBack()
    print("call StartGameAdPopupCtrl:ADBtnClicked callBack")
    StatisticsAD("finish", adIndex)
    AD_StandReportEventResult("0", adiadIndex)
    AccountManager:ad_finish(adIndex)
    self:CloseBtnClicked()
  end
  
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adIndex)
  
  local function failCallback(result)
    AD_StandReportEventResult("0", id, true, result)
  end
  
  if curWatchADType then
    t_ad_data.curADCallBack = callBack
    t_ad_data.curADFailedCallBack = failCallback
    StatisticsAD("onclick", adIndex)
    Advertisement:request(curWatchADType, id, adIndex)
    AD_StandReportEventActive("0", id)
  else
    print("StartGameAdPopupCtrl:ADBtnClicked: no curWatchADType")
  end
end

function StartGameAdPopupCtrl:Notify(strType)
  print("StartGameAdPopupCtrl:Notify:strType = ", strType)
  local param = self.model:GetIncomingParam()
  print(param)
  if AdvertCommonHandle and param and param.gid and param.gid > 0 then
    threadpool:notify(param.gid, ErrorCode.OK, strType)
  end
end

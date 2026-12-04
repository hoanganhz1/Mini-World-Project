local getTicketsCtrl = Class("getTicketsCtrl", ClassList.UIBaseCtrl)

function getTicketsCtrl:Create(param)
  return ClassList.getTicketsCtrl.new(param)
end

function getTicketsCtrl:Init(param)
end

function getTicketsCtrl:Start()
end

function getTicketsCtrl:Refresh()
  self.view:InitGuideView(false)
  if getkv("developerStep2") == nil then
    setkv("developerStep2", 1)
    self.view:setGuideGetTicket(true)
  end
  self.view.widgets.getVoteList:setNumItems(0)
  GetInst("developerDataMgr"):ReqMissionStatus(GetInst("developerDataMgr"):GetActivityType(), function()
    self.view.widgets.getVoteList:setNumItems(GetInst("developerDataMgr"):getMissionLen())
  end)
end

function getTicketsCtrl:RefreshList()
  self.view.widgets.getVoteList:setNumItems(GetInst("developerDataMgr"):getMissionLen())
end

function getTicketsCtrl:Reset()
end

function getTicketsCtrl:FGUIHandleEvent(eventName)
end

function getTicketsCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("getTicketsAutoGen")
end

function getTicketsCtrl:GetVoteListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local task = GetInst("developerDataMgr"):getMissionConfig()[index]
  local item = tolua.cast(obj, "miniui.GComponent")
  local btnGo = obj:getChildByPath("btnGo")
  local btnGet = obj:getChildByPath("btnGet")
  local txtTaskContent = item:getChild("txtTaskContent")
  local imgTickets = item:getChild("imgTickets")
  local txtTicketNum = item:getChild("txtTicketNum")
  if task.target > 100 then
    task.target = task.target / 60
  end
  if task.event == 2 then
    local numProgress = math.floor(task.progress / 60)
    txtTaskContent:setText(task.name .. "(" .. numProgress .. "/" .. task.target .. ")")
  elseif task.event == 22 then
    local numProgress = math.floor(task.progress / 60)
    txtTaskContent:setText(task.name .. "(" .. numProgress .. "/" .. task.target .. ")")
  else
    txtTaskContent:setText(task.name .. "(" .. task.progress .. "/" .. task.target .. ")")
  end
  txtTicketNum:setText("x" .. task.bonus[1].num)
  local btnCtrl = item:getController("btnCtrl")
  if task.status == 0 then
    btnCtrl:setSelectedIndex(2)
  elseif task.status == 1 then
    btnCtrl:setSelectedIndex(0)
  elseif task.status == 2 then
    btnCtrl:setSelectedIndex(1)
  end
  item:setCustomData(index)
  if task.status == 0 then
    self:RemoveListener(btnGo)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btnGo, UIEventType_Click, function(obj, context)
      self:OnGotoBtnClick(obj, context)
    end)
    btnGo:setCustomData({
      key = tonumber(key)
    })
  end
  if task.status == 1 then
    self:RemoveListener(btnGet)
    local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(btnGet, UIEventType_Click, function(obj, context)
      local event = GetInst("developerDataMgr"):getMissionConfig()[obj:getParent():getCustomData()].event
      standReportEvent("57", "GET_VOTES", "LotteryButton", "click", {standby1 = event})
      self:OnGetRewardBtnClick(obj, context)
    end)
    btnGet:setCustomData({
      key = tonumber(key2)
    })
  end
end

function getTicketsCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function getTicketsCtrl:OnGotoBtnClick(obj, context)
  local customData = obj:getParent():getCustomData()
  local task = GetInst("developerDataMgr"):getMissionConfig()[customData]
  if task.event == 26 then
    local function callBack()
      local param = {}
      
      param.event = 26
      param.value = 1
      GetInst("developerDataMgr"):ReqMissionEvent(param, function()
        local ctrl = GetInst("MiniUIManager"):GetCtrl("getTickets")
        if ctrl then
          ctrl:RefreshList()
        end
      end)
      local adIndex = 34
      AccountManager:ad_finish(adIndex)
      StatisticsAD("finish", adIndex)
    end
    
    local adIndex = 34
    if not t_ad_data.canShow(adIndex) then
      ShowGameTipsWithoutFilter("\229\185\191\229\145\138\230\156\170\229\138\160\232\189\189\229\174\140\230\136\144")
      return
    end
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(adIndex)
    if curWatchADType then
      t_ad_data.curADCallBack = callBack
      StatisticsAD("onclick", adIndex)
      Advertisement:request(curWatchADType, id, adIndex)
    else
      print("MiNiMusicFestivalCtrl:ADBtnClicked: no curWatchADType")
    end
  elseif task.event == 15 then
    JumpToLocalMap()
  elseif task.event == 4 then
    JumpToMiniWorks()
  else
    JumpToMultiplayer()
  end
  GetInst("MiniUIManager"):CloseUI("getTicketsAutoGen")
  if GetInst("developerDataMgr"):GetActivityType() == "contest_map" then
    GetInst("MiniUIManager"):CloseUI("developerAutoGen")
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_video" then
    GetInst("MiniUIManager"):CloseUI("VideoCreationAutoGen")
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
    GetInst("MiniUIManager"):CloseUI("CommunitystarAutoGen")
  end
end

function getTicketsCtrl:OnGetRewardBtnClick(obj, context)
  local customData = obj:getParent():getCustomData()
  local index = GetInst("developerDataMgr"):getMissionConfig()[customData].index
  GetInst("developerDataMgr"):ReqGetReward(GetInst("developerDataMgr"):GetActivityType(), customData, index, function()
    self.view.widgets.getVoteList:setNumItems(GetInst("developerDataMgr"):getMissionLen())
  end)
end

function getTicketsCtrl:BtnGuideGetTicketClick()
  GetInst("developerDataMgr"):ReqGetReward(GetInst("developerDataMgr"):GetActivityType(), 1, 1, function()
    self.view.widgets.getVoteList:setNumItems(GetInst("developerDataMgr"):getMissionLen())
  end)
  self.view:setGuideGetTicket(false)
  self.view:setGuideClose(true)
end

function getTicketsCtrl:BtnGuideCloseClick()
  self.view:setGuideClose(false)
  GetInst("MiniUIManager"):CloseUI("getTicketsAutoGen")
  local ctrl = GetInst("MiniUIManager"):GetCtrl("developer")
  if ctrl then
    ctrl:GuideVote()
  end
end

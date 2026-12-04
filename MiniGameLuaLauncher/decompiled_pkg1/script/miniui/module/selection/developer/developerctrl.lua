local developerCtrl = Class("developerCtrl", ClassList.UIBaseCtrl)

function developerCtrl:Create(param)
  return ClassList.developerCtrl.new(param)
end

function developerCtrl:Init(param)
end

function developerCtrl:Start()
  self.view.widgets.bg_developer:setURL("ui/mobile/texture0/bigtex/bg_developer.png")
end

function developerCtrl:Refresh()
  self.view:InitGuideView(false)
  self.view.widgets.voteList:setNumItems(#GetInst("developerDataMgr"):GetCandidateList())
  self.view.widgets.btnList:setNumItems(2)
  self.view.widgets.btnList:setSelectedIndex(0)
  GetInst("developerDataMgr"):SetTypeBtnIndex(0)
  self.view.widgets.txtTime:setText(GetS(1001402, "2022\229\185\18001.05-01.19"))
  self.view.widgets.txtMap:setText(GetS(1001411))
  self.view.widgets.txtC:setText(GetS(1001409))
  self.view.widgets.txtT:setText(GetS(1001410))
  self:refreshNums()
  self.voteTime = 0
  if getkv("developerStep1") == nil then
    setkv("developerStep1", 1)
    self.view:setGuideGetTicket(true)
  end
end

function developerCtrl:Reset()
end

function developerCtrl:FGUIHandleEvent(eventName)
end

function developerCtrl:refreshNums()
  self.view.widgets.txtTickets:setText("x" .. GetInst("developerDataMgr"):GetAwardNum())
  self.view.widgets.txtCoupons:setText("x" .. GetInst("developerDataMgr"):GetExchangeNum())
  if GetInst("developerDataMgr"):GetWaitGetRewardNum() > 0 then
    self.view.widgets.redPointTicket:setVisible(true)
  else
    self.view.widgets.redPointTicket:setVisible(false)
  end
end

function developerCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("developerAutoGen")
end

function developerCtrl:BtnGetTicketClick()
  GetInst("MiniUIManager"):OpenUI("getTickets", "miniui/miniworld/Selection", "getTicketsAutoGen", {})
end

function developerCtrl:BtnExchangeClick()
  GetInst("MiniUIManager"):OpenUI("exchangeStore", "miniui/miniworld/Selection", "exchangeStoreAutoGen", {})
end

function developerCtrl:BtnRulesClick()
  GetInst("MiniUIManager"):OpenUI("selectionRules", "miniui/miniworld/Selection", "selectionRulesAutoGen", {})
end

function developerCtrl:BtnMapClick()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("developerDataMgr"):GetMapID(), {forceQuickUpCSRoom = true})
    if not ret then
      ShowGameTips(tips or GetS(35888))
      return
    end
    GetInst("MiniUIManager"):CloseUI("developerAutoGen")
  end)
end

function developerCtrl:VoteListItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local voteList = GetInst("developerDataMgr"):GetCandidateList()
  local candidateData = voteList[idx + 1]
  local btnVote = obj:getChildByPath("btnVote")
  local btn_introduce = obj:getChildByPath("btn_introduce")
  local loaderBg = btn_introduce:getChild("n17")
  local txtName = btn_introduce:getChild("txtName")
  local txtMiniUin = btn_introduce:getChild("txtMiniUin")
  local txtVoteNum = btn_introduce:getChild("txtVoteNum")
  local imgConcerned = btn_introduce:getChildByPath("imgConcerned")
  local txtConcerned = btn_introduce:getChildByPath("txtConcerned")
  local imgIcon = loaderBg:getChildByPath("m2_Ico")
  local imgIconFrame = loaderBg:getChildByPath("m2_IcoFrame")
  txtName:setText(candidateData.NickName)
  txtVoteNum:setText(GetS(1001432, candidateData.vote))
  txtMiniUin:setText(GetS(4714, getShortUin(candidateData.uin or 0)))
  txtConcerned:setText(GetS(1001406))
  if candidateData.attention == 0 then
    txtConcerned:setVisible(false)
    imgConcerned:setVisible(false)
  else
    txtConcerned:setVisible(true)
    imgConcerned:setVisible(true)
  end
  imgIcon:setIcon(candidateData.head_url)
  local frameFile = PEC_GetHeadFrameName(candidateData.head_id)
  imgIconFrame:setIcon(frameFile)
  self:RemoveListener(btnVote)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btnVote, UIEventType_Click, function(obj, context)
    local curTimestamp = getServerTime()
    if curTimestamp > GetInst("developerDataMgr"):GetStartEndTime() then
      ShowGameTips(GetS(1001552))
      return
    end
    if GetInst("developerDataMgr"):GetAwardNum() == 0 then
      ShowGameTips(GetS(1001435))
    else
      if self.voteTime == 0 then
        self.voteTime = getServerTime()
      else
        if (getServerTime() - self.voteTime) * 1000 < 1500 then
          ShowGameTips(GetS(1001554, 1.5))
          return
        end
        self.voteTime = getServerTime()
      end
      GetInst("developerDataMgr"):ReqVoteCandidate(GetInst("developerDataMgr"):GetActivityType(), candidateData.uin, function(retstr)
        ShowGameTips(GetS(1001436))
        txtVoteNum:setText(GetS(1001432, GetInst("developerDataMgr"):GetCandidateList()[idx + 1].vote))
        self:refreshNums()
      end, voteList[idx + 1].id)
    end
  end)
  btnVote:setCustomData({
    key = tonumber(key)
  })
  self:RemoveListener(btn_introduce)
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(btn_introduce, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):OpenUI("authorIntroduce", "miniui/miniworld/Selection", "authorIntroduceAutoGen", candidateData)
  end)
  btn_introduce:setCustomData({
    key = tonumber(key2)
  })
end

function developerCtrl:BtnListItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local txtTitle = obj:getChildByPath("title")
  local txtTitle2 = obj:getChildByPath("n3")
  if idx == 0 then
    txtTitle:setText(GetS(1001400))
    txtTitle2:setText(GetS(1001400))
  elseif idx == 1 then
    txtTitle:setText(GetS(1001401))
    txtTitle2:setText(GetS(1001401))
  end
end

function developerCtrl:BtnListClickItem(obj, context)
  local selectedIndex = self.view.widgets.btnList:getSelectedIndex()
  if selectedIndex == GetInst("developerDataMgr"):GetTypeBtnIndex() then
    return
  end
  GetInst("developerDataMgr"):SetTypeBtnIndex(selectedIndex)
  GetInst("developerDataMgr"):sortCandidates(function()
    self.view.widgets.voteList:setNumItems(#GetInst("developerDataMgr"):GetCandidateList())
  end)
end

function developerCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function developerCtrl:BtnGuideGetTicketClick()
  self.view:setGuideGetTicket(false)
  GetInst("MiniUIManager"):OpenUI("getTickets", "miniui/miniworld/Selection", "getTicketsAutoGen", {})
end

function developerCtrl:GuideVote()
  if getkv("developerStep3") == nil then
    setkv("developerStep3", 1)
    self.view:setGuideVote(true)
  end
end

function developerCtrl:BtnGuideVoteClick()
  local candidateData = GetInst("developerDataMgr"):GetCandidateList()[1]
  GetInst("developerDataMgr"):ReqVoteCandidate(GetInst("developerDataMgr"):GetActivityType(), candidateData.uin, function(retstr)
    self.view.widgets.voteList:setNumItems(#GetInst("developerDataMgr"):GetCandidateList())
    self:refreshNums()
  end)
  self.view:setGuideVote(false)
  if getkv("developerStep4") == nil then
    setkv("developerStep4", 1)
    self.view.widgets.imgTicket1:setVisible(true)
    GetInst("MiniUIComponents"):run(self.view.widgets.tran1, "Transition.play", function()
      self.view.widgets.imgTicket1:setVisible(false)
      self.view.widgets.imgTicketFly:setVisible(true)
      GTween:to({x = 204, y = 173}, {x = 978, y = 461}, 0.5):setTarget(self.view.widgets.imgTicketFly, Position_TweenPropType)
      threadpool:work(function()
        threadpool:wait(0.5)
        self.view.widgets.imgTicketFly:setVisible(false)
        self.view.widgets.imgTicket2:setVisible(true)
        GetInst("MiniUIComponents"):run(self.view.widgets.tran2, "Transition.play", function()
          self.view.widgets.imgTicket2:setVisible(false)
        end)
      end)
    end)
  end
end

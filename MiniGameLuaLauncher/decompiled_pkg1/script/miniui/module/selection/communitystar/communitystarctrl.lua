local CommunitystarCtrl = Class("CommunitystarCtrl", ClassList.UIBaseCtrl)

function CommunitystarCtrl:Create(param)
  return ClassList.CommunitystarCtrl.new(param)
end

function CommunitystarCtrl:Init(param)
end

function CommunitystarCtrl:Start()
  self.view.widgets.bg_Communitystar:setURL("ui/mobile/texture0/bigtex/bg_Communitystar.png")
end

function CommunitystarCtrl:Refresh()
  self.view.widgets.btnList:setNumItems(2)
  self.view.widgets.btnList:setSelectedIndex(0)
  GetInst("developerDataMgr"):SetTypeBtnIndex(0)
  self.view.widgets.txtTime:setText(GetS(1001402, "2022\229\185\18003.01-03.11"))
  self.view.widgets.voteList:setNumItems(#GetInst("developerDataMgr"):GetCandidateList())
  self.view.widgets.txtC:setText(GetS(1001409))
  self.view.widgets.txtT:setText(GetS(1001410))
  self:refreshNums()
  self.voteTime = 0
end

function CommunitystarCtrl:refreshNums()
  self.view.widgets.txtTickets:setText("x" .. GetInst("developerDataMgr"):GetAwardNum())
  self.view.widgets.txtCoupons:setText("x" .. GetInst("developerDataMgr"):GetExchangeNum())
  if GetInst("developerDataMgr"):GetWaitGetRewardNum() > 0 then
    self.view.widgets.redPointTicket:setVisible(true)
  else
    self.view.widgets.redPointTicket:setVisible(false)
  end
end

function CommunitystarCtrl:Reset()
end

function CommunitystarCtrl:FGUIHandleEvent(eventName)
end

function CommunitystarCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("CommunitystarAutoGen")
end

function CommunitystarCtrl:BtnExchangeClick()
  GetInst("MiniUIManager"):OpenUI("exchangeStore", "miniui/miniworld/Selection", "exchangeStoreAutoGen", {})
end

function CommunitystarCtrl:BtnRulesClick()
  GetInst("MiniUIManager"):OpenUI("selectionRules", "miniui/miniworld/Selection", "selectionRulesAutoGen", {})
end

function CommunitystarCtrl:BtnGetTicketClick()
  GetInst("MiniUIManager"):OpenUI("getTickets", "miniui/miniworld/Selection", "getTicketsAutoGen", {})
end

function CommunitystarCtrl:VoteListItemRenderer(comp, idx, obj)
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

function CommunitystarCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function CommunitystarCtrl:BtnListItemRenderer(comp, idx, obj)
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

function CommunitystarCtrl:BtnListClickItem(obj, context)
  local selectedIndex = self.view.widgets.btnList:getSelectedIndex()
  if selectedIndex == GetInst("developerDataMgr"):GetTypeBtnIndex() then
    return
  end
  GetInst("developerDataMgr"):SetTypeBtnIndex(selectedIndex)
  GetInst("developerDataMgr"):sortCandidates(function()
    self.view.widgets.voteList:setNumItems(#GetInst("developerDataMgr"):GetCandidateList())
  end)
end

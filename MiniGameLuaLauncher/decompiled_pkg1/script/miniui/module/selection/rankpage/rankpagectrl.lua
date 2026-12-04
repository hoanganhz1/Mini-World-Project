local rankPageCtrl = Class("rankPageCtrl", ClassList.UIBaseCtrl)

function rankPageCtrl:Create(param)
  return ClassList.rankPageCtrl.new(param)
end

function rankPageCtrl:Init(param)
end

function rankPageCtrl:Start()
  self.view.widgets.bg_rank:setURL("ui/mobile/texture0/bigtex/bg_rank.png")
end

function rankPageCtrl:Refresh()
  self.view.widgets.txtGouponDesc:setText(GetS(1001409))
  self.view.widgets.txtNum:setText("x" .. GetInst("developerDataMgr"):GetExchangeNum())
  self.view.widgets.txtbtnMoreMapTitle:setText(GetS(1001441))
  self.view.widgets.txtbtnMapViewTitle:setText(GetS(1001442))
  self.view.widgets.txtbtnMoreMapDesc:setText(GetS(1001420))
  self.view.widgets.txtbtnMapViewDesc:setText(GetS(1001411))
  self.view.widgets.txtbtnExchangeDesc:setText(GetS(1001440))
  GetInst("developerDataMgr"):SetTypeBtnIndex(1)
  GetInst("developerDataMgr"):sortCandidates(function()
    self.view.widgets.rankCompRankList:setNumItems(2)
  end)
  if GetInst("developerDataMgr"):GetActivityType() == "contest_map" then
    self.view.widgets.txtTimes:setText(GetS(1001412, " 01.20-01.23"))
    standReportEvent("57", "ANNUAL_RESULT", "ExhibitionButton", "view")
    standReportEvent("57", "ANNUAL_RESULT", "MoreButton", "view")
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_video" then
    self.view.widgets.txtTimes:setText(GetS(1001412, " 02.27-02.28"))
    self:HideBtns()
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
    self.view.widgets.txtTimes:setText(GetS(1001412, " 03.12-03.13"))
    self:HideBtns()
  end
  self:refreshNums()
end

function rankPageCtrl:HideBtns()
  self.view.widgets.btnMoreMap:setVisible(false)
  self.view.widgets.btnMapView:setVisible(false)
end

function rankPageCtrl:refreshNums()
  self.view.widgets.txtNum:setText("x" .. GetInst("developerDataMgr"):GetExchangeNum())
  if GetInst("developerDataMgr"):GetExchangeNum() > 0 then
    self.view.widgets.redPointTicket:setVisible(true)
  else
    self.view.widgets.redPointTicket:setVisible(false)
  end
end

function rankPageCtrl:Reset()
end

function rankPageCtrl:FGUIHandleEvent(eventName)
end

function rankPageCtrl:BtnExchangeClick()
  GetInst("MiniUIManager"):OpenUI("exchangeStore", "miniui/miniworld/Selection", "exchangeStoreAutoGen", {})
end

function rankPageCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("rankPageAutoGen")
end

function rankPageCtrl:BtnMapViewClick()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(GetInst("developerDataMgr"):GetMapID(), {forceQuickUpCSRoom = true})
    if not ret then
      ShowGameTips(tips or GetS(35888))
      return
    end
    standReportEvent("57", "ANNUAL_RESULT", "ExhibitionButton", "click")
    GetInst("MiniUIManager"):CloseUI("rankPageAutoGen")
  end)
end

function rankPageCtrl:BtnMoreMapClick()
  if GetInst("developerDataMgr"):GetMoreMap() ~= nil then
    standReportEvent("57", "ANNUAL_RESULT", "MoreButton", "click")
    open_http_link(GetInst("developerDataMgr"):GetMoreMap())
  end
end

function rankPageCtrl:RankCompRankLIstItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local txtTitle, list
  if idx == 0 then
    txtTitle = obj:getChildByPath("txtTopDesc")
    if GetInst("developerDataMgr"):GetActivityType() == "contest_map" then
      txtTitle:setText(GetS(1001413))
    elseif GetInst("developerDataMgr"):GetActivityType() == "contest_video" then
      txtTitle:setText(GetS(1001415))
    elseif GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
      txtTitle:setText(GetS(1001417))
    end
    list = obj:getChildByPath("listTopAuthor")
    list:setCustomData(1)
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp2, idx2, obj2)
      self:ListItemRenderer(comp2, idx2, obj2)
    end)
    local len = GetInst("developerDataMgr"):GetCandidateListLen()
    if 9 < len then
      list:setNumItems(10)
    else
      list:setNumItems(len)
    end
  elseif idx == 1 then
    txtTitle = obj:getChildByPath("txtTitle")
    if GetInst("developerDataMgr"):GetActivityType() == "contest_map" then
      txtTitle:setText(GetS(1001414))
    elseif GetInst("developerDataMgr"):GetActivityType() == "contest_video" then
      txtTitle:setText(GetS(1001416))
    elseif GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
      txtTitle:setText(GetS(1001418))
    end
    list = obj:getChildByPath("listExcellent")
    list:setCustomData(2)
    local len = GetInst("developerDataMgr"):GetCandidateListLen() - 10
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp2, idx2, obj2)
      self:ListItemRenderer(comp2, idx2, obj2)
    end)
    if 0 < len then
      list:setNumItems(len)
    else
      list:setNumItems(0)
    end
  end
end

function rankPageCtrl:ListItemRenderer(comp, idx, obj)
  local customdata = comp:getCustomData()
  obj = tolua.cast(obj, "miniui.GComponent")
  local voteList = GetInst("developerDataMgr"):GetCandidateList()
  local index = idx + 1
  if customdata == 2 then
    index = idx + 11
  end
  local candidateData = voteList[index]
  local btn_introduce = obj:getChildByPath("btn_rank_introduce")
  local loaderBg = btn_introduce:getChild("n6")
  local txtName = btn_introduce:getChild("txtAuthor")
  local txtMiniUin = btn_introduce:getChild("txtMiniuin")
  local txtVoteNum = btn_introduce:getChild("txtVoteNum")
  local imgIcon = loaderBg:getChildByPath("m2_Ico")
  local imgIconFrame = loaderBg:getChildByPath("m2_IcoFrame")
  txtName:setText(candidateData.NickName)
  txtVoteNum:setText(GetS(1001432, candidateData.vote))
  txtMiniUin:setText(GetS(4714, getShortUin(candidateData.uin or 0)))
  imgIcon:setIcon(candidateData.head_url)
  local frameFile = PEC_GetHeadFrameName(candidateData.head_id)
  imgIconFrame:setIcon(frameFile)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_introduce, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):OpenUI("authorIntroduce", "miniui/miniworld/Selection", "authorIntroduceAutoGen", candidateData)
  end)
end

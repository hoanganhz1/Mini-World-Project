local CreationCenterHomeView = Class("CreationCenterHomeView", ClassList.UIBaseView)

function CreationCenterHomeView:Create(param)
  return ClassList.CreationCenterHomeView.new(param)
end

function CreationCenterHomeView:Init(param)
  self.super:Init(param)
end

function CreationCenterHomeView:ShowCreatorTask(isShow)
  self.root:getChildByPath("user_panel.creatorPanel"):setVisible(isShow)
  self.root:getChildByPath("append.task_panel"):setVisible(isShow)
end

function CreationCenterHomeView:InitView()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreationCenterHomeView:InitHeadInfo(uin, info)
  GetInst("CreationCenterInterface"):SetHeadIcon(self.widgets.headIcon, self.widgets.headBord, uin)
  self.widgets.userName:setText(info.NickName)
  if info.attention_count then
    local funsStr = GetInst("CreationCenterInterface"):FormatNumStr(info.attention_count)
    self.widgets.funsNum:setText(funsStr .. GetS(210))
  end
end

function CreationCenterHomeView:InitCreatorInfo(creatorInfo)
  if creatorInfo.curLvl then
    self.widgets.creatorLvlLbl:setText(GetS(6660208) .. creatorInfo.curLvl)
  end
  if creatorInfo.dayNum then
    local dayStr = GetS(6660207, creatorInfo.dayNum)
    self.widgets.creatorDayLbl:setText(dayStr)
  end
  if creatorInfo.curScore and creatorInfo.lvlScore and creatorInfo.lvlScore > 0 then
    local str = string.format("[color=#107537]%s[/color]/%s", creatorInfo.curScore, creatorInfo.lvlScore)
    self.widgets.creatorBarLbl:setText(str)
    local pcs = creatorInfo.curScore / creatorInfo.lvlScore
    self.widgets.creatorBar:setValue(pcs * 100)
  end
end

function CreationCenterHomeView:InitNewWorkInfo(newWorkInfo)
  local mapImg = self.widgets.newWorkItem:getChild("map_img")
  local mapName = self.widgets.newWorkItem:getChild("map_name")
  local gameNum = self.widgets.newWorkItem:getChild("game_num")
  local gameTime = self.widgets.newWorkItem:getChild("game_time")
  local gameAvgTime = self.widgets.newWorkItem:getChild("game_avg_time")
  local likeNum = self.widgets.newWorkItem:getChild("like_lbl")
  local dislikeNum = self.widgets.newWorkItem:getChild("dislike_lbl")
  local collectNum = self.widgets.newWorkItem:getChild("collect_lbl")
  local rewardNum = self.widgets.newWorkItem:getChild("reward_lbl")
  local shareNum = self.widgets.newWorkItem:getChild("share_lbl")
  mapImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  mapName:setText("-")
  gameNum:setText(0)
  gameTime:setText(0)
  gameAvgTime:setText(0)
  likeNum:setText(0)
  dislikeNum:setText(0)
  collectNum:setText(0)
  rewardNum:setText(0)
  shareNum:setText(0)
  if newWorkInfo.url then
    GetInst("CreationCenterInterface"):DownImgAndSet(mapImg, newWorkInfo.url)
  end
  if newWorkInfo.name then
    mapName:setText(newWorkInfo.name)
  end
  if newWorkInfo.worldtype then
  end
  if newWorkInfo.play_count then
    local playStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.play_count)
    gameNum:setText(playStr)
  end
  if newWorkInfo.play_time then
    local ptStr = GetInst("CreationCenterInterface"):FormatSecToMS(newWorkInfo.play_time)
    gameTime:setText(ptStr)
  end
  if newWorkInfo.play_avg_time then
    local pvtStr = GetInst("CreationCenterInterface"):FormatSecToMS(newWorkInfo.play_avg_time)
    gameAvgTime:setText(pvtStr)
  end
  if newWorkInfo.praise then
    local prsStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.praise)
    likeNum:setText(prsStr)
  end
  if newWorkInfo.dislike then
    local dskStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.dislike)
    dislikeNum:setText(dskStr)
  end
  if newWorkInfo.collect then
    local cltStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.collect)
    collectNum:setText(cltStr)
  end
  if newWorkInfo.block then
    local blkStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.block)
    rewardNum:setText(blkStr)
  end
  if newWorkInfo.share then
    local shrStr = GetInst("CreationCenterInterface"):FormatNumStr(newWorkInfo.share)
    shareNum:setText(shrStr)
  end
end

function CreationCenterHomeView:InitCommentItem(item, data)
  item:setVisible(true)
  local headIcon = item:getChild("headIcon")
  local headBord = item:getChild("headBord")
  GetInst("CreationCenterInterface"):SetHeadIcon(headIcon, headBord, tonumber(data.uin))
  local userNameLble = item:getChild("userName")
  local mapNameLbl = item:getChild("mapName")
  local commentLbl = item:getChild("comment")
  local timeLbl = item:getChild("timelbl")
  userNameLble:setText(data.name)
  local textStr = GetInst("CreationCenterInterface"):FormatLenStr(data.text, 28)
  commentLbl:setText(textStr)
  local dataStr = GetInst("CreationCenterInterface"):FormatTimeStr2(data.time)
  timeLbl:setText(dataStr)
  mapNameLbl:setText("\227\128\138" .. data.map .. "\227\128\139")
end

function CreationCenterHomeView:InitNewTaskItem(itemObj, data, isFinish)
  local taskCtrl = itemObj:getController("task_controller")
  if data.info.event == 51 then
    if not isFinish then
      taskCtrl:setSelectedIndex(4)
    elseif data.info.status == 0 then
      itemObj:getChild("btn_dotask"):setTitle(GetS(6660209))
      taskCtrl:setSelectedIndex(0)
    elseif data.info.status == 1 then
      taskCtrl:setSelectedIndex(3)
    end
  elseif data.info.status == 0 then
    if data.data.jumpId ~= 0 then
      taskCtrl:setSelectedIndex(0)
    else
      taskCtrl:setSelectedIndex(1)
    end
  elseif data.info.status == 1 then
    taskCtrl:setSelectedIndex(3)
  elseif data.info.status == 2 then
    taskCtrl:setSelectedIndex(2)
  end
  local contentLbl = itemObj:getChild("content_lbl")
  local statusLbl = itemObj:getChild("status_lbl")
  local nameStr = GetInst("CreationCenterInterface"):FormatLenStr(data.data.name, 15)
  contentLbl:setText(nameStr)
  local stStr = string.format("[color=#3D4546]%s[/color]/%s", data.info.progress, data.data.target)
  statusLbl:setText(stStr)
end

function CreationCenterHomeView:InitCreatorTaskItem(itemObj, data)
  local taskCtrl = itemObj:getController("task_controller")
  local typeCtrl = itemObj:getController("type_controller")
  if data.info.status == 0 then
    if data.data.jumpId ~= 0 then
      taskCtrl:setSelectedIndex(0)
    else
      taskCtrl:setSelectedIndex(1)
    end
  elseif data.info.status == 1 then
    taskCtrl:setSelectedIndex(3)
  elseif data.info.status == 2 then
    taskCtrl:setSelectedIndex(2)
  end
  if data.info.daily == 1 then
    typeCtrl:setSelectedIndex(0)
  elseif data.info.weekly == 1 then
    typeCtrl:setSelectedIndex(1)
  elseif data.info.daily == 0 and data.info.weekly == 0 then
    typeCtrl:setSelectedIndex(2)
  end
  local contentLbl = itemObj:getChild("content_lbl")
  local awardLbl = itemObj:getChild("award_lbl")
  local statusLbl = itemObj:getChild("status_lbl")
  local nameStr = GetInst("CreationCenterInterface"):FormatLenStr(data.data.name, 12)
  contentLbl:setText(nameStr)
  local awardStr = ""
  if data.info.activityVal and 0 < data.info.activityVal then
    awardStr = GetS(6660215) .. "+" .. data.info.activityVal
  end
  if data.info.imaginationVal and 0 < data.info.imaginationVal then
    if awardStr ~= "" then
      awardStr = awardStr + "\t\t"
    end
    awardStr = awardStr .. GetS(6660216) .. "+" .. data.info.imaginationVal
  end
  awardLbl:setText(awardStr)
  local stStr = string.format("[color=#3D4546]%s[/color]/%s", data.info.progress, data.data.target)
  statusLbl:setText(stStr)
end

function CreationCenterHomeView:ShowRankInfo(isShow)
  self.root:getChildByPath("append.rank_panel"):setVisible(isShow)
end

function CreationCenterHomeView:InitRankInfo(data)
  self:ShowRankInfo(true)
  local rank_panel = self.root:getChildByPath("append.rank_panel")
  local tempData = data
  data = {}
  if tempData.list_time then
    data[1] = {}
    data[1].rankTypeName = GetS(6660449)
    data[1].infoList = tempData.list_time
  end
  if tempData.list_count then
    data[2] = {}
    data[2].rankTypeName = GetS(6660450)
    data[2].infoList = tempData.list_count
  end
  if tempData.list_active then
    data[3] = {}
    data[3].rankTypeName = GetS(6660451)
    data[3].infoList = tempData.list_active
  end
  self.widgets.hideHelpBtn:setVisible(false)
  self.widgets.tipLayer:setVisible(false)
  local nodeTable = {}
  if rank_panel then
    for i = 1, 3 do
      local block = rank_panel:getChild("blockData" .. i)
      local rankTypeName = block:getChild("rankTypeName")
      rankTypeName:setText(data[i].rankTypeName)
      local noDataTip = block:getChild("noDataTip")
      noDataTip:setVisible(true)
      for j = 1, 3 do
        local info = block:getChild("info" .. j)
        info:setVisible(false)
        local infoData = data[i].infoList[j]
        local isHaveInfoData = infoData and true or false
        if isHaveInfoData then
          info:setVisible(true)
          noDataTip:setVisible(false)
          local headIcon = info:getChild("headIcon")
          local headBord = info:getChild("headBord")
          local uin = infoData.uin
          GetInst("CreationCenterInterface"):SetHeadIcon(headIcon, headBord, tonumber(uin))
          GetInst("MiniUIEventDispatcher"):addEventListener(info:getChild("headBtn"), UIEventType_Click, function(obj, context)
            OpenNewPlayerCenter(tonumber(uin))
          end)
          info:getController("c1"):setSelectedIndex(i == 3 and 1 or 0)
          local line = info:getChild("line")
          line:setVisible(j ~= 3)
          local nickName = info:getChild("nickName")
          nickName:setText(infoData.name)
          local num = info:getChild("num")
          if infoData.num then
            local str = ""
            if i == 1 then
              infoData.num = infoData.num / 60
              str = string.format("%.1f%s", infoData.num, GetS(4975))
            else
              str = string.format("%d%s", infoData.num, GetS(502))
            end
            num:setText(str)
          end
          local rankCtrl = info:getController("rankCtrl")
          rankCtrl:setSelectedIndex(j - 1)
        end
      end
    end
  end
end

function CreationCenterHomeView:RenderInspEvtItem(itemObj, data, index)
  local dataLbl = itemObj:getChild("dataLbl")
  local evtLbl = itemObj:getChild("evtLbl")
  local detailLbl = itemObj:getChild("detailLbl")
  if data.dataEvt then
    evtLbl:setText(data.dataEvt)
  end
  if data.dataDetail then
    detailLbl:setText(data.dataDetail)
  end
  if data.dataTime then
    local m = tonumber(os.date("%m", data.dataTime / 1000))
    local d = tonumber(os.date("%d", data.dataTime / 1000))
    local dataStr = GetS(6660459, m, d)
    dataLbl:setText(dataStr)
  end
end

function CreationCenterHomeView:RenderRctActItem(itemObj, data, index)
  local actLbl = itemObj:getChild("act_name")
  local actTime = itemObj:getChild("act_time")
  local detailLbl = itemObj:getChild("detailLbl")
  local button1 = itemObj:getChild("button1")
  local button2 = itemObj:getChild("button2")
  if data.actName then
    actLbl:setText(data.actName)
  end
  if data.actDesc then
    detailLbl:setText(data.actDesc)
  end
  local curTime = AccountManager:getSvrTime() or os.time()
  local startTime = data.startTime / 1000
  if curTime >= startTime then
    if data.stopTime then
      local stopTime = data.stopTime / 1000
      local m = tonumber(os.date("%m", stopTime))
      local d = tonumber(os.date("%d", stopTime))
      local dataStr = GetS(6660459, m, d) .. "    " .. GetS(6660460)
      actTime:setText(dataStr)
    end
    if data.deadline then
      local deadline = data.deadline / 1000
      local m = tonumber(os.date("%m", deadline))
      local d = tonumber(os.date("%d", deadline))
      local dataStr = GetS(6660459, m, d) .. "    " .. GetS(6660461)
      actTime:setText(dataStr)
    end
  else
    local m = tonumber(os.date("%m", startTime))
    local d = tonumber(os.date("%d", startTime))
    local dataStr = GetS(6660459, m, d) .. "    " .. GetS(6660462)
    actTime:setText(dataStr)
  end
  if data.btnList[1] then
    button1:setVisible(true)
    button1:setText(data.btnList[1].name)
  else
    button1:setVisible(false)
  end
  if data.btnList[2] then
    button2:setVisible(true)
    button2:setText(data.btnList[2].name)
  else
    button2:setVisible(false)
  end
  if button1:isVisible() and not button2:isVisible() then
    itemObj:getController("btnpos_ctrl"):setSelectedIndex(1)
  end
end

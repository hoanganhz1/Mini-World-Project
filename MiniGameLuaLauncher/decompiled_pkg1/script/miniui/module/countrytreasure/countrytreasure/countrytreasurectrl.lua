local countryTreasureCtrl = Class("countryTreasureCtrl", ClassList.UIBaseCtrl)

function countryTreasureCtrl:Create(param)
  return ClassList.countryTreasureCtrl.new(param)
end

function countryTreasureCtrl:Init(param)
end

function countryTreasureCtrl:Start()
  ReqMapInfo(GetInst("countryTreasureDataMgr"):getMapList(), function(maps, userdata)
    if GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen") then
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl.view.widgets.mapList:setNumItems(#maps)
      GetInst("MiniUIManager"):GetUI("countryTreasureAutoGen").ctrl:RefreshMap(maps)
    end
  end)
  standReportEvent("9804", "NATIONAL_DAY_TOP", "", "view")
end

function countryTreasureCtrl:Refresh()
  self.view:UpdateBg()
  local scrollPanel = self.view.widgets.n31:getScrollPane()
  scrollPanel:setPosY(230)
  local list = self.view.root:getChild("n31")
  local rewardList = list:getChildAt(0)
  local image = rewardList:getChild("n29")
  local pvalue = 495 * GetInst("countryTreasureDataMgr"):getProgressValue()
  print("countryTreasureCtrl:Refresh( pvalue ", pvalue)
  image:setHeight(pvalue)
  local configs = GetInst("countryTreasureDataMgr").voteConfig
  for i = 1, #configs do
    local startName = 67
    local obj = rewardList:getChild("n" .. startName + i)
    self:RefreshRewardItem(obj, configs[i])
    local btnIcon = obj:getChild("n11")
    self:RemoveListener(btnIcon)
    local iconReceive = obj:getChild("n3")
    iconReceive:setVisible(configs[i].reward.haveGot)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btnIcon, UIEventType_Click, function(obj, context)
      if GetInst("countryTreasureDataMgr").accVoteNum < configs[i].voteNum then
        ShowGameTipsWithoutFilter("\230\156\170\232\190\190\229\136\176\230\138\149\231\165\168\230\149\176")
        return
      end
      if configs[i].reward.haveGot then
        return
      end
      GetInst("countryTreasureDataMgr"):GetAward(function(retstr)
        local ret = safe_string2table(retstr)
        print("countryTreasureDataMgr GetAward", ret)
        if ret.ret ~= 0 then
          return
        end
        for k, v in pairs(ret.msg.award_record) do
          configs[k].haveGot = true
        end
        SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
          {
            id = configs[i].reward.id,
            num = configs[i].reward.num
          }
        }, "")
        iconReceive:setVisible(true)
      end, i)
    end)
    btnIcon:setCustomData({
      key = tonumber(key)
    })
  end
  self.view.widgets.accuCnt:setText(GetInst("countryTreasureDataMgr").accVoteNum .. " \231\165\168")
  self.view.widgets.itemNum:setText("x" .. GetInst("countryTreasureDataMgr").voteNum)
  self.view.widgets.mapList:setNumItems(#GetInst("countryTreasureDataMgr"):getMapList())
  self.view.widgets.n31:setScrollItemToViewOnClick(false)
  self:CheckGuide()
  self:UpdateTask(GetInst("countryTreasureDataMgr"):getTaskList())
  self:CheckRedDot()
end

function countryTreasureCtrl:Reset()
end

function countryTreasureCtrl:FGUIHandleEvent(eventName)
end

function countryTreasureCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("countryTreasureAutoGen")
end

function countryTreasureCtrl:BtnShareClick()
  standReportEvent("9804", "BUTTON", "Share", "click")
  SetShareScene("Treasure")
  local isPc = GetClientInfo():isPC() and 1 or 0
  if SdkManager:isShareEnabled() then
    if GetClientInfo():isPC() then
      local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0"
      local long_url_ = url_addParams(temp_url)
      long_url_ = ns_http_sec.encodeS7Url(long_url_)
      GetClientInfo():clickCopy(long_url_)
      ShowGameTips(GetS(739), 3)
    else
      SetShareScene("Treasure")
      local para = {}
      para.shareType = MapShareType.Treasure
      para.imgPath = "ui/mobile/texture0/bigtex/bg_mapplan_share.jpg"
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_minilobby"
      })
      GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
    end
  else
    local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0"
    local long_url_ = url_addParams(temp_url)
    print("before encode:", long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    print("after encode:", long_url_)
    GetClientInfo():clickCopy(long_url_)
    ShowGameTips(GetS(739), 3)
  end
end

function countryTreasureCtrl:BtnAskClick()
  standReportEvent("9804", "BUTTON", "Help", "click")
  self.view.root:getController("ask"):setSelectedIndex(1)
end

function countryTreasureCtrl:BtnCloseAskClick()
  self.view.root:getController("ask"):setSelectedIndex(0)
end

function countryTreasureCtrl:BtnMissionCloseClick()
  self.view.root:getController("ask"):setSelectedIndex(0)
  self:CheckGuide()
end

function countryTreasureCtrl:BtnGetVoteClick()
  standReportEvent("9804", "BUTTON", "Voting", "click")
  self.view.root:getController("ask"):setSelectedIndex(2)
end

function countryTreasureCtrl:MapListItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local mapList = GetInst("countryTreasureDataMgr"):getMapList()
  local mapID = mapList[idx + 1]
  local btnCheck = obj:getChild("btnCheck")
  btnCheck:setVisible(true)
  self:RemoveListener(btnCheck)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btnCheck, UIEventType_Click, function(obj, context)
    ShowMiniWorksMapDetailByMapID(mapID)
  end)
  btnCheck:setCustomData({
    key = tonumber(key)
  })
  local voteBtn = obj:getChild("voteBtn")
  self:RemoveListener(voteBtn)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(voteBtn, UIEventType_Click, function(obj, context)
    if GetInst("countryTreasureDataMgr").voteNum == 0 then
      ShowGameTipsWithoutFilter("\230\138\149\231\165\168\229\136\184\228\184\141\232\182\179,\229\191\171\229\142\187\229\129\154\228\187\187\229\138\161\232\142\183\229\143\150\229\144\167")
      return
    end
    GetInst("countryTreasureDataMgr"):voteMap(function(retstr)
      local ret = safe_string2table(retstr)
      print("countryTreasureDataMgr voteMap", ret, GetInst("countryTreasureDataMgr").mapList)
      if ret.ret == 0 then
        GetInst("countryTreasureDataMgr").voteNum = ret.msg.ticket_count
        GetInst("countryTreasureDataMgr").accVoteNum = ret.msg.vote_count
        for i, v in ipairs(ret.msg.map_list) do
          for i1, v1 in pairs(GetInst("countryTreasureDataMgr").mapList) do
            if v.map_id == v1.map_id then
              v1.vote = v.vote
            end
            print(" v.map_id == v1.map_id ", v.map_id, v1.map_id, v1.vote, v.vote)
          end
        end
        self:Refresh()
        ShowGameTipsWithoutFilter("\230\138\149\231\165\168\230\136\144\229\138\159")
      elseif ret.msg == "vote frequently" then
        ShowGameTipsWithoutFilter("\230\138\149\231\165\168\229\164\170\229\191\171\228\186\134\239\188\140\232\175\183\230\133\162\231\130\185\230\147\141\228\189\156")
      else
        ShowGameTipsWithoutFilter(ret.msg)
      end
    end, mapID)
  end)
  voteBtn:setCustomData({
    key = tonumber(key)
  })
  local voteNum = GetInst("countryTreasureDataMgr"):getVoteNum(idx + 1)
  if 10000000 < voteNum then
    obj:getChild("voteNum"):setText("\231\165\168\230\149\176:" .. math.floor(voteNum / 10000) .. GetS(3841))
  elseif 1000000 < voteNum then
    obj:getChild("voteNum"):setText("\231\165\168\230\149\176:" .. string.format("%0.1f", voteNum / 10000) .. GetS(3841))
  elseif 100000 < voteNum then
    obj:getChild("voteNum"):setText("\231\165\168\230\149\176:" .. string.format("%0.2f", voteNum / 10000) .. GetS(3841))
  elseif 10000 <= voteNum then
    obj:getChild("voteNum"):setText("\231\165\168\230\149\176:" .. string.format("%0.3f", voteNum / 10000) .. GetS(3841))
  else
    obj:getChild("voteNum"):setText("\231\165\168\230\149\176:" .. voteNum)
  end
end

function countryTreasureCtrl:RefreshRewardItem(obj, data)
  print(" countryTreasureCtrl:RefreshRewardItem ", data)
  self.view:RefreshRewardItem(obj, data)
end

function countryTreasureCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function countryTreasureCtrl:RefreshMap(maps)
  for i = 1, #GetInst("countryTreasureDataMgr"):getMapList() do
    if i > self.view.widgets.mapList:numChildren() then
      return
    end
    local listItem = self.view.widgets.mapList:getChildAt(i - 1)
    if not listItem then
      print("        GetInst(countryTreasureDataMgr):getMapList()      ", i, GetInst("countryTreasureDataMgr"):getMapList())
      return
    end
    local map = maps[i]
    local mapName = map.name
    local len = Utf8StringLen(map.name)
    if 9 < len then
      mapName = Utf8StringSub(map.name, 8) .. "..."
    end
    print("countryTreasureCtrl map ", tostring(map))
    listItem:getChild("mapName"):setText(mapName)
    local loader = listItem:getChild("mapPic")
    print("countryTreasureCtrl:RefreshMap", listItem:getName())
    local url_list = {}
    for j = 1, #mapservice.thumbnailServers do
      local server_url = mapservice.thumbnailServers[j]
      local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
      table.insert(url_list, url)
    end
    local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
    local check_md5 = map.download_thumb_md5
    DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
      loader:setIcon(file_path)
    end)
    local desc1 = "\228\184\139\232\189\189:"
    local desc2 = "\231\165\168\230\149\176:"
    local downloadText = listItem:getChild("downLoadNum")
    local voteNum = GetInst("countryTreasureDataMgr"):getVoteNum(i)
    self.view:UpdateText(desc1, downloadText, map.download_count)
    self.view:UpdateText(desc2, listItem, voteNum)
  end
end

function countryTreasureCtrl:VoteMap(index)
  standReportEvent("9804", "BUTTON", "Voting", "click")
  local mapId = GetInst("countryTreasureDataMgr").mapList[index]
  GetInst("countryTreasureDataMgr"):voteMap(function(retstr)
    local ret = safe_string2table(retstr)
    print("countryTreasureCtrl voteMap", ret)
    if ret.ret == 0 then
      GetInst("countryTreasureDataMgr").voteNum = ret.msg.ticket_count
      GetInst("countryTreasureDataMgr").accVoteNum = ret.msg.vote_count
      for i, v in ipairs(ret.msg.map_list) do
        for i1, v1 in pairs(GetInst("countryTreasureDataMgr").mapList) do
          if v.map_id == v1.map_id then
            v1.vote = v.vote
          end
        end
      end
      self:Refresh()
      ShowGameTipsWithoutFilter("\230\138\149\231\165\168\230\136\144\229\138\159")
    else
      ShowGameTipsWithoutFilter(ret.msg)
    end
  end, mapId.map_id)
end

function countryTreasureCtrl:BtnVoteGuide1Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(1)
end

function countryTreasureCtrl:BtnVoteGuide2Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(2)
end

function countryTreasureCtrl:BtnVoteGuide3Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(3)
end

function countryTreasureCtrl:BtnVoteGuide4Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(4)
end

function countryTreasureCtrl:BtnVoteGuide5Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(5)
end

function countryTreasureCtrl:BtnVoteGuide6Click()
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:VoteMap(6)
end

function countryTreasureCtrl:BtnGetRewardGuideClick()
  self.view.root:getController("c2"):setSelectedIndex(0)
  local configs = GetInst("countryTreasureDataMgr").voteConfig
  GetInst("countryTreasureDataMgr"):GetAward(function(retstr)
    local ret = safe_string2table(retstr)
    print("countryTreasureDataMgr GetAward", ret)
    if ret.ret ~= 0 then
      return
    end
    for k, v in pairs(ret.msg.award_record) do
      configs[k].reward.haveGot = true
    end
    SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", {
      {
        id = configs[1].reward.id,
        num = configs[1].reward.num
      }
    }, "")
    self:Refresh()
  end, 1)
end

function countryTreasureCtrl:CheckGuide()
  if self.view.root:getController("ask"):getSelectedIndex() ~= 0 then
    return
  end
  if GetInst("countryTreasureDataMgr").voteNum >= 1 and GetInst("countryTreasureDataMgr").accVoteNum == 0 then
    self.view.root:getController("c2"):setSelectedIndex(1)
    return
  end
  local config = GetInst("countryTreasureDataMgr").voteConfig[1]
  if GetInst("countryTreasureDataMgr").accVoteNum >= config.voteNum and not config.reward.haveGot then
    self.view.root:getController("c2"):setSelectedIndex(2)
    return
  end
end

countryTreasureCtrl.taskIcon = {
  "icon_popup_enter",
  "icon_popup_adv",
  "icon_popup_play",
  "icon_popup_share"
}

function countryTreasureCtrl:N35N32ItemRenderer(comp, idx, obj)
  print(" countryTreasureCtrl:N35N32ItemRenderer ")
  obj = tolua.cast(obj, "miniui.GComponent")
  local taskList = GetInst("countryTreasureDataMgr"):getTaskList()
  if not taskList[idx + 1].task_progress then
    return
  end
  local title = obj:getChild("n2")
  local rewardNum = obj:getChild("n4")
  local taskIcon = obj:getChild("n1")
  local finishBtn = obj:getChild("n8")
  local finishTxt = obj:getChildByPath("n8.n1")
  local gotoBtn = obj:getChild("n6")
  local gotoTxt = obj:getChildByPath("n6.n1")
  taskIcon:setURL("ui://c_guobaoplan/popup01/" .. self.taskIcon[taskList[idx + 1].id])
  rewardNum:setText("+" .. taskList[idx + 1].vote_ticket)
  gotoTxt:setText("\229\137\141\229\190\128\229\174\140\230\136\144")
  finishTxt:setText("\233\162\134\229\143\150\229\165\150\229\138\177")
  title:setText(taskList[idx + 1].name .. "(" .. taskList[idx + 1].task_progress .. "/" .. taskList[idx + 1].target .. ")")
  self:RemoveListener(finishBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(finishBtn, UIEventType_Click, function(obj, context)
    GetInst("countryTreasureDataMgr"):GetTaskAward(function(retstr)
      GetInst("countryTreasureDataMgr"):OnTaskDataUpdate(retstr)
      self:UpdateTask(GetInst("countryTreasureDataMgr"):getTaskList())
    end, taskList[idx + 1].id)
  end)
  finishBtn:setCustomData({
    key = tonumber(key)
  })
  self:RemoveListener(gotoBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
    self.view.root:getController("ask"):setSelectedIndex(0)
    if taskList[idx + 1].event == 26 then
      local function callBack()
        local param = {}
        
        param.event = 26
        GetInst("countryTreasureDataMgr"):ReposrtTask(nil, param)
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
        print("StartGameAdPopupCtrl:ADBtnClicked: no curWatchADType")
      end
    else
    end
  end)
  gotoBtn:setCustomData({
    key = tonumber(key)
  })
  local state = taskList[idx + 1].task_status
  local controller = obj:getController("c1")
  controller:setSelectedIndex(state)
  if taskList[idx + 1].event == 26 then
    local adIndex = 34
    if t_ad_data.canShow(adIndex) then
      AccountManager:ad_show(adIndex)
    end
  end
end

function countryTreasureCtrl:UpdateTask(taskList)
  print(" countryTreasureCtrl:UpdateTask", taskList)
  self.view.widgets.n35N32:setNumItems(#taskList)
end

function countryTreasureCtrl:CheckRedDot()
  self.redDot = self.view.root:getChild("n21")
  self.redDot:setVisible(GetInst("countryTreasureDataMgr"):CheckTaskFinish())
end

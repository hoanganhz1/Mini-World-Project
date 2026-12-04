local main_mlbxtrCtrl = Class("main_mlbxtrCtrl", ClassList.UIBaseCtrl)

function main_mlbxtrCtrl:Create(param)
  return ClassList.main_mlbxtrCtrl.new(param)
end

function main_mlbxtrCtrl:Init(param)
  self.super:Init(param)
end

function main_mlbxtrCtrl:Start()
  self.super:Start()
  self.view.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_desk_newyear.png")
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  local _trans = self.view.root:getTransition("openui")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  self.view:OnStart()
end

function main_mlbxtrCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.img_map_newyear:setURL("ui/mobile/texture0/bigtex/img_map_newyear.png")
  self.view.root:getChild("loader_img03"):setURL("ui/mobile/texture0/bigtex/img_WaterCarnival_map0.png")
  local itemNum = GetInst("TangDynastyDataManager"):GetItemNum()
  self.view.widgets.itemNum:setText(itemNum .. "")
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl:updateExchangeNum(itemNum)
  end
  self.view.widgets.missionList:setNumItems(#GetInst("TangDynastyDataManager"):GetXiaoTangRenList())
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("TangDynastyDataManager").xiaotangrenMapId)
  local taskData = GetInst("TangDynastyDataManager"):GetXiaoTangRenList()[1]
  local isClicked = getkv("main_map_isClicked")
  if taskData.status == 1 and not isClicked then
    self.view.widgets.ctrl_newbie:setSelectedIndex(1)
  else
    self.view.widgets.ctrl_newbie:setSelectedIndex(0)
  end
  local configMarket = GetInst("chinesenewyearMgr").configMlbxtr
  if configMarket then
    local _, _, _, m, d = string.find(configMarket.startTime, "(%d+)-(%d+)-(%d+)")
    local _, _, _, m1, d1 = string.find(configMarket.endTime, "(%d+)-(%d+)-(%d+)")
    local lang = get_game_lang()
    if lang == GameEnum.eLang.eMSA or lang == GameEnum.eLang.eGER or lang == GameEnum.eLang.eITA or lang == GameEnum.eLang.eRUS or lang == GameEnum.eLang.eVIE or lang == GameEnum.eLang.eARA then
      self.view.root:getChild("n8"):setText(string.format(GetS(50506), d, m, d1, m1))
    else
      self.view.root:getChild("n8"):setText(string.format(GetS(50506), m, d, m1, d1))
    end
  end
  GetInst("timeReqMgr"):on("main_mlbxtrCtrl", bind(function()
    GetInst("chinesenewyearMgr"):reqMission(1, 3, nil, function(retstr)
      if not GetInst("MiniUIManager"):GetCtrl("main_mlbxtr") then
        return
      end
      ShowLoadLoopFrame(false)
      local dataMgr = GetInst("TangDynastyDataManager")
      local ret = safe_string2table(retstr)
      if ret and ret.ret and ret.ret == 0 then
        dataMgr.itemNum = ret.msg.exchange_num
        dataMgr:UpdateTangPeopleTask(ret.msg)
        self:Refresh()
        self.uin = AccountManager:getUin()
        self.lastUpdateTime = getServerTime()
      end
    end)
  end, self), nil, 5)
end

function main_mlbxtrCtrl:Reset()
  self.super:Reset()
  GetInst("timeReqMgr"):off("main_mlbxtrCtrl")
end

function main_mlbxtrCtrl:FGUIHandleEvent(eventName)
end

function main_mlbxtrCtrl:N55Click(obj, context)
  setkv("main_map_isClicked", 1)
  self.view.widgets.ctrl_newbie:setSelectedIndex(0)
  local taskData = GetInst("TangDynastyDataManager"):GetXiaoTangRenList()[1]
  GetInst("TangDynastyDataManager"):GetTaskAward(function(ret)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_mlbxtr")
    if ret.ret == 0 then
      local itemNum = ret.msg.bonus.share[1].num
      ChineseNewYearRewardUI(12934, itemNum)
      if ctrl then
        ctrl:Refresh()
      end
    else
    end
  end, taskData.id)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl.view.widgets.ctrl_newbie:setSelectedIndex(0)
  end
end

function main_mlbxtrCtrl:BtnHelpClick()
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(50509))
end

function main_mlbxtrCtrl:BtnCloseClick()
  standReportEvent("9806", "WATER_CARNIVAL", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("main_mlbxtrAutoGen")
end

function main_mlbxtrCtrl:MissionListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local missionName = item:getChild("n29")
  local icon = item:getChild("n25")
  local progressTxt = item:getChild("n24")
  local itemNum = item:getChild("n27")
  local getBtn = item:getChild("n22")
  local useBtn = item:getChild("n30")
  local gotoBtn = item:getChild("n31")
  local shareBtn = item:getChild("n32")
  local watchBtn = item:getChild("n33")
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    local getText = getBtn:getChild("title")
    local useText = useBtn:getChild("title")
    local gotoText = gotoBtn:getChild("title")
    local shareText = shareBtn:getChild("title")
    local grayText = item:getChild("n35")
    local watchText = watchBtn:getChild("title")
    missionName:setFontSize(30)
    progressTxt:setFontSize(30)
    getText:setFontSize(40)
    gotoText:setFontSize(40)
    shareText:setFontSize(40)
    watchText:setFontSize(40)
    useText:setFontSize(40)
    grayText:setFontSize(40)
  end
  self:RemoveListener(getBtn)
  self:RemoveListener(useBtn)
  self:RemoveListener(gotoBtn)
  self:RemoveListener(shareBtn)
  self:RemoveListener(watchBtn)
  local musicList = GetInst("TangDynastyDataManager"):GetXiaoTangRenList()
  local taskData = musicList[idx + 1]
  missionName:setText(taskData.name)
  itemNum:setText("x" .. taskData.bonus[1].num)
  progressTxt:setText(GetS(50513) .. " " .. taskData.progress .. "/" .. taskData.target)
  local tex = MiniuiGetItemIconTexture(12934)
  icon:setTexture(tex)
  local controller = item:getController("btn")
  if taskData.status == 1 then
    controller:setSelectedIndex(0)
  elseif taskData.status == 2 then
    controller:setSelectedIndex(5)
  end
  local event = taskData.event
  if event == 30 or event == 9 then
    if taskData.status == 0 then
      controller:setSelectedIndex(2)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
      if taskData.gain_item then
        GetInst("UIManager"):Open("Shop", {tabType = 2})
        GetInst("UIManager"):Open("ShopSkinDisplay", {
          skinId = taskData.gain_item,
          tabType = 1
        })
      else
        global_jump_ui(11)
      end
    end)
    gotoBtn:setCustomData({
      key = tonumber(key)
    })
  elseif event == 26 then
    local adIndex = 34
    if t_ad_data.canShow(adIndex) then
      AccountManager:ad_show(adIndex)
    end
    if taskData.status == 0 then
      controller:setSelectedIndex(4)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(watchBtn, UIEventType_Click, function(obj, context)
      local function callBack()
        local param = {}
        
        param.event = 26
        param.value = 1
        GetInst("TangDynastyDataManager"):ReposrtTask(param)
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
    end)
    watchBtn:setCustomData({
      key = tonumber(key)
    })
  elseif event == 28 then
    if taskData.status == 0 then
      controller:setSelectedIndex(1)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(useBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_chinesenewyear"
      })
      GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {
        c_index = 2,
        code = "",
        count = taskData.bonus[1].num
      })
    end)
    useBtn:setCustomData({
      key = tonumber(key)
    })
  elseif event == 29 then
    if taskData.status == 0 then
      controller:setSelectedIndex(3)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(shareBtn, UIEventType_Click, function(obj, context)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_chinesenewyear"
      })
      GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {c_index = 1})
      controller:setSelectedIndex(3)
    end)
    shareBtn:setCustomData({
      key = tonumber(key)
    })
  elseif event == 24 then
    if taskData.status == 0 then
      controller:setSelectedIndex(3)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(shareBtn, UIEventType_Click, function(obj, context)
      OpenShareMiniBeanUI({
        imgPath = "ui/mobile/texture0/bigtex/fx_dtzgn.png"
      })
    end)
    shareBtn:setCustomData({
      key = tonumber(key)
    })
  elseif event == 2 or event == 1 then
    if taskData.status == 0 then
      controller:setSelectedIndex(2)
      if event == 2 then
        progressTxt:setText(GetS(50513) .. " 0/1")
      end
    elseif event == 2 then
      progressTxt:setText(GetS(50513) .. " 1/1")
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
      threadpool:work(function()
        standReportEvent("9806", "WATER_CARNIVAL", "GoButton", "click", {standby1 = idx})
        InsertStandReportGameJoinParamArg({
          sceneid = "9806",
          cardid = "WATER_CARNIVAL",
          compid = "GoButton"
        })
        GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "WATER_CARNIVAL", "GoButton")
        if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
          SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
        end
        local mapId = GetInst("TangDynastyDataManager").xiaotangrenMapId
        ReqMapInfo({mapId}, function(maps)
          EnterMap(maps, nil, function(ret)
            if not ret then
              ShowGameTips(GetS(35888))
            end
          end)
        end)
        GetInst("MiniUIManager"):CloseUI("main_mlbxtrAutoGen")
        GetInst("MiniUIManager"):CloseUI("main_mapAutoGen")
      end)
    end)
    gotoBtn:setCustomData({
      key = tonumber(key)
    })
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(getBtn, UIEventType_Click, function(obj, context)
    standReportEvent("9806", "WATER_CARNIVAL", "RewardButton", "click")
    GetInst("TangDynastyDataManager"):GetTaskAward(function(ret)
      if ret.ret == 0 then
        local itemNum = ret.msg.bonus.share[1].num
        ChineseNewYearRewardUI(12934, itemNum)
        self:Refresh()
      else
        self:ShowMsg(ret.msg)
      end
    end, taskData.id)
  end)
  getBtn:setCustomData({
    key = tonumber(key)
  })
end

function main_mlbxtrCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function OpenShareMiniBeanUI(param)
  SetShareScene("TangPeople")
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    local para = {}
    para.shareType = MapShareType.TangPeople
    para.imgPath = param.imgPath
    para.pixPath = param.imgPath
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
    return
  end
  local isPc = GetClientInfo():isPC() and 1 or 0
  if SdkManager:isShareEnabled() then
    if GetClientInfo():isPC() then
      local temp_url = g_http_root .. "miniw/php_cmd?act=set_share_win_bean_data&" .. http_getS1() .. "&flag=0"
      local long_url_ = url_addParams(temp_url)
      long_url_ = ns_http_sec.encodeS7Url(long_url_)
      GetClientInfo():clickCopy(long_url_)
      ShowGameTips(GetS(739), 3)
    else
      local para = {}
      para.shareType = MapShareType.TangPeople
      para.imgPath = param.imgPath
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_minilobby"
      })
      GetInst("MiniUIManager"):OpenUI("MapAndMiniBeansShare", "miniui/miniworld/share", "MapAndMiniBeansShareAutoGen", para)
    end
  else
    return
  end
end

function main_mlbxtrCtrl:BtnEnterMapClick()
  threadpool:work(function()
    standReportEvent("9806", "WATER_CARNIVAL", "EnterButton", "click")
    InsertStandReportGameJoinParamArg({
      sceneid = "9806",
      cardid = "WATER_CARNIVAL",
      compid = "EnterButton"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "WATER_CARNIVAL", "EnterButton")
    local _trans = self.view.root:getTransition("entermap")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
    threadpool:wait(0.7)
    if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
      SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
    end
    local mapId = GetInst("TangDynastyDataManager").xiaotangrenMapId
    ReqMapInfo({mapId}, function(maps)
      EnterMap(maps, nil, function(ret)
      end)
    end)
    GetInst("MiniUIManager"):CloseUI("main_mlbxtrAutoGen")
    GetInst("MiniUIManager"):CloseUI("main_mapAutoGen")
  end)
end

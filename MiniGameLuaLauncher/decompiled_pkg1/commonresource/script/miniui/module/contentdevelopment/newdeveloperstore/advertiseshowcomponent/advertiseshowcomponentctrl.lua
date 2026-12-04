local AdvertiseShowComponentCtrl = Class("AdvertiseShowComponentCtrl", ClassList.UIBaseCtrl)

function AdvertiseShowComponentCtrl:Create(param)
  return ClassList.AdvertiseShowComponentCtrl.new(param)
end

function AdvertiseShowComponentCtrl:Init(param)
  self.super:Init(param)
  self.Buttons = {}
end

function AdvertiseShowComponentCtrl:Start()
  self.define = {}
  self.define.taskType = {MINI_POINT = 1, WATCH_AD = 2}
  self.define.AdInfo = {
    adPosition = 26,
    newAdPos = {
      {pos = 26, trigger_priority = 999999999},
      {pos = 16, trigger_priority = 999999999},
      {pos = 14, trigger_priority = 999999999}
    },
    callBack = function(isLottery, report_id)
      self:PlayAdComplete(isLottery, report_id)
    end
  }
  self.super:Start()
  self.view:InitView()
  self.model:InitData()
  GetInst("NewDeveloperStoreInterface"):WelfareReport("AdPlay", "view")
  GetInst("NewDeveloperStoreInterface"):WelfareReport("AdsAward", "view")
end

function AdvertiseShowComponentCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.exchangeList:setNumItems(self.model:GetDataNum())
  self.isHide = false
  local dataNum = self.model:GetDataNum()
  local standby1 = ""
  for i = 1, dataNum do
    local data = self.model:GetDataByIndex(i)
    local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(data.item_id)
    standby1 = standby1 .. data.item_id
    if name then
      standby1 = standby1 .. "_" .. name .. ","
    else
      standby1 = standby1 .. ","
    end
  end
  standReportEvent("6001", "PROP_AD", "Exchange", "view", {
    cid = self.model:GetMapid(),
    standby1 = standby1
  })
  self:ReqMiniPointTaskInfos()
  self.hadBuyItemIds = {}
  if not self.timeKey then
    self.timeKey = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.freshTime, function()
      self:UpdateFreshTime()
    end, 1, math.maxinteger, 0, false)
  end
  self:UpdateFreshTime()
  standReportEvent("6001", "PROP_AD", "-", "view", {
    cid = self.model:GetMapid()
  })
  standReportEvent("6001", "PROP_AD", "AdPlay", "view", {
    cid = self.model:GetMapid()
  })
end

function AdvertiseShowComponentCtrl:UpdateFreshTime()
  local freshTime = self.model:GetTaskFreshTime()
  local now = getServerNow()
  if freshTime and freshTime > now then
    self.view:ShowAwardList(true)
    local str = GetInst("TimerUtil"):GetDateFormatDHMS(freshTime - now)
    self.view.widgets.freshTime:setText(GetS(23167, str))
  else
    self.view:ShowAwardList(false)
    if self.timeKey then
      GetInst("MiniUIScheduler"):unreg(self.timeKey)
      self.timeKey = nil
    end
  end
end

function AdvertiseShowComponentCtrl:Reset()
  self.super:Reset()
  self.isHide = true
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function AdvertiseShowComponentCtrl:Remove()
  self.super:Reset()
  self.isHide = true
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function AdvertiseShowComponentCtrl:FGUIHandleEvent(eventName)
end

function AdvertiseShowComponentCtrl:Btn_advertisementClick(obj, context)
  standReportEvent("6001", "PROP_AD", "AdPlay", "click", {
    cid = self.model:GetMapid()
  })
  if not self.model:GetIsUpLoad() then
    ShowGameTipsWithoutFilter(GetS(23048), 3)
    return
  end
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(23116))
    return
  end
  GetInst("NewDeveloperStoreInterface"):WelfareReport("AdPlay", "click")
  OnReqWatchADMiniPoint(1, self.define.AdInfo)
  standReportEvent("6001", "PROP_AD", "AdPlay", "ad_play", {
    cid = self.model:GetMapid()
  })
end

function AdvertiseShowComponentCtrl:Btn_helpClick(obj, context)
  getglobal("ShopAdvertHelpFrame"):Show()
  getglobal("ShopAdvertHelpFrameTitleName"):SetText(GetS(30111))
  getglobal("ShopAdvertHelpFrameBoxContent"):SetText(GetS(30119), 73, 70, 63)
end

function AdvertiseShowComponentCtrl:PlayAdComplete(isLottery, report_id)
  GetInst("NewDeveloperStoreInterface"):WelfareReport("AdPlay", "ad_complete", "26")
  standReportEvent("6001", "PROP_AD", "AdPlay", "ad_complete", {
    cid = self.model:GetMapid()
  })
  self:ReqReportWatchAd()
end

function AdvertiseShowComponentCtrl:ExchangeListClickItem(obj, context)
  if self.buttonclick then
    self.buttonclick = false
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local viewindex = tablist:getChildIndex(item)
  local index = tablist:childIndexToItemIndex(viewindex)
  index = index + 1
  local data = self.model:GetDataByIndex(index)
  local para = {
    fullScreen = {Type = "Normal"},
    itemid = data.item_id
  }
  GetInst("MiniUIManager"):OpenUI("ItemFrom", "miniui/miniworld/NewDeveloperStore", "ItemFromAutoGen", para)
end

function AdvertiseShowComponentCtrl:ExchangeListItemRenderer(comp, idx, obj)
  self:ObjAddEvent(comp, idx, obj)
  local data = self.model:GetDataByIndex(idx + 1)
  if self.hadBuyItemIds and self.hadBuyItemIds[data.item_id] then
    data.hadbuy = self.hadBuyItemIds[data.item_id]
  else
    data.hadbuy = false
  end
  self.view:ItemReander(obj, data, self.model:GetMinipoint())
end

function AdvertiseShowComponentCtrl:ObjAddEvent(comp, idx, obj)
  if not self.Buttons[obj] then
    local item = tolua.cast(obj, "miniui.GComponent")
    self.Buttons[obj] = item
    local button = item:getChild("n8")
    GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(lobj, context)
      local data = self.model:GetDataByIndex(idx + 1)
      local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(data.item_id)
      standReportEvent("6001", "PROP_AD", "Exchange", "click", {
        cid = self.model:GetMapid(),
        standby1 = data.item_id,
        standby2 = name
      })
      self.buttonclick = true
      if button:isGrayed() then
        return
      end
      if self.model:GetIsUpLoad() then
        button:setGrayed(true)
        GetInst("NewDeveloperStoreInterface"):WelfareReport("AdsAward", "click")
        self.model:Receive(idx + 1, function(code)
          if code == 0 then
            DeveloperStoreBuyItemSuccess(data.item_id, true)
            self.hadBuyItemIds[data.item_id] = true
            self:ReqMiniPointTaskInfos()
            self:ReqReportMiniPointCost(data.cost_num)
            standReportEvent("6001", "PROP_AD", "Exchange", "success", {
              cid = self.model:GetMapid(),
              standby1 = data.item_id,
              standby2 = name,
              standby3 = data.cost_num
            })
            if not self.isHide and not tolua.isnull(self.view.widgets.exchangeList) then
              self.view.widgets.exchangeList:setNumItems(self.model:GetDataNum())
            end
          else
            standReportEvent("6001", "PROP_AD", "Exchange", "failed", {
              cid = self.model:GetMapid()
            })
          end
        end)
      else
        ShowGameTipsWithoutFilter(GetS(23048), 3)
      end
    end)
  end
end

function AdvertiseShowComponentCtrl:AwardListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local viewindex = tablist:getChildIndex(item)
  local index = tablist:childIndexToItemIndex(viewindex)
  index = index + 1
  local state = self.model:GetTaskDataByIndex(index)
  local cfg = self.model:GetTaskConfigByIndex(index)
  if state == 1 then
    self:ReqGetMiniPointTaskReward(index)
  else
    local para = {
      fullScreen = {Type = "Normal"},
      itemid = cfg.awardid
    }
    GetInst("MiniUIManager"):OpenUI("ItemFrom", "miniui/miniworld/NewDeveloperStore", "ItemFromAutoGen", para)
  end
  standReportEvent("6001", "PROP_AD", "AdReward", "click", {
    cid = self.model:GetMapid()
  })
end

function AdvertiseShowComponentCtrl:AwardListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local cfg = self.model:GetTaskConfigByIndex(index)
  local state = self.model:GetTaskDataByIndex(index)
  local opentype = self.model:GetTaskOpenType()
  local progress = self.model:GetTaskDataProgress()
  local data = {
    state = state,
    cfg = cfg,
    opentype = opentype,
    progress = progress,
    define = self.define.taskType
  }
  self.view:AwardListItemRenderer(comp, idx, obj, data)
end

function AdvertiseShowComponentCtrl:ReqMiniPointTaskInfos()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "get_cost_minidot_award_info"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(ret)
    if not ret or not ret[1] then
      return
    elseif ret[1].ret == 0 then
      if not tolua.isnull(self.view.widgets.awardList) then
        self.model:SetTaskData(ret)
        self.view.widgets.awardList:setNumItems(5)
        self.view:SetAwardListProgressBar(ret)
      end
    elseif ret[1].ret ~= 0 then
      if not TipsByHttpTimeCheckError(ret[1].ret) then
        ShowGameTipsWithoutFilter(ret[1].msg)
      end
      if ret[1].ret == -7 then
      end
    end
  end, nil, nil, true, true)
end

function AdvertiseShowComponentCtrl:ReqGetMiniPointTaskReward(taskIdx)
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "receive_minidot_award",
    taskidx = taskIdx
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local cfg = self.model:GetTaskConfigByIndex(taskIdx)
      SetGameRewardFrameInfo(GetS(3160), {
        {
          id = cfg.awardid,
          num = cfg.awardnum
        }
      }, "")
      ret.num = self.model:GetTaskDataProgress()
      if not tolua.isnull(self.view.widgets.awardList) then
        self.model:SetTaskData(ret)
        self.view.widgets.awardList:setNumItems(5)
        self.view:SetAwardListProgressBar(ret)
      end
    elseif ret[1].ret == -36 then
      ShowGameTipsWithoutFilter(GetS(70591))
    elseif ret[1].ret == -37 then
      ShowGameTipsWithoutFilter(GetS(70590))
    elseif not TipsByHttpTimeCheckError(ret[1].ret) then
      ShowGameTipsWithoutFilter(ret[1].msg)
    end
  end, nil, nil, true, true)
end

function AdvertiseShowComponentCtrl:ReqReportMiniPointCost(cost)
  ShowLoadLoopFrame(true, "ReqReportMiniPointCost")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "deduct_minidian",
    cost = cost
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("ReqReportMiniPointCost:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqReportMiniPointCost")
    print("ReqReportMiniPointCost Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
    elseif ret[1].ret ~= 0 then
      print(ret[1].msg)
    end
  end, nil, nil, true, true)
end

function AdvertiseShowComponentCtrl:ReqReportWatchAd()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "report_watch_ads"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("ReqReportWatchAd:", url)
  ns_http.func.rpc(url, function(ret)
    print("ReqReportWatchAd Rsp:", ret)
  end, nil, nil, true, true)
end

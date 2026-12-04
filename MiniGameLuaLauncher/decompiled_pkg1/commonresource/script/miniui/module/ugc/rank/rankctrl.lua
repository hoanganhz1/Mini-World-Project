local RankCtrl = Class("RankCtrl", ClassList.UIBaseCtrl)

function RankCtrl:Create(param)
  return ClassList.RankCtrl.new(param)
end

function RankCtrl:Init(param)
  self.super:Init(param)
end

function RankCtrl:Start()
  self:InitUI()
  self.curRankIndex = nil
  self.isRefreshBtn = true
  if CurWorld and CurWorld:isGameMakerRunMode() then
    if self.model:GetRankenable() then
      self.view:ShowMainBtn()
      self.view:HideList()
      self.view.showRanBtn:setVisible(true)
    else
      self.view:HideMainBtn()
      self.view:HideList()
      self.view.showRanBtn:setVisible(false)
    end
    self.view:ShowNotInitData()
    local data = UGCGetInst("RankingMgr"):GetDatas()
    if data then
      self:RefreshData(data)
    end
  else
    self.view:HideMainBtn()
    self.view:HideList()
    self.view.showRanBtn:setVisible(false)
  end
end

function RankCtrl:Refresh()
end

function RankCtrl:OnRemove()
  GetInst("UgcMsgHandler"):ClearUpRank()
  self.view:OnRemove()
  local dispatcher = GetInst("MiniUIEventDispatcher")
  if dispatcher then
    dispatcher:clearCallback(self.itemClickItemKey)
    self.itemClickItemKey = nil
    dispatcher:clearCallback(self.ranktabItemClickItemKey)
    self.ranktabItemClickItemKey = nil
    dispatcher:clearCallback(self.btnBlackkey)
    self.btnBlackkey = nil
    dispatcher:clearCallback(self.showhandlekey)
    self.showhandlekey = nil
  end
end

function RankCtrl:InitUI()
  self.view:InitView()
  self.msgHandler = GetInst("UgcMsgHandler"):GetRank()
  self._callFuncTab = self:EventTab()
  self.msgHandler:regByEventTab(self._callFuncTab)
  self.ranktabItemClickItemKey = FuiRegisterEvent(self.view.ranktab, UIEventType_ClickItem, cc.handler(self, function(this, obj, context)
    self:OnRankTabClick(obj, context)
  end))
  self.itemClickItemKey = FuiRegisterEvent(self.view.list, UIEventType_ClickItem, cc.handler(self, function(this, obj, context)
    self:OnItemClick(obj, context)
  end))
  self.btnBlackkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnBlack, UIEventType_Click, function(obj, context)
    self:CloseRank()
  end)
  self.showhandlekey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.showRanBtn, UIEventType_Click, function(obj, context)
    self:OnRankShowClick(1)
  end)
end

function RankCtrl:OnRankTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local index = item:getCustomData()
  if self.curRankIndex ~= index then
    self.view:SetTabSelect(item)
    self:ChangeRankType(index)
    self:RefreshList(true)
    self:SendStandReportData(2)
  end
end

function RankCtrl:OnItemClick(obj, context)
  local isCloud = false
  if self.curRankIndex then
    local data = self.model:GetRankData(self.curRankIndex)
    if data.cfg.scope == MapRankScope.Cloud then
      isCloud = true
    end
  end
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local userData = item:getCustomData()
  if userData and userData.uin and userData.name then
    local userinfo
    if isCloud then
      userinfo = {
        uin = userData.uin,
        name = userData.name,
        skin = 0,
        frameid = 0,
        hasAvatar = 0,
        model = 0
      }
    else
      userinfo = self:GetRoomUserInfo(userData.uin)
    end
    if userinfo and next(userinfo) then
      local size = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getSize()
      local offset = 326 - (size.width - 1280) / 2
      userinfo.aligPos = self.view.rankPanel:localToGlobal({x = offset, y = 43})
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/userInfoInteract"
      })
      GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
    end
  end
end

function RankCtrl:GetRoomUserInfo(uin)
  local userinfo = {}
  if ClientCurGame then
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 0, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo and briefInfo.uin == uin then
        userinfo.name = briefInfo.nickname
        userinfo.uin = briefInfo.uin
        userinfo.model = briefInfo.model
        userinfo.skin = briefInfo.accountSkinID
        userinfo.frameid = briefInfo.frameid
        local isHeadAvt = 0
        if briefInfo.customjson ~= nil and 0 < #briefInfo.customjson then
          isHeadAvt = tonumber(briefInfo.customjson)
        end
        userinfo.hasAvatar = isHeadAvt
        break
      end
    end
  end
  return userinfo
end

function RankCtrl:RefreshList(isScrollTop)
  if self.curRankIndex then
    local data = self.model:GetRankData(self.curRankIndex)
    self.view:RefreshRankList(data, isScrollTop)
    if data.cfg.classify == MapRankClassify.Player and data.cfg.showself == 1 then
      self.view:SetSelfInfo(self.model:GetPlayerSelfInfo(self.curRankIndex))
    end
  end
end

function RankCtrl:ChangeRankType(index)
  self.curRankIndex = index
end

function RankCtrl:CloseRank()
  self.view:HideList()
  if self.model:GetRankenable() then
    self.view.showRanBtn:setVisible(true)
  else
    self.view.showRanBtn:setVisible(false)
  end
end

function RankCtrl:OpenRank(index)
  self:OnRankShowClick(3)
  local nums = self.view.ranktab:getNumItems()
  for i = 1, nums do
    local obj = self.view.ranktab:getChildAt(i - 1)
    local idx = obj:getCustomData()
    if idx == index then
      self.view:SetTabSelect(obj)
      self:ChangeRankType(index)
      self:RefreshList()
      break
    end
  end
end

function RankCtrl:EventTab()
  local switch = {
    [RankDef.fresh_rank_data] = function(eventName, param)
      if param and param.data then
        self:RefreshData(param)
      end
    end
  }
  return switch
end

function RankCtrl:RefreshData(data)
  self.view:HideNotInitData()
  self.model:SetAllRankDatas(data.data)
  self.model:SetRankenable(data.rankenable)
  if self.isRefreshBtn then
    if self.model:GetRankenable() then
      if not self.view:GetIsShowList() then
        self.view.showRanBtn:setVisible(true)
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5012", "MINI_ADVANCEDMODE_RANK", "RankButton", "view")
    else
      self.view.showRanBtn:setVisible(false)
    end
    self.isRefreshBtn = false
  end
  if self.curRankIndex == nil then
    self.view:RefreshRankTab(self.model:GetRankTabData(), 1)
    self:ChangeRankType(1)
  end
  self:RefreshList()
end

function RankCtrl:OnRankShowClick(standby2)
  self.view:ShowList()
  self.view.showRanBtn:setVisible(false)
  if not self.model:GetIsInitData() then
    self.view:ShowNotInitData()
  end
  self:SendStandReportData(standby2)
end

function RankCtrl:SendStandReportData(standby2)
  local data = self.model:GetRankData(self.curRankIndex)
  local standby1 = 0
  if data and data.cfg then
    if data.cfg.scope == MapRankScope.Cloud then
      standby1 = 1
    elseif data.cfg.classify == MapRankClassify.Player then
      standby1 = 2
    elseif data.cfg.classify == MapRankClassify.Team then
      standby1 = 3
    elseif data.cfg.classify == MapRankClassify.All then
      standby1 = 4
    end
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5012", "MINI_ADVANCEDMODE_RANK", "RankList", "view", {standby1 = standby1, standby2 = standby2})
end

function RankCtrl:TabView()
  if self.view:GetIsShowList() then
    self:CloseRank()
    return true
  elseif self.model:GetRankenable() then
    self:OnRankShowClick(4)
    return true
  end
  return false
end

function RankCtrl:RefreshRankBtnInfo()
  local data = self.model:GetRankData(self.curRankIndex)
  if data and data.cfg then
    local cfg = data.cfg
    local ranktitle = self.view.showRanBtn:getChild("ranktitle")
    local curController = self.view.showRanBtn:getController("c1")
    if curController then
      if cfg.sorttype > 2 then
        curController:setSelectedIndex(1)
        ranktitle:setText("")
      else
        ranktitle:setText("")
        curController:setSelectedIndex(0)
      end
    end
    local rankscore = self.view.showRanBtn:getChild("rankscore")
    local iconflag = self.view.showRanBtn:getChild("iconflag")
    iconflag:setVisible(cfg.iconix ~= 0)
    iconflag:setIcon("ui://ugc_common/icon/icon_rank_" .. cfg.iconix)
    local selfdata = self.model:GetPlayerSelfInfo(self.curRankIndex)
    if selfdata then
      ranktitle:setText(selfdata.index or "")
      rankscore:setText(self.view:ChangeValue(selfdata.value) or "")
    end
  end
end

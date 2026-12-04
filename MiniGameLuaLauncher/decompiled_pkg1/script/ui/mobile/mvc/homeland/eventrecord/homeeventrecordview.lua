local HomeEventRecordView = Class("HomeEventRecordView", ClassList.UIBaseView)

function HomeEventRecordView:Create(param)
  return ClassList.HomeEventRecordView.new(param)
end

function HomeEventRecordView:Init()
  self.HomeEventRecord = getglobal("HomeEventRecord")
  self.TitleName = self:GetChild("TitleFrameName", self.HomeEventRecord)
  self.RecordList = self:GetChild("RecordList", self.HomeEventRecord)
  self.RemindList = self:GetChild("RemindList", self.HomeEventRecord)
  self.HomeEvent = self:GetChild("HomeEvent", self.HomeEventRecord)
  self.TodayVister = self:GetChild("TodayVister", self.HomeEventRecord)
  self.TotalVister = self:GetChild("TotalVister", self.HomeEventRecord)
  self.NoContentImg = self:GetChild("NoPlayer", self.HomeEventRecord)
  self.NoContentTxt = self:GetChild("EmptyTxt", self.HomeEventRecord)
  self.TitleName:SetText(GetS(41176))
end

function HomeEventRecordView:UpdateUI(visitorData)
  local visitInfo = visitorData.visit
  local event_visit = visitorData.event_visit
  self.TodayVister:SetText(visitInfo.today_num or 0)
  self.TotalVister:SetText(visitInfo.history_num or 0)
  local listDef = self.define.ListDef[1]
  self.RecordList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
  self.RecordList:setCurOffsetY(0)
  listDef = self.define.ListDef[2]
  self.RemindList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
  self.RemindList:setCurOffsetY(0)
  if #event_visit == 0 then
    self.NoContentImg:Show()
    self.NoContentTxt:Show()
  else
    self.NoContentImg:Hide()
    self.NoContentTxt:Hide()
  end
end

function HomeEventRecordView:RecordList_ResetCellItemData(cell, idx, datainfo)
  local Time = self:GetChild("Time", cell)
  Time:SetText(self:GetEventTimeStr(datainfo.event_time) or "")
  local EnterGomeMapBtn = self:GetChild("EnterFriendHomeBtn", cell)
  EnterGomeMapBtn:SetClientID(datainfo.uin or 0)
  
  local function callback(cell, uin, profile)
    local NickName = self:GetChild("Name", cell)
    local PlayerHead = self:GetChild("HeadFrame", cell)
    local PlayerHeadIcon = self:GetChild("HeadIcon", cell)
    local Sex = self:GetChild("SexIcon", cell)
    local Event = self:GetChild("Event", cell)
    local event = self.define.HomeEvent
    if profile then
      local RoleInfo = profile.RoleInfo
      if RoleInfo and RoleInfo.NickName then
        local name = ""
        if datainfo.event_id == 2 and datainfo.param1 and tonumber(datainfo.param1) then
          name = MonsterCsv:get(tonumber(datainfo.param1)).Name
        end
        Event:SetText(GetS(event[datainfo.event_id], RoleInfo.NickName, name))
        NickName:SetText(RoleInfo.NickName or "")
        HeadCtrl:SetPlayerHeadByUin(PlayerHeadIcon:GetName(), uin, RoleInfo.head_id, RoleInfo.SkinID, RoleInfo.HasAvatar)
      end
      PlayerHead:SetTexture(HeadFrameCtrl:getTexPath(profile.head_frame_id or 1))
      if profile.gender == nil or profile.gender == 0 then
        Sex:SetSize(28, 10)
        Sex:SetTexUV("icon_sex")
      elseif profile.gender == 1 then
        Sex:SetSize(25, 25)
        Sex:SetTexUV("icon_male")
      elseif profile.gender == 2 then
        Sex:SetSize(25, 25)
        Sex:SetTexUV("icon_female")
      end
    end
  end
  
  if datainfo.uin then
    GetInst("HomeLandDataManager"):GetProfileByUin(datainfo.uin, callback, cell)
  end
end

function HomeEventRecordView:RemindList_ResetCellItemData(cell, idx, datainfo)
  local name = ""
  if datainfo.param1 and tonumber(datainfo.param1) then
    print("datainfo.param1 = " .. datainfo.param1)
    if datainfo.event_id == 7 then
      local npcDef = MonsterCsv:get(tonumber(datainfo.param1))
      if npcDef and npcDef.Name then
        name = npcDef.Name
      end
      print("MonsterCsv:get, id = " .. datainfo.param1 .. ", name = " .. name)
    elseif datainfo.event_id == 8 then
      local petExploreDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("PetExploreDef", tonumber(datainfo.param1))
      if petExploreDef and petExploreDef.MapName then
        name = GetS(petExploreDef.MapName)
        print("DefMgr:getPetExploreDef, id = " .. datainfo.param1 .. ", petMap = " .. name)
      end
    end
  end
  local event = self.define.HomeEvent
  local Event = self:GetChild("Event", cell)
  Event:SetText(GetS(event[datainfo.event_id], name), 101, 116, 118)
  local height = Event:GetTotalHeight()
  Event:SetSize(170, height)
  local Time = self:GetChild("Time", cell)
  Time:SetText(self:GetEventTimeStr(datainfo.event_time) or "")
  cell:SetSize(170, height + 30)
end

function HomeEventRecordView:GetEventTimeStr(time)
  local now = os.time()
  local interval = now - time
  local Minute = 60
  local TenMinute = 10 * Minute
  local OneHour = TenMinute * 6
  local OneDay = OneHour * 24
  local SevenDays = OneDay * 7
  if interval <= TenMinute then
    return GetS(41177)
  elseif interval <= OneHour then
    return GetS(41178, math.floor(interval / Minute))
  elseif interval <= OneDay then
    return GetS(41179, math.floor(interval / OneHour))
  elseif interval <= SevenDays then
    return GetS(41180, math.floor(interval / OneDay))
  else
    return GetS(41180, 7)
  end
end

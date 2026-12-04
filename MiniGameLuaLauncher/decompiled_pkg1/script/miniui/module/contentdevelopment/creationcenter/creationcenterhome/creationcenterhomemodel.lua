local CreationCenterHomeModel = Class("CreationCenterHomeModel", ClassList.UIBaseModel)

function CreationCenterHomeModel:Create(param)
  return ClassList.CreationCenterHomeModel.new(param)
end

function CreationCenterHomeModel:Init(param)
  self.super:Init(param)
  self.creatorInfo = {}
end

function CreationCenterHomeModel:GetCreatorData(callback)
  local function RespCb(cbdata)
    if callback then
      if cbdata and cbdata.ret == 0 and cbdata.data then
        local creator = cbdata.data.creator
        
        self.creatorInfo.creator = creator
        local curLvl = creator.level
        self.creatorInfo.isCreator = creator ~= nil and next(creator) ~= nil and curLvl ~= nil
        GetInst("CreationCenterInterface"):SetIsCreator(self.creatorInfo.isCreator)
        GetInst("CreationCenterInterface"):SetCreatorInfo(self.creatorInfo)
        if creator then
          if creator.create_time then
            local dayNum = math.floor((os.time() - creator.create_time) / 86400)
            self.creatorInfo.dayNum = dayNum
          end
          self.creatorInfo.curScore = creator.score or 0
          self.creatorInfo.addScore = creator.last_add_image_score or 0
          self.creatorInfo.curLvl = curLvl
          self.creatorInfo.wkLvl = creator.week_level
          if creator.config and curLvl then
            local needScore = 0
            local preLvlScore = creator.config[curLvl - 1]
            local curLvlScore = creator.config[curLvl]
            local nextLvlScroe = creator.config[curLvl + 1]
            if nextLvlScroe then
              needScore = nextLvlScroe.s - curLvlScore.s
            end
            if curLvl == #creator.config then
              needScore = curLvlScore.s - preLvlScore.s
            else
              self.creatorInfo.curScore = self.creatorInfo.curScore - curLvlScore.s
            end
            self.creatorInfo.lvlScore = needScore
            if 0 > self.creatorInfo.curScore then
              self.creatorInfo.curScore = 0
            end
            if self.creatorInfo.curScore > self.creatorInfo.lvlScore then
              self.creatorInfo.curScore = self.creatorInfo.lvlScore
            end
          end
        end
        callback(self.creatorInfo)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("CreationCenterInterface"):SetIsCreator(false)
  GetInst("CreationCenterHomeService"):ReqCreatorInfo(RespCb)
end

function CreationCenterHomeModel:GetCreatorInfo()
  return self.creatorInfo or {}
end

function CreationCenterHomeModel:GetNoticeData(callback)
  local function RespCb(ret)
    if callback then
      if ret and ret.code == 0 and ret.data then
        local noticeInfo = {}
        
        for _, value in ipairs(ret.data) do
          local isInsert = true
          if value.notice_type and value.notice_type == 2 then
            local ntcTime = value.time
            local curTime = getServerTime()
            if ntcTime and curTime then
              local diff = curTime - ntcTime
              local t = 86400
              if 1 < diff / t then
                isInsert = false
              end
            end
          end
          if isInsert then
            table.insert(noticeInfo, value)
          end
        end
        self.noticeInfo = noticeInfo
        callback(self.noticeInfo)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqNoticeInfo(RespCb)
end

function CreationCenterHomeModel:GetNoticeDataByIdx(idx)
  if self.noticeInfo then
    return self.noticeInfo[idx]
  else
    return nil
  end
end

function CreationCenterHomeModel:GetNewWorkData(callback)
  local function RespCb(ret)
    if callback then
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqNewWorkInfo(RespCb)
end

function CreationCenterHomeModel:GetRankData(callback)
  local function RespCb(data)
    if callback then
      callback(data)
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqRankInfo(RespCb)
end

function CreationCenterHomeModel:GetCommentPanelData(callback)
  GetInst("CreatorCommentsService"):ReqCommentListByNum(2, 0, function(ret, data)
    if callback then
      callback(ret, data)
    end
  end)
end

function CreationCenterHomeModel:GetCreatorTaskData(callback)
  local function RespCb(data)
    if callback then
      callback(data)
    end
  end
  
  GetInst("CreatorTasksService"):ReqCreatorTaskInfo(RespCb)
end

function CreationCenterHomeModel:SetTaskInfoData(infoData, award_num, exchange_num)
  self.infoTaskData = {}
  self.wkGiftData = {award_num = award_num, exchange_num = exchange_num}
  local isNew = false
  for _, value in pairs(infoData) do
    if value.data.event == 51 then
      isNew = true
    end
    if value.data.event == 38 then
      table.insert(self.wkGiftData, value)
    elseif value.data.isClientShow == 1 then
      table.insert(self.infoTaskData, value)
    end
  end
  if not isNew then
    local list1 = {}
    local list2 = {}
    local list3 = {}
    for index, value in ipairs(self.infoTaskData) do
      if value.info.status == 1 then
        table.insert(list1, value)
      elseif value.info.status == 2 then
        table.insert(list3, value)
      else
        table.insert(list2, value)
      end
    end
    for _, value in ipairs(list2) do
      table.insert(list1, value)
    end
    for _, value in ipairs(list3) do
      table.insert(list1, value)
    end
    self.infoTaskData = list1
  else
    local info1 = self.infoTaskData[1]
    local info2 = self.infoTaskData[2]
    if info1 and info2 then
      self.infoTaskData[1] = info2
      self.infoTaskData[2] = info1
    end
  end
  table.sort(self.wkGiftData, function(a, b)
    return a.data.target < b.data.target
  end)
  return self.infoTaskData
end

function CreationCenterHomeModel:GetTaskInfoData()
  return self.infoTaskData or {}
end

function CreationCenterHomeModel:GetWKTaskGift()
  return self.wkGiftData
end

function CreationCenterHomeModel:GetTotalData()
  return self.totalData
end

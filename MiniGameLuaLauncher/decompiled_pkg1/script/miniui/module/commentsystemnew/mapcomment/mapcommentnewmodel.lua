local MapCommentNewModel = Class("MapCommentNewModel", ClassList.UIBaseModel)

function MapCommentNewModel:Create(param)
  return ClassList.MapCommentNewModel.new(param)
end

function MapCommentNewModel:Init(param)
  self.super:Init(param)
  self.commentList = {}
  self.secondCommentList = {}
  self.lastPull = 0
  self.totalCount = 0
  self.secondLastPull = 0
  self.secondTotalCount = 0
  self.firstTop = 0
  self.secondTop = 0
end

function MapCommentNewModel:GetInputPage()
  return self.data.incomingParam.page
end

function MapCommentNewModel:GetCommentParam()
  return self.data.incomingParam.param
end

function MapCommentNewModel:AddComment(data)
  table.insert(self.commentList, data)
end

function MapCommentNewModel:GetCommentData(index)
  return self.commentList[index]
end

function MapCommentNewModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function MapCommentNewModel:GetArchiveWorldId()
  if self.data.incomingParam.ArchiveWorldDesc then
    local owid = self.data.incomingParam.ArchiveWorldDesc.fromowid
    if owid <= 0 then
      owid = self.data.incomingParam.ArchiveWorldDesc.worldid
    end
    return owid
  end
  return 0
end

function MapCommentNewModel:GetArchiveOwner()
  if self.data.incomingParam.ArchiveWorldDesc then
    return self.data.incomingParam.ArchiveWorldDesc.realowneruin
  end
end

function MapCommentNewModel:GetCommentNum()
  return #self.commentList
end

function MapCommentNewModel:GetCommentTotal()
  return self.totalCount
end

function MapCommentNewModel:RemoveFirstComment(index)
  table.remove(self.commentList, index)
  self.totalCount = self.totalCount - 1
end

function MapCommentNewModel:RefreshData(order, offset, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  
  local function callback(ret)
    if ret ~= 0 and ret ~= 8 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.commentList = GetInst("CommentSystemServiceNew"):GetCommentByMap(worldid)
    self.lastPull = #self.commentList
    self.totalCount = GetInst("CommentSystemServiceNew"):GetCommentTotal()
    if refreshCallback then
      refreshCallback()
    end
  end
  
  local cStatus = GetInst("CommentSystemServiceNew"):GetCommentStatus(worldid)
  if cStatus ~= 2 and cStatus ~= 4 then
    GetInst("CommentSystemServiceNew"):ReqCommentList(worldid, order, offset, true, callback)
  end
end

function MapCommentNewModel:SendAddData(data, isSecond, index)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  self.commentList = GetInst("CommentSystemServiceNew"):GetCommentByMap(worldid)
  if isSecond then
    local list = self.commentList[index]
    if not list.headInfo then
      list.headInfo = {}
    end
    table.insert(list.headInfo, data)
  else
    table.insert(self.commentList, data)
  end
end

function MapCommentNewModel:RefreshDataFromCache()
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  self.commentList = GetInst("CommentSystemServiceNew"):GetCommentByMap(worldid)
end

function MapCommentNewModel:ClearData()
  self.commentList = {}
  self.lastPull = 0
  self.totalCount = 0
end

function MapCommentNewModel:ClearSecondData()
  self.secondCommentList = {}
  self.secondLastPull = 0
  self.secondTotalCount = 0
end

function MapCommentNewModel:RefreshSecondData(worldid, param, refreshCallback)
  local key = param.id1 .. param.id2
  
  local function callback(ret)
    if ret ~= 0 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.secondCommentList = GetInst("CommentSystemServiceNew"):GetSecondCommentList(key)
    self.secondLastPull = #self.secondCommentList
    if refreshCallback then
      refreshCallback(ret)
    end
  end
  
  GetInst("CommentSystemServiceNew"):ReqDetailComment(worldid, param, callback)
end

function MapCommentNewModel:sendSecondAddData(param, data)
  local key = param.id1 .. param.id2
  self.secondCommentList = GetInst("CommentSystemServiceNew"):GetSecondCommentList(key)
  table.insert(self.secondCommentList, data)
end

function MapCommentNewModel:GetSecondComment(index)
  return self.secondCommentList[index]
end

function MapCommentNewModel:GetSecondCommentNum()
  return #self.secondCommentList
end

function MapCommentNewModel:GetSecondTotal()
  return self.secondTotalCount
end

function MapCommentNewModel:SetSecondTotal(total)
  self.secondTotalCount = total
end

function MapCommentNewModel:RemoveSecondComment(index)
  table.remove(self.secondCommentList, index)
  self.secondTotalCount = self.secondTotalCount - 1
end

function MapCommentNewModel:StrickComment(index)
  local t = self.commentList[index]
end

function MapCommentNewModel:LocationRefreshFirstData(param, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  local dir = param.dir
  
  local function callback(ret, top, bottom)
    if ret ~= 0 and ret ~= 8 then
      return
    end
    if ret == 8 or ret == 5 then
      if refreshCallback then
        refreshCallback(0, dir, ret)
      end
      return
    end
    self.commentList = GetInst("CommentSystemServiceNew"):GetCommentByMap(worldid)
    local total = #self.commentList
    local num = total - self.lastPull
    self.lastPull = #self.commentList
    self.totalCount = GetInst("CommentSystemServiceNew"):GetCommentTotal()
    self.firstTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("CommentSystemServiceNew"):LocationReqCommentList(worldid, param, callback)
end

function MapCommentNewModel:GetFirstFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[1]
end

function MapCommentNewModel:GetLastFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[#self.commentList]
end

function MapCommentNewModel:LocationRefreshSecondData(param, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local key = param.id1 .. param.id2
  local dir = param.dir
  
  local function callback(ret, top, bottom)
    if ret ~= 0 and ret ~= 8 then
      return
    end
    if ret == 8 or ret == 5 then
      if refreshCallback then
        refreshCallback(nil, dir, ret)
      end
      return
    end
    self.secondCommentList = GetInst("CommentSystemServiceNew"):GetSecondCommentList(key)
    local total = #self.secondCommentList
    local num = total - self.secondLastPull
    self.secondLastPull = #self.secondCommentList
    self.secondTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("CommentSystemServiceNew"):ReqLocationDetailComment(self:GetArchiveWorldId(), param, callback)
end

function MapCommentNewModel:GetFirstSecondData()
  if not self.secondCommentList then
    return
  end
  return self.secondCommentList[1]
end

function MapCommentNewModel:GetLastSecondData()
  if not self.secondCommentList then
    return
  end
end

function MapCommentNewModel:LocationFirstCommnentIsTop()
  return self.firstTop > 0
end

function MapCommentNewModel:LocationSecondCommnentIsTop()
  return self.secondTop > 0
end

function MapCommentNewModel:GetAligmentType()
  return self.data.incomingParam.aligment or 0
end

local MapCommentModel = Class("MapCommentModel", ClassList.UIBaseModel)

function MapCommentModel:Create(param)
  return ClassList.MapCommentModel.new(param)
end

function MapCommentModel:Init(param)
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

function MapCommentModel:GetInputPage()
  return self.data.incomingParam.page
end

function MapCommentModel:GetCommentParam()
  return self.data.incomingParam.param
end

function MapCommentModel:AddComment(data)
  table.insert(self.commentList, data)
end

function MapCommentModel:GetCommentData(index)
  return self.commentList[index]
end

function MapCommentModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function MapCommentModel:GetArchiveWorldId()
  if self.data.incomingParam.ArchiveWorldDesc then
    local owid = self.data.incomingParam.ArchiveWorldDesc.fromowid
    if owid <= 0 then
      owid = self.data.incomingParam.ArchiveWorldDesc.worldid
    end
    return owid
  end
  return 0
end

function MapCommentModel:GetArchiveOwner()
  if self.data.incomingParam.ArchiveWorldDesc then
    return self.data.incomingParam.ArchiveWorldDesc.realowneruin
  end
end

function MapCommentModel:GetCommentNum()
  return #self.commentList
end

function MapCommentModel:GetCommentTotal()
  return self.totalCount
end

function MapCommentModel:RemoveFirstComment(index)
  table.remove(self.commentList, index)
  self.totalCount = self.totalCount - 1
end

function MapCommentModel:RefreshData(order, offset, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  
  local function callback(ret)
    if ret ~= 0 and ret ~= 8 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.commentList = GetInst("CommentSystemService"):GetCommentByMap(worldid)
    self.lastPull = #self.commentList
    self.totalCount = GetInst("CommentSystemService"):GetCommentTotal()
    if refreshCallback then
      refreshCallback()
    end
  end
  
  local cStatus = GetInst("CommentSystemService"):GetCommentStatus(worldid)
  if cStatus ~= 2 and cStatus ~= 4 then
    GetInst("CommentSystemService"):ReqCommentList(worldid, order, offset, true, callback)
  end
end

function MapCommentModel:RefreshDataFromCache()
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local worldid = self:GetArchiveWorldId()
  self.commentList = GetInst("CommentSystemService"):GetCommentByMap(worldid)
end

function MapCommentModel:ClearData()
  self.commentList = {}
  self.lastPull = 0
  self.totalCount = 0
end

function MapCommentModel:ClearSecondData()
  self.secondCommentList = {}
  self.secondLastPull = 0
  self.secondTotalCount = 0
end

function MapCommentModel:RefreshSecondData(worldid, param, refreshCallback)
  local key = param.id1 .. param.id2
  
  local function callback(ret)
    if ret ~= 0 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.secondCommentList = GetInst("CommentSystemService"):GetSecondCommentList(key)
    self.secondLastPull = #self.secondCommentList
    if refreshCallback then
      refreshCallback(ret)
    end
  end
  
  GetInst("CommentSystemService"):ReqDetailComment(worldid, param, callback)
end

function MapCommentModel:GetSecondComment(index)
  return self.secondCommentList[index]
end

function MapCommentModel:GetSecondCommentNum()
  return #self.secondCommentList
end

function MapCommentModel:GetSecondTotal()
  return self.secondTotalCount
end

function MapCommentModel:SetSecondTotal(total)
  self.secondTotalCount = total
end

function MapCommentModel:RemoveSecondComment(index)
  table.remove(self.secondCommentList, index)
  self.secondTotalCount = self.secondTotalCount - 1
end

function MapCommentModel:StrickComment(index)
  local t = self.commentList[index]
end

function MapCommentModel:LocationRefreshFirstData(param, refreshCallback)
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
    self.commentList = GetInst("CommentSystemService"):GetCommentByMap(worldid)
    local total = #self.commentList
    local num = total - self.lastPull
    self.lastPull = #self.commentList
    self.totalCount = GetInst("CommentSystemService"):GetCommentTotal()
    self.firstTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("CommentSystemService"):LocationReqCommentList(worldid, param, callback)
end

function MapCommentModel:GetFirstFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[1]
end

function MapCommentModel:GetLastFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[#self.commentList]
end

function MapCommentModel:LocationRefreshSecondData(param, refreshCallback)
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
    self.secondCommentList = GetInst("CommentSystemService"):GetSecondCommentList(key)
    local total = #self.secondCommentList
    local num = total - self.secondLastPull
    self.secondLastPull = #self.secondCommentList
    self.secondTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("CommentSystemService"):ReqLocationDetailComment(self:GetArchiveWorldId(), param, callback)
end

function MapCommentModel:GetFirstSecondData()
  if not self.secondCommentList then
    return
  end
  return self.secondCommentList[1]
end

function MapCommentModel:GetLastSecondData()
  if not self.secondCommentList then
    return
  end
end

function MapCommentModel:LocationFirstCommnentIsTop()
  return self.firstTop > 0
end

function MapCommentModel:LocationSecondCommnentIsTop()
  return self.secondTop > 0
end

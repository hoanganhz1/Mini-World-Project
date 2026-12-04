local SvrMapCommentModel = Class("SvrMapCommentModel", ClassList.UIBaseModel)

function SvrMapCommentModel:Create(param)
  return ClassList.SvrMapCommentModel.new(param)
end

function SvrMapCommentModel:Init(param)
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

function SvrMapCommentModel:GetInputPage()
  return self.data.incomingParam.page
end

function SvrMapCommentModel:GetCommentParam()
  return self.data.incomingParam.param
end

function SvrMapCommentModel:AddComment(data)
  table.insert(self.commentList, data)
end

function SvrMapCommentModel:GetCommentData(index)
  return self.commentList[index]
end

function SvrMapCommentModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function SvrMapCommentModel:GetArchiveWorldId()
  if self.data.incomingParam.ArchiveWorldDesc then
    local owid = self.data.incomingParam.ArchiveWorldDesc.fromowid
    if owid <= 0 then
      owid = self.data.incomingParam.ArchiveWorldDesc.worldid
    end
    return owid
  end
  return 0
end

function SvrMapCommentModel:GetArchiveOwner()
  if self.data.incomingParam.ArchiveWorldDesc then
    return self.data.incomingParam.ArchiveWorldDesc.realowneruin
  end
end

function SvrMapCommentModel:GetCommentNum()
  return #self.commentList
end

function SvrMapCommentModel:GetCommentTotal()
  return self.totalCount
end

function SvrMapCommentModel:RemoveFirstComment(index)
  table.remove(self.commentList, index)
  self.totalCount = self.totalCount - 1
end

function SvrMapCommentModel:RefreshData(order, offset, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local svrID = g_SvrMapHelper:GetSvrID()
  
  local function callback(ret)
    if ret ~= 0 and ret ~= 8 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.commentList = GetInst("SvrCommentSystemService"):GetCommentByMap(svrID)
    self.lastPull = #self.commentList
    self.totalCount = GetInst("SvrCommentSystemService"):GetCommentTotal()
    if refreshCallback then
      refreshCallback()
    end
  end
  
  local cStatus = GetInst("SvrCommentSystemService"):GetCommentStatus(svrID)
  if cStatus ~= 2 and cStatus ~= 4 then
    GetInst("SvrCommentSystemService"):ReqCommentList(svrID, order, offset, true, callback)
  end
end

function SvrMapCommentModel:SendAddData(data, isSecond, index)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  self.commentList = GetInst("SvrCommentSystemService"):GetCommentByMap(g_SvrMapHelper:GetSvrID())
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

function SvrMapCommentModel:RefreshDataFromCache()
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  self.commentList = GetInst("SvrCommentSystemService"):GetCommentByMap(g_SvrMapHelper:GetSvrID())
end

function SvrMapCommentModel:ClearData()
  self.commentList = {}
  self.lastPull = 0
  self.totalCount = 0
end

function SvrMapCommentModel:ClearSecondData()
  self.secondCommentList = {}
  self.secondLastPull = 0
  self.secondTotalCount = 0
end

function SvrMapCommentModel:RefreshSecondData(worldid, param, refreshCallback)
  local key = param.id1 .. param.id2
  
  local function callback(ret)
    if ret ~= 0 then
      ShowGameTips("req comment err ret:" .. ret, 3)
      return
    end
    self.secondCommentList = GetInst("SvrCommentSystemService"):GetSecondCommentList(key)
    self.secondLastPull = #self.secondCommentList
    if refreshCallback then
      refreshCallback(ret)
    end
  end
  
  GetInst("SvrCommentSystemService"):ReqDetailComment(worldid, param, callback)
end

function SvrMapCommentModel:sendSecondAddData(param, data)
  local key = param.id1 .. param.id2
  self.secondCommentList = GetInst("SvrCommentSystemService"):GetSecondCommentList(key)
  table.insert(self.secondCommentList, data)
end

function SvrMapCommentModel:GetSecondComment(index)
  return self.secondCommentList[index]
end

function SvrMapCommentModel:GetSecondCommentNum()
  return #self.secondCommentList
end

function SvrMapCommentModel:GetSecondTotal()
  return self.secondTotalCount
end

function SvrMapCommentModel:SetSecondTotal(total)
  self.secondTotalCount = total
end

function SvrMapCommentModel:RemoveSecondComment(index)
  table.remove(self.secondCommentList, index)
  self.secondTotalCount = self.secondTotalCount - 1
end

function SvrMapCommentModel:StrickComment(index)
  local t = self.commentList[index]
end

function SvrMapCommentModel:LocationRefreshFirstData(param, refreshCallback)
  if not self.data.incomingParam.ArchiveWorldDesc then
    return
  end
  local svrID = g_SvrMapHelper:GetSvrID()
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
    self.commentList = GetInst("SvrCommentSystemService"):GetCommentByMap(svrID)
    local total = #self.commentList
    local num = total - self.lastPull
    self.lastPull = #self.commentList
    self.totalCount = GetInst("SvrCommentSystemService"):GetCommentTotal()
    self.firstTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("SvrCommentSystemService"):LocationReqCommentList(svrID, param, callback)
end

function SvrMapCommentModel:GetFirstFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[1]
end

function SvrMapCommentModel:GetLastFirstData()
  if not self.commentList then
    return
  end
  return self.commentList[#self.commentList]
end

function SvrMapCommentModel:LocationRefreshSecondData(param, refreshCallback)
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
    self.secondCommentList = GetInst("SvrCommentSystemService"):GetSecondCommentList(key)
    local total = #self.secondCommentList
    local num = total - self.secondLastPull
    self.secondLastPull = #self.secondCommentList
    self.secondTop = top or 0
    if refreshCallback then
      refreshCallback(num, dir, ret)
    end
  end
  
  GetInst("SvrCommentSystemService"):ReqLocationDetailComment(g_SvrMapHelper:GetSvrID(), param, callback)
end

function SvrMapCommentModel:GetFirstSecondData()
  if not self.secondCommentList then
    return
  end
  return self.secondCommentList[1]
end

function SvrMapCommentModel:GetLastSecondData()
  if not self.secondCommentList then
    return
  end
end

function SvrMapCommentModel:LocationFirstCommnentIsTop()
  return self.firstTop > 0
end

function SvrMapCommentModel:LocationSecondCommnentIsTop()
  return self.secondTop > 0
end

function SvrMapCommentModel:GetAligmentType()
  return self.data.incomingParam.aligment or 0
end

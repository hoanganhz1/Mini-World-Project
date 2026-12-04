local WelfareShowComponentModel = Class("WelfareShowComponentModel", ClassList.UIBaseModel)

function WelfareShowComponentModel:Create(param)
  return ClassList.WelfareShowComponentModel.new(param)
end

function WelfareShowComponentModel:Init(param)
  self.super:Init(param)
end

function WelfareShowComponentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function WelfareShowComponentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function WelfareShowComponentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function WelfareShowComponentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function WelfareShowComponentModel:InitData()
  self.Upconfig = {}
  self.config = {}
  local CtypeTbl = GetInst("NewDeveloperStoreInterface"):GetWelfareCtypeTbl()
  local ret, result = pcall(JSON.decode, JSON, self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.config)
  if ret and result then
    self.config = result
    local svrTime = getServerNow()
    for k, v in pairs(self.config) do
      if v.open == 1 then
        if v.ctype >= CtypeTbl.ct_consume_money and v.ctype <= CtypeTbl.ct_consume_minidian then
          local valid = true
          if v.limit_stime and v.limit_day and utils.ts2day(v.limit_stime + v.limit_day * 86400) - utils.ts2day(svrTime) <= 0 then
            valid = false
          end
          if valid then
            table.insert(self.Upconfig, v)
          end
        else
          table.insert(self.Upconfig, v)
        end
      end
    end
    self:Sort()
  end
end

function WelfareShowComponentModel:SetLikeAndDislike(like, dislike)
  self.Like = like
  self.DisLike = dislike
end

function WelfareShowComponentModel:SetHaveComment(state)
  self.haveComment = state
end

function WelfareShowComponentModel:GetHaveComment()
  if self.haveComment and self.haveComment.comment1 and self.haveComment.comment1 > 0 then
    return true
  end
  return false
end

function WelfareShowComponentModel:CheckHaveOpration()
  if self.Like ~= nil and self.DisLike ~= nil and (self.Like or self.DisLike) then
    return true
  end
  return false
end

function WelfareShowComponentModel:GetDataNum()
  return #self.Upconfig
end

function WelfareShowComponentModel:GetDataByIndex(index)
  return self.Upconfig[index]
end

function WelfareShowComponentModel:GetDataids()
  return self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.ids
end

function WelfareShowComponentModel:Sort()
  local lefttable = {}
  local consumetable = {}
  local middletable = {}
  local righttable = {}
  local noids = true
  local CtypeTbl = GetInst("NewDeveloperStoreInterface"):GetWelfareCtypeTbl()
  local idsTbl = self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.ids
  for k, v in pairs(self.Upconfig) do
    noids = true
    if idsTbl then
      for key, value in pairs(idsTbl) do
        if v.id == value then
          table.insert(righttable, v)
          noids = false
          break
        end
      end
    end
    if noids then
      if GetInst("NewDeveloperStoreInterface"):CheckCondition(v.ctype, self:GetMapid(), self:CheckHaveOpration(), self:GetHaveComment()) then
        if v.ctype >= CtypeTbl.ct_consume_money and v.ctype <= CtypeTbl.ct_consume_minidian then
          table.insert(consumetable, v)
        else
          table.insert(lefttable, v)
        end
      else
        table.insert(middletable, v)
      end
    end
  end
  
  local function cmp(a, b)
    return a.ctype < b.ctype
  end
  
  table.sort(lefttable, cmp)
  table.sort(consumetable, cmp)
  table.sort(middletable, cmp)
  table.sort(righttable, cmp)
  local alltable = {}
  for key, value in pairs(lefttable) do
    table.insert(alltable, value)
  end
  for key, value in pairs(consumetable) do
    table.insert(alltable, value)
  end
  for key, value in pairs(middletable) do
    table.insert(alltable, value)
  end
  for key, value in pairs(righttable) do
    table.insert(alltable, value)
  end
  self.Upconfig = alltable
end

function WelfareShowComponentModel:Rewards(index, callfun)
  local cdata = self:GetDataByIndex(index)
  if cdata and cdata.id then
    GetInst("NewDeveloperStoreServer"):RecRewards(self:GetMapid(), 2, cdata.id, self:GetAuthorUin(), function(code, msg, ldata)
      if code == 0 then
        if ldata and ldata.ids then
          self.data.incomingParam.para.WareInfo.Welfareinfo.Welfareinfo.ids = ldata.ids.cids and ldata.ids.cids or ldata.ids
          self:Sort()
        end
        if callfun then
          callfun()
        end
      else
        ShowGameTipsWithoutFilter(msg)
      end
    end)
  end
end

function WelfareShowComponentModel:FlushData(fun)
  GetInst("NewDeveloperStoreInterface"):FlushRemoteWelfareInfo(function()
    self:InitData()
    if fun then
      fun()
    end
  end)
end

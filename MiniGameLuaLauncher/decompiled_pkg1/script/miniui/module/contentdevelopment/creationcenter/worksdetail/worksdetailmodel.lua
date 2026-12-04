local WorksDetailModel = Class("WorksDetailModel", ClassList.UIBaseModel)

function WorksDetailModel:Create(param)
  return ClassList.WorksDetailModel.new(param)
end

function WorksDetailModel:Init(param)
  self.super:Init(param)
end

function WorksDetailModel:SetIncomingParam(param)
  self.worldid = param.worldid
  self.worlddata = param.worlddata
  self.mapInfo = param.mapInfo
  self.isNotUpload = param.isNotUpload
end

function WorksDetailModel:GetWorldId()
  return self.worldid
end

function WorksDetailModel:GetWorldData()
  return self.worlddata
end

function WorksDetailModel:GetMapInfo()
  return self.mapInfo
end

function WorksDetailModel:GetIsNotUpload()
  return self.isNotUpload
end

function WorksDetailModel:GetWorkDataById(worldid, callback)
  local function RespCb(ret)
    if callback then
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqWorkInfoById(worldid, RespCb)
end

local BTDebugModel = Class("BTDebugModel", ClassList.UIBaseModel)

function BTDebugModel:Create(param)
  return ClassList.BTDebugModel.new(param)
end

function BTDebugModel:Init()
  self.data.btreeid = 0
end

function BTDebugModel:UpdateFrameType()
  local incomingParam = self:GetIncomingParam()
  local btreeid = incomingParam and incomingParam.btreeid
  if self.data.btreeid ~= btreeid then
    self:Clean()
    self.data.btreeid = btreeid
    return true
  end
  return false
end

function BTDebugModel:Clean()
end

function BTDebugModel:GetShowData(key)
  local btreeid = self.data.btreeid
  local btree = btreeid and BTManager and BTManager:GetInstance(btreeid)
  if not btree then
    return nil
  end
  local pnode = btree:GetNodeByKey(key)
  if not pnode then
    return nil
  end
  local showdata = {}
  local luadata = pnode:LockLuaData()
  pcall(function()
    if pnode:GetShowData("nodetype", luadata) and luadata:GetType() == BTLuaDataType_String then
      showdata.nodetype = luadata:GetValue_String()
    end
    if pnode:GetShowData("active", luadata) and luadata:GetType() == BTLuaDataType_Bool then
      showdata.active = luadata:GetValue_Bool()
    end
    if pnode:GetShowData("tip", luadata) and luadata:GetType() == BTLuaDataType_String then
      showdata.tip = luadata:GetValue_String()
    end
  end)
  pnode:UnlockLuaData()
  return showdata
end

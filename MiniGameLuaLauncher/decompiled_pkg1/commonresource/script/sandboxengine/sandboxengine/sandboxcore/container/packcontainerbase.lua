PackContainerLuaBase = ClassNative("PackContainerLuaBase", function(num, base_index, player)
  return PackContainerLua:new(num, base_index, player)
end)
local __private = {}

function PackContainerLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function PackContainerLuaBase:index2GridCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:index2GridBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  local usertype = tolua.type(ret)
  if usertype then
    result:SetData_Userdata(usertype, ret)
  end
  return result
end

function PackContainerLuaBase:afterChangeGridCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:afterChangeGridBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function PackContainerLuaBase:canPutItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canPutItemBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function PackContainerLuaBase:onAttachUICallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onAttachUIBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function PackContainerLuaBase:onDetachUICallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onDetachUIBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function PackContainerLuaBase:getGridCountCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getGridCountBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function PackContainerLuaBase:addItemLuaCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:addItemLuaBase(param.resid, param.num, param.durable, param.userdata, param.userdata_str, param.enchant)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function PackContainerLuaBase:addItem_byGridCopyDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:addItem_byGridCopyDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function __private:autoBindCallBack()
  local schedulerName = {
    "index2Grid",
    "afterChangeGrid",
    "canPutItem",
    "onAttachUI",
    "onDetachUI",
    "getGridCount",
    "addItemLua",
    "addItem_byGridCopyData"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("PackContainerLua not find callback function" .. v)
    end
  end
end

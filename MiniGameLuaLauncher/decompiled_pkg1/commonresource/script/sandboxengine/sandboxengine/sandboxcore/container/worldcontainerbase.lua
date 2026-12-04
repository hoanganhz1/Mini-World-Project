WorldContainerLuaBase = ClassNative("WorldContainerLuaBase", function(baseindex)
  return WorldContainerLua:new(baseindex)
end)
local __private = {}

function WorldContainerLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function WorldContainerLuaBase:enterWorldCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:enterWorldBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:startVehicleCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:startVehicleBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:leaveWorldCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:leaveWorldBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getObjTypeCallBack(pContent)
end

function WorldContainerLuaBase:canAddToChunkCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canAddToChunkBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getItemAndAttribCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getItemAndAttribBase(param.pItemInfos, param.pAttrInfos)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:syncItemUserdataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:syncItemUserdataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:syncCustomActorModelDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:syncCustomActorModelDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:syncFullyCustomModelDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:syncFullyCustomModelDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:updateCustomActorModelDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:updateCustomActorModelDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:updateFullyCustomModelDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:updateFullyCustomModelDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:updateTickCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:updateTickBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:updateDisplayCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:updateDisplayBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:dropItemsCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:dropItemsBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:calComparatorInputOverrideCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:calComparatorInputOverrideBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:index2GridCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:index2GridBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  local usertype = tolua.type(ret)
  if usertype then
    result:SetData_Userdata(usertype, ret)
  end
  return result
end

function WorldContainerLuaBase:canPutItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canPutItemBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:onAttachUICallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onAttachUIBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:onDetachUICallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onDetachUIBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:onAttachToMechCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onAttachToMechBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:onDetachFromMechCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onDetachFromMechBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:addOpenUINCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:addOpenUINBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:removeOpenUINCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:removeOpenUINBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:afterChangeGridCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:afterChangeGridBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:resetOpenUINsCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:resetOpenUINsBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:checkPutItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:checkPutItemBase(param.itemid, param.num)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getGridByItemIDCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getGridByItemIDBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  local usertype = tolua.type(ret)
  if usertype then
    result:SetData_Userdata(usertype, ret)
  end
  return result
end

function WorldContainerLuaBase:replaceGridByBluePrintCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:replaceGridByBluePrintBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getTextCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getTextBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:setTextCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setTextBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getAttribCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getAttribBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:needSetPasswordCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:needSetPasswordBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:setPasswordCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setPasswordBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getPasswordCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getPasswordBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:getBPFileNameCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getBPFileNameBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:getBPDataStrCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getBPDataStrBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:StartWorkingCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:StartWorkingBase(param.sheetName, param.authorName)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:MakeCustoModelCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:MakeCustoModelBase(param.uin, param.modelname, param.modeldesc, param.modeltype)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:setBrushMonsterAttrCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setBrushMonsterAttrBase(param.MobResID, param.everyNum, param.maxNum, param.spawnWide, param.spawnHigh, param.spawnDelay, param.numSwitch, param.DelaySwitch)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getBrushMonsterAttrCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getBrushMonsterAttrBase()
  local result = MNSandbox.SandboxResult(self, true)
  local usertype = tolua.type(ret)
  if usertype then
    result:SetData_Userdata(usertype, ret)
  end
  return result
end

function WorldContainerLuaBase:bindCustomAvatarCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:bindCustomAvatarBase(param.bonename, param.modelfilename, param.scale, param.yaw, param.pitch, param.offsetx, param.offsety, param.offsetz)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:setRateByPowerCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setRateByPowerBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:outsideWorkAreaCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:outsideWorkAreaBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getMachineAttributeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getMachineAttributeBase(param.iType, param.bNeedCal)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:checkIfCanGenVehicleCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:checkIfCanGenVehicleBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:preVehicleBlockCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:preVehicleBlockBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:buildVehicleBlockCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:buildVehicleBlockBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getVehicleBuildInfoCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getVehicleBuildInfoBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:VehicleCentroidDisplayCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:VehicleCentroidDisplayBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:clearCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:clearBase()
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:addItemByCountCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:addItemByCountBase(param.itemid, param.num)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:removeItemByCountCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:removeItemByCountBase(param.itemid, param.num)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:updateActionerDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:updateActionerDataBase(param.jsonstr, param.startPos, param.rotateType)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getActionerDataStrCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getActionerDataStrBase(param.fromWorkShop, param.start)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:setSensorValueCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setSensorValueBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getSensorValueCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getSensorValueBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:getIsSensorReverCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getIsSensorReverBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:setIsSensorReverCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setIsSensorReverBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:setSensorValueAndIsReverCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setSensorValueAndIsReverBase(param.value, param.b)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getEditFlagCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getEditFlagBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getLootResultInfoSizeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getLootResultInfoSizeBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:getLootResultInfoByTypeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getLootResultInfoByTypeBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:setTombStoneTitleCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setTombStoneTitleBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:setTombStoneContentCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setTombStoneContentBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:getTombStoneTitleCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getTombStoneTitleBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:getTombStoneContentCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getTombStoneContentBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:getMobGiftNumCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getMobGiftNumBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:setTemperatureLevCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:setTemperatureLevBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:canEditActorModelCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canEditActorModelBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:canEditFullyCustomModelCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:canEditFullyCustomModelBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getGridNumCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getGridNumBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:getBaseIndexCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getBaseIndexBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Number(ret)
  return result
end

function WorldContainerLuaBase:remoteMarkBlockForUpdateCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:remoteMarkBlockForUpdateBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:resetEntityBySyncDataCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:resetEntityBySyncDataBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:convertRotateByBluePrintCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:convertRotateByBluePrintBase(param)
  local result = MNSandbox.SandboxResult(self, true)
  return result
end

function WorldContainerLuaBase:shieldDialogueCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:shieldDialogueBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:doOpenContainerCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:doOpenContainerBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_Bool(ret)
  return result
end

function WorldContainerLuaBase:getContainerNameCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getContainerNameBase()
  local result = MNSandbox.SandboxResult(self, true)
  result:SetData_String(ret)
  return result
end

function WorldContainerLuaBase:saveJsonCallBack(pContent)
end

function WorldContainerLuaBase:loadJsonCallBack(pContent)
end

function __private:autoBindCallBack()
  local schedulerName = {
    "enterWorld",
    "startVehicle",
    "leaveWorld",
    "getObjType",
    "canAddToChunk",
    "getItemAndAttrib",
    "syncItemUserdata",
    "syncCustomActorModelData",
    "syncFullyCustomModelData",
    "updateCustomActorModelData",
    "updateFullyCustomModelData",
    "updateTick",
    "updateDisplay",
    "dropItems",
    "calComparatorInputOverride",
    "index2Grid",
    "canPutItem",
    "onAttachUI",
    "onDetachUI",
    "onAttachToMech",
    "onDetachFromMech",
    "addOpenUIN",
    "removeOpenUIN",
    "afterChangeGrid",
    "resetOpenUINs",
    "checkPutItem",
    "getGridByItemID",
    "replaceGridByBluePrint",
    "getText",
    "setText",
    "getAttrib",
    "needSetPassword",
    "setPassword",
    "getPassword",
    "getBPFileName",
    "getBPDataStr",
    "StartWorking",
    "MakeCustoModel",
    "setBrushMonsterAttr",
    "getBrushMonsterAttr",
    "bindCustomAvatar",
    "setRateByPower",
    "outsideWorkArea",
    "getMachineAttribute",
    "checkIfCanGenVehicle",
    "preVehicleBlock",
    "buildVehicleBlock",
    "getVehicleBuildInfo",
    "VehicleCentroidDisplay",
    "clear",
    "addItemByCount",
    "removeItemByCount",
    "updateActionerData",
    "getActionerDataStr",
    "setSensorValue",
    "getSensorValue",
    "getIsSensorRever",
    "setIsSensorRever",
    "setSensorValueAndIsRever",
    "getEditFlag",
    "getLootResultInfoSize",
    "getLootResultInfoByType",
    "setTombStoneTitle",
    "setTombStoneContent",
    "getTombStoneTitle",
    "getTombStoneContent",
    "getMobGiftNum",
    "setTemperatureLev",
    "canEditActorModel",
    "canEditFullyCustomModel",
    "getGridNum",
    "getBaseIndex",
    "remoteMarkBlockForUpdate",
    "resetEntityBySyncData",
    "convertRotateByBluePrint",
    "shieldDialogue",
    "doOpenContainer",
    "getContainerName",
    "saveJson",
    "loadJson"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("WorldContainerLua not find callback function" .. v)
    end
  end
end

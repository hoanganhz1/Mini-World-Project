local BuffAction = ClassEx("BuffAction", ClassList.TestCaseBase)
local SWIMMY_BUFF = 230
local QUICK_BUFF = 1
local CUSTOM_BUFF_1 = 50000002

function BuffAction:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  self:IsCustomBuff()
  self:GetBuffData()
  self:GetBuffCfg()
  self:HasBuff()
  self:CompareBuff()
  self:AddReplaceAndRemoveBuff()
  self:TestOtherApi()
end

function BuffAction:IsCustomBuff()
  local isCustomBuff1 = GameVM.Buff:isCustomBuff(SWIMMY_BUFF)
  local isCustomBuff2 = GameVM.Buff:isCustomBuff(CUSTOM_BUFF_1)
  if ErrorCode.OK ~= isCustomBuff1 and ErrorCode.OK == isCustomBuff2 then
    self:Log("isCustomBuff: true")
  else
    self:Log("isCustomBuff: false")
    self:SetIsSuccessEx(false)
  end
end

function BuffAction:GetBuffData()
  local buffInfo = {id = SWIMMY_BUFF, lvl = 2}
  local code, buff, level = GameVM.Buff:getBuffData(buffInfo)
  if ErrorCode.OK == code and SWIMMY_BUFF == buff and 2 == level then
    self:Log("getBuffData: true")
  else
    self:Log("getBuffData: false")
    self:SetIsSuccessEx(false)
  end
end

function BuffAction:GetBuffCfg()
  local buff = SWIMMY_BUFF
  local level = 2
  local code, buffid = GameVM.Buff:getBuffCfg({id = buff, lvl = level})
  if ErrorCode.OK == code and buff * 1000 + level == buffid then
    self:Log("getBuffCfg: true")
  else
    self:Log("getBuffCfg: false")
    self:SetIsSuccessEx(false)
  end
end

function BuffAction:HasBuff()
  local flag = true
  local playerid = GameVM.Trigger.Player:getHost()
  local buff1 = {id = 999, lvl = 1}
  local addBuff = GameVM.Trigger.Buff:addBuff(playerid, buff1, true)
  local hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff1)
  if addBuff and hasBuff then
  else
    flag = false
  end
  if addBuff then
    local removeBuff = GameVM.Trigger.Buff:removeBuff(playerid, buff1)
    local hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff1)
    if removeBuff and not hasBuff then
    else
      flag = false
    end
  end
  if flag then
    self:Log("hasBuff: true")
  else
    self:Log("hasBuff: false")
  end
  self:SetIsSuccessEx(flag)
end

function BuffAction:CompareBuff()
  local flag = true
  if not GameVM.Trigger.Buff:compareBuff({id = 999, lvl = 1}, 999001) then
    flag = false
  end
  if GameVM.Trigger.Buff:compareBuff({id = 230, lvl = 1}, 999001) then
    flag = false
  end
  if flag then
    self:Log("compareBuff: true")
  else
    self:Log("compareBuff: false")
  end
  self:SetIsSuccessEx(flag)
end

function BuffAction:AddReplaceAndRemoveBuff()
  local flag = true
  local playerid = GameVM.Trigger.Player:getHost()
  local buff1 = {id = 999, lvl = 1}
  local buff2 = {id = 230, lvl = 1}
  local addBuff = GameVM.Trigger.Buff:addBuff(playerid, buff1, true)
  local hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff1)
  if addBuff and hasBuff then
    self:Log("addBuff: true")
    local replaceBuff = GameVM.Trigger.Buff:replaceBuff(playerid, buff1, buff2, true)
    hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff2)
    if replaceBuff and hasBuff then
      self:Log("replaceBuff: true")
      local removeBuff = GameVM.Trigger.Buff:removeBuff(playerid, buff2)
      hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff2)
      if removeBuff and not hasBuff then
        self:Log("removeBuff: true")
      else
        self:Log("removeBuff: false")
        flag = false
      end
    else
      self:Log("replaceBuff: false")
      local removeBuff = GameVM.Trigger.Buff:removeBuff(playerid, buff1)
      hasBuff = GameVM.Trigger.Buff:hasBuff(playerid, buff1)
      if removeBuff and not hasBuff then
        self:Log("removeBuff: true")
      else
        self:Log("removeBuff: false")
      end
      flag = false
    end
  else
    self:Log("addBuff: false")
    flag = false
  end
  self:SetIsSuccessEx(flag)
end

function BuffAction:TestOtherApi()
  local goodBuff = {id = QUICK_BUFF, lvl = 3}
  local badBuff = {id = SWIMMY_BUFF, lvl = 1}
  local time = 30
  local addGoodBuff = GameVM.Trigger.Buff:addBuff(self.playerid, goodBuff, false, time)
  local addBadBuff = GameVM.Trigger.Buff:addBuff(self.playerid, badBuff, true)
  local code, num
  code, num = GameVM.Buff:getBuffNumByBuffid(self.playerid, QUICK_BUFF)
  if ErrorCode.OK == code and 1 == num then
    self:Log("getBuffNumByBuffid: true")
  else
    self:Log("getBuffNumByBuffid: false")
    self:SetIsSuccessEx(false)
  end
  local buffList
  code, num, buffList = GameVM.Buff:getBuffList(self.playerid)
  if ErrorCode.OK == code and 2 == num then
    self:Log("getBuffList: true")
  else
    self:Log("getBuffList: false")
    self:SetIsSuccessEx(false)
  end
  local index
  code, index = GameVM.Buff:getBuffIndex(self.playerid, QUICK_BUFF)
  if buffList and QUICK_BUFF == buffList[index] then
    self:Log("getBuffIndex: true")
  else
    self:Log("getBuffIndex: false")
    self:SetIsSuccessEx(false)
  end
  local tick
  code, tick = GameVM.Buff:getBuffLeftTime(self.playerid, QUICK_BUFF)
  if ErrorCode.OK == code and tick == time then
    self:Log("getBuffLeftTick: true")
    self:Log("getBuffLeftTime: true")
  else
    self:Log("getBuffLeftTick: false")
    self:Log("getBuffLeftTime: false")
    self:SetIsSuccessEx(false)
  end
  local name
  code, name = GameVM.Buff:getBuffName(self.playerid, QUICK_BUFF)
  if ErrorCode.OK == code and "" ~= name then
    self:Log("getBuffName: true")
  else
    self:Log("getBuffName: false")
    self:SetIsSuccessEx(false)
  end
  local hasGoodBuff, hasBadBuff
  code = GameVM.Buff:clearAllBadBuff(self.playerid)
  hasGoodBuff = GameVM.Trigger.Buff:hasBuff(self.playerid, goodBuff)
  hasBadBuff = GameVM.Trigger.Buff:hasBuff(self.playerid, badBuff)
  if ErrorCode.OK == code and hasGoodBuff and not hasBadBuff then
    self:Log("clearAllBadBuff: true")
  else
    self:Log("clearAllBadBuff: false")
    self:SetIsSuccessEx(false)
  end
  code = GameVM.Buff:clearAllBuff(self.playerid)
  hasGoodBuff = GameVM.Trigger.Buff:hasBuff(self.playerid, goodBuff)
  if ErrorCode.OK == code and not hasGoodBuff then
    self:Log("clearAllBuff: true")
  else
    self:Log("clearAllBuff: false")
    self:SetIsSuccessEx(false)
  end
end

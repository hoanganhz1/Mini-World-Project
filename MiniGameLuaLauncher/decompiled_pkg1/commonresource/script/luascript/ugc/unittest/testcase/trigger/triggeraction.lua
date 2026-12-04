local TriggerAction = ClassEx("TriggerAction", ClassList.TestCaseBase)

function TriggerAction:OnStart()
  local envid = get_game_env()
  if envid == 0 then
    self.triggerid1 = "142894795616345507109670"
    self.triggerid2 = "142894795616347851897659"
  else
    self.triggerid1 = "100004475916342780846901"
    self.triggerid2 = "10000447591634783265135"
  end
  self:ExecuteTrigger()
  self:ExeTriggerTimes()
  self:SetTriggerActive()
  self:SetTriggerListActive()
  self:RunScript()
end

function TriggerAction:ExecuteTrigger()
  local pos1 = self.CommTools:GetPlayPos()
  GameVM.Trigger:exeTrigger(self.triggerid2)
  local pos2 = self.CommTools:GetPlayPos()
  if pos1.x + 5 == pos2.x then
    self:Log("ExecuteTrigger: true")
  else
    self:Log("ExecuteTrigger: false")
    self:SetIsSuccessEx(false)
  end
end

function TriggerAction:ExeTriggerTimes()
  local pos1 = self.CommTools:GetPlayPos()
  GameVM.Trigger:exeTriggerTimes(1, 2, self.triggerid2, nil, false)
  local pos2 = self.CommTools:GetPlayPos()
  if pos1.x + 10 == pos2.x then
    self:Log("exeTriggerTimes: true")
  else
    self:Log("exeTriggerTimes: false")
    self:SetIsSuccessEx(false)
  end
end

function TriggerAction:SetTriggerActive()
  GameVM.Trigger:setTriggerActive(self.triggerid1, false)
  local isActive = GameVM.Trigger:getTriggerActive(self.triggerid1)
  if false == isActive then
    self:Log("setTriggerActive: true")
  else
    self:Log("setTriggerActive: false")
    self:SetIsSuccessEx(false)
  end
end

function TriggerAction:SetTriggerListActive()
  local triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(self.triggerid1)
  if triggerInfo then
    local triggerList = {}
    for _, v in ipairs(triggerInfo) do
      if v.triggerid then
        table.insert(triggerList, v.triggerid)
      end
    end
    GameVM.Trigger:setTriggerListActive(triggerList, false)
    local isActive = GameVM.Trigger:getTriggerActive(self.triggerid2)
    if false == isActive then
      self:Log("setTriggerListActive: true")
    else
      self:Log("setTriggerListActive: false")
      self:SetIsSuccessEx(false)
    end
  else
    self:Log("setTriggerListActive: false")
    self:SetIsSuccessEx(false)
  end
end

function TriggerAction:RunScript()
  local function runCode()
    local luascript = [[

local host = Player:getHostUin()
    Player:setAttr(host,2, 50)]]
    local scriptname = "    \230\156\170\229\145\189\229\144\141\232\132\154\230\156\172"
    local f = LoadLuaScript(luascript, scriptname)
    if f then
      f()
    end
  end
  
  runCode()
  local host = GameVM.Player:getHostUin()
  local code, hp = GameVM.Player:getAttr(host, 2)
  if code == ErrorCode.OK and hp == 50 then
    self:Log("runScript: true")
  else
    self:Log("runScript: false")
    self:SetIsSuccessEx(false)
  end
end

local GameApi = ClassEx("GameApi", ClassList.TestCaseBase)

function GameApi:DoGameEnd()
  local ret = GameVM.Game:doGameEnd()
  if ret == ErrorCode.OK then
    self:Log("doGameEnd: true")
  else
    self:Log("doGameEnd: false")
    self:SetIsSuccessEx(false)
  end
end

function GameApi:GetDefString()
  local ret, str = GameVM.Game:getDefString(1)
  if ret == ErrorCode.OK and type(str) == "string" then
    self:Log("getDefString: true")
  else
    self:Log("getDefString: false")
    self:SetIsSuccessEx(false)
  end
end

function GameApi:SetScriptVar()
  local index = 1
  local val = 5
  local ret = GameVM.Game:setScriptVar(index, val)
  if ret == ErrorCode.OK then
    self:Log("setScriptVar: true")
  else
    self:Log("setScriptVar: false")
    self:SetIsSuccessEx(false)
  end
  local result, getVal = GameVM.Game:getScriptVar(index)
  if result == ErrorCode.OK and getVal == 5 then
    self:Log("getScriptVar: true")
  else
    self:Log("getScriptVar: false")
    self:SetIsSuccessEx(false)
  end
  ret = GameVM.Game:sendScriptVars2Client()
  if ret == ErrorCode.OK then
    self:Log("sendScriptVars2Client: true")
  else
    self:Log("sendScriptVars2Client: false")
    self:SetIsSuccessEx(false)
  end
end

function GameApi:AddGlobalEffect()
  local playerPos = self.CommTools:GetPlayPos()
  local ret, effectid = GameVM.Game:addRenderGlobalEffect("particles/Fog.ent")
  if ret == ErrorCode.OK and effectid ~= nil then
    self:Log("addRenderGlobalEffect: true")
  else
    self:Log("addRenderGlobalEffect: false")
    self:SetIsSuccessEx(false)
  end
  if not effectid then
    return
  end
  if GameVM.Game:setRenderGlobalEffectPos(effectid, playerPos.x, playerPos.y, playerPos.z) == ErrorCode.OK then
    self:Log("setRenderGlobalEffectPos: true")
  else
    self:Log("setRenderGlobalEffectPos: false")
    self:SetIsSuccessEx(false)
  end
  if GameVM.Game:setRenderGlobalEffectScale(effectid, 2, 2, 2) == ErrorCode.OK then
    self:Log("setRenderGlobalEffectScale: true")
  else
    self:Log("setRenderGlobalEffectScale: false")
    self:SetIsSuccessEx(false)
  end
  if GameVM.Game:removeRenderGlobalEffect(effectid) == ErrorCode.OK then
    self:Log("removeRenderGlobalEffect: true")
  else
    self:Log("removeRenderGlobalEffect: true")
    self:SetIsSuccessEx(false)
  end
end

function GameApi:MsgBox()
  GameVM.Game:msgBox("\230\181\139\232\175\149\231\148\168\228\190\139\230\181\139\232\175\149")
end

function GameApi:OnStart()
  self:SetScriptVar()
  self:AddGlobalEffect()
  self:MsgBox()
end

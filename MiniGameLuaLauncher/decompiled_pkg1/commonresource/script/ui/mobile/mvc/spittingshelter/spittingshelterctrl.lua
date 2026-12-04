local spittingShelterCtrl = Class("spittingShelterCtrl", ClassList.UIBaseCtrl)

function spittingShelterCtrl:Create(param)
  return ClassList.spittingShelterCtrl.new(param)
end

function spittingShelterCtrl:Init(param)
  self.Alpha = 1
  self.curLookDir = nil
end

function spittingShelterCtrl:Start()
end

function spittingShelterCtrl:Refresh()
  self.Alpha = 1
  if CurMainPlayer == nil then
    return
  end
  self.curLookDir = CurMainPlayer:getLookDir()
  self.view:UpdatePanel(self.Alpha)
end

function spittingShelterCtrl:Reset()
end

function spittingShelterCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function spittingShelterCtrl:spittingShelter_OnUpdate()
  if CurMainPlayer == nil then
    return
  end
  local NewLookDir = CurMainPlayer:getLookDir()
  local Dir = Rainbow.Vector3f()
  Dir.x = self.curLookDir.x - NewLookDir.x
  Dir.y = self.curLookDir.y - NewLookDir.y
  Dir.z = self.curLookDir.z - NewLookDir.z
  local DirDist = Dir:LengthSqr()
  self.Alpha = self.Alpha - 0.05 * (DirDist + 1)
  if self.Alpha <= 0 then
    self:CloseBtnClicked()
    return
  end
  self.view:UpdatePanel(self.Alpha)
end

local Alpha = 1
local curLookDir, spittingShelter, spittingShelterMask, lastTick

function spittingShelter_OnShow()
  Alpha = 1
  curLookDir = CurMainPlayer:getLookDir()
  spittingShelter = getglobal("spittingShelter")
  spittingShelterMask = getglobal("spittingShelterMask")
  lastTick = CommonUtil:getSystemTick()
end

function spittingShelter_OnHide()
end

function spittingShelter_OnUpdate()
  if CurMainPlayer == nil then
    return
  end
  local NowTick = CommonUtil:getSystemTick()
  local NewLookDir = CurMainPlayer:getLookDir()
  local Dir = Rainbow.Vector3f()
  Dir.x = curLookDir.x - NewLookDir.x
  Dir.y = curLookDir.y - NewLookDir.y
  Dir.z = curLookDir.z - NewLookDir.z
  local DirDist = Dir:LengthSqr() * 5
  Alpha = Alpha - (NowTick - lastTick) / 15000 * (DirDist * 3 + 1)
  if Alpha <= 0 then
    spittingShelter:Hide()
    return
  end
  lastTick = NowTick
  spittingShelterMask:SetBlendAlpha(Alpha)
end

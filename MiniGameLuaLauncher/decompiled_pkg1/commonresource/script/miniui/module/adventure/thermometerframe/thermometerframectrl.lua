local thermometerFrameCtrl = ClassEx("thermometerFrameCtrl", ClassList.UIBaseCtrl)

function thermometerFrameCtrl:Create(param)
  return ClassList.thermometerFrameCtrl.new(param)
end

function thermometerFrameCtrl:Init(param)
  self.super:Init(param)
end

function thermometerFrameCtrl:setPosIndex()
  self.view.mainFrameCtrl:setSelectedIndex(2)
  if getglobal("RoleAttrFrame"):IsShown() or GetInst("MiniUIManager"):IsShown("RoleAttrFrame") then
    self.view.mainFrameCtrl:setSelectedIndex(2)
  elseif getglobal("WaterPressureGauges"):IsShown() then
    self.view.mainFrameCtrl:setSelectedIndex(0)
  else
    self.view.mainFrameCtrl:setSelectedIndex(1)
  end
end

function thermometerFrameCtrl:InitView()
  if MainPlayerAttrib ~= nil then
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    self.rootNode = self.view.root
    local width = scence:getWidth()
    self.rootNode:setWidth(width)
    self:setPosIndex()
    local frameY = self.view.root:getY()
    local frameX = self.view.root:getX()
    if frameY ~= 0 or frameX ~= 0 then
      self.view.root:setY(0)
      self.view.root:setX(0)
    end
    local posTemperature = MainPlayerAttrib:getFinalPosTemperature()
    local playerTemperature = MainPlayerAttrib:getTemperature()
    posTemperature = posTemperature > TEMPERATURE_MAX_HEAT and TEMPERATURE_MAX_HEAT or posTemperature
    posTemperature = posTemperature < TEMPERATURE_MIN_ICE and TEMPERATURE_MIN_ICE or posTemperature
    local black_rotation = self.view.widgets.black_needle:getRotation()
    local PosDegree = 0
    if -3 <= posTemperature and posTemperature <= 3 then
      PosDegree = posTemperature * 14
    elseif 3 < posTemperature then
      PosDegree = 42 + (posTemperature - 3) * 7
    elseif posTemperature < -3 then
      PosDegree = -42 + (posTemperature + 3) * 7
    end
    local PlayerDegree = 0
    if -3 <= playerTemperature and playerTemperature <= 3 then
      PlayerDegree = playerTemperature * 14
    elseif 3 < playerTemperature then
      PlayerDegree = 42 + (playerTemperature - 3) * 7
    elseif playerTemperature < -3 then
      PlayerDegree = -42 + (playerTemperature + 3) * 7
    end
    local DegreeTemp = math.abs(PosDegree - black_rotation)
    if DegreeTemp <= 4 then
      black_rotation = PosDegree
    end
    if PosDegree > black_rotation then
      self.view.widgets.black_needle:setRotation(black_rotation + 2)
    elseif PosDegree < black_rotation then
      self.view.widgets.black_needle:setRotation(black_rotation - 2)
    else
      self.view.widgets.black_needle:setRotation(PosDegree)
    end
    self.view.widgets.white_needle:setRotation(PlayerDegree)
    if black_rotation < self.ColdTemp then
      self.view.widgets.left_png:setVisible(true)
      self.view.widgets.left_png:setAlpha((-1 * black_rotation - -1 * self.ColdTemp) / 84)
    elseif black_rotation > self.HotTemp then
      self.view.widgets.right_png:setVisible(true)
      self.view.widgets.right_png:setAlpha((black_rotation - self.HotTemp) / 84)
    else
      self.view.widgets.left_png:setVisible(false)
      self.view.widgets.right_png:setVisible(false)
    end
    local mainFrameALpha = self.view.widgets.thermometerFrame:getAlpha()
    if black_rotation < self.ColdTemp or black_rotation > self.HotTemp or PlayerDegree < self.ColdTemp or PlayerDegree > self.HotTemp then
      if mainFrameALpha < 1 and 0 <= mainFrameALpha then
        self.view.widgets.thermometerFrame:setAlpha(mainFrameALpha + 0.05)
      else
        self.view.widgets.thermometerFrame:setAlpha(1)
      end
      self.tick = 50
      self.view.widgets.thermometerFrame:setVisible(true)
    elseif self.tick ~= nil and 0 < self.tick then
      self.tick = self.tick - 1
    elseif 0 < mainFrameALpha - 0.01 then
      self.view.widgets.thermometerFrame:setAlpha(mainFrameALpha - 0.02)
    else
      self.view.widgets.thermometerFrame:setVisible(false)
      self.view.widgets.thermometerFrame:setAlpha(0)
    end
  else
    GetInst("MiniUIManager"):CloseUI("thermometerFrameAutoGen")
  end
end

function thermometerFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function thermometerFrameCtrl:Refresh()
end

function thermometerFrameCtrl:Reset()
end

function thermometerFrameCtrl:FGUIHandleEvent(eventName)
end

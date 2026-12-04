local function struct2table(cstruct, tab)
  local target = {}
  
  for k, v in pairs(tab) do
    if v and cstruct[v] then
      target[v] = cstruct[v]
    end
  end
  return target
end

local function table2struct(cstruct, tab)
  for k, v in pairs(tab) do
    if v and cstruct[v] then
      cstruct[v] = k
    end
  end
end

local DisplayBoard = ClassEx("DisplayBoard", ClassList.TestCaseBase)

function DisplayBoard:OnStart()
  self.curdisplayboardID = 40000001
  self:CreateDisBoard()
  self:showBoard()
  self:setBoardPicture()
end

function DisplayBoard:CreateDisBoard()
  local playerid = GameVM.Trigger.Player:getHost()
  local pos = GameVM.Trigger.Player:getPosition(playerid)
  if not pos or not pos.x then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:getPosition ")
  end
  local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
  if not boardmgr then
    return ErrorCode.FAILED
  end
  local def = boardmgr:createDisplayBoardDef()
  def.visible = true
  def.startPosX = pos.x + 1
  def.startPosY = pos.y + 1
  def.startPosZ = pos.z + 1
  def.endPosX = pos.x + 6
  def.endPosY = pos.y + 1
  def.endPosZ = pos.z + 6
  def.uuid = 40000001
  def.mapid = 0
  def.width = 500
  def.height = 500
  def.rotationX = 0
  def.rotationY = 0
  def.rotationZ = 0
  def.directionX = 0
  def.directionY = 0
  def.directionZ = 0
  def.type = 1
  def.videoType = 0
  def.pathOrLink = ""
  def.alphaPlate = 100
  def.colorPlateR = 255
  def.colorPlateR = 255
  def.colorPlateB = 255
  def.scaleType = 3
  def.alignType = 5
  local ret = boardmgr:createDisplayBoardByDef(def)
  if not ret then
    self:Log("ERROR DisplayBoard:createDisplayBoardByDef Faile")
    self:SetIsSuccessEx(false)
  end
end

function DisplayBoard:showBoard()
  local playerid = GameVM.Trigger.Player:getHost()
  local ret = GameVM.Trigger.DisPlayBoard:showBoard(playerid, self.curdisplayboardID)
  if not ret then
    self:Log("ERROR DisplayBoard:showBoard1 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = self.unitTestManager:isDisplayBoardVisible(self.curdisplayboardID)
  if ret == false then
    self:Log("ERROR DisplayBoard:showBoard2 ", ret)
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.Trigger.DisPlayBoard:hideBoard(playerid, self.curdisplayboardID)
  local ret = self.unitTestManager:isDisplayBoardVisible(self.curdisplayboardID)
  if ret then
    self:Log("ERROR DisplayBoard:showBoard3 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function DisplayBoard:setBoardPicture()
  local playerid = GameVM.Trigger.Player:getHost()
  local ret = GameVM.Trigger.DisPlayBoard:setBoardPicture(playerid, self.curdisplayboardID, "3401")
  if not ret then
    self:Log("ERROR DisplayBoard:setBoardPicture1 ", ret)
  end
  threadpool:wait(1)
  local ret = self.unitTestManager:isDisplayBoardTexture(self.curdisplayboardID, "3401")
  if ret == false then
    self:Log("ERROR DisplayBoard:setBoardPicture2 ", ret)
    self:SetIsSuccessEx(false)
  end
end

function DisplayBoard:OnFinish()
end

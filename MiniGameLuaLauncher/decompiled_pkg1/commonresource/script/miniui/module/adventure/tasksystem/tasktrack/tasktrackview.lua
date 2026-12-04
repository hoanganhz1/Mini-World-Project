local TaskTrackView = Class("TaskTrackView")

function TaskTrackView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameStrata(FS_BACKGROUND)
  self.rootNode:SetFrameLevel(5)
  self.bg = self.rootNode:getChild("bg")
  self.awards = self.rootNode:getChild("awards")
  self.taskicon = self.rootNode:getChild("taskicon")
  self.numtext = self.rootNode:getChild("numtext")
  self.title = self.rootNode:getChild("title")
  self.described = self.rootNode:getChild("described")
  self.awardTile = self.rootNode:getChild("n5")
  self.awardTile:setText(GetS(90005))
  self:resetRootNodePos()
end

function TaskTrackView:init()
end

function TaskTrackView:resetRootNodePos()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local height = scence:getHeight()
  self.rootNode:setPosition(0, height / 2 - 150)
end

function TaskTrackView:GenerateStr(str)
  if type(str) == "string" then
    local pos = string.find(str, "@item_")
  end
end

function TaskTrackView:updateTrackViewInfo(taskDef)
  self.title:setText(taskDef.Name)
  local retStr = string.gsub(taskDef.TrackDesc, "@item_(%d+)#", function(s)
    local itemDef = ItemDefCsv:get(tonumber(s))
    local itemName = ""
    if itemDef and itemDef.Name then
      itemName = itemDef.Name
    end
    return "[color=#cfa7a0f]" .. itemName .. "[/color]"
  end)
  local descText = string.gsub(retStr, "@(%d+)", function(s)
    return "(" .. TaskSubSystem:GetTaskArryNum(CurMainPlayer:getObjId(), taskDef.ID) .. "/" .. taskDef.GoalNum .. ")"
  end)
  self.described:setText(descText)
  self.awards:setVisible(false)
  self.numtext:setText("")
  self.awardTile:setVisible(false)
  if taskDef.RewardType == 0 then
    if 0 < taskDef.RewardID then
      self.numtext:setText("x" .. tostring(taskDef.RewardNum))
      self.awards:setVisible(true)
      self.awards:setTexture(MiniuiGetItemIconTexture(taskDef.RewardID))
      self.awardTile:setVisible(true)
    end
  elseif taskDef.RewardType == 1 and 0 < taskDef.RewardNum then
    self.awards:setIcon("ui://newTaskSystem/img/icon_xingxing")
    self.numtext:setText("x" .. tostring(taskDef.RewardNum))
    self.awards:setVisible(true)
    self.awardTile:setVisible(true)
  end
  if string.find(taskDef.Icon, "#") then
    local str = taskDef.Icon
    self.taskicon:setURL("ui/roleicons/" .. string.sub(str, 2) .. ".png")
  elseif taskDef.Icon ~= "" then
    self.taskicon:setTexture(MiniuiGetItemIconTexture(taskDef.Icon))
  end
end

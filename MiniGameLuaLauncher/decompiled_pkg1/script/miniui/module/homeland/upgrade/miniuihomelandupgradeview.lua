local MiniUIHomelandUpgradeView = Class("MiniUIHomelandUpgradeView")

function MiniUIHomelandUpgradeView:onLoad()
  if not self.rootNode then
    return
  end
  self.mainController = self.rootNode:getController("c1")
  self.titleNode = self.rootNode:getChildByPath("frame3.title.title")
  self.titleNode:setText(GetS(46038))
  self.closeBtn = self.rootNode:getChildByPath("frame3.title.btn")
  self.titleUnlock = self.rootNode:getChildByPath("grade.title_unlock")
  self.titleUnlock:setText(GetS(46027))
  self.currentLevel = self.rootNode:getChildByPath("grade.r_title_currentlevel_0")
  self.nexttLevel = self.rootNode:getChildByPath("grade.r_title_nextlevel_0")
  self.expProgress = self.rootNode:getChildByPath("grade.pb2")
  self.levelIcon = self.rootNode:getChildByPath("grade.loader_item")
  self.upgradeList = {}
  for i = 1, #GetInst("HomeLandConfig").define.HomeLevelUpgradeWay do
    local temple = {}
    temple.item = self.rootNode:getChild("item_" .. i)
    temple.icon = self.rootNode:getChildByPath("item_" .. i .. ".loader_icon")
    temple.way = self.rootNode:getChildByPath("item_" .. i .. ".r_title_task")
    temple.getexperience = self.rootNode:getChildByPath("item_" .. i .. ".title_getexperience")
    self.upgradeList[i] = temple
  end
  self:RegistEvent()
end

function MiniUIHomelandUpgradeView:onShow()
end

function MiniUIHomelandUpgradeView:onHide()
end

function MiniUIHomelandUpgradeView:init(param)
end

function MiniUIHomelandUpgradeView:UpdateLevelIcon(level)
  local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
  local homePackCount = DefMgr:getHomePackDef(curLevelInfo.AwardPackID)
  local awardPackDef = DefMgr:getHomePackAwardDefByIndex(tonumber(curLevelInfo.AwardPackID), 1)
  if awardPackDef then
    local itemid = awardPackDef.Item_ID[0]
    self.levelIcon:setTexture(MiniuiGetItemIconTexture(itemid))
  end
end

function MiniUIHomelandUpgradeView:UpdateExp(level, exp)
  self.currentLevel:setText(GetS(46004) .. level)
  if level < DefMgr:getHomeLevelDefNum() then
    local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
    local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level + 1)
    local value = 0
    local num = 0
    if curLevelInfo and nextLevelInfo and nextLevelInfo.Exp then
      value = (exp - curLevelInfo.Exp) / (nextLevelInfo.Exp - curLevelInfo.Exp)
      num = nextLevelInfo.Exp - curLevelInfo.Exp - (exp - curLevelInfo.Exp)
    end
    if 1 <= value then
      level = level + 1
      local curLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level)
      local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(level + 1)
      if curLevelInfo and nextLevelInfo and nextLevelInfo.Exp then
        value = (exp - curLevelInfo.Exp) / (nextLevelInfo.Exp - curLevelInfo.Exp)
        num = nextLevelInfo.Exp - curLevelInfo.Exp - (exp - curLevelInfo.Exp)
      end
    end
    self.nexttLevel:setText(GetS(46005, num))
    self.expProgress:setMax(1)
    self.expProgress:setValue(value)
  end
end

function MiniUIHomelandUpgradeView:UpdateUpgradeWay(upgradeDataList)
  for i = 1, #upgradeDataList do
    self.upgradeList[i].way:setText(GetS(upgradeDataList[i]))
    self.upgradeList[i].getexperience:setText(GetS(GetInst("HomeLandConfig").define.HomeLevelUpgradeWayDesc[i]))
    self.upgradeList[i].icon:setURL(GetInst("HomeLandConfig").define.HomeLevelUpgradeIcon[i])
  end
end

function MiniUIHomelandUpgradeView:RegistEvent()
end

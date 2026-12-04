local ActivityTimeLimitRechargeView = Class("ActivityTimeLimitRechargeView", ClassList.UIBaseView)

function ActivityTimeLimitRechargeView:Create(param)
  return ClassList.ActivityTimeLimitRechargeView.new(param)
end

function ActivityTimeLimitRechargeView:Init(param)
  self.root:makeFullScreen()
  self.activityTitleList = {}
  self.moduleList = {}
  self.pkgpath = "miniui/miniworld/activity_time_limit_recharge"
end

function ActivityTimeLimitRechargeView:Start()
  if getglobal("ShopRecharge") then
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    local level = getglobal("ShopRecharge"):GetFrameLevel() + 3
    self.root:SetFrameLevel(level)
    self.root:setOpaque(false)
  end
  self.widgets.touchMask:setTouchable(true)
end

function ActivityTimeLimitRechargeView:onUpdate(dt)
  for key, module in pairs(self.moduleList) do
    if module.code and module.code.OnUpdate and module.node:isVisible() then
      module.code:OnUpdate(dt)
    end
  end
end

function ActivityTimeLimitRechargeView:UpdateTitleItem(index, item, cellData)
  self.activityTitleList[index] = item
  local title = item:getChild("title")
  title:setText(cellData.titleName)
end

function ActivityTimeLimitRechargeView:SetTitleTimeValue(str)
  self.widgets.bigTitleKeepTimeValue:setText(str)
end

function ActivityTimeLimitRechargeView:SetActivityNum(num)
  self.widgets.smallTitleList:setNumItems(num)
  self.totalModuleAmount = num
end

function ActivityTimeLimitRechargeView:SetActivityTitleSelect(index)
  for idx, value in ipairs(self.activityTitleList) do
    local itemBtn = tolua.cast(self.activityTitleList[idx], "miniui.GButton")
    if index == idx then
      itemBtn:setSelected(true)
    else
      itemBtn:setSelected(false)
    end
  end
end

function ActivityTimeLimitRechargeView:RefreshContentView(targetIndex, oneActivityCfg)
  local style = oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.showStyleConfig and oneActivityCfg.basicConfig.showStyleConfig.pageStyle
  DebugRechargeActivityPrint("RefreshContentView style", style, targetIndex)
  local totalModuleAmount = self.totalModuleAmount or 10
  local moduleData = {activityCfg = oneActivityCfg, index = targetIndex}
  for index = 1, totalModuleAmount do
    if self.moduleList[index] then
      if index == targetIndex then
        self.moduleList[index].node:setVisible(true)
        self.moduleList[index].code:init(moduleData)
        self.moduleList[index].code:onShow()
      else
        self.moduleList[index].node:setVisible(false)
      end
    elseif index == targetIndex then
      if style == 1 then
        self:addFirstRechargeModule(index, moduleData)
      elseif style == 2 then
        self:addAddupRechargeModule(index, moduleData)
      else
        if style == 3 then
          self:addAddupConsumeModule(index, moduleData)
        else
        end
      end
    end
  end
end

function ActivityTimeLimitRechargeView:addFirstRechargeModule(index, moduleData)
  local classlua = "TimeLimitFirstRechargeAutoGen"
  local packageName = "activity_time_limit_recharge"
  local fuiNodeName = "firstRechargeModule"
  local t_module = self:addContentModule(classlua, packageName, fuiNodeName, moduleData)
  self.moduleList[index] = t_module
end

function ActivityTimeLimitRechargeView:addAddupRechargeModule(index, moduleData)
  local classlua = "TimeLimitAddUpRechargeAutoGen"
  local packageName = "activity_time_limit_recharge"
  local fuiNodeName = "addupRechargeModule"
  local t_module = self:addContentModule(classlua, packageName, fuiNodeName, moduleData)
  self.moduleList[index] = t_module
end

function ActivityTimeLimitRechargeView:addAddupConsumeModule(index, moduleData)
  local classlua = "TimeLimitAddUpConsumeAutoGen"
  local packageName = "activity_time_limit_recharge"
  local fuiNodeName = "addupConsumeModule"
  local t_module = self:addContentModule(classlua, packageName, fuiNodeName, moduleData)
  self.moduleList[index] = t_module
end

function ActivityTimeLimitRechargeView:addContentModule(classlua, packageName, fuiNodeName, moduleData)
  local newNode = UIPackage:createObject(packageName, fuiNodeName)
  if not newNode then
    DebugRechargeActivityPrint("addFirstRechargeModule createObject fail name =", packageName, fuiNodeName)
    return
  end
  GetInst("LuaRequireMgr"):CheckRequireUIScripts(classlua)
  self.widgets.contentArea:addChild(newNode)
  local pos = self.widgets.contentArea:getPosition()
  newNode:setPosition(0, 0)
  DebugRechargeActivityPrint("newNode:setPosition", pos.x, pos.y)
  newNode:setName(classlua)
  if not ClassList[classlua] then
    DebugRechargeActivityPrint("addFirstRechargeModule ClassList[classlua] = nil", classlua)
    return
  end
  local param = moduleData
  local nodecode = ClassList[classlua].new(param)
  nodecode:setRoot(newNode)
  nodecode:onLoad()
  nodecode:init(param)
  nodecode:onShow()
  newNode:addRelation(self.widgets.contentArea, Center_Center_RelationType)
  return {node = newNode, code = nodecode}
end

function ActivityTimeLimitRechargeView:UpdateBigTitle(titleStr)
  self.widgets.bigTitleText:setText(titleStr)
end

function ActivityTimeLimitRechargeView:UpdateActivityKeepTime(titleStr)
  self.widgets.bigTitleKeepTimeValue:setText(titleStr)
end

function ActivityTimeLimitRechargeView:ModuleOnRemove(titleStr)
  for key, module in pairs(self.moduleList) do
    if module.code and module.code.onRemove then
      module.code:onRemove()
    end
  end
end

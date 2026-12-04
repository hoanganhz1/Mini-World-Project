local DeveloperEditTriggerListCtrl = Class("DeveloperEditTriggerListCtrl", ClassList.UIBaseCtrl)

function DeveloperEditTriggerListCtrl:Create(param)
  return ClassList.DeveloperEditTriggerListCtrl.new(param)
end

function DeveloperEditTriggerListCtrl:Init(param)
  self.define.trggierChildHight = 52
  self.define.trggierChildWidth = 432
  self.define.interval = 8
  self.define.trggerdata = {}
  self.define.globalOption = {planeBaseWidth = 433, planeBaseHeight = 550}
  self.define.TRIGGER_ENUM = {ONE_TRIGGER = 1, GROUP_TRIGGER = 2}
end

function DeveloperEditTriggerListCtrl:Start()
end

function DeveloperEditTriggerListCtrl:isOldtrigger()
  local oldtrgger = false
  local key, modid = next(self.model:getMobTrggierInfo())
  local localtrggier = self.model:isLocalTrgger()
  local oldtrgger = localtrggier == false and modid ~= nil and true or false
  return oldtrgger
end

function DeveloperEditTriggerListCtrl:Refresh()
  self.view:UpdateTab(self.model:getTriggerData())
  self:SelectTab(1)
end

function DeveloperEditTriggerListCtrl:getTriggerData()
  return self.model:getTriggerData()
end

function DeveloperEditTriggerListCtrl:getCurrentShowTriggerData()
  local allTriggerData = self:getTriggerData()
  local currentOpenIndex = self.model:GetCurTabIndex()
  return allTriggerData[currentOpenIndex]
end

function DeveloperEditTriggerListCtrl:getCurTabIndex()
  return self.model:GetCurTabIndex()
end

function DeveloperEditTriggerListCtrl:Reset()
  self.model:reset()
end

function DeveloperEditTriggerListCtrl:SelectTab(tabIndex)
  local curTabIndex = self.model:GetCurTabIndex()
  if curTabIndex ~= tabIndex then
    self.model:SetCurTabIndex(tabIndex)
    self.view:UpdateTabState(tabIndex)
    local triggerData = self:getTriggerData()
    self.view:UpdateTriggerList(triggerData[tabIndex])
  end
end

function DeveloperEditTriggerListCtrl:SelectOption(index, parentIndex, uiName)
  local triggerData
  local triggerid = {}
  if string.find(uiName, "Mod") then
    if self:isOldtrigger() then
      triggerData = self.model:getModTriggerData(self.model:GetCurOpenModId())
    else
      triggerData = self.model:getModLocalTriggerData(self.model:GetCurOpenModId())
    end
  else
    triggerData = self.model:getGlobalTriggerData()
  end
  if triggerData and triggerData[parentIndex] and triggerData[parentIndex][index] and triggerData[parentIndex][index].triggerid then
    triggerid = {
      triggerData[parentIndex][index].triggerid
    }
  end
  self.model:GetIncomingParam().callback(triggerid)
  self:CloseBtnClicked()
end

function DeveloperEditTriggerListCtrl:TabBtnClicked()
  local index = this:GetClientID()
  local useTrigger = self.model:GetIncomingParam().useTrigger
  if useTrigger == self.define.TRIGGER_ENUM.ONE_TRIGGER then
    self:SelectTab(index + 1)
  else
    local triggerData = self:getTriggerData()
    local triggerids = {}
    if triggerData and triggerData[index + 1] then
      for i = 1, #triggerData[index + 1] do
        if triggerData[index + 1][i].triggerid then
          table.insert(triggerids, triggerData[index + 1][i].triggerid)
        end
      end
    end
    self.model:GetIncomingParam().callback(triggerids)
    self:CloseBtnClicked()
  end
end

function DeveloperEditTriggerListCtrl:GroupChildBtnClicked()
  local useTrigger = self.model:GetIncomingParam().useTrigger
  if useTrigger == self.define.TRIGGER_ENUM.GROUP_TRIGGER then
    ShowGameTips(GetS(13065))
    return
  end
  local index = this:GetClientID() + 1
  local currentOpenData = self:getCurrentShowTriggerData()
  local triggerid = {}
  if currentOpenData and currentOpenData[index] and currentOpenData[index].triggerid then
    triggerid = {
      currentOpenData[index].triggerid
    }
  end
  self.model:GetIncomingParam().callback(triggerid)
  self:CloseBtnClicked()
end

function DeveloperEditTriggerListCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperEditTriggerListCtrl:getModDef(id)
  local def
  local typename = self.model:getTriggerName()
  if typename == "blocklocal" then
    def = BlockDefCsv:get(id)
  elseif typename == "actorlocal" then
    def = MonsterCsv:get(id)
  elseif typename == "itemlocal" then
    def = ItemDefCsv:get(id)
  elseif typename == "plotlocal" then
    def = DefMgr:getNpcPlotDef(id)
  elseif typename == "craftlocal" then
    def = DefMgr:getCraftingDef(id)
    if def then
      def = ItemDefCsv:get(def.ResultID)
    end
  elseif typename == "furnacelocal" then
    def = DefMgr:getFurnaceDef(id)
  elseif typename == "statuslocal" then
    def = DefMgr:getStatusDef(id)
  else
    print("ERROR Mod Type name is ", typename)
  end
  return def
end

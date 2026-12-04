local main_tangyearAutoGen = Class("main_tangyearAutoGen", ClassList.MiniUICommonNodeClass)
local main_tangyearCtrl, main_tangyearModel, main_tangyearView = GetInst("MiniUIManager"):GetMVC("main_tangyearAutoGen")

function main_tangyearAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_tangyearAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function main_tangyearAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_tangyearAutoGen:onHide()
  self.ctrl:Reset()
end

function main_tangyearAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_tangyearCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task1GetBtn, UIEventType_Click, function(obj, context)
    if self.Task1GetBtnClick then
      self:Task1GetBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task1GoBtn, UIEventType_Click, function(obj, context)
    if self.Task1GoBtnClick then
      self:Task1GoBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task2GetBtn, UIEventType_Click, function(obj, context)
    if self.Task2GetBtnClick then
      self:Task2GetBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task2GoBtn, UIEventType_Click, function(obj, context)
    if self.Task2GoBtnClick then
      self:Task2GoBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task3GetBtn, UIEventType_Click, function(obj, context)
    if self.Task3GetBtnClick then
      self:Task3GetBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.task3GoBtn, UIEventType_Click, function(obj, context)
    if self.Task3GoBtnClick then
      self:Task3GoBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_go, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
end

function main_tangyearView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_help = self.root:getChild("btn_help")
  local ellList = self.root:getChild("n36")
  local cell = ellList:getChildAt(0)
  self.widgets.task1GetBtn = cell:getChild("getBtn")
  self.widgets.task1GoBtn = cell:getChild("goBtn")
  self.widgets.task1Title = cell:getChild("taskTitle")
  self.widgets.task1RewardNumTxt = cell:getChild("reward_numTxt")
  self.widgets.task1Ctrl = cell:getController("btn")
  self.widgets.task1ProTxt = cell:getChild("rewardTxt")
  local cell = ellList:getChildAt(1)
  self.widgets.task2GetBtn = cell:getChild("getBtn")
  self.widgets.task2GoBtn = cell:getChild("goBtn")
  self.widgets.task2Title = cell:getChild("taskTitle")
  self.widgets.task2RewardNumTxt = cell:getChild("reward_numTxt")
  self.widgets.task2Ctrl = cell:getController("btn")
  self.widgets.task2ProTxt = cell:getChild("rewardTxt")
  cell = ellList:getChildAt(2)
  self.widgets.task3GetBtn = cell:getChild("getBtn")
  self.widgets.task3GoBtn = cell:getChild("goBtn")
  self.widgets.task3Title = cell:getChild("taskTitle")
  self.widgets.task3RewardNumTxt = cell:getChild("reward_numTxt")
  self.widgets.task3Ctrl = cell:getController("btn")
  self.widgets.task3ProTxt = cell:getChild("rewardTxt")
  self.widgets.btn_go = self.root:getChild("btn_go")
  self.widgets.timeTxt = self.root:getChild("title_time")
  self.widgets.numTxt = self.root:getChild("title_number")
end

local main_yearbeastAutoGen = Class("main_yearbeastAutoGen", ClassList.MiniUICommonNodeClass)
local main_yearbeastCtrl, main_yearbeastModel, main_yearbeastView = GetInst("MiniUIManager"):GetMVC("main_yearbeastAutoGen")

function main_yearbeastAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_yearbeastAutoGen", {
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

function main_yearbeastAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_yearbeastAutoGen:onHide()
  self.ctrl:Reset()
end

function main_yearbeastAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_yearbeastCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task1Btn_off, UIEventType_Click, function(obj, context)
    if self.Group_task1Btn_offClick then
      self:Group_task1Btn_offClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task1Btn_on, UIEventType_Click, function(obj, context)
    if self.Group_task1Btn_onClick then
      self:Group_task1Btn_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task2Btn_off, UIEventType_Click, function(obj, context)
    if self.Group_task2Btn_offClick then
      self:Group_task2Btn_offClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task2Btn_on, UIEventType_Click, function(obj, context)
    if self.Group_task2Btn_onClick then
      self:Group_task2Btn_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task3Btn_off, UIEventType_Click, function(obj, context)
    if self.Group_task3Btn_offClick then
      self:Group_task3Btn_offClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task3Btn_on, UIEventType_Click, function(obj, context)
    if self.Group_task3Btn_onClick then
      self:Group_task3Btn_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task4Btn_off, UIEventType_Click, function(obj, context)
    if self.Group_task4Btn_offClick then
      self:Group_task4Btn_offClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.group_task4Btn_on, UIEventType_Click, function(obj, context)
    if self.Group_task4Btn_onClick then
      self:Group_task4Btn_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.helpBtn, UIEventType_Click, function(obj, context)
    if self.HelpBtnClick then
      self:HelpBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.enterBtn, UIEventType_Click, function(obj, context)
    if self.EnterBtnClick then
      self:EnterBtnClick(obj, context)
    end
  end)
end

function main_yearbeastView:GetHandleNodes()
  self.widgets = {}
  self.widgets.group_task1Btn_off = self.root:getChildByPath("group_task1.btn_off")
  self.widgets.group_task1Btn_on = self.root:getChildByPath("group_task1.btn_on")
  self.widgets.group_task1Title_txt = self.root:getChildByPath("group_task1.title_txt")
  self.widgets.group_task1Full_txt = self.root:getChildByPath("group_task1.full_txt")
  self.widgets.group_task1Pro_txt = self.root:getChildByPath("group_task1.pro_txt")
  self.widgets.group_task1Ctrl = self.root:getChild("group_task1"):getController("c1")
  self.widgets.group_task1Btn_offRedbagTxt = self.root:getChildByPath("group_task1.btn_on.redBag_numTxt")
  self.widgets.group_task1Btn_onRedbagTxt = self.root:getChildByPath("group_task1.btn_off.redBag_numTxt")
  self.widgets.group_task2Btn_off = self.root:getChildByPath("group_task2.btn_off")
  self.widgets.group_task2Btn_on = self.root:getChildByPath("group_task2.btn_on")
  self.widgets.group_task2Title_txt = self.root:getChildByPath("group_task2.title_txt")
  self.widgets.group_task2Full_txt = self.root:getChildByPath("group_task2.full_txt")
  self.widgets.group_task2Pro_txt = self.root:getChildByPath("group_task2.pro_txt")
  self.widgets.group_task2Ctrl = self.root:getChild("group_task2"):getController("c1")
  self.widgets.group_task2Btn_offRedbagTxt = self.root:getChildByPath("group_task2.btn_on.redBag_numTxt")
  self.widgets.group_task2Btn_onRedbagTxt = self.root:getChildByPath("group_task2.btn_off.redBag_numTxt")
  self.widgets.group_task3Btn_off = self.root:getChildByPath("group_task3.btn_off")
  self.widgets.group_task3Btn_on = self.root:getChildByPath("group_task3.btn_on")
  self.widgets.group_task3Title_txt = self.root:getChildByPath("group_task3.title_txt")
  self.widgets.group_task3Full_txt = self.root:getChildByPath("group_task3.full_txt")
  self.widgets.group_task3Pro_txt = self.root:getChildByPath("group_task3.pro_txt")
  self.widgets.group_task3Ctrl = self.root:getChild("group_task3"):getController("c1")
  self.widgets.group_task3Btn_offRedbagTxt = self.root:getChildByPath("group_task3.btn_on.redBag_numTxt")
  self.widgets.group_task3Btn_onRedbagTxt = self.root:getChildByPath("group_task3.btn_off.redBag_numTxt")
  self.widgets.group_task4Btn_off = self.root:getChildByPath("group_task4.btn_off")
  self.widgets.group_task4Btn_on = self.root:getChildByPath("group_task4.btn_on")
  self.widgets.group_task4Title_txt = self.root:getChildByPath("group_task4.title_txt")
  self.widgets.group_task4Full_txt = self.root:getChildByPath("group_task4.full_txt")
  self.widgets.group_task4Pro_txt = self.root:getChildByPath("group_task4.pro_txt")
  self.widgets.group_task4Ctrl = self.root:getChild("group_task4"):getController("c1")
  self.widgets.group_task4Btn_offRedbagTxt = self.root:getChildByPath("group_task4.btn_on.redBag_numTxt")
  self.widgets.group_task4Btn_onRedbagTxt = self.root:getChildByPath("group_task4.btn_off.redBag_numTxt")
  self.widgets.numTxt = self.root:getChildByPath("group_redBag.r_title_number")
  self.widgets.helpBtn = self.root:getChild("helpBtn")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.enterBtn = self.root:getChild("enterBtn")
  self.widgets.timeTxt = self.root:getChild("timeTxt")
end

local CreateServerAutoGen = Class("CreateServerAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServerCtrl, CreateServerModel, CreateServerView = GetInst("MiniUIManager"):GetMVC("CreateServerAutoGen")

function CreateServerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServerAutoGen", {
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

function CreateServerAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServerAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServerCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.maplistArchiveList, UIEventType_ClickItem, function(obj, context)
    if self.MaplistArchiveListClickItem then
      self:MaplistArchiveListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.maplistArchiveList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MaplistArchiveListItemRenderer then
      self:MaplistArchiveListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.baseinfoPasswordcheck, UIEventType_Click, function(obj, context)
    if self.BaseinfoPasswordcheckClick then
      self:BaseinfoPasswordcheckClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.baseinfoBtn_showpassword, UIEventType_Click, function(obj, context)
    if self.BaseinfoBtn_showpasswordClick then
      self:BaseinfoBtn_showpasswordClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_create, UIEventType_Click, function(obj, context)
    if self.Btn_createClick then
      self:Btn_createClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtn_enter, UIEventType_Click, function(obj, context)
    if self.TipsBtn_enterClick then
      self:TipsBtn_enterClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtn_close, UIEventType_Click, function(obj, context)
    if self.TipsBtn_closeClick then
      self:TipsBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtn_againcreate, UIEventType_Click, function(obj, context)
    if self.TipsBtn_againcreateClick then
      self:TipsBtn_againcreateClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.servername, UIEventType_TextChange, function(obj, context)
    if self.Input_ServerName_TextChange then
      self:Input_ServerName_TextChange(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.serverdesc, UIEventType_TextChange, function(obj, context)
    if self.Input_ServerDesc_TextChange then
      self:Input_ServerDesc_TextChange(obj, context)
    end
  end)
end

function CreateServerView:GetHandleNodes()
  self.widgets = {}
  self.widgets.maplistArchiveList = self.root:getChildByPath("maplist.archiveList")
  self.widgets.baseinfoPeopleNumChoice1 = self.root:getChildByPath("baseinfo.peopleNumChoice1")
  self.widgets.baseinfoPeopleNumChoice2 = self.root:getChildByPath("baseinfo.peopleNumChoice2")
  self.widgets.baseinfoPeopleNumChoice3 = self.root:getChildByPath("baseinfo.peopleNumChoice3")
  self.widgets.baseinfoPeopleNumChoice4 = self.root:getChildByPath("baseinfo.peopleNumChoice4")
  self.widgets.baseinfoPeopleNumChoice5 = self.root:getChildByPath("baseinfo.peopleNumChoice5")
  self.widgets.baseinfoPeopleNumChoice6 = self.root:getChildByPath("baseinfo.peopleNumChoice6")
  self.widgets.baseinfoPeopleNumChoice7 = self.root:getChildByPath("baseinfo.peopleNumChoice7")
  self.widgets.baseinfoPeopleNumChoice8 = self.root:getChildByPath("baseinfo.peopleNumChoice8")
  self.widgets.baseinfoPasswordcheck = self.root:getChildByPath("baseinfo.passwordcheck")
  self.widgets.baseinfoBtn_showpassword = self.root:getChildByPath("baseinfo.btn_showpassword")
  self.widgets.baseinfoEnter1 = self.root:getChildByPath("baseinfo.enter1")
  self.widgets.baseinfoEnter2 = self.root:getChildByPath("baseinfo.enter2")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_create = self.root:getChild("btn_create")
  self.widgets.tipsBtn_enter = self.root:getChildByPath("tips.btn_enter")
  self.widgets.tipsBtn_close = self.root:getChildByPath("tips.btn_close")
  self.widgets.tipsBtn_againcreate = self.root:getChildByPath("tips.btn_againcreate")
  self.widgets.servername = self.root:getChildByPath("baseinfo.input_servername")
  self.widgets.serverdesc = self.root:getChildByPath("baseinfo.input_serverdesc")
end

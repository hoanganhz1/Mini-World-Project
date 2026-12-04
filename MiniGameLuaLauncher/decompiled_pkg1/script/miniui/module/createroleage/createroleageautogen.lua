local CreateRoleAgeAutoGen = Class("CreateRoleAgeAutoGen", ClassList.MiniUICommonNodeClass)
local CreateRoleAgeCtrl, CreateRoleAgeModel, CreateRoleAgeView = GetInst("MiniUIManager"):GetMVC("CreateRoleAgeAutoGen")

function CreateRoleAgeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateRoleAgeAutoGen", {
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

function CreateRoleAgeAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateRoleAgeAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function CreateRoleAgeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateRoleAgeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.completeBtn, UIEventType_Click, function(obj, context)
    if self.CompleteBtn_OnClick then
      self:CompleteBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtn_OnClick then
      self:CloseBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.progressBarAge, UIEventType_Changed, function(obj, context)
    self:ChangeAge(obj, context)
  end)
end

function CreateRoleAgeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.progressBarAge = tolua.cast(self.root:getChild("n23"), "miniui.GSlider")
  self.widgets.bubbleAge = self.widgets.progressBarAge:getChild("AgeText")
  self.widgets.completeBtn = self.root:getChild("btn_define")
  self.widgets.closeBtn = self.root:getChild("btn_close")
  self.widgets.tipsText = self.root:getChild("title_tips")
end

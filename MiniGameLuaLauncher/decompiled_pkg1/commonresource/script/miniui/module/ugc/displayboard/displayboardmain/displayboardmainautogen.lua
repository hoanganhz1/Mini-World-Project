local DisplayBoardMainAutoGen = Class("DisplayBoardMainAutoGen", ClassList.MiniUICommonNodeClass)
local DisplayBoardMainCtrl, DisplayBoardMainModel, DisplayBoardMainView = GetInst("MiniUIManager"):GetMVC("DisplayBoardMainAutoGen")

function DisplayBoardMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DisplayBoardMainAutoGen", {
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

function DisplayBoardMainAutoGen:onShow()
  self.ctrl:Refresh()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_displayboard_view)
  end
end

function DisplayBoardMainAutoGen:onHide()
  self.ctrl:Reset()
end

function DisplayBoardMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_displayboard_view)
  end
end

function DisplayBoardMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addNewUI, UIEventType_Click, function(obj, context)
    if self.AddNewUIClick then
      self:AddNewUIClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.uiEditBtn, UIEventType_Click, function(obj, context)
    if self.UiEditBtnClick then
      self:UiEditBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addPic, UIEventType_Click, function(obj, context)
    if self.AddPicClick then
      self:AddPicClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chooseBtn, UIEventType_Click, function(obj, context)
    if self.ChooseBtnClick then
      self:ChooseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.alphaAddBtn, UIEventType_Click, function(obj, context)
    if self.AlphaAddBtnClick then
      self:AlphaAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.alphaSubBtn, UIEventType_Click, function(obj, context)
    if self.AlphaSubBtnClick then
      self:AlphaSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.colorChooseBtn, UIEventType_Click, function(obj, context)
    if self.ColorChooseBtnClick then
      self:ColorChooseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.collisionSwitch, UIEventType_Click, function(obj, context)
    if self.CollisionSwitchClick then
      self:CollisionSwitchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.xPosAddBtn, UIEventType_Click, function(obj, context)
    if self.XPosAddBtnClick then
      self:XPosAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.xPosSubBtn, UIEventType_Click, function(obj, context)
    if self.XPosSubBtnClick then
      self:XPosSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.yPosAddBtn, UIEventType_Click, function(obj, context)
    if self.YPosAddBtnClick then
      self:YPosAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.yPosSubBtn, UIEventType_Click, function(obj, context)
    if self.YPosSubBtnClick then
      self:YPosSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.zPosAddBtn, UIEventType_Click, function(obj, context)
    if self.ZPosAddBtnClick then
      self:ZPosAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.zPosSubBtn, UIEventType_Click, function(obj, context)
    if self.ZPosSubBtnClick then
      self:ZPosSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.xRotationAddBtn, UIEventType_Click, function(obj, context)
    if self.XRotationAddBtnClick then
      self:XRotationAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.xRotationSubBtn, UIEventType_Click, function(obj, context)
    if self.XRotationSubBtnClick then
      self:XRotationSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.yRotationAddBtn, UIEventType_Click, function(obj, context)
    if self.YRotationAddBtnClick then
      self:YRotationAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.yRotationSubBtn, UIEventType_Click, function(obj, context)
    if self.YRotationSubBtnClick then
      self:YRotationSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.zRotationAddBtn, UIEventType_Click, function(obj, context)
    if self.ZRotationAddBtnClick then
      self:ZRotationAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.zRotationSubBtn, UIEventType_Click, function(obj, context)
    if self.ZRotationSubBtnClick then
      self:ZRotationSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.widthSizeAddBtn, UIEventType_Click, function(obj, context)
    if self.WidthSizeAddBtnClick then
      self:WidthSizeAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.widthSizeSubBtn, UIEventType_Click, function(obj, context)
    if self.WidthSizeSubBtnClick then
      self:WidthSizeSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.heightSizeAddBtn, UIEventType_Click, function(obj, context)
    if self.HeightSizeAddBtnClick then
      self:HeightSizeAddBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.heightSizeSubBtn, UIEventType_Click, function(obj, context)
    if self.HeightSizeSubBtnClick then
      self:HeightSizeSubBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deleteDisplayboardBtn, UIEventType_Click, function(obj, context)
    if self.DeleteDisplayboardBtnClick then
      self:DeleteDisplayboardBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.changeSide, UIEventType_Click, function(obj, context)
    if self.ChangeSideClick then
      self:ChangeSideClick(obj, context)
    end
  end)
end

function DisplayBoardMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.addNewUI = self.root:getChildByPath("propertyPanel.content.m2_addNewUI")
  self.widgets.uiEditBtn = self.root:getChildByPath("propertyPanel.content.m2_uiEditBtn")
  self.widgets.addPic = self.root:getChildByPath("propertyPanel.content.m2_addPic")
  self.widgets.chooseBtn = self.root:getChildByPath("propertyPanel.content.m2_chooseBtn")
  self.widgets.alphaAddBtn = self.root:getChildByPath("propertyPanel.content.m2_alphaAddBtn")
  self.widgets.alphaSubBtn = self.root:getChildByPath("propertyPanel.content.m2_alphaSubBtn")
  self.widgets.colorChooseBtn = self.root:getChildByPath("propertyPanel.content.m2_colorChooseBtn")
  self.widgets.collisionSwitch = self.root:getChildByPath("propertyPanel.content.m2_collisionSwitch")
  self.widgets.xPosAddBtn = self.root:getChildByPath("propertyPanel.content.m2_xPosAddBtn")
  self.widgets.xPosSubBtn = self.root:getChildByPath("propertyPanel.content.m2_xPosSubBtn")
  self.widgets.yPosAddBtn = self.root:getChildByPath("propertyPanel.content.m2_yPosAddBtn")
  self.widgets.yPosSubBtn = self.root:getChildByPath("propertyPanel.content.m2_yPosSubBtn")
  self.widgets.zPosAddBtn = self.root:getChildByPath("propertyPanel.content.m2_zPosAddBtn")
  self.widgets.zPosSubBtn = self.root:getChildByPath("propertyPanel.content.m2_zPosSubBtn")
  self.widgets.xRotationAddBtn = self.root:getChildByPath("propertyPanel.content.m2_xRotationAddBtn")
  self.widgets.xRotationSubBtn = self.root:getChildByPath("propertyPanel.content.m2_xRotationSubBtn")
  self.widgets.yRotationAddBtn = self.root:getChildByPath("propertyPanel.content.m2_yRotationAddBtn")
  self.widgets.yRotationSubBtn = self.root:getChildByPath("propertyPanel.content.m2_yRotationSubBtn")
  self.widgets.zRotationAddBtn = self.root:getChildByPath("propertyPanel.content.m2_zRotationAddBtn")
  self.widgets.zRotationSubBtn = self.root:getChildByPath("propertyPanel.content.m2_zRotationSubBtn")
  self.widgets.widthSizeAddBtn = self.root:getChildByPath("propertyPanel.content.m2_widthSizeAddBtn")
  self.widgets.widthSizeSubBtn = self.root:getChildByPath("propertyPanel.content.m2_widthSizeSubBtn")
  self.widgets.heightSizeAddBtn = self.root:getChildByPath("propertyPanel.content.m2_heightSizeAddBtn")
  self.widgets.heightSizeSubBtn = self.root:getChildByPath("propertyPanel.content.m2_heightSizeSubBtn")
  self.widgets.deleteDisplayboardBtn = self.root:getChildByPath("propertyPanel.content.m2_deleteDisplayboardBtn")
  self.widgets.closeBtn = self.root:getChildByPath("propertyPanel.m2_closeBtn")
  self.widgets.changeSide = self.root:getChildByPath("propertyPanel.m2_changeSide")
end

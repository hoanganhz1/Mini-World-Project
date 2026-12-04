local MiniClubAreaSetAutoGen = Class("MiniClubAreaSetAutoGen", ClassList.MiniUICommonNodeClass)
local MiniClubAreaSetCtrl, MiniClubAreaSetModel, MiniClubAreaSetView = GetInst("MiniUIManager"):GetMVC("MiniClubAreaSetAutoGen")

function MiniClubAreaSetAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniClubAreaSetAutoGen", {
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

function MiniClubAreaSetAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniClubAreaSetAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniClubAreaSetAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniClubAreaSetCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.helpBtn, UIEventType_Click, function(obj, context)
    if self.HelpBtnClick then
      self:HelpBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.areaBtn, UIEventType_Click, function(obj, context)
    if self.AreaBtnClick then
      self:AreaBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_addsong, UIEventType_Click, function(obj, context)
    if self.AddSongBtnClick then
      self:AddSongBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardBtn, UIEventType_Click, function(obj, context)
    if self.AwardBtnClick then
      self:AwardBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClick then
      self:SaveBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardList, UIEventType_ClickItem, function(obj, context)
    if self.AwardListClickItem then
      self:AwardListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.awardList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AwardListItemRenderer then
      self:AwardListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.helpCloseBtn, UIEventType_Click, function(obj, context)
    if self.HelpCloseBtnClick then
      self:HelpCloseBtnClick(obj, context)
    end
  end)
end

function MiniClubAreaSetView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.helpBtn = self.root:getChild("m2_helpBtn")
  self.widgets.areaTipLbl = self.root:getChild("m2_areaTipLbl")
  self.widgets.areaName = self.root:getChild("m2_areaName")
  self.widgets.areaBtn = self.root:getChild("m2_areaBtn")
  self.widgets.awardBtn = self.root:getChild("m2_awardBtn")
  self.widgets.saveBtn = self.root:getChild("m2_saveBtn")
  self.widgets.awardList = self.root:getChild("m2_awardList")
  self.widgets.helpCloseBtn = self.root:getChildByPath("m2_helpPanel.frameBg.m2_closeBtn")
  self.widgets.helpPanel = self.root:getChild("m2_helpPanel")
  self.widgets.btn_addsong = self.root:getChild("btn_addsong")
  self.widgets.lbl_presetSong = self.root:getChild("lbl_presetSong")
  self.widgets.lbl_presetSongNum = self.root:getChild("lbl_presetSongNum")
  self.widgets.lbl_presetSongTitle = self.root:getChild("lbl_presetSongTitle")
  if not GetInst("musicLibraryManager"):isOpen() then
    self.widgets.btn_addsong:setVisible(false)
    self.widgets.lbl_presetSong:setVisible(false)
    self.widgets.lbl_presetSongNum:setVisible(false)
    self.widgets.lbl_presetSongTitle:setVisible(false)
  end
end

return MiniClubAreaSetAutoGen

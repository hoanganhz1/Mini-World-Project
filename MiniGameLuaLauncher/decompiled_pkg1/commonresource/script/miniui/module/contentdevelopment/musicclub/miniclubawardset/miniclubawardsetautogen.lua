local MiniClubAwardSetAutoGen = Class("MiniClubAwardSetAutoGen", ClassList.MiniUICommonNodeClass)
local MiniClubAwardSetCtrl, MiniClubAwardSetModel, MiniClubAwardSetView = GetInst("MiniUIManager"):GetMVC("MiniClubAwardSetAutoGen")

function MiniClubAwardSetAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniClubAwardSetAutoGen", {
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

function MiniClubAwardSetAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniClubAwardSetAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniClubAwardSetAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniClubAwardSetCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selectBtn, UIEventType_Click, function(obj, context)
    if self.SelectBtnClick then
      self:SelectBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.delBtn, UIEventType_Click, function(obj, context)
    if self.DelBtnClick then
      self:DelBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.saveBtn, UIEventType_Click, function(obj, context)
    if self.SaveBtnClick then
      self:SaveBtnClick(obj, context)
    end
  end)
end

function MiniClubAwardSetView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.awardWay = self.root:getChild("m2_awardWay")
  self.widgets.condRank = self.root:getChild("m2_condRank")
  self.widgets.condScore = self.root:getChild("m2_condScore")
  self.widgets.selectBtn = self.root:getChild("m2_selectBtn")
  self.widgets.delBtn = self.root:getChild("m2_delBtn")
  self.widgets.saveBtn = self.root:getChild("m2_saveBtn")
  self.widgets.awardItem = self.root:getChild("m2_awardItem")
end

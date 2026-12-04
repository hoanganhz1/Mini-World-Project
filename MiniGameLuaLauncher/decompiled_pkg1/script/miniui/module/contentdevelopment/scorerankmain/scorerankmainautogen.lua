local ScoreRankMainAutoGen = Class("ScoreRankMainAutoGen", ClassList.MiniUICommonNodeClass)
local ScoreRankMainCtrl, ScoreRankMainModel, ScoreRankMainView = GetInst("MiniUIManager"):GetMVC("ScoreRankMainAutoGen")

function ScoreRankMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ScoreRankMainAutoGen", {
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

function ScoreRankMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function ScoreRankMainAutoGen:onHide()
  self.ctrl:Reset()
end

function ScoreRankMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ScoreRankMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_rankList, UIEventType_ClickItem, function(obj, context)
    if self.M_rankListClickItem then
      self:M_rankListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_rankList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_rankListItemRenderer then
      self:M_rankListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.M_closeBtnClick then
      self:M_closeBtnClick(obj, context)
    end
  end)
end

function ScoreRankMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_rankList = self.root:getChild("m_rankList")
  self.widgets.m_closeBtn = self.root:getChild("m_closeBtn")
end

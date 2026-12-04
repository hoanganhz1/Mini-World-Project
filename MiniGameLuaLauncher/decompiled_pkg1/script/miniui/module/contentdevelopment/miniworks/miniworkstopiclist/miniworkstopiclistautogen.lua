local MiniWorksTopicListAutoGen = Class("MiniWorksTopicListAutoGen", ClassList.MiniUICommonNodeClass)
local MiniWorksTopicListCtrl, MiniWorksTopicListModel, MiniWorksTopicListView = GetInst("MiniUIManager"):GetMVC("MiniWorksTopicListAutoGen")

function MiniWorksTopicListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniWorksTopicListAutoGen", {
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

function MiniWorksTopicListAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniWorksTopicListAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniWorksTopicListAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniWorksTopicListCtrl:RegisterUIEvents()
  GetInst("MiniUIComponents"):setCallbackWithCaller(self.view.widgets.topicList, "GList.itemRenderer", self.TopicListItemRenderer, self)
end

function MiniWorksTopicListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.topicList = self.root:getChild("list")
end

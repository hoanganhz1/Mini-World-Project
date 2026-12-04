local GuideComponent_DownloadTip = Class("GuideComponent_DownloadTip")

function GuideComponent_DownloadTip:InitComponent(container, componentNode, content)
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = componentNode
  self:getChildNode()
  self:InitData()
  self:registerUIEvent()
  self:SetView()
end

function GuideComponent_DownloadTip:InitData()
  self.tipContent = {
    [1] = {
      txt = GetS(55420),
      img = "ui://guideu1/image/img_tips1"
    },
    [2] = {
      txt = GetS(55421),
      img = "ui://guideu1/image/img_tips2"
    },
    [3] = {
      txt = GetS(55422),
      img = "ui://guideu1/image/img_tips3"
    }
  }
end

function GuideComponent_DownloadTip:SetView()
  self.widgets.list:setNumItems(#self.tipContent)
end

function GuideComponent_DownloadTip:getChildNode()
  local widgets = {}
  self.widgets = widgets
  widgets.closeBtn = self.rootNode:getChildByPath("btn_close")
  widgets.list = self.rootNode:getChildByPath("list")
end

function GuideComponent_DownloadTip:RenderTipItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local txt = item:getChildByPath("txt")
  local loader = item:getChildByPath("loader")
  txt:setText(self.tipContent[idx].txt)
  loader:setURL(self.tipContent[idx].img)
end

function GuideComponent_DownloadTip:registerUIEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.widgets.closeBtn, UIEventType_Click, self.onClickCloseBtn, self)
  MiniUIComponents:setCallbackWithCaller(self.widgets.list, "GList.itemRenderer", self.RenderTipItem, self)
end

function GuideComponent_DownloadTip:onClickCloseBtn()
  local tb = {}
  tb.standby1 = self.stepData.meta.type
  local guideReport = GetInst("GuideReport")
  tb.standby2 = self.stepData.stepIndex
  guideReport:ReportData("Next", "click", tb)
  if self.owner then
    self.owner:Finish()
  end
end

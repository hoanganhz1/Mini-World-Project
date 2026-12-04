local main_cartoonCtrl = Class("main_cartoonCtrl", ClassList.UIBaseCtrl)
local LISTITEM_NUM = 4

function main_cartoonCtrl:Create(param)
  return ClassList.main_cartoonCtrl.new(param)
end

function main_cartoonCtrl:Init(param)
  self.super:Init(param)
end

function main_cartoonCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.selIndex = 1
  self:RefreshList()
  self:RefreshCartoomImgShow()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cartoon_img, UIEventType_Click, function(obj, context)
    if self.selIndex >= LISTITEM_NUM then
      GetInst("MiniUIManager"):CloseUI("main_cartoonAutoGen", true)
    else
      self.selIndex = self.selIndex + 1
      self:RefreshCartoomImgShow()
      self:RefreshList()
    end
  end)
end

function main_cartoonCtrl:Refresh()
  self.super:Refresh()
  local msg = self.model:GetIncomingParam()
  if msg.index == 1 then
    if not getkv("cartoonShow1", false) then
      setkv("cartoonShow1", true)
    end
    standReportEvent("9808", "CREATE_GREATWALL", "HistoryPopup", "view")
  elseif msg.index == 2 then
    if not getkv("cartoonShow2", false) then
      setkv("cartoonShow2", true)
    end
    standReportEvent("9808", "CREATE_GREATWALL", "AffectPopup", "view")
  elseif msg.index == 3 then
    if not getkv("cartoonShow3", false) then
      setkv("cartoonShow3", true)
    end
    standReportEvent("9808", "CREATE_GREATWALL", "PresentPopup", "view")
  end
end

function main_cartoonCtrl:RefreshCartoomImgShow()
  local msg = self.model:GetIncomingParam()
  local res = string.format("ui/mobile/texture0/bigtex/anniversary_cartoon%d_%d.png", msg.index, self.selIndex)
  self.view.widgets.cartoon_img:setURL(res)
  if self.selIndex == 1 then
    self.view.widgets.btn_left:setVisible(false)
    self.view.widgets.btn_right:setVisible(true)
  elseif self.selIndex == 4 then
    self.view.widgets.btn_left:setVisible(true)
    self.view.widgets.btn_right:setVisible(false)
  else
    self.view.widgets.btn_left:setVisible(true)
    self.view.widgets.btn_right:setVisible(true)
  end
end

function main_cartoonCtrl:RefreshList()
  self.view.widgets.dotList:setNumItems(LISTITEM_NUM)
  for i = 1, LISTITEM_NUM do
    local itemObj = self.view.widgets.dotList:getChildAt(i - 1)
    local buttonC = itemObj:getController("button")
    if self.selIndex == i then
      buttonC:setSelectedIndex(1)
    else
      buttonC:setSelectedIndex(0)
    end
    itemObj:setTouchable(false)
  end
end

function main_cartoonCtrl:Reset()
  self.super:Reset()
end

function main_cartoonCtrl:FGUIHandleEvent(eventName)
end

function main_cartoonCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_cartoonAutoGen", true)
end

function main_cartoonCtrl:Btn_leftClick(obj, context)
  self.selIndex = self.selIndex - 1
  self:RefreshCartoomImgShow()
  self:RefreshList()
end

function main_cartoonCtrl:Btn_rightClick(obj, context)
  self.selIndex = self.selIndex + 1
  self:RefreshCartoomImgShow()
  self:RefreshList()
end

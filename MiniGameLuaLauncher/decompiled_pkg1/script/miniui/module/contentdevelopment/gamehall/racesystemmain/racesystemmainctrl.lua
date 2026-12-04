local RaceSystemMainCtrl = Class("RaceSystemMainCtrl", ClassList.UIBaseCtrl)

function RaceSystemMainCtrl:Create(param)
  return ClassList.RaceSystemMainCtrl.new(param)
end

function RaceSystemMainCtrl:Init(param)
  self.super:Init(param)
end

function RaceSystemMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.widgets.tablist:setTouchable(false)
  self.view.widgets.tablist:setNumItems(#self.model:GetLeftTabData())
  self.view.widgets.tablist:setTouchable(true)
  self:SetSelctTab(1)
  self.paths = {}
end

function RaceSystemMainCtrl:Refresh()
  self.super:Refresh()
end

function RaceSystemMainCtrl:Reset()
  self.super:Reset()
end

function RaceSystemMainCtrl:FGUIHandleEvent(eventName)
end

function RaceSystemMainCtrl:OPenH5(url)
  open_http_link(url, "posting")
end

function RaceSystemMainCtrl:CloseClick(obj, context)
  self.view:closeAllPage()
  GetInst("MiniUIManager"):CloseUI("RaceSystemMainAutoGen")
end

function RaceSystemMainCtrl:TablistItemRenderer(comp, idx, obj)
  local data = self.model:GetTabInfoByInx(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if data then
    local ntext = itemObj:getChild("ntext")
    local htext = itemObj:getChild("htext")
    ntext:setText(data.title)
    htext:setText(data.title)
  end
end

function RaceSystemMainCtrl:TablistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  self:SetSelctTab(index)
end

function RaceSystemMainCtrl:SetSelctTab(index)
  local item = self.view.widgets.tablist:getChildAt(index - 1)
  item = tolua.cast(item, "miniui.GButton")
  item:setSelected(true)
  local itemIndex = self.view.widgets.tablist:childIndexToItemIndex(index) or 1
  if not self.view:GetPageCodeCtrl(itemIndex) then
    local param = self:GetCreateParam(index)
    self.view:CreatePage(param)
  end
  self.view:ShowPage(itemIndex)
end

function RaceSystemMainCtrl:GetCreateParam(index)
  local tabInfo = self.model:GetTabInfoByInx(index)
  if tabInfo then
    local cparam = {}
    if 1 == tabInfo.type then
      cparam.name = "hall"
      cparam.classlua = "hallAutoGen"
    else
      cparam.name = "raceThemeMain"
      cparam.classlua = "raceThemeMainAutoGen"
    end
    cparam.packagename = "RaceSystem"
    cparam.index = index
    cparam.param = tabInfo
    return cparam
  else
    return nil
  end
end

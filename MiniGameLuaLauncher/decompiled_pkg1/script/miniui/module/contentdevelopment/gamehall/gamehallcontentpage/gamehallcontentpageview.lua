local GameHallContentPageView = ClassEx("GameHallContentPageView", ClassList.UIBaseView)

function GameHallContentPageView:Create(param)
  return ClassList.GameHallContentPageView.new(param)
end

function GameHallContentPageView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
end

function GameHallContentPageView:InitView()
  self.widgets.list_title:setVirtual()
  self.widgets.list_title:setNumItems(0)
  self.widgets.list_title:getScrollPane():cancelDragging()
  self.widgets.list_page:setNumItems(0)
  self.widgets.list_page:getScrollPane():cancelDragging()
  self.widgets.list_page:getScrollPane():setMouseWheelEnabled(false)
end

function GameHallContentPageView:Refresh(cfg, firstPageIdx)
  cfg = cfg or {}
  cfg.subPages = cfg.subPages or {}
  self.widgets.list_title:setVirtual()
  self.widgets.list_title:setNumItems(0)
  self.widgets.list_title:setNumItems(#cfg.subPages)
  self.widgets.list_title:getScrollPane():cancelDragging()
  self.widgets.list_page:setNumItems(0)
  self.widgets.list_page:getScrollPane():cancelDragging()
  self.widgets.list_page:getScrollPane():setMouseWheelEnabled(false)
  self.widgets.btn_create:setVisible(not cfg.hideCreate)
  self.widgets.btn_team:setVisible(not cfg.hideTeam)
  self.widgets.btn_scan:setVisible(not cfg.hideScan)
  for index, value in ipairs(self.pageInfo) do
    value.code:onRemove()
  end
  self.pageInfo = {}
  for index, subPageCfg in ipairs(cfg.subPages) do
    local node = UIPackage:createObject(subPageCfg.pagePackageName, subPageCfg.pageUIName)
    node:setName(subPageCfg.pageClass)
    self.widgets.list_page:addChildAt(node, index - 1)
    node:setSize(self.widgets.list_page:getWidth(), self.widgets.list_page:getHeight())
    local nodecode = ClassList[subPageCfg.pageClass].new()
    nodecode:setRoot(node)
    nodecode:onLoad()
    nodecode:init({
      contentCfg = subPageCfg,
      RptSceneID = cfg.RptSceneID
    })
    self.pageInfo[index] = {}
    self.pageInfo[index].obj = node
    self.pageInfo[index].code = nodecode
    self.pageInfo[index].className = subPageCfg.pageClass
  end
  if #cfg.subPages > 0 then
    local tabCtrl = self.root:getController("tab")
    local firstIdx = tabCtrl:getSelectedIndex()
    if firstPageIdx then
      firstIdx = firstPageIdx
    end
    if firstIdx < 0 or firstIdx >= self.widgets.list_title:getNumItems() then
      firstIdx = 0
    end
    self.widgets.list_title:scrollToView(firstIdx, false)
    self.widgets.list_page:scrollToView(firstIdx, false)
    local titlebtn = tolua.cast(self.widgets.list_title:getChildAt(firstIdx), "miniui.GButton")
    if tabCtrl:getSelectedIndex() ~= firstIdx then
      tabCtrl:setSelectedIndex(firstIdx)
    elseif not titlebtn:isSelected() then
      titlebtn:setSelected(true)
    else
      tabCtrl:setSelectedIndex(firstIdx)
    end
    return firstIdx
  end
end

function GameHallContentPageView:GetCurHeadTitleSelectedIdx()
  local tabCtrl = self.root:getController("tab")
  return tabCtrl:getSelectedIndex()
end

function GameHallContentPageView:GetPageItem(idx)
  if self.pageInfo[idx + 1] then
    return self.pageInfo[idx + 1].obj
  end
end

function GameHallContentPageView:GetPageCode(idx)
  if self.pageInfo[idx + 1] then
    return self.pageInfo[idx + 1].code
  end
end

function GameHallContentPageView:GetPageInfos()
  return self.pageInfo
end

function GameHallContentPageView:GetPageCodeWithName(name)
  for i, v in ipairs(self.pageInfo) do
    if name .. "AutoGen" == v.className then
      return v.code
    end
  end
  return nil
end

function GameHallContentPageView:addEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(evtType)
  if customData[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
  end
  customData[key] = nil
  if callBack then
    customData[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
  end
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

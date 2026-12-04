local MiniUIComposeMainView = Class("MiniUIComposeMainView")
local maxTab = 2

function MiniUIComposeMainView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(11)
  self.titleNode = self.rootNode:getChild("title01")
  self.titleNode:getController("c1"):setSelectedIndex(0)
  self.closeBtn = self.titleNode:getChild("btn")
  self.pageController = self.rootNode:getController("tab")
  if isAbroadEvn() then
    self.openWikiBtn = self.rootNode:getChild("n65")
  end
  local searchNodeList = {
    btn = self.rootNode:getChild("n52"),
    input = self.rootNode:getChild("text_input")
  }
  self.selectIndex = -1
  self.pageInfo = {}
  local titleIds = {
    41355,
    2093,
    2115,
    2091,
    2092
  }
  local nodes = {
    "comp_composition",
    "comp_repair",
    "comp_runeidentify",
    "comp_runeinlay",
    "comp_runecompound"
  }
  local nodeclass = {
    "MiniUICraftMain",
    "MiniUIItemRepairMain",
    "MiniUIRuneIdentifyMain",
    "MiniUIRuneInlayMain",
    "MiniUIRuneCompoundMain"
  }
  for i = 1, maxTab do
    self.pageInfo[i] = {}
    self.pageInfo[i].tab = self.rootNode:getChild("tab" .. i)
    self.pageInfo[i].title = GetS(titleIds[i])
    self.pageInfo[i].tab:setText(self.pageInfo[i].title)
    self.pageInfo[i].classname = nodeclass[i]
    self.pageInfo[i].resname = nodes[i]
    self.pageInfo[i].rootnode = self.rootNode:getChild(nodes[i] .. "root")
    self.pageInfo[i].node = nil
  end
end

function MiniUIComposeMainView:showPage(index, fromId, param)
  self:setSearchNodeVisible(index)
  if index <= 0 or index > #self.pageInfo then
    return
  end
  self.selectIndex = index
  local pageInfo = self.pageInfo[index]
  local strTitle = pageInfo.title
  if fromId and index == 1 then
    local itemDef = ItemDefCsv:get(fromId)
    if itemDef then
      strTitle = itemDef.Name
    end
  end
  local textTitle = self.titleNode:getChild("title")
  if textTitle then
    textTitle:setText(strTitle)
  end
  if not pageInfo.node then
    local node = UIPackage:createObject("compose", pageInfo.resname)
    pageInfo.rootnode:addChild(node)
    pageInfo.node = node
    pageInfo.code = ClassList[pageInfo.classname].new()
    pageInfo.code:setRoot(node)
    if pageInfo.classname == "MiniUICraftMain" then
      local searchNodeList = {
        btn = self.rootNode:getChild("n52"),
        input = self.rootNode:getChild("text_input")
      }
      pageInfo.code:setSearchNodeList(searchNodeList)
    end
    pageInfo.code:onLoad()
    pageInfo.code:init(param)
  elseif pageInfo.classname == "MiniUICraftMain" and param then
    pageInfo.code:resetParam(param)
  elseif pageInfo.classname == "MiniUIItemRepairMain" then
    pageInfo.code:init()
  end
end

function MiniUIComposeMainView:getCurrentShowPageIndex()
  return self.selectIndex
end

function MiniUIComposeMainView:setSearchNodeVisible(index)
  self.rootNode:getChild("n52"):setVisible(index == 1)
  self.rootNode:getChild("text_input"):setVisible(index == 1)
  self.rootNode:getChild("n51"):setVisible(index == 1)
  self.rootNode:getChild("n55"):setVisible(index == 1)
end

function MiniUIComposeMainView:turnToPage(index)
  if index <= 0 or index > #self.pageInfo then
    return
  end
  self.pageController:setSelectedIndex(index - 1)
end

function MiniUIComposeMainView:updateTabShow(tabs)
  for i = 1, maxTab do
    self.pageInfo[i].tab:setVisible(false)
  end
  if type(tabs) == "table" and 0 < #tabs then
    for _, value in ipairs(tabs) do
      if self.pageInfo[value] then
        self.pageInfo[value].tab:setVisible(true)
      end
    end
  else
  end
end

function MiniUIComposeMainView:onHide()
  for _, value in ipairs(self.pageInfo) do
    if value.code then
      value.code:onHide()
    end
  end
  self.selectIndex = -1
end

function MiniUIComposeMainView:onShow()
  for index, value in ipairs(self.pageInfo) do
    if value.code and index == 1 then
      value.code:onShow()
    end
  end
end

function MiniUIComposeMainView:getCurrentShowPageNode()
  local index = self.pageController:getSelectedIndex() + 1
  if self.pageInfo[index] and self.pageInfo[index].node then
    return self.pageInfo[index].node
  end
  return nil
end

function MiniUIComposeMainView:getCurrentShowPageCode()
  local index = self.pageController:getSelectedIndex() + 1
  if self.pageInfo[index] and self.pageInfo[index].code then
    return self.pageInfo[index].code
  end
  return nil
end

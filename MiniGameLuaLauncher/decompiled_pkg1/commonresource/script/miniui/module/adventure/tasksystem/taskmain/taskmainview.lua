local TaskMainView = Class("TaskMainView")

function TaskMainView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TaskMainView:init()
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(501)
  self.tabInfo = {
    [1] = {
      tabBtnStrId = GetS(90019),
      str = "\228\184\187\231\186\191"
    },
    [2] = {
      tabBtnStrId = GetS(90020),
      str = "\231\148\159\228\186\167"
    },
    [3] = {
      tabBtnStrId = GetS(90021),
      str = "\230\136\152\230\150\151"
    },
    [4] = {
      tabBtnStrId = GetS(90022),
      str = "\230\142\162\231\180\162"
    }
  }
  self.list = self.rootNode:getChild("n6")
  self.tabBtn = {}
  table.insert(self.tabBtn, self.rootNode:getChild("t_tab_up1"))
  table.insert(self.tabBtn, self.rootNode:getChild("t_tab_up2"))
  table.insert(self.tabBtn, self.rootNode:getChild("t_tab_up3"))
  table.insert(self.tabBtn, self.rootNode:getChild("t_tab_up4"))
  for k, v in pairs(self.tabBtn) do
    v:setVisible(false)
  end
  self.closeBtn = self.rootNode:getChild("closetab"):getChild("btn")
  self.rootNode:getChild("closetab"):getChild("title"):setText(GetS(90014))
end

function TaskMainView:initTab(tabTag)
  for k, v in pairs(self.tabBtn) do
    v:setCustomData(-1)
    v:setVisible(false)
  end
  for k, v in pairs(tabTag) do
    local tabBtn = self.tabBtn[k] or nil
    if tabBtn then
      local tab = self.tabInfo[tonumber(v)]
      tabBtn:setVisible(true)
      tabBtn:setCustomData(tonumber(v))
      local title = tabBtn:getChild("title")
      title:setText(tab.tabBtnStrId)
    end
  end
end

function TaskMainView:selectInitTab(key)
  for k, v in pairs(self.tabBtn) do
    local k = v:getCustomData() or 0
    if key == k then
      v:getController("c1"):setSelectedIndex(1)
    else
      v:getController("c1"):setSelectedIndex(0)
    end
  end
end

function TaskMainView:updateSelectInfo(item, itemData)
  GetInst("TaskSystemManager"):UpdateListObjectiveItemInfo(item, itemData)
end

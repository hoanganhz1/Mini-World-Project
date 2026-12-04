local NewMiniworksView = Class("NewMiniworksView", ClassList.UIBaseView)

function NewMiniworksView:Create(param)
  return ClassList.NewMiniworksView.new(param)
end

function NewMiniworksView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.define = {}
  self.define.tab = {
    {
      url_selected = "ui://newMiniWorks/Imgs/icon_featured_o",
      url_noSelected = "ui://newMiniWorks/Imgs/icon_featured_h",
      title = GetS(3816)
    },
    {
      url_selected = "ui://newMiniWorks/Imgs/icon_topic_o",
      url_noSelected = "ui://newMiniWorks/Imgs/icon_topic_h",
      title = GetS(3871)
    }
  }
  self.tabBg = self.root:getChildByPath("Frame.n76")
  self.screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if self.screenEdgeOffset > 0 then
    self.tabBg:setWidth(self.tabBg:getInitSize().width + self.screenEdgeOffset)
  else
    self.screenEdgeOffset = 0
  end
end

function NewMiniworksView:GetTabConfig()
  return self.define.tab
end

function NewMiniworksView:ShowTxtColor(curLabel)
  for k, v in pairs(self.checkBkgList) do
    local name = v:getParent():getChild("Name")
    local icon = v:getParent():getChild("Icon")
    local tabName = v:getParent():getName()
    if k == curLabel then
      name:setColor(self.define.tab.name_select)
      icon:setURL(self.define.tab[tabName].url_selected)
    else
      name:setColor(self.define.tab.name_noSelect)
      icon:setURL(self.define.tab[tabName].url_noSelected)
    end
  end
end

function NewMiniworksView:ShowCheckBkg(curLabel)
  for k, v in pairs(self.checkBkgList) do
    if k == curLabel then
      v:setVisible(true)
    else
      v:setVisible(false)
    end
  end
end

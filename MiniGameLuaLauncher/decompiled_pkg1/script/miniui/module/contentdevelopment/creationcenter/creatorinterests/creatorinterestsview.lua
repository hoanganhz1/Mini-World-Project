local CreatorInterestsView = Class("CreatorInterestsView", ClassList.UIBaseView)

function CreatorInterestsView:Create(param)
  return ClassList.CreatorInterestsView.new(param)
end

function CreatorInterestsView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.packageName = "CreationCenter"
  self.createUIName = "create_panel"
  self.rewardUIName = "reward_panel"
  self.itemUIName1 = "comment_item_1"
  self.itemUIName2 = "comment_item_2"
  self.levelItem = {}
end

function CreatorInterestsView:InitView()
  self.widgets.toplist:setVirtual()
  self.widgets.toplist:setNumItems(0)
  self.widgets.toplist:getScrollPane():cancelDragging()
  self.widgets.list_create:setNumItems(0)
  self.widgets.list_create:getScrollPane():cancelDragging()
  self.widgets.list_create:getScrollPane():setMouseWheelEnabled(false)
  self.widgets.list_reward:setNumItems(0)
  self.widgets.list_reward:getScrollPane():cancelDragging()
  self.widgets.list_reward:getScrollPane():setMouseWheelEnabled(false)
  self.widgets.m_btnTab0:getChild("ntext"):setText(GetS(6660231))
  self.widgets.m_btnTab0:getChild("htext"):setText(GetS(6660231))
  self.widgets.m_btnTab1:getChild("ntext"):setText(GetS(6660234))
  self.widgets.m_btnTab1:getChild("htext"):setText(GetS(6660234))
end

function CreatorInterestsView:InitList(count)
  self.widgets.toplist:setNumItems(count)
  self.widgets.list_create:setNumItems(count)
  self.widgets.list_reward:setNumItems(count)
end

function CreatorInterestsView:SetTopListIndex(index)
  self.widgets.toplist:setSelectedIndex(index)
  self.widgets.list_create:scrollToView(index)
  self.widgets.list_reward:scrollToView(index)
end

function CreatorInterestsView:InitRightItem(obj, cfg)
  for i, data in ipairs(cfg) do
    local rightItem = UIPackage:createObject(self.packageName, self.itemUIName1)
    local m2_des = rightItem:getChild("m2_des")
    local m2_des_h = rightItem:getChild("m2_des_h")
    local m2_icon = rightItem:getChild("m2_icon")
    m2_des:setText(data.desc)
    m2_des_h:setText(data.desc)
    if m2_des_h:getHeight() > m2_des:getHeight() then
      m2_des:setVisible(false)
    else
      m2_des_h:setVisible(false)
    end
    rightItem:getChild("m3_des"):setText(data.title)
    GetInst("GameHallToolInterface"):DownloadPng(m2_icon, data.iconPath)
    obj:getChild("m2_equityList"):addChildAt(rightItem, i - 1)
  end
end

function CreatorInterestsView:InitLevelAwardItem(obj, cfg, level)
  self.levelItem[level] = {}
  for i, data in ipairs(cfg) do
    local rightItem = UIPackage:createObject(self.packageName, self.itemUIName2)
    local ctrl = rightItem:getController("actgift_ctrl")
    ctrl:setSelectedIndex(0)
    local id = data.id and data.id or data.item.id
    local def = Getitemdef(tonumber(id))
    if def and def.Name then
      rightItem:getChild("m2_des"):setText(def.Name)
    end
    local texture = MiniuiGetItemIconTexture(tonumber(id))
    if texture then
      rightItem:getChild("m2_icon"):setTexture(texture)
    end
    if def and def.Chip == 1 then
      rightItem:getChild("chip_icon"):setVisible(true)
    end
    table.insert(self.levelItem[level], rightItem)
    obj:getChild("m2_levelList"):addChildAt(rightItem, i - 1)
  end
end

function CreatorInterestsView:InitActiveAwardItem(obj)
  for i = 1, 2 do
    local rightItem = UIPackage:createObject(self.packageName, self.itemUIName2)
    local ctrl = rightItem:getController("actgift_ctrl")
    ctrl:setSelectedIndex(i)
    obj:getChild("m2_activeList"):addChildAt(rightItem, i - 1)
  end
end

function CreatorInterestsView:InitAwardState()
  local model = GetInst("MiniUIManager"):GetCtrl("CreatorInterests").model
  for level, itemes in ipairs(self.levelItem) do
    local taskInfo = model:GetLevelAwardStateByIndex(level)
    for i, v in ipairs(itemes) do
      if taskInfo.status == 0 then
        v:getChild("m2_state"):setText(GetS(6660433))
        v:getChild("m2_btn"):setVisible(false)
        v:getChild("m2_state"):setVisible(true)
      elseif taskInfo.status == 1 then
        v:getChild("m2_btn"):setVisible(true)
        v:getChild("m2_state"):setVisible(false)
        local btn = tolua.cast(v:getChild("m2_btn"), "miniui.GComponent")
        GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
          local ctrl = GetInst("MiniUIManager"):GetCtrl("CreatorInterests")
          if ctrl then
            ctrl:ReqGetAward(level)
            standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "LevelRewardToReceive", "click", {
              standby1 = ctrl.curLevel
            })
          end
        end)
      elseif taskInfo.status == 2 then
        v:getChild("m2_state"):setText(GetS(6660432))
        v:getChild("m2_btn"):setVisible(false)
        v:getChild("m2_state"):setVisible(true)
      end
    end
  end
end

function CreatorInterestsView:RefreshAwardState(level)
  local items = self.levelItem[level]
  for i, v in ipairs(items) do
    v:getChild("m2_state"):setText(GetS(6660432))
    v:getChild("m2_btn"):setVisible(false)
    v:getChild("m2_state"):setVisible(true)
  end
end

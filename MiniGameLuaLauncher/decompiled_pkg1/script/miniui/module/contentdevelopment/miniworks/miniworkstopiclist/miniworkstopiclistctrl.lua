local MiniWorksTopicListCtrl = Class("MiniWorksTopicListCtrl", ClassList.UIBaseCtrl)

function MiniWorksTopicListCtrl:Create(param)
  return ClassList.MiniWorksTopicListCtrl.new(param)
end

function MiniWorksTopicListCtrl:Init(param)
end

function MiniWorksTopicListCtrl:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
end

function MiniWorksTopicListCtrl:Start()
  self.rootNode = self.view.root
  if not self.rootNode then
    return
  end
  self.content = self.rootNode:getChild("list")
  self.view.content = self.content
  self.scrollPlane = self.content:getScrollPane()
  self.scrollPlane:setMouseWheelEnabled(true)
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:center(false)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local offset = UIFrameMgr:GetScreenEdge()
  local leftPos = 205 + offset
  self.rootNode:setPosition(leftPos, 100)
  self.rootNode:addRelation(scence, Size_RelationType)
  self.rootNode:addRelation(scence, Left_Left_RelationType)
  self.rootNode:addRelation(scence, Top_Top_RelationType)
  self.rootNode:SetFrameLevel(1001)
  self.content:SetFrameLevel(1001)
end

function MiniWorksTopicListCtrl:Refresh()
  local nums = #mapservice.topics
  if nums then
    self.view:SetArchiveNum(nums)
  end
end

function MiniWorksTopicListCtrl:TopicListItemRenderer(comp, index, obj)
  local itemIdx = index + 1
  local data = self.model:GetIncomingParam()
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self:AddItemBtnsEvent(itemIdx, itemObj)
  self.view:RenderListItem(itemIdx, itemObj, data)
end

function MiniWorksTopicListCtrl:OnItemClick(obj, context)
  local index = obj:getParent():getCustomData()
  if index and type(index) == "number" then
    JumpToTopicByIndex(index)
  end
end

function MiniWorksTopicListCtrl:AddItemBtnsEvent(itemIdx, itemObj)
  itemObj:setCustomData(itemIdx)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("click_area"), UIEventType_Click, function(obj, context)
    self:OnItemClick(obj, context)
  end)
end

local StarStationTransferFrameCtrl = Class("StarStationTransferFrameCtrl", ClassList.UIBaseCtrl)

function StarStationTransferFrameCtrl:Create(param)
  return ClassList.StarStationTransferFrameCtrl.new(param)
end

function StarStationTransferFrameCtrl:Init(param)
  self.super:Init(param)
end

function StarStationTransferFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function StarStationTransferFrameCtrl:OnUpdate()
end

function StarStationTransferFrameCtrl:Refresh()
  self.super:Refresh()
  self.view:setTitle(self.model.srcStarStationName, self.model.isSanjiaomen)
  self.view.widgets.list:setNumItems(#self.model.destStarStationList)
end

function StarStationTransferFrameCtrl:Reset()
  self.super:Reset()
end

function StarStationTransferFrameCtrl:FGUIHandleEvent(eventName)
end

function StarStationTransferFrameCtrl:listItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local oldIndex = self.model:getChooseIndex()
  local index = idx + 1
  obj:setName(index)
  local param = self.model.destStarStationList[index]
  if param.consolePos then
    local strPos = string.format("(%s,%s)", param.consolePos.x, param.consolePos.z)
    obj:getChild("n3"):setText(GetS(80015, strPos, param.consolePos.y))
  else
    obj:getChild("n3"):setText(GetS(80015, GetS(80038), GetS(80038)))
  end
  obj:getChild("n10"):setText(param.starStationName)
  obj:getChild("n8"):setText(self.model.costStar)
  local list = obj:getParent():getChildren()
  self:refreshListItem(list[index], index == oldIndex)
end

function StarStationTransferFrameCtrl:OnStarStationTransferResult(transferType, result)
  if transferType == 0 then
    if result == 0 then
      GetInst("StarStationManager"):closeStarStationView(2)
      local gDestStarStationID = GetInst("StarStationManager"):getDefine("gDestStarStationID")
      local param = {
        status = STARSTATION_TRANSFERING,
        starStationID = self.model.srcStarStationID,
        destStarStationID = gDestStarStationID,
        destMapID = self.model.destMapID,
        disableOperateUI = false
      }
      GetInst("StarStationManager"):openStarStationView(3, param)
    elseif result == -2 then
      self:useStarRet_2()
    elseif result == -3 then
      ShowGameTips(GetS(80031), 3)
    elseif result == -4 then
      ShowGameTips(GetS(80029), 3)
    elseif result == -5 then
      ShowGameTips(GetS(80029), 3)
    else
      ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
    end
  elseif result == 0 then
    GetInst("StarStationManager"):closeStarStationView(2)
    local tooldef = ToolDefCsv:get(ITEM_SANJIAOMEN)
    if tooldef and 0 < tooldef.ID and 0 < tooldef.SkillCD then
      CurMainPlayer:setSkillCD(tooldef.ID, tooldef.SkillCD)
    end
  elseif result == -2 then
    self:useStarRet_2()
  else
    ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
  end
end

function StarStationTransferFrameCtrl:listClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if not item then
    return
  end
  local list = item:getParent():getChildren()
  local chooseIndex = tonumber(item:getName())
  local oldIndex = self.model:getChooseIndex()
  if oldIndex == chooseIndex then
    return
  end
  self.model:setChooseIndex(chooseIndex)
  self:refreshListItem(list[oldIndex], false)
  self:refreshListItem(list[chooseIndex], true)
end

function StarStationTransferFrameCtrl:refreshListItem(obj, bool)
  obj:setHeight(bool and 161 or 70)
  obj:getChild("n3"):setVisible(bool)
  obj:getChild("n4"):setVisible(bool)
  obj:getChild("n9"):setVisible(bool)
  obj:getChild("n7"):setVisible(bool)
  obj:getChild("n8"):setVisible(bool)
end

local StarStationStarTravelFrameView = Class("StarStationStarTravelFrameView", ClassList.UIBaseView)

function StarStationStarTravelFrameView:Create(param)
  return ClassList.StarStationStarTravelFrameView.new(param)
end

function StarStationStarTravelFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6000)
end

function StarStationStarTravelFrameView:setReadOnly(readOnly)
  self.widgets.transferTip:setVisible(readOnly)
  self.widgets.m_confrimBtn:setVisible(not readOnly)
end

function StarStationStarTravelFrameView:refreshLeftTab(args)
  if not args then
    return
  end
  local selectIdx = args.idx
  local mapId = args.mapId
  local texture = args.bkg
  for index = 0, 2 do
    local tab = self.widgets.m_mainFrameM_leftList:getChildAt(index)
    if tab then
      tab:getChild("n6"):setVisible(selectIdx ~= index)
      tab:getChild("n7"):setVisible(selectIdx == index)
      tab:getChild("n3"):setVisible(mapId == index)
      tab:getChild("n4"):setVisible(mapId == index)
    end
  end
  if texture then
    self.widgets.m_mapPic:setIcon(texture)
  end
  if args.text then
    self.widgets.m_tip:setText(GenerateUBBStr(GetS(args.text)))
  end
  self.widgets.m_confrimBtn:setTitle(GetS(80011))
  self:setReadOnly(args.readOnly)
end

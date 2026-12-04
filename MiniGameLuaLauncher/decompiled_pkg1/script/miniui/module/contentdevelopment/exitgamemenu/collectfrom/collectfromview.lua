local collectFromView = Class("collectFromView", ClassList.UIBaseView)

function collectFromView:Create(param)
  return ClassList.collectFromView.new(param)
end

function collectFromView:Init(param)
  self.super:Init(param)
  self.isPc = false
  self.strData = {
    GetS(25228),
    GetS(25230),
    GetS(25228) .. "(Y)",
    GetS(25230) .. "(Y)"
  }
end

function collectFromView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(3201)
  self.widgets.collectControl = self.widgets.collect:getController("m2_focus")
  self.widgets.collecttext = self.widgets.collect:getChild("n4")
end

function collectFromView:SetValue(mapInfo, mapname, isLocal, ispc)
  self.isPc = ispc
  if mapInfo then
    if isLocal then
      self.widgets.collect:setTouchable(false)
      self.widgets.collect:setGrayed(true)
    else
      self.widgets.collect:setTouchable(true)
      self.widgets.collect:setGrayed(false)
    end
    self:InitCollectBtnState(mapInfo)
  else
    self.widgets.collect:setTouchable(false)
    self.widgets.collect:setGrayed(true)
  end
  local mapnamestr = "[color=#FA7A0F]" .. mapname .. "[/color]"
  mapnamestr = GetS(25268, mapnamestr)
  self.widgets.text:setText(mapnamestr)
end

function collectFromView:UpdateCollectBtnState(isCollect, count)
  if isCollect then
    self:CollectSetInex(1)
  else
    self:CollectSetInex(0)
  end
end

function collectFromView:InitCollectBtnState(CurArchiveMap)
  if CurArchiveMap and not CurArchiveMap.fromHttp then
    if IsMapCollected(CurArchiveMap.owid) then
      self:CollectSetInex(1)
    else
      self:CollectSetInex(0)
    end
  end
end

function collectFromView:KeyTouch(obj, isDown)
  local btnControll = obj:getController("button")
  if isDown then
    btnControll:setSelectedIndex(1)
  else
    btnControll:setSelectedIndex(0)
  end
end

function collectFromView:CollectSetInex(index)
  local lindex, str = self:GetIndex(index)
  self.widgets.collectControl:setSelectedIndex(lindex)
  self.widgets.collecttext:setText(str)
end

function collectFromView:GetIndex(index)
  local rindex = index
  local str = ""
  if self.isPc then
    rindex = rindex + 2
  end
  str = self.strData[rindex + 1]
  return rindex, str
end

local AIEditorLineRoot = ClassEx("AIEditorLineRoot")

function AIEditorLineRoot:Create(param)
  return ClassList.AIEditorLineRoot.new(param)
end

function AIEditorLineRoot:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = param.root
  self._dragLine = nil
  self._lineData = {}
end

function AIEditorLineRoot:CleanData()
  self._lineData = {}
end

function AIEditorLineRoot:GetLinkInfo(linkInfo)
  for idx, info in ipairs(self._lineData) do
    if linkInfo.beginUUID == info.beginUUID and (not (linkInfo.targetLuaNode or info.targetUUID) or linkInfo.targetUUID == info.targetUUID) then
      return info, idx
    end
  end
end

function AIEditorLineRoot:EndLink(linkInfo)
  linkInfo = linkInfo or {}
  self:RemoveLink(linkInfo)
  if linkInfo.findInput and linkInfo.targetLuaNode then
    local cmdMG = GetInst("AIEditorCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local beginLuaNode = GetInst("AIEditorFactory"):GetLuaNode(linkInfo.beginUUID)
    if beginLuaNode:GetCfg().Type == AIDefine.NodeType.Root then
      cmdList:AddAndExecteSubCmd(beginLuaNode:GetUnlinkCmd(nil, 1))
    end
    cmdList:AddAndExecteSubCmd(linkInfo.targetLuaNode:GetUnlinkCmd(nil, 0))
    linkInfo.targetUUID = linkInfo.targetLuaNode:GetUUID()
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdLink.new(linkInfo))
    cmdList:Commit()
  elseif linkInfo.findOutput and linkInfo.beginLuaNode then
    local cmdMG = GetInst("AIEditorCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local beginLuaNode = linkInfo.beginLuaNode
    if beginLuaNode:GetCfg().Type == AIDefine.NodeType.Root then
      cmdList:AddAndExecteSubCmd(beginLuaNode:GetUnlinkCmd(nil, 1))
    end
    cmdList:AddAndExecteSubCmd(linkInfo.targetNode:GetUnlinkCmd(nil, 0))
    linkInfo.beginUUID = linkInfo.beginLuaNode:GetUUID()
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdLink.new(linkInfo))
    cmdList:Commit()
  end
end

function AIEditorLineRoot:ShowLink(linkInfo)
  local endRect, beginRect
  local beginUUID = linkInfo.beginUUID
  local targetUUID = linkInfo.targetUUID
  local stageLayePos = linkInfo.stageLayePos
  if linkInfo.beginNode then
    beginRect = linkInfo.beginNode:GetOutPutRect()
  elseif beginUUID then
    beginRect = GetInst("AIEditorFactory"):GetLuaNode(beginUUID):GetOutPutRect()
  elseif linkInfo.beginLuaNode then
    beginRect = linkInfo.beginLuaNode:GetOutPutRect()
  else
    beginRect = {
      {
        x = stageLayePos.x,
        y = stageLayePos.y
      },
      {
        x = stageLayePos.x,
        y = stageLayePos.y
      }
    }
  end
  if linkInfo.targetNode then
    endRect = linkInfo.targetNode:GetInputRect()
  elseif targetUUID then
    endRect = GetInst("AIEditorFactory"):GetLuaNode(targetUUID):GetInputRect()
  elseif linkInfo.targetLuaNode then
    endRect = linkInfo.targetLuaNode:GetInputRect()
  else
    endRect = {
      {
        x = stageLayePos.x,
        y = stageLayePos.y
      },
      {
        x = stageLayePos.x,
        y = stageLayePos.y
      }
    }
  end
  if not beginRect or not endRect then
    return
  end
  local lineNode = linkInfo.lineNode
  if not lineNode then
    lineNode = UIPackage:createObject("ugc_aieditor", "linkLineItem")
    self._fuiNode:addChild(lineNode)
    linkInfo.lineNode = lineNode
    lineNode:setName((linkInfo.beginUUID or linkInfo.targetUUID) .. ".line")
    table.insert(self._lineData, linkInfo)
    MiniLog("add new line", linkInfo.beginUUID or "nil", linkInfo.targetUUID or "nil")
    local globalScale = GetInst("AIEditorInterface"):GetScale()
    lineNode:getChild("n0"):getChild("n0"):setScale(1, 1 / globalScale)
    lineNode:getChild("n0"):getChild("head"):setScale(1 / globalScale, 1 / globalScale)
  end
  local beginPos, endPos = self:GetNearPos(beginRect, endRect)
  local angle = self:getAngleByPos(beginPos, endPos)
  lineNode:getChild("n0"):setRotation(angle)
  lineNode:setPosition(beginPos.x, beginPos.y)
  local length = cc.pGetDistance(beginPos, endPos)
  lineNode:getChild("n0"):setWidth(length)
end

function AIEditorLineRoot:GetNearPos(rect1, rect2)
  local minx = math.min(rect1[1].y, rect2[1].y)
  local maxx = math.max(rect1[2].y, rect2[2].y)
  local len = maxx - minx
  local twoLineLen = rect1[2].y - rect1[1].y + rect2[2].y - rect2[1].y
  local beginPos = {x = 0, y = 0}
  local endPos = {x = 0, y = 0}
  if len <= twoLineLen then
    if rect1[1].y < rect2[1].y then
      beginPos.y = rect2[1].y
    else
      beginPos.y = rect1[1].y
    end
    endPos.y = beginPos.y
  elseif rect1[1].y < rect2[1].y then
    beginPos.y = rect1[2].y
    endPos.y = rect2[1].y
  else
    beginPos.y = rect1[1].y
    endPos.y = rect2[2].y
  end
  if rect1[1].x < rect2[1].x then
    beginPos.x = rect1[2].x
    endPos.x = rect2[1].x
  else
    beginPos.x = rect1[1].x
    endPos.x = rect2[2].x
  end
  return beginPos, endPos
end

function AIEditorLineRoot:getAngleByPos(p1, p2)
  local p = {}
  p.x = p2.x - p1.x
  p.y = p2.y - p1.y
  local r = math.atan2(p.y, p.x) * 180 / math.pi
  return r
end

function AIEditorLineRoot:RemoveLink(linkInfo)
  local theLine, index = self:GetLinkInfo(linkInfo)
  if not theLine or not index then
    return
  end
  theLine.lineNode:removeFromParent()
  table.remove(self._lineData, index)
end

function AIEditorLineRoot:DragMoveNode(params)
  local luaBlock = params.luaBlock
  local dragInfo = params.dragInfo
  local uuid = luaBlock:GetUUID()
  luaBlock:GetDragInputOutPutRect()
  for idx, info in ipairs(self._lineData) do
    if uuid == info.beginUUID or info.targetUUID == uuid then
      self:ShowLink(info)
    end
  end
end

function AIEditorLineRoot:UpdateBlockLine(uuid)
  for idx, info in ipairs(self._lineData) do
    if uuid == info.beginUUID or info.targetUUID == uuid then
      self:ShowLink(info)
    end
  end
end

function AIEditorLineRoot:ChangeLineScale()
  local globalScale = GetInst("AIEditorInterface"):GetScale()
  for i, info in ipairs(self._lineData) do
    if info.lineNode and not tolua.isnull(info.lineNode) then
      info.lineNode:getChild("n0"):getChild("n0"):setScale(1, 1 / globalScale)
      info.lineNode:getChild("n0"):getChild("head"):setScale(1 / globalScale, 1 / globalScale)
    end
  end
end

function AIEditorLineRoot:EventTab()
  local switch = {
    [AIDefine.msg.END_LINK_LINE] = function(eventName, params)
      self:EndLink(params)
    end,
    [AIDefine.msg.UPDATE_BLOCK_LINK_LINE] = function(eventName, params)
      self:UpdateBlockLine(params)
    end,
    [AIDefine.msg.SHOW_LINE] = function(eventName, params)
      self:ShowLink(params)
    end,
    [AIDefine.msg.REMOVE_LINE] = function(eventName, params)
      self:RemoveLink(params)
    end,
    [AIDefine.msg.DRAG_BLOCK_MOVING] = function(eventName, params)
      self:DragMoveNode(params)
    end,
    [AIDefine.msg.STAGELAYER_SCALE_CHANGE] = function(eventName, params)
      self:ChangeLineScale()
    end
  }
  return switch
end

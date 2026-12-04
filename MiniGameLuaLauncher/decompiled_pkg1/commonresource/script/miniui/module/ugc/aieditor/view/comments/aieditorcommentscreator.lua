local instance
local AIEditorCommentsCreator = Class("AIEditorCommentsCreator")
local defualtWidth = 160
local defualtHeight = 160

function AIEditorCommentsCreator:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorCommentsCreator.instance()
  end
  return instance
end

function AIEditorCommentsCreator:Init(param)
  self.globalComments = {}
end

function AIEditorCommentsCreator:EventTab()
  local switch = {
    [AIDefine.msg.MENU_BTN_COMMENTS_BLOCK] = function(eventName, param)
      if param and param.blockId then
        local project = GetInst("AIProjectManager"):GetCurProject()
        local vcBlock = project:FindNodeFast(param.blockId)
        if vcBlock and vcBlock:GetCreateComments() then
          return
        end
        local luaBlock = GetInst("AIEditorFactory"):GetLuaNode(param.blockId)
        local size = luaBlock:GetSize()
        local cmdData = {
          id = param.blockId,
          typ = VisualCodeDef.CommentsType.blockComments,
          status = VisualCodeDef.CommentsStatus.unfold,
          text = nil,
          x = size.width + 128,
          y = 0,
          width = defualtWidth,
          height = defualtHeight,
          blockType = luaBlock:GetBlockType()
        }
        local cmdMG = GetInst("AIEditorCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [AIDefine.msg.MENU_BTN_COMMENTS_WORKSPACE] = function(eventName, param)
      if param and param.gPos then
        local screenSize = GetInst("AIEditorInterface"):GetBaseSize()
        local pos = self.blockParent:globalToLocal({
          x = param.gPos.x,
          y = param.gPos.y
        })
        local cmdData = {
          id = GetInst("AIUUIDManager"):GenBlackBoardUUID(),
          typ = VisualCodeDef.CommentsType.globalComments,
          status = VisualCodeDef.CommentsStatus.unfold,
          text = nil,
          x = pos.x,
          y = pos.y,
          width = defualtWidth,
          height = defualtHeight,
          root = self.blockParent,
          createComments = true
        }
        local cmdMG = GetInst("AIEditorCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [AIDefine.msg.MENU_BTN_DELETE_COMMENTS] = function(eventName, param)
      if param and param.id then
        local cmdData
        local project = GetInst("AIProjectManager"):GetCurProject()
        if param.typ == VisualCodeDef.CommentsType.blockComments then
          local vcBlock = project:FindNodeFast(param.id)
          local luaBlock = GetInst("AIEditorFactory"):GetLuaNode(param.id)
          if not vcBlock:GetCreateComments() then
            return
          end
          local pos = vcBlock:GetCommentsPosition()
          local size = vcBlock:GetCommentsSize()
          cmdData = {
            id = param.id,
            typ = param.typ,
            status = vcBlock:GetCommentsStatus(),
            text = vcBlock:GetBlockComments(),
            x = pos.x,
            y = pos.y,
            width = size.width,
            height = size.height,
            blockType = luaBlock:GetBlockType()
          }
        elseif param.typ == VisualCodeDef.CommentsType.globalComments then
          local pos = project:GetCommentsPosition(param.id)
          local size = project:GetCommentsSize(param.id)
          cmdData = {
            id = param.id,
            typ = param.typ,
            status = project:GetCommentsStatus(param.id),
            text = project:GetGlobalComments(param.id),
            x = pos.x,
            y = pos.y,
            width = size.width,
            height = size.height,
            root = self.blockParent
          }
        end
        local cmdMG = GetInst("AIEditorCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdDelComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [AIDefine.msg.MENU_BTN_CLEAR_WORKSPACE] = function(eventName, param)
      local project = GetInst("AIProjectManager"):GetCurProject()
      local commentsArray = project:GetAllComments()
      local tempArray = UgcDeepCopy(commentsArray or {})
      for key, value in pairs(tempArray) do
        self:RemoveGlobalComments(value)
      end
    end,
    [AIDefine.msg.MENU_BTN_PASTE_COMMENTS] = function(eventName, param)
      if param and param.pos then
        local localPos = self.blockParent:globalToLocal(param.pos)
        local data = GetInst("AIEditorUIHelper"):GetCopyComments()
        local cmdData = {
          id = GetInst("AIUUIDManager"):GenBlackBoardUUID(),
          typ = VisualCodeDef.CommentsType.globalComments,
          status = data.status,
          text = data.text,
          x = localPos.x,
          y = localPos.y,
          width = data.width,
          height = data.height,
          root = self.blockParent,
          createComments = true
        }
        local cmdMG = GetInst("AIEditorCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [AIDefine.msg.MENU_BTN_COPY_COMMENTS] = function(eventName, param)
      if param and param.id then
        local project = GetInst("AIProjectManager"):GetCurProject()
        local data = project:GetOneComments(param.id)
        GetInst("AIEditorUIHelper"):SetCopyComments(data)
        GetInst("AIEditorUIHelper"):SetCopyInfo(nil)
      end
    end,
    [AIDefine.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS] = function(eventName, param)
      if param and param.id and param.pos then
        local localPos = self.blockParent:globalToLocal(param.pos)
        local project = GetInst("AIProjectManager"):GetCurProject()
        local data = project:GetOneComments(param.id)
        local cmdData = {
          id = GetInst("AIUUIDManager"):GenBlackBoardUUID(),
          typ = VisualCodeDef.CommentsType.globalComments,
          status = data.status,
          text = data.text,
          x = localPos.x + 64,
          y = localPos.y + 64,
          width = data.width,
          height = data.height,
          root = self.blockParent,
          createComments = true
        }
        local cmdMG = GetInst("AIEditorCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end
  }
  return switch
end

function AIEditorCommentsCreator:onStart()
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AIEditorCommentsCreator:OnRemove()
  self._msgHandler.unregByEventTab(self._EventList)
end

function AIEditorCommentsCreator:Dispatcher(msg, param)
  if not msg then
    return
  end
  self._msgHandler:dispatcher(msg, param)
end

function AIEditorCommentsCreator:SetGlobalCommentsRoot(param)
  if param.blockParent then
    self.blockParent = param.blockParent
  end
  if param.touchParent then
    self.touchParent = param.touchParent
  end
end

function AIEditorCommentsCreator:GetGlobalCommentsRoot()
  return {
    blockParent = self.blockParent,
    touchParent = self.touchParent
  }
end

function AIEditorCommentsCreator:SetDeleteRangeX(x)
  self.deleteRangeX = x
end

function AIEditorCommentsCreator:GetDeleteRangeX()
  return self.deleteRangeX
end

function AIEditorCommentsCreator:CreateGlobalComments(param)
  local commentsInst = ClassList.AIEditorCommentsNode.new()
  param.root = param.root or self.blockParent
  commentsInst:InitData(param)
  commentsInst:AddComments(param)
  if param.isPreview then
    return commentsInst
  end
  local id = param.id
  self.globalComments[id] = commentsInst
end

function AIEditorCommentsCreator:LoadGlobalCommentsFromDB()
  if not self.blockParent then
    return
  end
  if GetInst("AIEditorFunction"):IsRunMode() then
    return
  end
  local project = GetInst("AIProjectManager"):GetCurProject()
  local commentsArray = project:GetAllComments()
  for index, value in ipairs(commentsArray or {}) do
    if value.id and value.status and value.typ then
      local pos = project:GetCommentsPosition(value.id)
      local size = project:GetCommentsSize(value.id)
      local param = {
        id = value.id,
        typ = VisualCodeDef.CommentsType.globalComments,
        status = project:GetCommentsStatus(value.id) or VisualCodeDef.CommentsStatus.unfold,
        text = project:GetGlobalComments(value.id),
        x = pos.x,
        y = pos.y,
        width = size.width,
        height = size.height,
        root = self.blockParent
      }
      local commentsInst = ClassList.AIEditorCommentsNode.new()
      commentsInst:InitData(param)
      commentsInst:InitComments(param)
      local id = param.id
      self.globalComments[id] = commentsInst
    end
  end
end

function AIEditorCommentsCreator:RemoveGlobalComments(param)
  local id = param.id
  if not self.globalComments[id] then
    return
  end
  self.globalComments[id].commentsNode:removeFromParent()
  self.globalComments[id] = nil
  local project = GetInst("AIProjectManager"):GetCurProject()
  project:RemoveGlobalComments(id)
end

function AIEditorCommentsCreator:UpdateCommentsForward(param)
  if not param.id then
    return
  end
  self.globalComments[param.id]:UpdateCommentsForward(param)
end

function AIEditorCommentsCreator:UpdateCommentsBack(param)
  if not param.id then
    return
  end
  self.globalComments[param.id]:UpdateCommentsBack(param)
end

function AIEditorCommentsCreator:RemoveGlobalCommentsUI()
  local tab = self.globalComments or {}
  for key, value in pairs(tab) do
    value.commentsNode:removeFromParent()
  end
  self.globalComments = {}
end

function AIEditorCommentsCreator:Clear()
  self.globalComments = {}
end

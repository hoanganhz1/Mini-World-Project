local instance
local CommentsCreator = Class("CommentsCreator")
local defualtWidth = 160
local defualtHeight = 160

function CommentsCreator:GetInst()
  if instance == nil then
    instance = ClassList.CommentsCreator.instance()
  end
  return instance
end

function CommentsCreator:Init(param)
  self.globalComments = {}
end

function CommentsCreator:EventTab()
  local switch = {
    [VisualCodeDef.msg.MENU_BTN_COMMENTS_BLOCK] = function(eventName, param)
      if param and param.blockId then
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local vcBlock = MainWorkspace:GetBlockById(param.blockId)
        if vcBlock and vcBlock:GetCreateComments() then
          return
        end
        local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(param.blockId)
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
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_COMMENTS_WORKSPACE] = function(eventName, param)
      if param and param.gPos then
        local screenSize = GetInst("VisualCodeInterface"):GetBaseSize()
        local pos = self.blockParent:globalToLocal({
          x = param.gPos.x,
          y = param.gPos.y
        })
        local cmdData = {
          id = VCGenUUIDString(),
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
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdAddComments.new(cmdData))
        cmdList:Commit()
        self:Dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS] = function(eventName, param)
      if param and param.id then
        local cmdData
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        if param.typ == VisualCodeDef.CommentsType.blockComments then
          local vcBlock = MainWorkspace:GetBlockById(param.id)
          local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(param.id)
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
          local pos = MainWorkspace:GetCommentsPosition(param.id)
          local size = MainWorkspace:GetCommentsSize(param.id)
          cmdData = {
            id = param.id,
            typ = param.typ,
            status = MainWorkspace:GetCommentsStatus(param.id),
            text = MainWorkspace:GetGlobalComments(param.id),
            x = pos.x,
            y = pos.y,
            width = size.width,
            height = size.height
          }
        end
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdDelComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_CLEAR_WORKSPACE] = function(eventName, param)
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local commentsArray = MainWorkspace:GetAllComments()
      local tempArray = UgcDeepCopy(commentsArray or {})
      for key, value in pairs(tempArray) do
        self:RemoveGlobalComments(value)
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_PASTE_COMMENTS] = function(eventName, param)
      if param and param.pos then
        local localPos = self.blockParent:globalToLocal(param.pos)
        local data = GetInst("VisualCodeUIHelper"):GetCopyComments()
        local cmdData = {
          id = VCGenUUIDString(),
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
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_COPY_COMMENTS] = function(eventName, param)
      if param and param.id then
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local data = MainWorkspace:GetOneComments(param.id)
        GetInst("VisualCodeUIHelper"):SetCopyComments(data)
        GetInst("VisualCodeUIHelper"):SetCopyInfo(nil)
      end
    end,
    [VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS] = function(eventName, param)
      if param and param.id and param.pos then
        local localPos = self.blockParent:globalToLocal(param.pos)
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local data = MainWorkspace:GetOneComments(param.id)
        local cmdData = {
          id = VCGenUUIDString(),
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
        local cmdMG = GetInst("VisualCodeCmdManager")
        local cmdList = cmdMG:NewCmdBranch()
        cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdAddComments.new(cmdData))
        cmdList:Commit()
      end
    end
  }
  return switch
end

function CommentsCreator:onStart()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function CommentsCreator:OnRemove()
  self._msgHandler.unregByEventTab(self._EventList)
end

function CommentsCreator:Dispatcher(msg, param)
  if not msg then
    return
  end
  self._msgHandler:dispatcher(msg, param)
end

function CommentsCreator:SetGlobalCommentsRoot(param)
  if param.blockParent then
    self.blockParent = param.blockParent
  end
  if param.touchParent then
    self.touchParent = param.touchParent
  end
end

function CommentsCreator:GetGlobalCommentsRoot()
  return {
    blockParent = self.blockParent,
    touchParent = self.touchParent
  }
end

function CommentsCreator:SetDeleteRangeX(x)
  self.deleteRangeX = x
end

function CommentsCreator:GetDeleteRangeX()
  return self.deleteRangeX
end

function CommentsCreator:CreateGlobalComments(param)
  local commentsInst = ClassList.CommentsNode.new()
  param.root = param.root or self.blockParent
  commentsInst:InitData(param)
  commentsInst:AddComments(param)
  if param.isPreview then
    return commentsInst
  end
  local id = param.id
  self.globalComments[id] = commentsInst
  self:Dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
end

function CommentsCreator:LoadGlobalCommentsFromDB()
  if not self.blockParent then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local commentsArray = MainWorkspace:GetAllComments()
  for index, value in ipairs(commentsArray or {}) do
    if value.id and value.status and value.typ then
      local pos = MainWorkspace:GetCommentsPosition(value.id)
      local size = MainWorkspace:GetCommentsSize(value.id)
      local param = {
        id = value.id,
        typ = VisualCodeDef.CommentsType.globalComments,
        status = MainWorkspace:GetCommentsStatus(value.id) or VisualCodeDef.CommentsStatus.unfold,
        text = MainWorkspace:GetGlobalComments(value.id),
        x = pos.x,
        y = pos.y,
        width = size.width,
        height = size.height,
        root = self.blockParent
      }
      local commentsInst = ClassList.CommentsNode.new()
      commentsInst:InitData(param)
      commentsInst:InitComments(param)
      local id = param.id
      self.globalComments[id] = commentsInst
    end
  end
end

function CommentsCreator:RemoveGlobalComments(param)
  local id = param.id
  if not self.globalComments[id] then
    return
  end
  self.globalComments[id].commentsNode:removeFromParent()
  self.globalComments[id] = nil
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:RemoveGlobalComments(id)
  self:Dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
end

function CommentsCreator:UpdateCommentsForward(param)
  if not param.id then
    return
  end
  self.globalComments[param.id]:UpdateCommentsForward(param)
end

function CommentsCreator:UpdateCommentsBack(param)
  if not param.id then
    return
  end
  self.globalComments[param.id]:UpdateCommentsBack(param)
end

function CommentsCreator:RemoveGlobalCommentsUI()
  local tab = self.globalComments or {}
  for key, value in pairs(tab) do
    value.commentsNode:removeFromParent()
  end
  self.globalComments = {}
end

function CommentsCreator:Clear()
  self.globalComments = {}
end

local CodeAnswerMgr = ClassEx("CodeAnswerMgr")
local instance

function CodeAnswerMgr:GetInst()
  if instance == nil then
    instance = ClassList.CodeAnswerMgr.instance()
  end
  return instance
end

function CodeAnswerMgr:Init(param)
  self.answerDB = {}
  self.owid = 0
end

function CodeAnswerMgr:CreateCodeAnswer(brief)
  if not brief or not brief.blockId then
    return
  end
  local count = self:GetCodeAnserCount() + 1
  brief.name = GetS(300347) .. count
  brief.createTime = os.time()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local blockData = MainWorkspace:GetBlockById(brief.blockId)
  if blockData then
    brief.blockJson = blockData:ToJson(VCBlockToTableType.Copy)
  end
  local answerId = VCGenUUIDBase()
  self.answerDB[answerId] = brief
end

function CodeAnswerMgr:DeleteCodeAnswer(answerId)
  if not answerId or not self.answerDB[answerId] then
    return
  end
  self.answerDB[answerId] = nil
end

function CodeAnswerMgr:DeleteCodeAnswerByWorkSpaceId(workspaceId)
  local ids = {}
  for answerId, brief in pairs(self.answerDB or {}) do
    if brief.workspaceId == workspaceId then
      table.insert(ids, answerId)
    end
  end
  for i = #ids, 1, -1 do
    self:DeleteCodeAnswer(ids[i])
  end
end

function CodeAnswerMgr:DeleteCodeAnswerByBlockId(BlockId)
  local ids = {}
  for answerId, brief in pairs(self.answerDB or {}) do
    if brief.BlockId == BlockId then
      table.insert(ids, answerId)
    end
  end
  for i = #ids, 1, -1 do
    self:DeleteCodeAnswer(ids[i])
  end
end

function CodeAnswerMgr:ModifyAnswerName(answerId, name)
  if not answerId or not self.answerDB[answerId] then
    return
  end
  local brief = self.answerDB[answerId]
  brief.name = name or ""
end

function CodeAnswerMgr:GetCodeAnserCount()
  local count = 0
  for key, value in pairs(self.answerDB or {}) do
    count = count + 1
  end
  return count
end

function CodeAnswerMgr:OpenVisualCode(owid)
  self.owid = owid or self.owid
  self:Load()
end

function CodeAnswerMgr:CloseVisualCode()
  self:Save()
  self.owid = 0
  self.answerDB = {}
end

function CodeAnswerMgr:ExitVisualCode()
end

function CodeAnswerMgr:ToTable()
  local answerList = {}
  self:CopyMember(self.answerDB, answerList)
  return answerList
end

function CodeAnswerMgr:ToJson()
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable())
end

function CodeAnswerMgr:CopyMember(src, desc)
  for id, brief in pairs(src) do
    desc[id] = {
      blockId = brief.blockId,
      workspaceId = brief.workspaceId,
      actorType = brief.actorType,
      actorId = brief.actorId,
      name = brief.name,
      blockJson = brief.blockJson
    }
    desc[id] = UgcDeepCopy(brief)
  end
end

function CodeAnswerMgr:InitFromTable(answerDB)
  self.answerDB = {}
  self:CopyMember(answerDB, self.answerDB)
end

function CodeAnswerMgr:Load()
  if not GetInst("UgcFileSystem"):IsFileExisted(self:GetFilePath()) then
    return false
  end
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetFilePath())
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  self:InitFromTable(info)
  return true
end

function CodeAnswerMgr:Save()
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(self:GetFilePath(), json)
  end
end

function CodeAnswerMgr:GetFilePath()
  if not self.owid then
    return ""
  end
  return "data/w" .. self.owid .. "/visualcode/codeAnswer.db"
end

function CodeAnswerMgr:GetCodeAnswer(answerId)
  if not answerId or not self.answerDB[answerId] then
    return
  end
  return self.answerDB[answerId]
end

function CodeAnswerMgr:GetCodeAnswerDB()
  local answerDB = {}
  for id, brief in pairs(self.answerDB) do
    local tmp = UgcDeepCopy(brief)
    tmp.id = id
    table.insert(answerDB, tmp)
  end
  table.sort(answerDB, function(a, b)
    return (a.createTime or 0) < (b.createTime or 0)
  end)
  return answerDB
end

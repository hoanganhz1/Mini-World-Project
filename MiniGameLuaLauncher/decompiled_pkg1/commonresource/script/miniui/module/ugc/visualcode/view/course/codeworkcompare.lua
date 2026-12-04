local CodeWorkCompare = ClassEx("CodeWorkCompare")
local instance

function CodeWorkCompare:GetInst()
  if instance == nil then
    instance = ClassList.CodeWorkCompare.instance()
  end
  return instance
end

function CodeWorkCompare:Init(param)
end

function CodeWorkCompare:ToArray(topBlock, outArray)
  if not topBlock or not outArray then
    return
  end
  table.insert(outArray, topBlock)
  if topBlock.nextBlock then
    self:ToArray(topBlock.nextBlock, outArray)
  end
end

function CodeWorkCompare:IsEqual(workBlock, ansBlock, argsCheck, strict)
  if not (not workBlock.ID or ansBlock.ID) or not workBlock.ID and ansBlock.ID or workBlock.ID ~= ansBlock.ID then
    return false
  end
  if not (not workBlock.paramid or ansBlock.paramid) or not workBlock.paramid and ansBlock.paramid or workBlock.paramid ~= ansBlock.paramid then
    return false
  end
  if not (not workBlock.blockType or ansBlock.blockType) or not workBlock.blockType and ansBlock.blockType or workBlock.blockType ~= ansBlock.blockType then
    return false
  end
  if not (not ansBlock.name or workBlock.name) or ansBlock.name ~= workBlock.name then
    return false
  end
  if argsCheck then
    if ansBlock.messages and not workBlock.messages then
      return false
    end
    if ansBlock.messages and workBlock.messages and #workBlock.messages < #ansBlock.messages then
      return false
    end
    if strict and ansBlock.messages and workBlock.messages and #workBlock.messages ~= #ansBlock.messages then
      return false
    end
    if not (not ansBlock.innerBlock or workBlock.innerBlock) or not ansBlock.innerBlock and workBlock.innerBlock then
      return false
    end
    if ansBlock.innerBlock and workBlock.innerBlock then
    elseif not (not workBlock.value or ansBlock.value) or not workBlock.value and ansBlock.value or workBlock.value ~= ansBlock.value then
      return false
    end
    if ansBlock.children and not workBlock.children then
      return false
    end
  end
  return true
end

function CodeWorkCompare:ToArgsList(block)
  local argsList = {}
  for i = 1, #(block.messages or {}) do
    local args = block.messages[i].args or {}
    for j = 1, #args do
      if args[j].name ~= "SUBSTACK" then
        table.insert(argsList, block.messages[i])
      end
    end
  end
  return argsList
end

function CodeWorkCompare:CompareBlockWithArgs(workBlock, ansBlock, argsCheck, strict)
  local workBranch = self:ToArgsList(workBlock)
  local ansBranch = self:ToArgsList(ansBlock)
  if #workBranch ~= #ansBranch then
    return false
  end
  for i = 1, #(ansBlock.messages or {}) do
    local workArgs = workBlock.messages[i].args or {}
    local ansArgs = ansBlock.messages[i].args or {}
    for j = 1, #ansArgs do
      if argsCheck and not self:CompareBlock(workArgs[j], ansArgs[j], argsCheck, strict) then
        return false
      end
      if argsCheck and ansArgs[j].nextBlock and not workArgs[j].nextBlock then
        return false
      end
      if ansArgs[j].name == "SUBSTACK" and ansArgs[j].name == "SUBSTACK" then
        if strict then
          if ansArgs[j].nextBlock and not workArgs[j].nextBlock then
            return false
          end
          if not ansArgs[j].nextBlock and workArgs[j].nextBlock then
            return false
          end
          if ansArgs[j].nextBlock and workArgs[j].nextBlock and #ansArgs[j].nextBlock ~= #workArgs[j].nextBlock then
            return false
          end
        end
        if workArgs[j].nextBlock and ansArgs[j].nextBlock and not self:MatchBlocks(workArgs[j].nextBlock, ansArgs[j].nextBlock, argsCheck, strict) then
          return false
        end
      end
    end
  end
  return true
end

function CodeWorkCompare:CompareBlockWithTrigger(workBlock, ansBlock, argsCheck, strict)
  local workGroup = workBlock.children or {}
  local ansGroup = ansBlock.children or {}
  for key, group in pairs(ansGroup) do
    if workGroup[key] and ansGroup[key] and #workGroup[key] == #ansGroup[key] then
      for i = 1, #workGroup[key] do
        if not self:CompareBlock(workGroup[key][i], ansGroup[key][i], argsCheck, strict) then
          return false
        end
      end
    else
      return false
    end
  end
  return true
end

function CodeWorkCompare:CompareBlock(workBlock, ansBlock, argsCheck, strict)
  if not workBlock or not ansBlock then
    return false
  end
  if not self:IsEqual(workBlock, ansBlock, argsCheck, strict) then
    return false
  end
  if argsCheck and workBlock.innerBlock and ansBlock.innerBlock and not self:CompareBlock(workBlock.innerBlock, ansBlock.innerBlock, argsCheck, strict) then
    return false
  end
  if workBlock.blockType then
    if workBlock.blockType == VSBlockType.TriggerBlock then
      if not self:CompareBlockWithTrigger(workBlock, ansBlock, argsCheck, strict) then
        return false
      end
    elseif not self:CompareBlockWithArgs(workBlock, ansBlock, argsCheck, strict) then
      return false
    end
  end
  return true
end

function CodeWorkCompare:CompareBlocks(workArray, ansArray, argsCheck, strict)
  for i = 1, #ansArray do
    if not self:CompareBlock(workArray[i], ansArray[i], argsCheck, strict) then
      return false
    end
  end
  return true
end

function CodeWorkCompare:MatchBlocks(topBlock, ansBlocks, argsCheck, strict)
  if not topBlock or not ansBlocks then
    return false
  end
  local workArray, ansArray = {}, {}
  self:ToArray(topBlock, workArray)
  self:ToArray(ansBlocks, ansArray)
  if strict then
    if #workArray ~= #ansArray then
      return false
    end
  elseif #workArray < #ansArray then
    return false
  end
  for index = 1, #workArray do
    local leftLen = #workArray - index + 1
    if leftLen < #ansArray then
      return false
    end
    local matchArray = {}
    for i = index, #ansArray + index - 1 do
      table.insert(matchArray, workArray[i])
    end
    for i = 1, #ansArray do
      if self:CompareBlocks(matchArray, ansArray, argsCheck, strict) then
        return true
      end
    end
  end
  return false
end

function CodeWorkCompare:SearchSubBranch(topBlock, branchs)
  local blockArray = {}
  self:ToArray(topBlock, blockArray)
  for _, block in ipairs(blockArray) do
    for index = 1, #(block.messages or {}) do
      local workArgs = block.messages[index].args or {}
      for j = 1, #workArgs do
        if workArgs[j].name == "SUBSTACK" and workArgs[j].nextBlock then
          table.insert(branchs, workArgs[j].nextBlock)
          self:SearchSubBranch(workArgs[j].nextBlock, branchs)
        end
      end
    end
  end
end

function CodeWorkCompare:MatchAnswer(codeObjId, workspaceId, answerId, methodId, modeId, matchEvent)
  print(">>>> @todo ", codeObjId, workspaceId, answerId, methodId, modeId, matchEvent)
  if not (workspaceId and answerId and methodId) or not methodId then
    print("CodeWorkCompare param error ", codeObjId, workspaceId, answerId, methodId, modeId, matchEvent)
    return false
  end
  local argsCheck = modeId == 820005
  local strict = methodId == 820003
  local owid
  if CurWorld and CurWorld:getOWID() then
    owid = CurWorld:getOWID()
  end
  GetInst("CodeActorMgr"):OpenVisualCode(owid)
  GetInst("CodeAnswerMgr"):OpenVisualCode(owid)
  local workspace = GetInst("CodeActorMgr"):GetVCWorkSpace(workspaceId)
  local codeAns = GetInst("CodeAnswerMgr"):GetCodeAnswer(answerId)
  if not codeAns or not workspace then
    print("CodeWorkCompare error ", workspaceId, codeAns, workspace)
    return false
  end
  local blockJson = codeAns.blockJson
  local blockData = GetInst("UgcFileSystem"):Json2Table(blockJson)
  local matchSuc = false
  local topBlockDB = workspace:GetTopBlockDB()
  for _, topBlock in pairs(topBlockDB or {}) do
    local function MatchFunc()
      if self:MatchBlocks(topBlock, blockData, argsCheck, strict) then
        print(">>>> @todo MatchAnswer return true")
        
        return true
      end
      if not strict then
        local branchs = {}
        self:SearchSubBranch(topBlock, branchs)
        for _, branch in ipairs(branchs) do
          if self:MatchBlocks(branch, blockData, argsCheck, strict) then
            print(">>>> @todo MatchAnswer return true")
            return true
          end
        end
      end
      return false
    end
    
    if matchEvent then
      if topBlock.blockType == VSBlockType.Event and MatchFunc() then
        matchSuc = true
        break
      end
    elseif MatchFunc() then
      matchSuc = true
      break
    end
  end
  GetInst("CodeActorMgr"):CloseVisualCode(owid)
  GetInst("CodeAnswerMgr"):CloseVisualCode(owid)
  return matchSuc
end
